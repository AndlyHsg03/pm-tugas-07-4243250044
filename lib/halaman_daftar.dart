import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'planner_model.dart';
import 'tugas.dart';

/// Halaman daftar tugas. Stateful hanya untuk filter (ephemeral state);
/// daftar tugasnya sendiri berasal dari state bersama (PlannerModel).
class HalamanDaftar extends StatefulWidget {
  const HalamanDaftar({super.key});

  @override
  State<HalamanDaftar> createState() => _HalamanDaftarState();
}

class _HalamanDaftarState extends State<HalamanDaftar> {
  FilterTugas _filter = FilterTugas.semua;

  @override
  Widget build(BuildContext context) {
    // watch: halaman dibangun ulang setiap model berubah.
    final daftar = context.watch<PlannerModel>().daftarUntuk(_filter);

    return Scaffold(
      appBar: AppBar(title: const Text('Planner Tugas Kuliah')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/tambah'),
        icon: const Icon(Icons.add),
        label: const Text('Tugas'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Wrap(
                spacing: 8,
                children: [
                  for (final f in FilterTugas.values)
                    FilterChip(
                      label: Text(f.label),
                      selected: _filter == f,
                      onSelected: (_) => setState(() => _filter = f),
                    ),
                ],
              ),
            ),
          ),
          Expanded(
            child: daftar.isEmpty
                ? Center(
                    child: Text(
                      switch (_filter) {
                        FilterTugas.semua => 'Belum ada tugas',
                        FilterTugas.aktif => 'Tidak ada tugas aktif',
                        FilterTugas.selesai => 'Belum ada tugas selesai',
                      },
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.only(bottom: 88),
                    itemCount: daftar.length,
                    separatorBuilder: (context, i) => const Divider(height: 1),
                    itemBuilder: (context, i) => ItemTugas(tugas: daftar[i]),
                  ),
          ),
        ],
      ),
    );
  }
}

class ItemTugas extends StatelessWidget {
  const ItemTugas({super.key, required this.tugas});

  final TugasKuliah tugas;

  @override
  Widget build(BuildContext context) {
    final t = tugas;
    final skema = Theme.of(context).colorScheme;
    final terlambat = t.terlambat(DateTime.now());

    return ListTile(
      leading: Checkbox(
        value: t.selesai,
        // read: di dalam callback tidak perlu mendengarkan perubahan.
        onChanged: (v) => context
            .read<PlannerModel>()
            .tandaiSelesai(t.id, selesai: v ?? false),
      ),
      title: Text(
        t.judul,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: t.selesai
            ? const TextStyle(decoration: TextDecoration.lineThrough)
            : null,
      ),
      subtitle: Text(
        '${t.mataKuliah} · ${formatTanggal(t.tenggat)}'
        '${terlambat ? ' · Terlambat' : ''}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: terlambat ? TextStyle(color: skema.error) : null,
      ),
      trailing: IconButton(
        icon: const Icon(Icons.delete_outline),
        tooltip: 'Hapus',
        onPressed: () {
          context.read<PlannerModel>().hapus(t.id);
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text('"${t.judul}" dihapus')));
        },
      ),
    );
  }
}