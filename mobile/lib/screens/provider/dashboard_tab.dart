import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import '../../l10n.dart';
import '../../config.dart';
import '../../data/repo.dart';
import '../../theme.dart';
import '../../widgets/common.dart';
import 'add_inventory_screen.dart';
import '../common/chef_screen.dart';

/// Internal dashboard: insights for the user inside the app (Phase 3 whiteboard).
class DashboardTab extends StatelessWidget {
  const DashboardTab({super.key, required this.profile, required this.branch, required this.onNavigate, required this.onNeedsAction});
  final Json profile;
  final Json branch;
  final ValueChanged<int> onNavigate;
  final VoidCallback onNeedsAction;

  Future<Map<String, dynamic>> _load() async {
    final id = branch['branch_id'] as int;
    final r = await Future.wait([
      Repo.kpis(),
      Repo.inventory(id),
      Repo.wasteByMonth(id),
      Repo.wasteByCategory(),
      Repo.wasteSpikes(),
      Repo.rescueImpact(),
      Repo.inventoryAi(id),
    ]);
    return {'kpis': r[0], 'inv': r[1], 'month': r[2], 'cat': r[3], 'spikes': r[4], 'rescue': r[5], 'ai': r[6]};
  }

  String get _greeting {
    final h = DateTime.now().hour;
    return h < 12 ? t('Good morning') : (h < 18 ? t('Good afternoon') : t('Good evening'));
  }

