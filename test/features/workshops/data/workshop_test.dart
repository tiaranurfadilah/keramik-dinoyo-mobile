import 'package:flutter_test/flutter_test.dart';

import 'package:keramik_dinoyo_mobile/features/workshops/data/models/workshop.dart';

void main() {
  test('formats workshop schedule for list and detail displays', () {
    final workshop = Workshop.fromJson({
      'id': 1,
      'title': 'Workshop Keramik',
      'start_time': '09:00:00',
      'end_time': '12:00:00',
    });

    expect(workshop.duration, '09.00–12.00 WIB');
    expect(workshop.sessions.single.time, '09.00–12.00 WIB');
  });
}
