// Runs the sample app and sample cards on a real device, desktop, or simulator,
// with the platform plugins and touch input that widget tests do not have.
//
// Run from widgetbook/:
//   fvm flutter test integration_test -d macos
//   fvm flutter test integration_test -d <simulator id>
//
// The video test downloads its clip, so it needs a network connection.
import 'package:flutter/gestures.dart';
import 'package:flutter_adaptive_cards_test_support/flutter_adaptive_cards_test_support.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_workspace/generic_page.dart';
import 'package:widgetbook_workspace/main.dart';
import 'package:widgetbook_workspace/widgetbook_card_registry.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  final submissions = <Map<String, dynamic>>[];
  setUp(submissions.clear);

  Future<void> pumpCard(
    WidgetTester tester, {
    required List<Map<String, dynamic>> body,
    required List<Map<String, dynamic>> actions,
  }) async {
    await tester.pumpWidget(
      getTestWidgetFromMap(
        map: {
          'type': 'AdaptiveCard',
          'version': '1.5',
          'body': body,
          'actions': actions,
        },
        title: 'integration test',
        cardTypeRegistry: widgetbookCardTypeRegistry,
        onSubmit: (invoke) => submissions.add(invoke.data),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  testWidgets('the app starts on a story and shows its card', (tester) async {
    runWidgetbook(
      Config(
        initialRoute: '/?path=[Components]/TextBlock/Samples/Example 1',
        components: widgetbookConfig.components,
        addons: widgetbookConfig.addons,
        appBuilder: widgetbookConfig.appBuilder,
        home: widgetbookConfig.home,
      ),
    );
    await _pumpUntil(
      tester,
      () => find.text('This is some text').evaluate().isNotEmpty,
      reason: 'the TextBlock sample did not appear',
    );
  });

  testWidgets('a date and a time are picked and submitted', (tester) async {
    await pumpCard(
      tester,
      body: [
        {
          'type': 'Input.Date',
          'id': 'date',
          'value': '2026-03-10',
          'min': '2026-03-02',
          'max': '2026-03-20',
        },
        {
          'type': 'Input.Time',
          'id': 'time',
          'value': '10:30',
          'min': '09:00',
          'max': '11:45',
        },
      ],
      actions: [
        {'type': 'Action.Submit', 'title': 'Send'},
      ],
    );

    await tester.tap(find.byType(TextFormField));
    await tester.pumpAndSettle();
    await _changePickerValue(tester, wheelItem: '10', calendarDay: '12');
    await tapText(tester, 'OK');

    await tester.tap(find.byType(ElevatedButton).first);
    await tester.pumpAndSettle();
    await _changePickerValue(tester, wheelItem: '30', timeMinute: '32');
    await tapText(tester, 'OK');

    await tapText(tester, 'Send');

    expect(submissions.single, {'date': '2026-03-12', 'time': '10:32'});
  });

  testWidgets('a ShowCard opens and submits its input', (tester) async {
    await pumpCard(
      tester,
      body: [
        {'type': 'TextBlock', 'text': 'Feedback'},
      ],
      actions: [
        {
          'type': 'Action.ShowCard',
          'title': 'Comment',
          'card': {
            'type': 'AdaptiveCard',
            'body': [
              {'type': 'Input.Text', 'id': 'comment', 'label': 'Your comment'},
            ],
            'actions': [
              {'type': 'Action.Submit', 'title': 'Send'},
            ],
          },
        },
      ],
    );
    expect(find.byType(TextField), findsNothing);

    await tapText(tester, 'Comment');
    await tester.enterText(find.byType(TextField), 'Looks good');
    await tester.pumpAndSettle();
    await tapText(tester, 'Send');

    expect(submissions.single, {'comment': 'Looks good'});
  });

  testWidgets('the sample video plays', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: GenericPage(url: 'lib/samples/media/example1.json'),
        ),
      ),
    );
    final poster = find.byIcon(Icons.play_arrow);
    await _pumpUntil(
      tester,
      () => poster.evaluate().isNotEmpty,
      reason: 'the Media poster did not appear',
    );
    expect(find.byType(VideoPlayer), findsNothing);

    await tester.tap(poster.first);
    await _pumpUntil(
      tester,
      () => find.byType(VideoPlayer).evaluate().isNotEmpty,
      reason: 'the player did not start; is the network available?',
    );
    final player = tester
        .widget<VideoPlayer>(find.byType(VideoPlayer))
        .controller;
    await _pumpUntil(
      tester,
      () => player.value.position > const Duration(milliseconds: 500),
      reason: 'playback did not advance',
    );
    expect(player.value.isPlaying, isTrue);

    // Removes the card, which disposes the player before the test ends.
    await tester.pumpWidget(const SizedBox.shrink());
  });
}

/// Moves the open picker two steps on.
///
/// iOS and macOS show wheels, so this drags the one showing [wheelItem] by two
/// rows. Other platforms show a calendar or a clock: this taps [calendarDay],
/// or types [timeMinute] into the clock's keyboard-entry fields.
Future<void> _changePickerValue(
  WidgetTester tester, {
  required String wheelItem,
  String? calendarDay,
  String? timeMinute,
}) async {
  final platform = Theme.of(tester.element(find.text('OK'))).platform;
  if (platform == TargetPlatform.iOS || platform == TargetPlatform.macOS) {
    const rowHeight = 32.0; // CupertinoDatePicker's item extent.
    // The first kTouchSlop pixels start the drag without moving the wheel.
    await tester.timedDrag(
      find.text(wheelItem),
      const Offset(0, -2 * rowHeight - kTouchSlop),
      const Duration(seconds: 1),
    );
  } else if (calendarDay != null) {
    await tester.tap(find.text(calendarDay));
  } else {
    await tester.tap(find.byIcon(Icons.keyboard_outlined));
    await tester.pumpAndSettle();
    final fields = find.descendant(
      of: find.byType(TimePickerDialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(fields.last, timeMinute!);
  }
  await tester.pumpAndSettle();
}

/// Pumps frames in real time until [condition] holds, for up to 30 seconds.
///
/// `pumpAndSettle` does not wait for assets, downloads, or video playback.
Future<void> _pumpUntil(
  WidgetTester tester,
  bool Function() condition, {
  required String reason,
}) async {
  final deadline = DateTime.now().add(const Duration(seconds: 30));
  while (!condition()) {
    if (DateTime.now().isAfter(deadline)) fail(reason);
    await tester.pump(const Duration(milliseconds: 100));
  }
}
