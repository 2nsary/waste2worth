import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import '../../l10n.dart';
import 'package:intl/intl.dart';
import '../../config.dart';
import '../../data/repo.dart';
import '../../theme.dart';
import '../../widgets/common.dart';

/// Reports: waste analysis (FR 2, FR 7), demand forecast (FR 2), smart discounts (FR 4).
class ReportsTab extends StatelessWidget {
  const ReportsTab({super.key, required this.branch});
  final Json branch;

  @override
  Widget build(BuildContext context) {
    final id = branch['branch_id'] as int;
    return DefaultTabController(
      length: 3,
      child: Column(children: [
        TabBar(tabs: [Tab(text: t('Waste analysis')), Tab(text: t('Forecast')), Tab(text: t('Discounts'))]),
        Expanded(
          child: TabBarView(children: [
            _WasteAnalysis(branchId: id),
            _Forecast(branchId: id),
            _Discounts(branchId: id),
          ]),
        ),
      ]),
    );
  }
}

const _palette = [W2W.primary, W2W.tertiary, Color(0xFF4F9D8C), Color(0xFFE08E45), Color(0xFF8CD8C6), Color(0xFF6F7976), W2W.error, Color(0xFF2E7D32)];

class _WasteAnalysis extends StatelessWidget {
  const _WasteAnalysis({required this.branchId});
  final int branchId;

