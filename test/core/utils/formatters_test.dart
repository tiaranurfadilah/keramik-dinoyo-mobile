import 'package:flutter_test/flutter_test.dart';

import 'package:keramik_dinoyo_mobile/core/utils/formatters.dart';

void main() {
  test('capitalizes each displayed name part', () {
    expect(capitalizeName('abel putra'), 'Abel Putra');
    expect(capitalizeName('  abel  '), 'Abel');
  });

  test('formats API clock values as WIB time range', () {
    expect(formatTimeRange('09:00:00', '12:00:00'), '09.00–12.00 WIB');
    expect(formatTimeRange('9:00', '12:00'), '09.00–12.00 WIB');
  });
}