  @override
  Widget build(BuildContext context) {
    return AsyncView<Map<String, dynamic>>(
      load: _load,
      builder: (context, d, reload) {
        final inv = List<Json>.from(d['inv']);
        // most urgent first: expired / today, then the next days
        final expiring = inv.where((i) => ['critical', 'warning', 'expired'].contains(i['expiry_alert'])).toList()
          ..sort((a, b) => n(a['days_to_expiry']).compareTo(n(b['days_to_expiry'])));
        final needAction = inv.where((i) => i['expiry_alert'] == 'critical' || i['expiry_alert'] == 'expired').length;
        final inStock = inv.where((i) => i['expiry_alert'] != 'expired');
        final qty = inStock.fold<num>(0, (s, i) => s + n(i['quantity']));
        final months = List<Json>.from(d['month']);
        final now = DateTime.now();
        final thisMonth = months.where((m) {
          final dt = DateTime.tryParse('${m['month']}');
          return dt != null && dt.year == now.year && dt.month == now.month;
        }).fold<num>(0, (s, m) => s + n(m['wasted_kg']));
        final spikes = List<Json>.from(d['spikes']).where((s) => s['branch_id'] == branch['branch_id']).toList();
        final kpis = d['kpis'] as Json;
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            Text('$_greeting${isAr ? '،' : ','} ${profile['first_name']}', style: Theme.of(context).textTheme.headlineMedium),
            Text('${(branch['organization'] as Map?)?['name'] ?? ''} · ${branch['city'] ?? ''}',
                style: const TextStyle(color: W2W.onSurfaceVariant)),
            const SizedBox(height: 14),
            // the three numbers that matter every day
            Row(children: [
              Expanded(child: _BigNumber(value: '${inStock.length}', label: t('Batches in stock'), icon: Icons.inventory_2_outlined)),
              const SizedBox(width: 10),
              Expanded(child: _BigNumber(value: fmt(qty), unit: t('kg'), label: t('Available quantity'), icon: Icons.scale_outlined)),
              const SizedBox(width: 10),
              Expanded(child: _BigNumber(value: fmt(thisMonth), unit: t('kg'), label: t('Wasted this month'), icon: Icons.delete_outline)),
            ]),
            // one short alert with a direct way to act
            if (needAction > 0 || spikes.isNotEmpty) ...[
              const SizedBox(height: 12),
              _ActionBanner(
                text: needAction > 0
                    ? tf('{n} batches expire today or have expired', {'n': needAction})
                    : tf('Waste was unusually high on {date}', {'date': fmtDate(spikes.first['waste_date'], year: false)}),
                detail: spikes.isNotEmpty && needAction > 0
                    ? tf('Waste was unusually high on {date}', {'date': fmtDate(spikes.first['waste_date'], year: false)})
                    : null,
                button: needAction > 0 ? t('Take action') : t('View reports'),
                onTap: needAction > 0 ? onNeedsAction : () => onNavigate(3),
              ),
            ],
            const SizedBox(height: 16),
            Row(children: [
              _quick(context, Icons.add, t('Add stock'), () async {
                await Navigator.push(context, MaterialPageRoute(builder: (_) => AddInventoryScreen(branch: branch)));
                reload();
              }, filled: true),
              _quick(context, Icons.volunteer_activism_outlined, t('Donate'), () => onNavigate(2)),
              _quick(context, Icons.delete_outline, t('Record waste'), () => onNavigate(1)),
              _quick(context, Icons.soup_kitchen_outlined, t('Ask the chef'), () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ChefScreen(canUseInventory: true)))),
            ]),
            SectionTitle(t('Use these first'), trailing: TextButton(onPressed: () => onNavigate(1), child: Text(t('View all')))),
            if (expiring.isEmpty)
              Card(child: ListTile(leading: Icon(Icons.check_circle, color: W2W.primary), title: Text(t('Nothing is close to expiry 👏'))))
            else
              Card(
                child: Column(children: [
                  for (final i in expiring.take(4))
                    ListTile(
                      leading: CategoryIcon(i['category']),
                      title: Text('${i['food_item']}', style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text('${qtyText(i['quantity'], i['unit'])} · ${fmtDate(i['expiry_date'], year: false)}'),
                      onTap: () => onNavigate(1),
                      trailing: StatusChip(
                        n(i['days_to_expiry']) < 0 ? t('Expired') : (n(i['days_to_expiry']) == 0 ? t('Expires today') : tf('{n} days left', {'n': i['days_to_expiry']})),
                        color: i['expiry_alert'] == 'warning' ? W2W.tertiary : W2W.error,
                      ),
                    ),
                ]),
              ),
            SectionTitle(t('Waste trend (this branch)')),
            _WasteTrendChart(rows: List<Json>.from(d['month'])),
            SectionTitle(t('Where does waste come from?')),
            _CategoryBars(rows: List<Json>.from(d['cat'])),
            SectionTitle(t('Impact')),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    const Icon(Icons.recycling, color: W2W.primary),
                    const SizedBox(width: 8),
                    Text(tf('{kg} kg rescued', {'kg': fmt(n(kpis['total_rescued_kg']))}), style: Theme.of(context).textTheme.titleLarge),
                  ]),
                  const SizedBox(height: 10),
                  _ratioBar(n(kpis['total_rescued_kg']), n(kpis['total_waste_kg'])),
                  const SizedBox(height: 8),
                  Text(tf('Rescued vs. wasted across all organizations · {n} verified charities', {'n': kpis['verified_charities']}),
                      style: const TextStyle(color: W2W.onSurfaceVariant, fontSize: 13)),
                ]),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              color: W2W.surfaceLow,
              child: ListTile(
                leading: const Icon(Icons.auto_awesome, color: W2W.primary),
                title: Text(t('AI models active'), style: TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text(tf('Waste-risk model {a}% accurate · demand model {e}% error (running live in the database)',
                    {'a': (deployedClassifierAccuracy * 100).toStringAsFixed(1), 'e': deployedForecastMape.toStringAsFixed(1)}) +
                    '\n${tf('Tested on 456k real orders: {p}% less over-preparation', {'p': realDataWasteAvoided})}'),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _ratioBar(num rescued, num wasted) {
    final total = rescued + wasted;
    final r = total == 0 ? 0.0 : rescued / total;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: LinearProgressIndicator(value: r.toDouble(), minHeight: 12, color: W2W.primary, backgroundColor: W2W.errorContainer),
      ),
      const SizedBox(height: 4),
      Text(tf('{p}% of surplus diverted from the bin', {'p': (r * 100).toStringAsFixed(0)}), style: const TextStyle(fontWeight: FontWeight.w600)),
    ]);
  }

  Widget _quick(BuildContext context, IconData icon, String label, VoidCallback onTap, {bool filled = false}) {
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: filled ? W2W.primary : W2W.surfaceLow,
              child: Icon(icon, color: filled ? Colors.white : W2W.primary),
            ),
            const SizedBox(height: 6),
            Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
          ]),
        ),
      ),
    );
  }
}

