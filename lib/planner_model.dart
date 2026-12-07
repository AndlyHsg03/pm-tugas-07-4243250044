import 'dart:collection';

import 'package:flutter/foundation.dart';

import 'tugas.dart';

/// Pilihan filter di halaman daftar. Filter adalah ephemeral state, jadi
/// disimpan di widget (setState), bukan di model bersama.
enum FilterTugas {
  semua('Semua'),
  aktif('Aktif'),
  selesai('Selesai');

  const FilterTugas(this.label);

  final String label;
}

/// State bersama (app state): dibaca oleh halaman daftar, form, statistik,
/// dan badge navigasi. Tidak mengimpor pustaka UI, sehingga mudah diuji.
class PlannerModel extends ChangeNotifier {
  final List<TugasKuliah> _daftar = [];
  int _idBerikut = 1;

  List<TugasKuliah> get semua => UnmodifiableListView(_daftar);

  int get total => _daftar.length;
  int get jumlahSelesai => _daftar.where((t) => t.selesai).length;
  int get jumlahAktif => total - jumlahSelesai;

  /// Persentase tugas selesai (0-100), dibulatkan.
  int get persen => total == 0 ? 0 : (jumlahSelesai * 100 / total).round();

  /// Daftar sesuai [filter], diurutkan dari tenggat terdekat.
  List<TugasKuliah> daftarUntuk(FilterTugas filter) {
    final hasil = switch (filter) {
      FilterTugas.semua => [..._daftar],
      FilterTugas.aktif => _daftar.where((t) => !t.selesai).toList(),
      FilterTugas.selesai => _daftar.where((t) => t.selesai).toList(),
    };
    hasil.sort((a, b) => a.tenggat.compareTo(b.tenggat));
    return hasil;
  }

  void tambah({
    required String judul,
    required String mataKuliah,
    required DateTime tenggat,
  }) {
    if (judul.trim().isEmpty) {
      throw ArgumentError.value(judul, 'judul', 'tidak boleh kosong');
    }
    if (mataKuliah.trim().isEmpty) {
      throw ArgumentError.value(mataKuliah, 'mataKuliah', 'tidak boleh kosong');
    }
    _daftar.add(TugasKuliah(
      id: _idBerikut++,
      judul: judul.trim(),
      mataKuliah: mataKuliah.trim(),
      tenggat: tenggat,
    ));
    notifyListeners();
  }

  /// Menandai tugas selesai (atau membatalkannya dengan selesai: false).
  /// ID tidak dikenal atau status yang sama diabaikan tanpa notifikasi.
  void tandaiSelesai(int id, {bool selesai = true}) {
    final i = _daftar.indexWhere((t) => t.id == id);
    if (i == -1 || _daftar[i].selesai == selesai) return;
    _daftar[i] = _daftar[i].salin(selesai: selesai);
    notifyListeners();
  }

  void hapus(int id) {
    final sebelum = _daftar.length;
    _daftar.removeWhere((t) => t.id == id);
    if (_daftar.length != sebelum) notifyListeners();
  }

  /// Data awal agar aplikasi tidak kosong saat pertama dibuka.
  void muatContoh() {
    final n = DateTime.now();
    final hariIni = DateTime(n.year, n.month, n.day);
    tambah(
      judul: 'Laporan praktikum Basis Data',
      mataKuliah: 'Basis Data',
      tenggat: hariIni.add(const Duration(days: 2)),
    );
    tambah(
      judul: 'Tugas Rutin Pemrograman Mobile',
      mataKuliah: 'Pemrograman Mobile',
      tenggat: hariIni.add(const Duration(days: 5)),
    );
    tambah(
      judul: 'Ringkasan jurnal Jaringan Komputer',
      mataKuliah: 'Jaringan Komputer',
      tenggat: hariIni.add(const Duration(days: 9)),
    );
  }
}