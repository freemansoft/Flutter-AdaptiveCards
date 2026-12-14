import 'package:flutter/widgets.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_workspace/generic_page.dart';

part 'github_pnp_samples.stories.g.dart';

const meta = Meta(GenericPage.new);

const componentMeta = ComponentMeta(
  name: 'GitHubPNPSamples',
  path: '[Other]',
);

final $pnpAirportPassengers = _Story(
  name: 'Airport Passengers (inline images)',
  args: _Args.fixed(
    url: 'lib/samples/pnp_templates/ac-qv-airport-passengers.json',
  ),
);

final $pnpBenefits = _Story(
  name: 'Benefits',
  args: _Args.fixed(
    url: 'lib/samples/pnp_templates/ac-qv-benefits.json',
  ),
);

final $pnpCafe = _Story(
  name: 'Cafe',
  args: _Args.fixed(url: 'lib/samples/pnp_templates/ac-qv-cafe.json'),
);

final $pnpCalendarTeamCalendar = _Story(
  name: 'Calendar Team Calendar',
  args: _Args.fixed(
    url: 'lib/samples/pnp_templates/ac-qv-calendar-team-calendar.json',
  ),
);

final $pnpCreateTicketHelpdesk = _Story(
  name: 'Create Ticket Helpdesk',
  args: _Args.fixed(
    url: 'lib/samples/pnp_templates/ac-qv-create-ticket-helpdesk.json',
  ),
);

final $pnpEvent = _Story(
  name: 'Event',
  args: _Args.fixed(url: 'lib/samples/pnp_templates/ac-qv-event.json'),
);

final $pnpFaqs = _Story(
  name: 'FAQs',
  args: _Args.fixed(url: 'lib/samples/pnp_templates/ac-qv-faqs.json'),
);

final $pnpFormVaccination = _Story(
  name: 'Form Vaccination',
  args: _Args.fixed(
    url: 'lib/samples/pnp_templates/ac-qv-form-vaccination.json',
  ),
);

final $pnpHolidays = _Story(
  name: 'Holidays',
  args: _Args.fixed(
    url: 'lib/samples/pnp_templates/ac-qv-holidays.json',
  ),
);

final $pnpInventory = _Story(
  name: 'Inventory',
  args: _Args.fixed(
    url: 'lib/samples/pnp_templates/ac-qv-inventory.json',
  ),
);

final $pnpPraiseOthers = _Story(
  name: 'Praise Others',
  args: _Args.fixed(
    url: 'lib/samples/pnp_templates/ac-qv-praise-others.json',
  ),
);

final $pnpProductImageCarousel = _Story(
  name: 'Product Image Carousel',
  args: _Args.fixed(
    url: 'lib/samples/pnp_templates/ac-qv-product-image-carousel.json',
  ),
);

final $pnpTablePayslip = _Story(
  name: 'Table Payslip',
  args: _Args.fixed(
    url: 'lib/samples/pnp_templates/ac-qv-table-payslip.json',
  ),
);

final $pnpTimeoff = _Story(
  name: 'Timeoff',
  args: _Args.fixed(url: 'lib/samples/pnp_templates/ac-qv-timeoff.json'),
);
