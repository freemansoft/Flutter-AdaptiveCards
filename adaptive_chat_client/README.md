# adaptive_chat_client

A **server-driven-UI (SDUI) chat demo** for `flutter_adaptive_cards_fs`. The chat
log is a scrolling list of **Adaptive Cards authored entirely by the server**, and
the compose box is itself an Adaptive Card — so the whole conversation is driven by
card JSON, exercising the library's host-invoke patterns end to end.

Pairs with the Dart `shelf` backend in
[`../adaptive_chat_server_dart`](../adaptive_chat_server_dart).
Design notes: [`docs/superpowers/specs/2026-08-09-adaptive-chat-server-dart-design.md`](../docs/superpowers/specs/2026-08-09-adaptive-chat-server-dart-design.md).

```mermaid
flowchart TB
  PERSON["Person"]
  CLIENT["Chat client<br/>adaptive_chat_client (Flutter)"]
  SERVER["Chat server<br/>adaptive_chat_server_dart (shelf)"]
  OLLAMA["Ollama<br/>local model, /api/chat"]
  PERSON -->|"types a message"| CLIENT
  CLIENT -->|"renders card bubbles"| PERSON
  CLIENT -->|"POST .../interactions"| SERVER
  SERVER -->|"envelope of Adaptive Cards"| CLIENT
  SERVER -->|"system prompt + history + turn"| OLLAMA
  OLLAMA -->|"reply text or card JSON"| SERVER
```

## What makes it "server-driven"

- **The client is deliberately dumb.** It renders only what the server returns and
  never composes bubble UI itself. Bubble **alignment, fill colour, and rounded
  corners are all authored in the card JSON** by the server (a `ColumnSet` with a
  `stretch` spacer pushes a bubble left/right; `Container` `style` + `roundedCorners`
  give it its fill and shape). Swapping the server's card authoring changes the look
  with no client change.
- **The compose box is an Adaptive Card**, not a native widget: an `Input.Text`
  (multiline) + `Action.Submit`, wired through
  [`flutter_adaptive_cards_host_fs`](../packages/flutter_adaptive_cards_host_fs). Its
  submit flows through the exact same host-invoke path that in-card forms would — the
  point of the demo.
- **Rounded bubbles** come from the core library's Teams `roundedCorners` support:
  the server sets `roundedCorners: true` on each bubble `Container`, and
  `chatHostConfigs()` sets a 16 px `HostConfig.cornerRadius`.

## Architecture

```mermaid
flowchart TB
  subgraph app["adaptive_chat_client (Flutter)"]
    CP["ChatPage\napp bar (New conversation) · log · pending · start-error retry"]
    CC["ConversationController (ChangeNotifier)\nmessages · pending · composeEpoch · startError"]
    COMP["Compose card (Adaptive Card)\nInput.Text(message) + Action.Submit(send)\nwrapped in InheritedAdaptiveCardHandlers"]
    CBC["ChatBackendClient\nstartConversation() · sendInteraction()"]
    HC["chatHostConfigs()\nHostConfig(cornerRadius: 16)"]
    CP --> CC
    CP --> COMP
    COMP -->|onSubmit → send| CC
    CC --> CBC
    CP -. renders each message via .-> ADAPTIVE["AdaptiveCardsCanvas.map / RawAdaptiveCard\n(flutter_adaptive_cards_fs)"]
    HC --> ADAPTIVE
  end
  CBC -->|"POST {postNext} (X-Interaction-Id, PlainJson body)"| SRV["adaptive_chat_server_dart\n(shelf)"]
  SRV -->|"envelope: messages[] + links"| CBC
  CBC -->|appendMessages| CC
```

### Components (`lib/src/`)

