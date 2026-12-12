import 'package:material_ui/material_ui.dart';
import '../../l10n.dart';
import '../../data/repo.dart';
import '../../theme.dart';
import '../../widgets/common.dart';
import 'add_inventory_screen.dart';
import 'create_donation_screen.dart';

/// Inventory overview + expiry alerts (FR 1) with quick "record waste" and "donate" actions.
class InventoryTab extends StatefulWidget {
  const InventoryTab({super.key, required this.branch, required this.profile, this.filterRequest});
  final Json branch;
  final Json profile;
  /// Home screen sets this to jump straight to the batches that need action.
  final ValueNotifier<String?>? filterRequest;

  @override
  State<InventoryTab> createState() => _InventoryTabState();
}

class _InventoryTabState extends State<InventoryTab> {
  final _key = GlobalKey<AsyncViewState<List<Json>>>();
  String _filter = 'all';
  String _search = '';

  int get _branchId => widget.branch['branch_id'] as int;

  @override
  void initState() {
    super.initState();
    widget.filterRequest?.addListener(_applyRequest);
    Repo.changes.addListener(_onChanged);
  }

  void _onChanged() => _key.currentState?.reload();

  @override
  void dispose() {
    widget.filterRequest?.removeListener(_applyRequest);
    Repo.changes.removeListener(_onChanged);
    super.dispose();
  }

  void _applyRequest() {
    final f = widget.filterRequest?.value;
    if (f != null) {
      setState(() => _filter = f);
      widget.filterRequest!.value = null;
    }
  }

