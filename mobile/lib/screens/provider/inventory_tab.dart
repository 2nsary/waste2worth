import 'package:material_ui/material_ui.dart';
import '../../l10n.dart';
import '../../data/repo.dart';
import '../../theme.dart';
import '../../widgets/common.dart';
import 'add_inventory_screen.dart';
import 'create_donation_screen.dart';

/// Inventory overview + expiry alerts (FR 1) with quick "record waste" and "donate" actions.
class InventoryTab extends StatefulWidget {
  const InventoryTab({super.key, required this.branch, required this.profile});
  final Json branch;
  final Json profile;

  @override
  State<InventoryTab> createState() => _InventoryTabState();
}

class _InventoryTabState extends State<InventoryTab> {
  final _key = GlobalKey<AsyncViewState<List<Json>>>();
  String _filter = 'all';
  String _search = '';

  int get _branchId => widget.branch['branch_id'] as int;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final added = await Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => AddInventoryScreen(branch: widget.branch)));
          if (added == true) _key.currentState?.reload();
        },
        icon: const Icon(Icons.add),
        label: Text(t('Add stock')),
      ),
      body: AsyncView<List<Json>>(
        key: _key,
        load: () async {
          final r = await Future.wait([Repo.inventory(_branchId), Repo.inventoryAi(_branchId)]);
          final ai = r[1] as Map<int, Json>;
          return [for (final i in r[0] as List<Json>) {...i, 'ai': ai[i['inventory_id']]}];
        },
        builder: (context, all, reload) {
          int count(String f) => f == 'all' ? all.length : all.where((i) => i['expiry_alert'] == f).length;
          final items = all.where((i) {
            final okFilter = _filter == 'all' || i['expiry_alert'] == _filter;
            final okSearch = _search.isEmpty ||
                '${i['food_item']} ${i['batch_number']} ${i['category']}'.toLowerCase().contains(_search.toLowerCase());
            return okFilter && okSearch;
          }).toList();
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            children: [
              Text(t('Expiry Alerts'), style: Theme.of(context).textTheme.headlineMedium),
              Text(t('Take action before food goes to waste.'), style: TextStyle(color: W2W.onSurfaceVariant)),
              const SizedBox(height: 12),
              TextField(
                decoration: InputDecoration(hintText: t('Search item, batch or category'), prefixIcon: Icon(Icons.search), isDense: true),
                onChanged: (v) => setState(() => _search = v),
              ),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(children: [
                  for (final f in ['all', 'expired', 'critical', 'warning', 'ok'])
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text('${f == 'ok' ? t('Fresh') : pretty(f)} (${count(f)})'),
                        selected: _filter == f,
                        onSelected: (_) => setState(() => _filter = f),
                      ),
                    ),
                ]),
              ),
              const SizedBox(height: 8),
              if (items.isEmpty)
                Padding(padding: EdgeInsets.all(32), child: Center(child: Text(t('No items here'))))
              else
                for (final i in items) _InventoryCard(item: i, branch: widget.branch, onChanged: reload),
            ],
          );
        },
      ),
    );
  }
}

class _InventoryCard extends StatelessWidget {
  const _InventoryCard({required this.item, required this.branch, required this.onChanged});
  final Json item;
  final Json branch;
  final Future<void> Function() onChanged;

  @override
  Widget build(BuildContext context) {
    final alert = item['expiry_alert'] as String;
    final days = n(item['days_to_expiry']).toInt();
    final color = switch (alert) { 'expired' || 'critical' => W2W.error, 'warning' => W2W.tertiary, _ => W2W.primary };
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        child: Container(
          decoration: BoxDecoration(border: Border(left: BorderSide(color: color, width: 4))),
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              CategoryIcon(item['category']),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${item['food_item']}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                  Text('#${item['batch_number']}', style: const TextStyle(color: W2W.onSurfaceVariant, fontSize: 12)),
                ]),
              ),
              StatusChip(days < 0 ? t('Expired') : (days == 0 ? t('Today') : tf('{n} days left', {'n': days})), color: color),
            ]),
            const SizedBox(height: 10),
            Row(children: [
              Text(t('Remaining: '), style: const TextStyle(color: W2W.onSurfaceVariant)),
              Text('${fmt(n(item['quantity']))} ${item['unit']}', style: const TextStyle(fontWeight: FontWeight.w700)),
              const Spacer(),
              Text(tf('Expiry: {date}', {'date': fmtDate(item['expiry_date'])}), style: const TextStyle(color: W2W.onSurfaceVariant, fontSize: 13)),
            ]),
            if (item['ai'] != null) ...[
              const SizedBox(height: 8),
              _AiRisk(ai: item['ai'] as Json, unit: '${item['unit']}'),
            ],
            const SizedBox(height: 10),
            Row(children: [
              if (alert == 'expired' || alert == 'critical')
                FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: W2W.error, minimumSize: const Size(0, 40)),
                  onPressed: () => _recordWaste(context),
                  icon: const Icon(Icons.delete_outline, size: 18),
                  label: Text(t('Record waste')),
                )
              else
                OutlinedButton.icon(
                  onPressed: () => _recordWaste(context),
                  icon: const Icon(Icons.delete_outline, size: 18),
                  label: Text(t('Record waste')),
                ),
              const SizedBox(width: 8),
              if (alert != 'expired')
                FilledButton.icon(
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
                  onPressed: () async {
                    await Navigator.push(context,
                        MaterialPageRoute(builder: (_) => CreateDonationScreen(branch: branch, preselected: item)));
                    onChanged();
                  },
                  icon: const Icon(Icons.volunteer_activism, size: 18),
                  label: Text(t('Donate')),
                ),
            ]),
          ]),
        ),
      ),
    );
  }

  Future<void> _recordWaste(BuildContext context) async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => RecordWasteSheet(item: item),
    );
    if (saved == true) {
      if (context.mounted) toast(context, t('Waste recorded'));
      onChanged();
    }
  }
}

