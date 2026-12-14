import 'package:flutter/widgets.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_workspace/network_page.dart';

part 'microsoft15.stories.g.dart';

const meta = Meta(NetworkPage.new);

const componentMeta = ComponentMeta(
  name: 'Microsoft15',
  path: '[Other]',
);

final $networkExpenseReport = _Story(
  name: 'Expense Report',
  args: _Args.fixed(
    url: 'https://raw.githubusercontent.com/microsoft/AdaptiveCards/main/samples/v1.5/Scenarios/ExpenseReport.json',
  ),
);

final $networkShowCardWizard = _Story(
  name: 'Show Card Wizard',
  args: _Args.fixed(
    url: 'https://raw.githubusercontent.com/microsoft/AdaptiveCards/main/samples/v1.5/Scenarios/ShowCardWizard.json',
  ),
);

// use case is broken because of https://github.com/microsoft/AdaptiveCards/issues/9382
final $networkAgenda = _Story(
  name: 'Agenda',
  args: _Args.fixed(
    url: 'https://raw.githubusercontent.com/microsoft/AdaptiveCards/main/samples/v1.5/Scenarios/Agenda.json',
  ),
);

final $networkFlightUpdateTable = _Story(
  name: 'Flight Update Table',
  args: _Args.fixed(
    url: 'https://raw.githubusercontent.com/microsoft/AdaptiveCards/main/samples/v1.5/Scenarios/FlightUpdateTable.json',
  ),
);