  Future<void> _addStock() async {
    final added = await Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => AddInventoryScreen(branch: widget.branch)));
    if (added == true) _key.currentState?.reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addStock,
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
          bool match(Json i, String f) => switch (f) {
                'all' => true,
                'action' => i['expiry_alert'] == 'expired' || i['expiry_alert'] == 'critical',
                _ => i['expiry_alert'] == f,
              };
          int count(String f) => all.where((i) => match(i, f)).length;
          final items = all.where((i) {
            final okFilter = match(i, _filter);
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
                  for (final f in ['all', 'action', 'warning', 'ok'])
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: ChoiceChip(
                        label: Text('${switch (f) { 'ok' => t('Fresh'), 'action' => t('Needs action'), 'warning' => t('Use soon'), _ => t('All') }} (${count(f)})'),
                        selected: _filter == f,
                        onSelected: (_) => setState(() => _filter = f),
                      ),
                    ),
                ]),
              ),
              const SizedBox(height: 8),
              if (all.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(children: [
                    Text(t('No stock yet. Add your first batch to start tracking expiry dates.'), textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    FilledButton.icon(onPressed: _addStock, icon: const Icon(Icons.add), label: Text(t('Add stock'))),
                  ]),
                )
              else if (items.isEmpty)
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
    // red only for a real alert (expired / last day), amber for "use soon", green otherwise
    final color = switch (alert) { 'expired' || 'critical' => W2W.error, 'warning' => W2W.tertiary, _ => W2W.primary };
    final dayText = days < 0 ? t('Expired') : (days == 0 ? t('Expires today') : tf('{n} days left', {'n': days}));
    final ai = item['ai'] as Json?;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: Container(
          decoration: BoxDecoration(border: BorderDirectional(start: BorderSide(color: color, width: 4))),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                // 1. name + status
                Row(children: [
                  CategoryIcon(item['category']),
                  const SizedBox(width: 10),
                  Expanded(child: Text('${item['food_item']}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17))),
                  StatusChip(dayText, color: color),
                ]),
                const SizedBox(height: 12),
                // 2. quantity | expiry – always in the same order and place
                Row(children: [
                  Expanded(child: _Fact(label: t('Quantity'), value: qtyText(item['quantity'], item['unit']))),
                  Expanded(child: _Fact(label: t('Expires'), value: fmtDate(item['expiry_date']), color: alert == 'ok' ? null : color)),
                ]),
              ]),
            ),
            // 3. small details: batch, dates, price, AI – folded by default
            Theme(
              data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                dense: true,
                tilePadding: const EdgeInsets.symmetric(horizontal: 14),
                childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
                expandedCrossAxisAlignment: CrossAxisAlignment.start,
                title: Row(children: [
                  if (ai != null) ...[
                    Icon(Icons.auto_awesome, size: 14, color: _riskColor(ai)),
                    const SizedBox(width: 4),
                    Text(tf('AI risk: {level}', {'level': t('${ai['ai_waste_risk']}')}), style: TextStyle(fontSize: 12, color: _riskColor(ai), fontWeight: FontWeight.w600)),
                    const SizedBox(width: 8),
                  ],
                  Text(t('Details'), style: const TextStyle(fontSize: 12, color: W2W.onSurfaceVariant)),
                ]),
                children: [
                  _detail(t('Batch number'), '${item['batch_number']}'),
                  if (item['received_date'] != null) _detail(t('Received'), fmtDate(item['received_date'])),
                  if (item['unit_price'] != null) _detail(t('Unit price'), '${fmt(n(item['unit_price']))} ${t('EGP')}'),
                  if (ai != null) ...[
                    _detail(t('AI waste risk'), t('${ai['ai_waste_risk']}')),
                    _detail(t('Expected leftover'), qtyText(ai['expected_leftover'], item['unit'])),
                  ],
                ],
              ),
            ),
            // 4. actions – Donate is the main decision (dark green), waste is secondary
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              child: Row(children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: alert == 'expired'
                        ? OutlinedButton.styleFrom(foregroundColor: W2W.error, side: const BorderSide(color: W2W.error))
                        : null,
                    onPressed: () => _recordWaste(context),
                    icon: const Icon(Icons.delete_outline, size: 18),
                    label: Text(t('Record waste')),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: alert == 'expired'
                      ? Tooltip(
                          message: t('Expired food cannot be donated'),
                          child: OutlinedButton.icon(
                            onPressed: () => toast(context, t('This food has expired, so it cannot be donated. Record it as waste instead.'), error: true),
                            icon: const Icon(Icons.block, size: 18),
                            label: Text(t('Donate')),
                          ),
                        )
                      : FilledButton.icon(
                          style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
                          onPressed: () async {
                            await Navigator.push(context, MaterialPageRoute(builder: (_) => CreateDonationScreen(branch: branch, preselected: item)));
                            onChanged();
                          },
                          icon: const Icon(Icons.volunteer_activism, size: 18),
                          label: Text(t('Donate')),
                        ),
                ),
              ]),
            ),
          ]),
        ),
      ),
    );
  }

  static Color _riskColor(Json ai) => switch ('${ai['ai_waste_risk']}') { 'High' => W2W.error, 'Medium' => W2W.tertiary, _ => W2W.primary };

  Widget _detail(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(children: [
          Expanded(child: Text(label, style: const TextStyle(fontSize: 13, color: W2W.onSurfaceVariant))),
          Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
        ]),
      );

  Future<void> _recordWaste(BuildContext context) async {
    final msg = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => RecordWasteSheet(item: item),
    );
    if (msg != null) {
      if (context.mounted) toast(context, msg);
      onChanged();
    }
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.label, required this.value, this.color});
  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(fontSize: 12, color: W2W.onSurfaceVariant)),
        const SizedBox(height: 2),
        Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: color ?? W2W.onSurface)),
      ]);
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
      final left = n(widget.item['quantity']) - q;
      await db.from('inventory').update({'quantity': left}).eq('inventory_id', widget.item['inventory_id']);
      Repo.changed();
      if (mounted) {
        Navigator.pop(context, tf('{q} of {item} recorded as waste – {left} left', {
          'q': qtyText(q, widget.item['unit']), 'item': widget.item['food_item'], 'left': qtyText(left, widget.item['unit'])}));
      }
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
        Text('${widget.item['food_item']} · ${tf('{qty} in stock', {'qty': qtyText(widget.item['quantity'], widget.item['unit'])})}',
            style: const TextStyle(color: W2W.onSurfaceVariant)),
        const SizedBox(height: 16),
        TextField(
          controller: _qty,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(labelText: t('Quantity wasted'), suffixText: unitLabel(widget.item['unit'])),
        ),
        const SizedBox(height: 8),
        // one tap for the common amounts
        Wrap(spacing: 6, children: [
          for (final f in [0.25, 0.5, 1.0])
            ActionChip(
              label: Text(f == 1.0 ? t('All of it') : (f == 0.5 ? t('Half') : t('Quarter'))),
              onPressed: () => _qty.text = fmt(n(widget.item['quantity']) * f).replaceAll(',', ''),
            ),
        ]),
        const SizedBox(height: 12),
        Wrap(spacing: 6, runSpacing: 6, children: [
          for (final r in reasons)
            ChoiceChip(label: Text(pretty(r)), selected: _reason == r, onSelected: (_) => setState(() => _reason = r)),
        ]),
        const SizedBox(height: 12),
        TextField(controller: _notes, decoration: InputDecoration(labelText: t('Notes (optional)'))),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: _busy ? null : _save,
          child: _busy ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white)) : Text(t('Save')),
        ),
      ]),
    );
  }
}
