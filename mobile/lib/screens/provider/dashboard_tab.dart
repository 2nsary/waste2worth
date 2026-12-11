import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import '../../l10n.dart';
import 'package:intl/intl.dart';
import '../../config.dart';
import '../../data/repo.dart';
import '../../theme.dart';
import '../../widgets/common.dart';
import 'add_inventory_screen.dart';
import '../common/chef_screen.dart';

/// Internal dashboard: insights for the user inside the app (Phase 3 whiteboard).
class DashboardTab extends StatelessWidget {
  const DashboardTab({super.key, required this.profile, required this.branch, required this.onNavigate});
  final Json profile;
  final Json branch;
  final ValueChanged<int> onNavigate;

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
        final expiring = inv.where((i) => ['critical', 'warning', 'expired'].contains(i['expiry_alert'])).toList();
        final inStock = inv.where((i) => i['expiry_alert'] != 'expired');
        final qty = inStock.fold<num>(0, (s, i) => s + n(i['quantity']));
        final spikes = List<Json>.from(d['spikes']).where((s) => s['branch_id'] == branch['branch_id']).toList();
        final kpis = d['kpis'] as Json;
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            Text('$_greeting, ${profile['first_name']} 🌱', style: Theme.of(context).textTheme.headlineMedium),
            Text('${(branch['organization'] as Map?)?['name'] ?? ''} · ${branch['city'] ?? ''}',
                style: const TextStyle(color: W2W.onSurfaceVariant)),
            if (spikes.isNotEmpty) ...[
              const SizedBox(height: 14),
              Card(
                color: W2W.errorContainer,
                child: ListTile(
                  leading: const Icon(Icons.warning_amber_rounded, color: W2W.error),
                  title: Text(t('Unusual waste spike'), style: TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(tf('{kg} kg wasted on {date} (normal limit {limit} kg). Check storage & preparation.', {
                    'kg': fmt(n(spikes.first['wasted'])), 'date': fmtDate(spikes.first['waste_date']), 'limit': fmt(n(spikes.first['threshold']))})),
                ),
              ),
            ],
            const SizedBox(height: 14),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.35,
              children: [
                StatCard(icon: Icons.inventory_2_outlined, value: '${inStock.length}', label: t('Batches in stock')),
                StatCard(icon: Icons.scale_outlined, value: '${fmt(qty)} kg', label: t('Available quantity'), badge: t('Active')),
                StatCard(icon: Icons.warning_amber_rounded, value: '${expiring.length}', label: t('Expiring soon'),
                    badge: expiring.isEmpty ? null : t('Urgent'), color: W2W.error),
                StatCard(icon: Icons.auto_awesome, value: '${(d['ai'] as Map).values.where((a) => a['ai_waste_risk'] == 'High').length}',
                    label: t('High AI waste risk'), color: W2W.tertiary),
              ],
            ),
            const SizedBox(height: 14),
            Row(children: [
              _quick(context, Icons.inventory_2_outlined, t('Inventory'), () => onNavigate(1)),
              _quick(context, Icons.add_circle, t('Add stock'), () async {
                await Navigator.push(context, MaterialPageRoute(builder: (_) => AddInventoryScreen(branch: branch)));
                reload();
              }, filled: true),
              _quick(context, Icons.volunteer_activism_outlined, t('Donate'), () => onNavigate(2)),
              _quick(context, Icons.insights_outlined, t('Reports'), () => onNavigate(3)),
              _quick(context, Icons.soup_kitchen_outlined, t('Ask the chef'), () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ChefScreen(canUseInventory: true)))),
            ]),
            SectionTitle(t('Expiry alerts'), trailing: TextButton(onPressed: () => onNavigate(1), child: Text(t('View all')))),
            if (expiring.isEmpty)
              Card(child: ListTile(leading: Icon(Icons.check_circle, color: W2W.primary), title: Text(t('Nothing is close to expiry 👏'))))
            else
              Card(
                child: Column(children: [
                  for (final i in expiring.take(4))
                    ListTile(
                      leading: CategoryIcon(i['category']),
                      title: Text('${i['food_item']}', style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text('${i['batch_number']} · ${fmt(n(i['quantity']))} ${i['unit']}'),
                      trailing: StatusChip(
                        n(i['days_to_expiry']) < 0 ? t('Expired') : '${i['days_to_expiry']} days left',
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
                    return Text(DateFormat('MMM').format(DateTime.parse(rows[i]['month'])), style: const TextStyle(fontSize: 11));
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
                SizedBox(width: 64, child: Text('${fmt(e.value)} kg', textAlign: TextAlign.end, style: const TextStyle(fontSize: 12))),
              ]),
            ),
        ]),
      ),
    );
  }
}
