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

String hariSingkat(DateTime d) => _hari[d.weekday - 1];
String tanggalSingkat(DateTime d) => '${d.day} ${_bulan[d.month - 1]}';
String bulanTahun(DateTime d) => '${_bulanPanjang[d.month - 1]} ${d.year}';
String tanggalLengkap(DateTime d) =>
    '${d.day} ${_bulan[d.month - 1]} ${d.year}';
