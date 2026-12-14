import 'package:flutter/widgets.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_workspace/generic_page.dart';

part 'forms.stories.g.dart';

const meta = Meta(GenericPage.new);

const componentMeta = ComponentMeta(
  name: 'Forms',
  path: '[Other]',
);

final $formViaAssets = _Story(
  name: 'Form via Assets',
  args: _Args.fixed(url: 'assets/ac-qv-faqs.json'),
);

final $formWithInitData = _Story(
  name: 'Form with initData',
  args: _Args.fixed(
    url: 'assets/ac-qv-faqs.json',
    initData: {
      'fullname': 'a full name',
      'phonenumber': '1234567890',
      'bookingdate': '2023-05-08',
      'gender': 'female',
    },
  ),
);
