import 'package:material_ui/material_ui.dart';
import '../../l10n.dart';
import '../../data/repo.dart';
import '../../theme.dart';
import '../../widgets/common.dart';

/// Add a new batch to inventory with full validation (NFR 3).
class AddInventoryScreen extends StatefulWidget {
  const AddInventoryScreen({super.key, required this.branch});
  final Json branch;

  @override
  State<AddInventoryScreen> createState() => _AddInventoryScreenState();
}

class _AddInventoryScreenState extends State<AddInventoryScreen> {
  final _form = GlobalKey<FormState>();
  List<Json> _items = [];
  Json? _item;
  final _qty = TextEditingController();
  final _price = TextEditingController();
  final _batch = TextEditingController(text: 'B-${DateTime.now().millisecondsSinceEpoch % 1000000}');
  DateTime _received = DateTime.now();
  DateTime _expiry = DateTime.now().add(const Duration(days: 5));
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    Repo.foodItems().then((v) => setState(() => _items = v));
  }

  Future<void> _pick(bool expiry) async {
    final d = await showDatePicker(
      context: context,
      initialDate: expiry ? _expiry : _received,
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (d != null) setState(() => expiry ? _expiry = d : _received = d);
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    if (_expiry.isBefore(_received)) return toast(context, t('Expiry date cannot be before the received date'), error: true);
    setState(() => _busy = true);
    try {
      await Repo.addInventory({
        'branch_id': widget.branch['branch_id'],
        'food_item_id': _item!['food_item_id'],
        'batch_number': _batch.text.trim(),
        'quantity': num.parse(_qty.text),
        'unit': _item!['unit'],
        'unit_price': _price.text.isEmpty ? null : num.parse(_price.text),
        'received_date': _received.toIso8601String().substring(0, 10),
        'expiry_date': _expiry.toIso8601String().substring(0, 10),
      });
      if (mounted) {
        toast(context, t('Stock added'));
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) toast(context, errorText(e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(t('Add inventory'))),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(widget.branch['name'], style: const TextStyle(color: W2W.onSurfaceVariant)),
            const SizedBox(height: 16),
            DropdownButtonFormField<Json>(
              initialValue: _item,
              isExpanded: true,
              decoration: InputDecoration(labelText: t('Food item'), prefixIcon: Icon(Icons.fastfood_outlined)),
              items: [
                for (final i in _items)
                  DropdownMenuItem(value: i, child: Text('${i['name']}  ·  ${(i['food_category'] as Map)['name']}')),
              ],
              onChanged: (v) => setState(() => _item = v),
              validator: (v) => v == null ? t('Choose an item') : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _batch,
              decoration: InputDecoration(labelText: t('Batch number'), prefixIcon: Icon(Icons.qr_code)),
              validator: (v) => (v == null || v.trim().isEmpty) ? t('Required') : null,
            ),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(
                child: TextFormField(
                  controller: _qty,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(labelText: t('Quantity'), suffixText: _item?['unit'] ?? ''),
                  validator: (v) => (num.tryParse(v ?? '') ?? 0) > 0 ? null : t('Must be > 0'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: _price,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(labelText: t('Unit price'), suffixText: t('EGP')),
                  validator: (v) => (v == null || v.isEmpty || (num.tryParse(v) ?? -1) >= 0) ? null : t('Invalid'),
                ),
              ),
            ]),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(child: _dateTile(t('Received'), _received, () => _pick(false))),
              const SizedBox(width: 12),
              Expanded(child: _dateTile(t('Expiry'), _expiry, () => _pick(true))),
            ]),
            const SizedBox(height: 28),
            FilledButton(onPressed: _busy ? null : _save, child: Text(t('Save batch'))),
          ],
        ),
      ),
    );
  }

  Widget _dateTile(String label, DateTime d, VoidCallback onTap) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: InputDecorator(
          decoration: InputDecoration(labelText: label, prefixIcon: const Icon(Icons.event)),
          child: Text(fmtDate(d.toIso8601String())),
        ),
      );
}