| File                           | Responsibility                                                                                                                                                                                                                                                                             |
| ------------------------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `chat_models.dart`             | `ChatStart`, `ChatEnvelope` (`messages[]` + `links{self, postNext}`), `ChatBackendException` — wire types + `fromJson`.                                                                                                                                                                    |
| `chat_backend_client.dart`     | Transport. Reuses the host package's **request** serialization (`AdaptiveCardInvokeRequest.fromSubmit` + `PlainJsonInvokeAdapter.toMap`) to POST the compose submit, then parses the **chat envelope itself** (the response is cards to append, not an invoke-effect patch).               |
| `conversation_controller.dart` | `ChangeNotifier` state: rendered `messages`, `pending`, `composeEpoch` (resets the compose input), `starting`/`startError` (start-failure surfacing), `ready`. Client-generated interaction ids; follows `postNext`.                                                                       |
| `chat_page.dart`               | The screen: app bar (New conversation), the `ListView.builder` bubble log (`ObjectKey(card)` + fade entrance, auto-scrolled to the bottom on each new card), the pending indicator, the keyed `start-error` retry banner, and the compose card wrapped in `InheritedAdaptiveCardHandlers`. |
| `compose_card.dart`            | The compose Adaptive Card map (`Input.Text id=message`, multiline; `Action.Submit id=send`).                                                                                                                                                                                               |
| `chat_card_registry.dart`      | `chatCardTypeRegistry` — `Chart.*` elements and the inline `Media` player for server-authored bubbles.                                                                                                                                                                                     |
| `chat_host_config.dart`        | `chatHostConfigs()` — light/dark `HostConfig(cornerRadius: 16)` so bubbles read as rounded chat bubbles.                                                                                                                                                                                   |

### The wire contract (client view)

1. On launch, `ConversationController.startConversation()` → `POST /conversations` →
   `{ conversationId, links.postNext }`.
2. Compose **Submit** → `controller.send(text)` → `ChatBackendClient.sendInteraction`
   → `POST {postNext}` with header `X-Interaction-Id: <client id>` and a PlainJson
   invoke body (`{ kind, actionId, data: { message } }`).
3. Response is an **envelope** `{ conversationId, interactionId, messages[], links{self, postNext} }`.
   The controller appends `messages[]` to the log and
   follows the new `postNext` for the next send.
4. Reposting the **same** `X-Interaction-Id` returns the stored envelope
   (idempotent) — protects against double-submit.

A polished pending indicator + fade-in cover the round-trip (the model is
server-authoritative, so nothing renders until the server replies).

### Sequence (start on launch, then a send)

The controller is the hub: it never throws to the UI (start failures land in
`startError`), it flips `pending`/`composeEpoch` around each send, and it
`notifyListeners()` at every state change so the `ListenableBuilder` in
`ChatPage` re-renders. The compose box is itself an Adaptive Card, so a Submit
arrives through `InheritedAdaptiveCardHandlers.onSubmit` — the same host-invoke
path an in-card form would use.

```mermaid
---
title: "adaptive_chat_client — start conversation, then send a message"
---
sequenceDiagram
    autonumber
    participant U as User
    participant P as ChatPage (Flutter UI)
    participant K as Compose card<br/>Input.Text + Action.Submit
    participant C as ConversationController
    participant B as ChatBackendClient
    participant S as adaptive_chat_server_dart

    Note over P,S: App launch — start a conversation (from initState)
    P->>C: startConversation()
    C->>C: starting = true, notifyListeners()
    C->>B: startConversation()
    B->>S: POST /conversations
    alt 200 OK
        S-->>B: { conversationId, links.postNext }
        B-->>C: ChatStart
        C->>C: store conversationId + postNext, clear messages (ready = true)
    else non-200 / no connection
        S-->>B: error
        B-->>C: throw ChatBackendException
        C->>C: startError = e (ready stays false)
    end
    C->>C: starting = false, notifyListeners()
    C-->>P: rebuild — bubble log, or start-error retry banner

    Note over U,S: Send a message
    U->>K: type text, tap Submit
    K->>P: onSubmit(invoke.data.message)<br/>via InheritedAdaptiveCardHandlers
    P->>C: send(text)
    alt not ready / empty text / already pending
        C-->>P: ignored (no-op)
    else send
        C->>C: pending = true, composeEpoch++, notifyListeners()
        C-->>P: rebuild — pending bubble + empty compose card
        C->>B: sendInteraction(postNext, interactionId = i_000N, invoke)
        B->>B: AdaptiveCardInvokeRequest.fromSubmit + PlainJsonInvokeAdapter.toMap
        B->>S: POST {postNext}<br/>X-Interaction-Id + PlainJson body {data.message}
        Note over B,S: reposting the same X-Interaction-Id returns the stored envelope (idempotent)
        S-->>B: envelope { messages[], links.postNext }
        B-->>C: ChatEnvelope
        C->>C: messages.addAll(...), postNext = new, pending = false, notifyListeners()
        C-->>P: rebuild
        P->>P: render each card via AdaptiveCardsCanvas.map + auto-scroll to bottom
    end
```

