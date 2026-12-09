const List<String> _hari = [
  'SENIN',
  'SELASA',
  'RABU',
  'KAMIS',
  'JUMAT',
  'SABTU',
  'MINGGU'
];
const List<String> _bulan = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des'
];
const List<String> _bulanPanjang = [
  'JANUARI',
  'FEBRUARI',
  'MARET',
  'APRIL',
  'MEI',
  'JUNI',
  'JULI',
  'AGUSTUS',
  'SEPTEMBER',
  'OKTOBER',
  'NOVEMBER',
  'DESEMBER',
];

String rupiah(int value) {
  final s = value.toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    final fromEnd = s.length - i;
    buf.write(s[i]);
    if (fromEnd > 1 && fromEnd % 3 == 1) buf.write('.');
  }
  return 'Rp$buf';
}

String formatRupiah(int value) => rupiah(value);

String capitalizeName(String value) => value.trim().replaceAllMapped(
      RegExp(r'\S+'),
      (match) {
        final word = match.group(0)!;
        return '${word[0].toUpperCase()}${word.substring(1)}';
      },
    );

String formatTimeRange(String start, String end) =>
    '${_formatClock(start)}–${_formatClock(end)} WIB';

String _formatClock(String value) {
  final time = value.trim().replaceFirst(
        RegExp(r'\s*WIB$', caseSensitive: false),
        '',
      );
  final match = RegExp(r'^(\d{1,2})[:.](\d{2})(?::\d{2})?$').firstMatch(time);
  if (match == null) return time;
  return '${match.group(1)!.padLeft(2, '0')}.${match.group(2)}';
}

String hariSingkat(DateTime d) => _hari[d.weekday - 1];
String tanggalSingkat(DateTime d) => '${d.day} ${_bulan[d.month - 1]}';
String bulanTahun(DateTime d) => '${_bulanPanjang[d.month - 1]} ${d.year}';
String tanggalLengkap(DateTime d) =>
    '${d.day} ${_bulan[d.month - 1]} ${d.year}';