class _BigNumber extends StatelessWidget {
  const _BigNumber({required this.value, required this.label, required this.icon, this.unit});
  final String value;
  final String? unit;
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Card(
        color: W2W.surfaceLow,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(icon, color: W2W.primary, size: 20),
            const SizedBox(height: 8),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text.rich(TextSpan(children: [
                TextSpan(text: value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: W2W.onSurface)),
                if (unit != null) TextSpan(text: ' $unit', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: W2W.onSurfaceVariant)),
              ])),
            ),
            Text(label, maxLines: 2, style: const TextStyle(fontSize: 12, color: W2W.onSurfaceVariant)),
          ]),
        ),
      );
}

class _ActionBanner extends StatelessWidget {
  const _ActionBanner({required this.text, required this.button, required this.onTap, this.detail});
  final String text;
  final String? detail;
  final String button;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsetsDirectional.fromSTEB(14, 10, 8, 10),
        decoration: BoxDecoration(color: W2W.errorContainer, borderRadius: BorderRadius.circular(14)),
        child: Row(children: [
          const Icon(Icons.warning_amber_rounded, color: W2W.error),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(text, style: const TextStyle(fontWeight: FontWeight.w700)),
              if (detail != null) Text(detail!, style: const TextStyle(fontSize: 12, color: W2W.onSurfaceVariant)),
            ]),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: W2W.error, minimumSize: const Size(0, 40), padding: const EdgeInsets.symmetric(horizontal: 14)),
            onPressed: onTap,
            child: Text(button),
          ),
        ]),
      );
}

class _WasteTrendChart extends StatelessWidget {
  const _WasteTrendChart({required this.rows});
  final List<Json> rows;

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) return Card(child: ListTile(title: Text(t('No waste recorded yet'))));
    final spots = [for (var i = 0; i < rows.length; i++) FlSpot(i.toDouble(), n(rows[i]['wasted_kg']).toDouble())];
    final maxY = spots.map((s) => s.y).reduce((a, b) => a > b ? a : b) * 1.2;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 20, 20, 8),
        child: SizedBox(
          height: 200,
          child: LineChart(LineChartData(
            minY: 0,
            maxY: maxY,
            gridData: const FlGridData(drawVerticalLine: false),
            borderData: FlBorderData(show: false),
            titlesData: FlTitlesData(
              topTitles: const AxisTitles(),
              rightTitles: const AxisTitles(),
              leftTitles: AxisTitles(
                  sideTitles: SideTitles(showTitles: true, reservedSize: 40, getTitlesWidget: (v, m) => Text(fmt(v), style: const TextStyle(fontSize: 10)))),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  interval: 1,
                  getTitlesWidget: (v, m) {
                    final i = v.toInt();
                    if (i < 0 || i >= rows.length) return const SizedBox();
                    return Text(fmtDate(rows[i]['month'], year: false).split(' ').last, style: const TextStyle(fontSize: 11));
                  },
                ),
              ),
            ),
            lineBarsData: [
              LineChartBarData(
                spots: spots,
                isCurved: true,
                color: W2W.primary,
                barWidth: 3,
                dotData: const FlDotData(show: true),
                belowBarData: BarAreaData(show: true, color: W2W.primary.withValues(alpha: .12)),
              ),
            ],
          )),
        ),
      ),
    );
  }
}

class _CategoryBars extends StatelessWidget {
  const _CategoryBars({required this.rows});
  final List<Json> rows;

  @override
  Widget build(BuildContext context) {
    final byCat = <String, num>{};
    for (final r in rows) {
      byCat.update(r['category'] as String, (v) => v + n(r['wasted_kg']), ifAbsent: () => n(r['wasted_kg']));
    }
    final entries = byCat.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final max = entries.isEmpty ? 1 : entries.first.value;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          for (final e in entries)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(children: [
                Icon(CategoryIcon.iconFor(e.key), size: 18, color: W2W.primary),
                const SizedBox(width: 8),
                SizedBox(width: 100, child: Text(t(e.key), style: const TextStyle(fontSize: 13))),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                        value: (e.value / max).toDouble(), minHeight: 10, color: W2W.tertiary, backgroundColor: W2W.surfaceLow),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(width: 72, child: Text('${fmt(e.value)} ${t('kg')}', textAlign: TextAlign.end, style: const TextStyle(fontSize: 12))),
              ]),
            ),
        ]),
      ),
    );
  }
}
