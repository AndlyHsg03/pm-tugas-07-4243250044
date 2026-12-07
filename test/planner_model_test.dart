import 'package:flutter_test/flutter_test.dart';
import 'package:planner_tugas/planner_model.dart';
import 'package:planner_tugas/tugas.dart';

/// Model berisi tiga tugas dengan tenggat sengaja tidak berurutan.
PlannerModel buatModel() {
  final m = PlannerModel();
  m.tambah(
    judul: 'Laporan',
    mataKuliah: 'Basis Data',
    tenggat: DateTime(2026, 12, 20),
  );
  m.tambah(
    judul: 'Kuis',
    mataKuliah: 'Jaringan',
    tenggat: DateTime(2026, 12, 5),
  );
  m.tambah(
    judul: 'Proyek',
    mataKuliah: 'Mobile',
    tenggat: DateTime(2026, 12, 10),
  );
  return m;
}

void main() {
  test('tambah menambah tugas, memberi ID unik, dan memberi tahu listener',
      () {
    final m = PlannerModel();
    var notifikasi = 0;
    m.addListener(() => notifikasi++);

    m.tambah(
      judul: '  Laporan  ',
      mataKuliah: 'Basis Data',
      tenggat: DateTime(2026, 12, 20),
    );
    m.tambah(
      judul: 'Kuis',
      mataKuliah: 'Jaringan',
      tenggat: DateTime(2026, 12, 5),
    );

    expect(m.total, 2);
    expect(m.jumlahAktif, 2);
    expect(m.semua[0].judul, 'Laporan'); // spasi dipangkas
    expect(m.semua.map((t) => t.id).toSet().length, 2); // ID unik
    expect(notifikasi, 2);
  });

  test('tandaiSelesai mengubah statistik; ID tidak dikenal diabaikan', () {
    final m = buatModel();
    var notifikasi = 0;
    m.addListener(() => notifikasi++);

    m.tandaiSelesai(1);
    expect(m.jumlahSelesai, 1);
    expect(m.jumlahAktif, 2);
    expect(m.persen, 33);
    expect(notifikasi, 1);

    m.tandaiSelesai(99); // tidak ada
    m.tandaiSelesai(1); // status sama
    expect(notifikasi, 1); // tidak ada notifikasi tambahan

    m.tandaiSelesai(1, selesai: false); // dibatalkan
    expect(m.jumlahSelesai, 0);
    expect(notifikasi, 2);
  });

  test('hapus menghapus tugas dan hanya memberi tahu bila ada perubahan', () {
    final m = buatModel();
    var notifikasi = 0;
    m.addListener(() => notifikasi++);

    m.hapus(2);
    expect(m.total, 2);
    expect(m.semua.any((t) => t.id == 2), isFalse);
    expect(notifikasi, 1);

    m.hapus(2); // sudah tidak ada
    expect(notifikasi, 1);
  });

  test('daftarUntuk menyaring sesuai filter dan mengurutkan menurut tenggat',
      () {
    final m = buatModel();
    m.tandaiSelesai(2); // Kuis selesai

    final semua = m.daftarUntuk(FilterTugas.semua).map((t) => t.judul);
    expect(semua, ['Kuis', 'Proyek', 'Laporan']); // urut tenggat

    final aktif = m.daftarUntuk(FilterTugas.aktif).map((t) => t.judul);
    expect(aktif, ['Proyek', 'Laporan']);

    final selesai = m.daftarUntuk(FilterTugas.selesai).map((t) => t.judul);
    expect(selesai, ['Kuis']);
  });

  test('judul atau mata kuliah kosong ditolak', () {
    final m = PlannerModel();
    expect(
      () => m.tambah(
        judul: '   ',
        mataKuliah: 'Mobile',
        tenggat: DateTime(2026, 12, 1),
      ),
      throwsArgumentError,
    );
    expect(
      () => m.tambah(
        judul: 'Tugas',
        mataKuliah: '',
        tenggat: DateTime(2026, 12, 1),
      ),
      throwsArgumentError,
    );
    expect(m.total, 0);
  });

  test('persen bernilai 0 saat kosong dan 100 saat semua selesai', () {
    final m = PlannerModel();
    expect(m.persen, 0);

    final penuh = buatModel();
    for (final t in penuh.semua.toList()) {
      penuh.tandaiSelesai(t.id);
    }
    expect(penuh.persen, 100);
    expect(penuh.jumlahAktif, 0);
  });

  test('terlambat hanya berlaku untuk tugas belum selesai yang lewat tenggat',
      () {
    final tugas = TugasKuliah(
      id: 1,
      judul: 'Laporan',
      mataKuliah: 'Basis Data',
      tenggat: DateTime(2026, 12, 1),
    );
    expect(tugas.terlambat(DateTime(2026, 12, 2, 10)), isTrue);
    expect(tugas.terlambat(DateTime(2026, 12, 1, 23)), isFalse); // hari tenggat
    expect(tugas.salin(selesai: true).terlambat(DateTime(2026, 12, 2)), isFalse);
  });
}