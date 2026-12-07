import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'planner_model.dart';
import 'tugas.dart';

/// Form tambah tugas. State lokal: controller teks dan tanggal yang dipilih.
class HalamanForm extends StatefulWidget {
  const HalamanForm({super.key});

  @override
  State<HalamanForm> createState() => _HalamanFormState();
}

class _HalamanFormState extends State<HalamanForm> {
  final _kunci = GlobalKey<FormState>();
  late final TextEditingController _judul;
  late final TextEditingController _mataKuliah;
  late DateTime _tenggat;

  @override
  void initState() {
    super.initState();
    // Dibuat sekali di initState...
    _judul = TextEditingController();
    _mataKuliah = TextEditingController();
    final n = DateTime.now();
    _tenggat = DateTime(n.year, n.month, n.day).add(const Duration(days: 1));
  }

  @override
  void dispose() {
    // ...dan wajib dibuang di dispose agar tidak bocor memori.
    _judul.dispose();
    _mataKuliah.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal() async {
    final n = DateTime.now();
    final hariIni = DateTime(n.year, n.month, n.day);
    final dipilih = await showDatePicker(
      context: context,
      initialDate: _tenggat,
      firstDate: hariIni,
      lastDate: hariIni.add(const Duration(days: 365)),
    );
    // Setelah await, widget mungkin sudah ditutup.
    if (dipilih == null || !mounted) return;
    setState(() => _tenggat = dipilih);
  }

  void _simpan() {
    if (!(_kunci.currentState?.validate() ?? false)) return;

    context.read<PlannerModel>().tambah(
          judul: _judul.text,
          mataKuliah: _mataKuliah.text,
          tenggat: _tenggat,
        );
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Tugas ditambahkan')));
    context.pop();
  }

  String? _wajibIsi(String? nilai) =>
      (nilai == null || nilai.trim().isEmpty) ? 'Wajib diisi' : null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tambah Tugas')),
      body: Form(
        key: _kunci,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _judul,
              decoration: const InputDecoration(
                labelText: 'Judul tugas',
                border: OutlineInputBorder(),
              ),
              textInputAction: TextInputAction.next,
              validator: _wajibIsi,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _mataKuliah,
              decoration: const InputDecoration(
                labelText: 'Mata kuliah',
                border: OutlineInputBorder(),
              ),
              textInputAction: TextInputAction.done,
              validator: _wajibIsi,
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _pilihTanggal,
              icon: const Icon(Icons.event),
              label: Text('Tenggat: ${formatTanggal(_tenggat)}'),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _simpan,
              icon: const Icon(Icons.save_outlined),
              label: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}