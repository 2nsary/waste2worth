import 'package:material_ui/material_ui.dart';
import '../../data/repo.dart';
import '../../theme.dart';
import '../../widgets/common.dart';
import 'create_donation_screen.dart';
import 'donation_matching_screen.dart';

/// Donations overview + history for the selected branch.
class DonationsTab extends StatefulWidget {
  const DonationsTab({super.key, required this.branch});
  final Json branch;

  @override
  State<DonationsTab> createState() => _DonationsTabState();
}

class _DonationsTabState extends State<DonationsTab> {
  final _key = GlobalKey<AsyncViewState<List<Json>>>();
  String _filter = 'active';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.push(context, MaterialPageRoute(builder: (_) => CreateDonationScreen(branch: widget.branch)));
          _key.currentState?.reload();
        },
        icon: const Icon(Icons.add),
        label: const Text('New donation'),
      ),
      body: AsyncView<List<Json>>(
        key: _key,
        load: () => Repo.donations(widget.branch['branch_id'] as int),
        builder: (context, all, reload) {
          bool active(Json d) => ['available', 'matched', 'picked_up'].contains(d['status']);
          final list = all.where((d) => _filter == 'active' ? active(d) : !active(d)).toList();
          final delivered = all.where((d) => d['status'] == 'delivered');
          final kg = delivered.fold<num>(0, (s, d) => s + _qty(d));
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            children: [
              Text('Donations', style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: StatCard(icon: Icons.volunteer_activism, value: '${delivered.length}', label: 'Delivered')),
                const SizedBox(width: 12),
                Expanded(child: StatCard(icon: Icons.scale, value: '${fmt(kg)} kg', label: 'Food rescued', color: W2W.tertiary)),
              ]),
              const SizedBox(height: 14),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'active', label: Text('Active'), icon: Icon(Icons.schedule)),
                  ButtonSegment(value: 'history', label: Text('History'), icon: Icon(Icons.history)),
                ],
                selected: {_filter},
                onSelectionChanged: (s) => setState(() => _filter = s.first),
              ),
              const SizedBox(height: 12),
              if (list.isEmpty)
                const Padding(padding: EdgeInsets.all(32), child: Center(child: Text('No donations here yet')))
              else
                for (final d in list) _DonationCard(d: d, onChanged: reload),
            ],
          );
        },
      ),
    );
  }

  static num _qty(Json d) => (d['donation_item'] as List).fold<num>(0, (s, i) => s + n(i['quantity']));
}

class _DonationCard extends StatelessWidget {
  const _DonationCard({required this.d, required this.onChanged});
  final Json d;
  final Future<void> Function() onChanged;

  @override
  Widget build(BuildContext context) {
    final items = List<Json>.from(d['donation_item']);
    final allocs = List<Json>.from(d['donation_allocation']);
    final qty = items.fold<num>(0, (s, i) => s + n(i['quantity']));
    final names = items.map((i) => ((i['inventory'] as Map?)?['food_item'] as Map?)?['name'] ?? '').toSet().join(', ');
    final charity = allocs.isEmpty ? null : (allocs.last['charity_profile'] as Map?)?['name'];
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: d['status'] == 'available'
              ? () async {
                  await Navigator.push(context, MaterialPageRoute(builder: (_) => DonationMatchingScreen(donation: d)));
                  onChanged();
                }
              : null,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Text('#DON-${d['donation_id']}', style: const TextStyle(fontWeight: FontWeight.w700)),
                const Spacer(),
                StatusChip.forStatus(d['status']),
              ]),
              const SizedBox(height: 6),
              Text(names, style: const TextStyle(fontSize: 15)),
              const SizedBox(height: 6),
              Row(children: [
                const Icon(Icons.scale, size: 16, color: W2W.onSurfaceVariant),
                Text(' ${fmt(qty)} kg   '),
                const Icon(Icons.schedule, size: 16, color: W2W.onSurfaceVariant),
                Text(' Pickup by ${fmtDateTime(d['pickup_deadline'])}', style: const TextStyle(fontSize: 13)),
              ]),
              if (charity != null) ...[
                const SizedBox(height: 6),
                Row(children: [
                  const Icon(Icons.favorite, size: 16, color: W2W.primary),
                  Text(' $charity', style: const TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(width: 6),
                  StatusChip.forStatus(allocs.last['status']),
                ]),
              ],
              if (d['status'] == 'available') ...[
                const SizedBox(height: 10),
                const Row(children: [
                  Icon(Icons.auto_awesome, size: 16, color: W2W.primary),
                  Text(' Tap to find the best charity', style: TextStyle(color: W2W.primary, fontWeight: FontWeight.w600)),
                ]),
              ],
            ]),
          ),
        ),
      ),
    );
  }
}
