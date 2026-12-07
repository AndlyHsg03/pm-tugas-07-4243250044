import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'planner_model.dart';

/// Statistik otomatis ikut berubah karena memakai context.watch.
class HalamanStatistik extends StatelessWidget {
  const HalamanStatistik({super.key});

  @override
  Widget build(BuildContext context) {
    final m = context.watch<PlannerModel>();
    final teks = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Statistik')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: KartuStatistik(
                  ikon: Icons.list_alt,
                  label: 'Total',
                  nilai: '${m.total}',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: KartuStatistik(
                  ikon: Icons.check_circle_outline,
                  label: 'Selesai',
                  nilai: '${m.jumlahSelesai}',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: KartuStatistik(
                  ikon: Icons.pending_actions,
                  label: 'Aktif',
                  nilai: '${m.jumlahAktif}',
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text('Progres', style: teks.titleMedium),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: m.persen / 100,
            minHeight: 12,
            borderRadius: BorderRadius.circular(6),
          ),
          const SizedBox(height: 8),
          Text('${m.persen}% tugas selesai', style: teks.bodyLarge),
        ],
      ),
    );
  }
}

class KartuStatistik extends StatelessWidget {
  const KartuStatistik({
    super.key,
    required this.ikon,
    required this.label,
    required this.nilai,
  });

  final IconData ikon;
  final String label;
  final String nilai;

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        child: Column(
          children: [
            Icon(ikon),
            const SizedBox(height: 8),
            Text(nilai, style: teks.headlineMedium),
            Text(label, style: teks.bodySmall, overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }
}