/// Record waste in under 2 minutes (NFR 5 usability target).
class RecordWasteSheet extends StatefulWidget {
  const RecordWasteSheet({super.key, required this.item});
  final Json item;

  @override
  State<RecordWasteSheet> createState() => _RecordWasteSheetState();
}

class _RecordWasteSheetState extends State<RecordWasteSheet> {
  final _qty = TextEditingController();
  final _notes = TextEditingController();
  String _reason = 'expired';
  bool _busy = false;

  static const reasons = ['expired', 'overproduction', 'low_demand', 'storage_issue', 'spoiled', 'damaged', 'other'];

  Future<void> _save() async {
    final q = num.tryParse(_qty.text);
    if (q == null || q <= 0) return toast(context, t('Enter a quantity greater than 0'), error: true);
    if (q > n(widget.item['quantity'])) return toast(context, t('Quantity is more than what is in stock'), error: true);
    setState(() => _busy = true);
    try {
      await Repo.recordWaste({
        'inventory_id': widget.item['inventory_id'],
        'quantity': q,
        'waste_reason': _reason,
        'notes': _notes.text.isEmpty ? null : _notes.text,
        'waste_date': DateTime.now().toIso8601String().substring(0, 10),
      });
      await db.from('inventory').update({'quantity': n(widget.item['quantity']) - q}).eq('inventory_id', widget.item['inventory_id']);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) toast(context, errorText(e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + MediaQuery.of(context).viewInsets.bottom),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(t('Record waste'), style: Theme.of(context).textTheme.headlineSmall),
        Text('${widget.item['food_item']} · #${widget.item['batch_number']} · ${tf('{qty} {unit} in stock', {'qty': fmt(n(widget.item['quantity'])), 'unit': widget.item['unit']})}',
            style: const TextStyle(color: W2W.onSurfaceVariant)),
        const SizedBox(height: 16),
        TextField(
          controller: _qty,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(labelText: t('Quantity wasted'), suffixText: '${widget.item['unit']}'),
        ),
        const SizedBox(height: 12),
        Wrap(spacing: 6, runSpacing: 6, children: [
          for (final r in reasons)
            ChoiceChip(label: Text(pretty(r)), selected: _reason == r, onSelected: (_) => setState(() => _reason = r)),
        ]),
        const SizedBox(height: 12),
        TextField(controller: _notes, decoration: InputDecoration(labelText: t('Notes (optional)'))),
        const SizedBox(height: 16),
        FilledButton(onPressed: _busy ? null : _save, child: Text(t('Save'))),
      ]),
    );
  }
}


/// Live prediction from the in-database models: demand forecaster -> waste-risk classifier.
class _AiRisk extends StatelessWidget {
  const _AiRisk({required this.ai, required this.unit});
  final Json ai;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final level = '${ai['ai_waste_risk']}';
    final color = switch (level) { 'High' => W2W.error, 'Medium' => W2W.tertiary, _ => W2W.primary };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(color: color.withValues(alpha: .08), borderRadius: BorderRadius.circular(10)),
      child: Row(children: [
        Icon(Icons.auto_awesome, size: 16, color: color),
        const SizedBox(width: 6),
        Text(tf('AI waste risk: {level}', {'level': t(level)}), style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 13)),
        const SizedBox(width: 8),
        Expanded(
          child: Text(tf('Expected leftover: {qty} {unit}', {'qty': fmt(n(ai['expected_leftover'])), 'unit': unit}),
              style: const TextStyle(fontSize: 12, color: W2W.onSurfaceVariant), overflow: TextOverflow.ellipsis),
        ),
      ]),
    );
  }
}