  @override
  Widget build(BuildContext context) {
    return AsyncView<List<Json>>(
      load: () => Repo.recentWaste(branchId),
      builder: (context, rows, reload) {
        final total = rows.fold<num>(0, (s, r) => s + n(r['quantity']));
        final byReason = <String, num>{};
        for (final r in rows) {
          byReason.update(r['waste_reason'] as String, (v) => v + n(r['quantity']), ifAbsent: () => n(r['quantity']));
        }
        final entries = byReason.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(children: [
              Expanded(child: StatCard(icon: Icons.delete_outline, value: '${fmt(total)} ${t('kg')}', label: tf('Last {n} records', {'n': rows.length}), color: W2W.error)),
              const SizedBox(width: 12),
              Expanded(
                child: StatCard(
                  icon: Icons.search,
                  value: entries.isEmpty ? '-' : pretty(entries.first.key),
                  label: t('Top root cause'),
                  color: W2W.tertiary,
                ),
              ),
            ]),
            SectionTitle(t('Waste by reason')),
            if (entries.isNotEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(children: [
                    SizedBox(
                      height: 150,
                      width: 150,
                      child: PieChart(PieChartData(
                        sectionsSpace: 2,
                        centerSpaceRadius: 34,
                        sections: [
                          for (final (i, e) in entries.indexed)
                            PieChartSectionData(
                              value: e.value.toDouble(),
                              color: _palette[i % _palette.length],
                              radius: 38,
                              title: '${(e.value / total * 100).round()}%',
                              titleStyle: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
                            ),
                        ],
                      )),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        for (final (i, e) in entries.indexed)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 3),
                            child: Row(children: [
                              Container(width: 10, height: 10, color: _palette[i % _palette.length]),
                              const SizedBox(width: 6),
                              Expanded(child: Text(pretty(e.key), style: const TextStyle(fontSize: 13))),
                              Text('${fmt(e.value)} ${t('kg')}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                            ]),
                          ),
                      ]),
                    ),
                  ]),
                ),
              ),
            SectionTitle(t('Recent waste records')),
            for (final r in rows.take(25))
              Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: CategoryIcon((((r['inventory'] as Map)['food_item'] as Map)['food_category'] as Map)['name']),
                  title: Text('${((r['inventory'] as Map)['food_item'] as Map)['name']}'),
                  subtitle: Text('${fmtDate(r['waste_date'])} · ${pretty(r['waste_reason'])}'),
                  trailing: Text(qtyText(r['quantity'], (r['inventory'] as Map)['unit']), style: const TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _Forecast extends StatelessWidget {
  const _Forecast({required this.branchId});
  final int branchId;

  @override
  Widget build(BuildContext context) {
    return AsyncView<List<Json>>(
      load: () => Repo.forecasts(branchId),
      builder: (context, rows, reload) {
        if (rows.isEmpty) {
          return EmptyState(icon: Icons.query_stats, title: t('No forecast yet'), message: t('Forecasts for this branch will appear here.'));
        }
        final latestModel = rows.map((r) => r['model_version'] as String).reduce((a, b) => a.compareTo(b) >= 0 ? a : b);
        final data = rows.where((r) => r['model_version'] == latestModel).toList();
        final days = <String, List<num>>{};
        for (final r in data) {
          final d = r['forecast_date'] as String;
          final v = days.putIfAbsent(d, () => [0, 0, 0]);
          v[0] += n(r['predicted_quantity']);
          if (r['actual_quantity'] != null) {
            v[1] += n(r['actual_quantity']);
            v[2] = 1;
          }
        }
        final keys = days.keys.toList()..sort();
        final today = DateTime.now().toIso8601String().substring(0, 10);
        final next = data.where((r) => (r['forecast_date'] as String).compareTo(today) >= 0).toList();
        final byCat = <String, num>{};
        for (final r in next) {
          final c = ((r['food_item'] as Map)['food_category'] as Map)['name'] as String;
          byCat.update(c, (v) => v + n(r['predicted_quantity']), ifAbsent: () => n(r['predicted_quantity']));
        }
        final avgConf = data.fold<num>(0, (s, r) => s + n(r['confidence_level'])) / data.length;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(children: [
              Text(t('SMART LOGISTICS'), style: TextStyle(color: W2W.primary, fontWeight: FontWeight.w700)),
              const Spacer(),
              StatusChip(tf('Model {m}', {'m': latestModel})),
            ]),
            Text(t('Predict demand and plan your stock smarter.'), style: TextStyle(color: W2W.onSurfaceVariant)),
            const SizedBox(height: 4),
            Row(children: [
              Expanded(
                child: Text(tf('Decision Tree running inside the database · test error {e}%', {'e': deployedForecastMape}),
                    style: const TextStyle(fontSize: 12, color: W2W.primary)),
              ),
              TextButton.icon(
                onPressed: () async {
                  try {
                    await Repo.refreshForecasts();
                    if (context.mounted) toast(context, t('Forecast updated'));
                    reload();
                  } catch (e) {
                    if (context.mounted) toast(context, errorText(e), error: true);
                  }
                },
                icon: const Icon(Icons.refresh, size: 18),
                label: Text(t('Refresh forecast')),
              ),
            ]),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(child: StatCard(icon: Icons.trending_up, value: fmt(next.fold<num>(0, (s, r) => s + n(r['predicted_quantity']))), label: t('Predicted (next days)'))),
              const SizedBox(width: 12),
              Expanded(
                  child: StatCard(
                      icon: Icons.verified, value: '${(100 - deployedForecastMape).toStringAsFixed(1)}%', label: t('Model accuracy (test set)'), color: W2W.tertiary)),
            ]),
            SectionTitle(t('Demand velocity')),
            Card(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 20, 20, 8),
                child: SizedBox(
                  height: 220,
                  child: LineChart(LineChartData(
                    minY: 0,
                    gridData: const FlGridData(drawVerticalLine: false),
                    borderData: FlBorderData(show: false),
                    titlesData: FlTitlesData(
                      topTitles: const AxisTitles(),
                      rightTitles: const AxisTitles(),
                      leftTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: true, reservedSize: 44, getTitlesWidget: (v, m) => Text(fmt(v), style: const TextStyle(fontSize: 10)))),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          interval: 3,
                          getTitlesWidget: (v, m) {
                            final i = v.toInt();
                            if (i < 0 || i >= keys.length) return const SizedBox();
                            return Text(DateFormat('d/M').format(DateTime.parse(keys[i])), style: const TextStyle(fontSize: 10));
                          },
                        ),
                      ),
                    ),
                    lineBarsData: [
                      LineChartBarData(
                        spots: [for (var i = 0; i < keys.length; i++) FlSpot(i.toDouble(), days[keys[i]]![0].toDouble())],
                        isCurved: true,
                        color: W2W.primary,
                        barWidth: 3,
                        dotData: const FlDotData(show: false),
                        belowBarData: BarAreaData(show: true, color: W2W.primary.withValues(alpha: .1)),
                      ),
                      LineChartBarData(
                        spots: [
                          for (var i = 0; i < keys.length; i++)
                            if (days[keys[i]]![2] == 1) FlSpot(i.toDouble(), days[keys[i]]![1].toDouble()),
                        ],
                        isCurved: true,
                        color: W2W.tertiary,
                        barWidth: 2,
                        dashArray: [6, 4],
                        dotData: const FlDotData(show: false),
                      ),
                    ],
                  )),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(top: 6),
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(Icons.circle, size: 10, color: W2W.primary), Text(t(' Predicted   ')),
                Icon(Icons.circle, size: 10, color: W2W.tertiary), Text(t(' Actual')),
              ]),
            ),
            SectionTitle(t('Category forecast'), trailing: Text(tf('avg. confidence {n}%', {'n': (avgConf * 100).toStringAsFixed(0)}), style: const TextStyle(fontSize: 12))),
            for (final e in (byCat.entries.toList()..sort((a, b) => b.value.compareTo(a.value))))
              Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: CategoryIcon(e.key),
                  title: Text(t(e.key), style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(tf('Prepare about {n} units / day', {'n': fmt(e.value / (next.map((r) => r['forecast_date']).toSet().length.clamp(1, 99)))})),
                  trailing: Text(fmt(e.value), style: const TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _Discounts extends StatefulWidget {
  const _Discounts({required this.branchId});
  final int branchId;

  @override
  State<_Discounts> createState() => _DiscountsState();
}

class _DiscountsState extends State<_Discounts> {
  final _key = GlobalKey<AsyncViewState<List<Json>>>();

  @override
  Widget build(BuildContext context) {
    return AsyncView<List<Json>>(
      key: _key,
      load: () => Repo.discounts(widget.branchId),
      builder: (context, rows, reload) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: W2W.surfaceLow,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Icon(Icons.local_offer, color: W2W.primary),
                  SizedBox(width: 8),
                  Text(t('Smart discount suggestions'), style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                ]),
                const SizedBox(height: 6),
                Text(t('Items expiring within 4 days get 15–50% off so they sell before they become waste.')),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () async {
                    try {
                      final count = await Repo.suggestDiscounts();
                      if (context.mounted) toast(context, tf('{n} new suggestions', {'n': count}));
                      reload();
                    } catch (e) {
                      if (context.mounted) toast(context, errorText(e), error: true);
                    }
                  },
                  icon: const Icon(Icons.auto_awesome),
                  label: Text(t('Scan inventory now')),
                ),
              ]),
            ),
          ),
          const SizedBox(height: 12),
          if (rows.isEmpty) Padding(padding: EdgeInsets.all(24), child: Center(child: Text(t('No discount suggestions right now')))),
          for (final r in rows)
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Expanded(
                      child: Text('${((r['inventory'] as Map)['food_item'] as Map)['name']}',
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                    ),
                    StatusChip('-${fmt(n(r['percentage']))}%', color: W2W.tertiary),
                  ]),
                  const SizedBox(height: 4),
                  Text('#${(r['inventory'] as Map)['batch_number']} · ${qtyText((r['inventory'] as Map)['quantity'], (r['inventory'] as Map)['unit'])} · '
                      '${tf('expires {date}', {'date': fmtDate((r['inventory'] as Map)['expiry_date'])})}',
                      style: const TextStyle(color: W2W.onSurfaceVariant, fontSize: 13)),
                  const SizedBox(height: 8),
                  Row(children: [
                    Text('${fmt(n(r['original_price']))} EGP',
                        style: const TextStyle(decoration: TextDecoration.lineThrough, color: W2W.onSurfaceVariant)),
                    const SizedBox(width: 8),
                    Text('${fmt(n(r['discounted_price']))} EGP', style: const TextStyle(fontWeight: FontWeight.w700, color: W2W.primary, fontSize: 16)),
                    const Spacer(),
                    if (r['status'] == 'suggested') ...[
                      IconButton(
                        tooltip: t('Reject'),
                        onPressed: () async {
                          await Repo.setDiscountStatus(r['discount_id'] as int, 'rejected');
                          reload();
                        },
                        icon: const Icon(Icons.close, color: W2W.error),
                      ),
                      FilledButton(
                        style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
                        onPressed: () async {
                          await Repo.setDiscountStatus(r['discount_id'] as int, 'approved');
                          if (context.mounted) toast(context, t('Discount approved'));
                          reload();
                        },
                        child: Text(t('Approve')),
                      ),
                    ] else
                      StatusChip.forStatus(r['status']),
                  ]),
                ]),
              ),
            ),
        ],
      ),
    );
  }
}
