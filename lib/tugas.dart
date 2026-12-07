/// Model satu tugas kuliah. Immutable: perubahan dibuat lewat [salin].
class TugasKuliah {
  const TugasKuliah({
    required this.id,
    required this.judul,
    required this.mataKuliah,
    required this.tenggat,
    this.selesai = false,
  });

  final int id;
  final String judul;
  final String mataKuliah;
  final DateTime tenggat;
  final bool selesai;

  TugasKuliah salin({bool? selesai}) => TugasKuliah(
        id: id,
        judul: judul,
        mataKuliah: mataKuliah,
        tenggat: tenggat,
        selesai: selesai ?? this.selesai,
      );

  /// Terlambat bila belum selesai dan tenggatnya sebelum hari ini.
  bool terlambat(DateTime sekarang) =>
      !selesai &&
      tenggat.isBefore(DateTime(sekarang.year, sekarang.month, sekarang.day));
}

/// Format tanggal sederhana: 05/12/2026.
String formatTanggal(DateTime d) {
  final hari = d.day.toString().padLeft(2, '0');
  final bulan = d.month.toString().padLeft(2, '0');
  return '$hari/$bulan/${d.year}';
}