## Run

Start the backend first (see
[`../adaptive_chat_server_dart`](../adaptive_chat_server_dart)), then:

```bash
fvm flutter run -d chrome    # or -d macos
```

The client points at `http://localhost:8000` by default. In VS Code use the
**Adaptive Chat - Web** / **Adaptive Chat - Current** run targets, or the
**Adaptive Chat (server + web)** / **Adaptive Chat (Ollama server + web)**
compounds to launch server + app together.

**macOS + Chrome (web):** the first time the web build calls the local server,
macOS may block it until you enable **Google Chrome** under **System Settings →
Privacy & Security → Local Network**. Symptom: the app loads but every send
fails with a connection error.

**macOS (native app):** the desktop build runs in the App Sandbox, which blocks
**outbound** connections unless the app carries the network-client entitlement.
This repo enables `com.apple.security.network.client` in
[`macos/Runner/DebugProfile.entitlements`](macos/Runner/DebugProfile.entitlements)
and [`macos/Runner/Release.entitlements`](macos/Runner/Release.entitlements); if
you see "unable to connect," confirm those keys are present and do a **full
rebuild** (`fvm flutter run -d macos`) — entitlements are applied at build/sign
time, so a hot reload/restart won't pick them up. (This is a build entitlement,
not the Local Network system-settings toggle the web client needs.)

## Localization

The app's own chrome (app bar title, tooltips, the start-error banner, the
compose box's placeholder/Send button, and the default bubble role labels) is
localized via gen-l10n + `.arb` files — English and Spanish
today. This is ordinary Flutter app localization, distinct from the packages
under `packages/`, which ship no `.arb` files by design (see
[`docs/documentation-scope.md`](../docs/documentation-scope.md) and the
`adaptive-cards-localization` skill); the server's own **card content**
(the chat bubbles themselves) is author/model output and is never
translated by the client.

- Source strings: [`lib/l10n/app_en.arb`](lib/l10n/app_en.arb) /
  [`lib/l10n/app_es.arb`](lib/l10n/app_es.arb). Generated code (via
  `flutter pub get` / `flutter gen-l10n`, see [`l10n.yaml`](l10n.yaml)) lives
  in `lib/l10n/generated/` and is committed, matching this repo's convention
  of committing generated Dart output (e.g. `widgetbook/lib/components.g.dart`).
- `AdaptiveChatApp`'s `locale` parameter is a test seam (forces a locale
  instead of relying on the OS/test-runner default); the running app follows
  the device locale via `MaterialApp.supportedLocales`.
- The resolved locale's `userRoleLabel` / `assistantRoleLabel` strings are
  sent once, at `POST /conversations`, as the `userLabel` / `assistantLabel`
  body fields (see [`../adaptive_chat_server_dart`](../adaptive_chat_server_dart)'s
  wire contract) — the server has no locale awareness of its own. The
  resolved language tag is also sent as `language`, stored by the server for
  future use.

## Test

```bash
fvm flutter test
```

Widget/unit tests cover the backend client (mocked HTTP), the controller state
machine (pending/start-error), and the page (bubble append, pending,
auto-scroll-to-bottom, New-conversation, retry).

## Not covered here (by design)

In-card **form** submits (a returned card carrying its own inputs/actions posting
back to its `self` URL) are _designed for_ but not built — the envelope's per-card
`self` link is the hook. See the design doc's "Non-goals".

An assistant bubble may now carry rich **inputs and display elements** authored by
the server (date pickers, choice sets, FactSets, badges, carousels, tables,
ratings, icons, progress bars/rings, code blocks, images) instead of Markdown
text — the client renders whatever card the server sends, no code change
needed. See [`../adaptive_chat_server_dart`](../adaptive_chat_server_dart)'s
**Card replies (display-only)** section for the current palette. This is
**display-only**: the same gap as in-card form submits above, returned input
values do not post back anywhere yet.
