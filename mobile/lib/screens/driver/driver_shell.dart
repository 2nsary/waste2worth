import 'package:material_ui/material_ui.dart';
import '../../l10n.dart';
import '../../data/repo.dart';
import '../../theme.dart';
import '../../widgets/common.dart';
import '../common/profile_screen.dart';

/// Driver home: open delivery jobs, my deliveries, delivery details with status updates & food safety check (FR 6).
class DriverShell extends StatefulWidget {
  const DriverShell({super.key, required this.profile});
  final Json profile;

  @override
  State<DriverShell> createState() => _DriverShellState();
}

class _DriverShellState extends State<DriverShell> {
  int _tab = 0;
  int _version = 0;

  void _refresh() => setState(() => _version++);

  @override
  Widget build(BuildContext context) {
    final pages = [
      _DeliveryList(key: ValueKey('open$_version'), open: true, profile: widget.profile, onChanged: _refresh),
      _DeliveryList(key: ValueKey('mine$_version'), open: false, profile: widget.profile, onChanged: _refresh),
      ProfileScreen(profile: widget.profile, embedded: true),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Row(children: [Image.asset('assets/logo_mark.png', height: 32), const SizedBox(width: 8), Text(t('Deliveries'))]),
      ),
      body: IndexedStack(index: _tab, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: [
          NavigationDestination(icon: Icon(Icons.work_outline), selectedIcon: Icon(Icons.work, color: W2W.primary), label: t('Available')),
          NavigationDestination(icon: Icon(Icons.local_shipping_outlined), selectedIcon: Icon(Icons.local_shipping, color: W2W.primary), label: t('My deliveries')),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person, color: W2W.primary), label: t('Profile')),
        ],
      ),
    );
  }
}

class _DeliveryList extends StatelessWidget {
  const _DeliveryList({super.key, required this.open, required this.profile, required this.onChanged});
  final bool open;
  final Json profile;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return AsyncView<List<Json>>(
      load: open ? Repo.openDeliveries : Repo.myDeliveries,
      builder: (context, rows, reload) {
        if (rows.isEmpty) {
          return EmptyState(
            icon: open ? Icons.work_off_outlined : Icons.local_shipping_outlined,
            title: open ? t('No open jobs') : t('No deliveries yet'),
            message: open ? t('New jobs appear when a charity accepts a donation.') : t('Accept a job from the Available tab.'),
          );
        }
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            for (final d in rows)
              _DeliveryCard(
                d: d,
                onTap: () async {
                  await Navigator.push(context, MaterialPageRoute(builder: (_) => DeliveryDetailsScreen(delivery: d, profile: profile)));
                  onChanged();
                },
              ),
          ],
        );
      },
    );
  }
}

class _DeliveryCard extends StatelessWidget {
  const _DeliveryCard({required this.d, required this.onTap});
  final Json d;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final a = (d['donation_allocation'] ?? {}) as Map;
    final charity = (a['charity_profile'] ?? {}) as Map;
    final branch = ((a['donation'] ?? {}) as Map)['branch'] as Map? ?? {};
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Text('${d['tracking_number']}', style: const TextStyle(fontWeight: FontWeight.w700)),
              const Spacer(),
              StatusChip.forStatus(d['status']),
            ]),
            const SizedBox(height: 10),
            _stop(Icons.storefront, t('Pick up'), '${branch['name'] ?? ''}', '${branch['street'] ?? ''}, ${branch['city'] ?? ''}'),
            const Padding(padding: EdgeInsets.only(left: 11), child: SizedBox(height: 14, child: VerticalDivider(width: 2, thickness: 2))),
            _stop(Icons.volunteer_activism, t('Deliver to'), '${charity['name'] ?? ''}', '${charity['street'] ?? ''}, ${charity['city'] ?? ''}'),
            const SizedBox(height: 8),
            Text(tf('{qty} kg · pickup by {date}', {'qty': fmt(n(a['quantity'])), 'date': fmtDateTime((a['donation'] as Map?)?['pickup_deadline'])}),
                style: const TextStyle(color: W2W.onSurfaceVariant, fontSize: 13)),
          ]),
        ),
      ),
    );
  }

  Widget _stop(IconData icon, String label, String name, String address) => Row(children: [
        Icon(icon, size: 22, color: W2W.primary),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: const TextStyle(fontSize: 11, color: W2W.onSurfaceVariant)),
            Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
            Text(address, style: const TextStyle(fontSize: 12, color: W2W.onSurfaceVariant)),
          ]),
        ),
      ]);
}

class DeliveryDetailsScreen extends StatefulWidget {
  const DeliveryDetailsScreen({super.key, required this.delivery, required this.profile});
  final Json delivery;
  final Json profile;

  @override
  State<DeliveryDetailsScreen> createState() => _DeliveryDetailsScreenState();
}

class _DeliveryDetailsScreenState extends State<DeliveryDetailsScreen> {
  late String _status = widget.delivery['status'];
  late bool _mine = widget.delivery['driver_id'] == Repo.uid;
  List<Json> _checks = [];
  bool _busy = false;

  static const steps = ['scheduled', 'picked_up', 'in_transit', 'delivered'];

  int get _id => widget.delivery['delivery_id'] as int;

  @override
  void initState() {
    super.initState();
    _loadChecks();
  }

  Future<void> _loadChecks() async {
    final c = await Repo.safetyChecks(_id);
    if (mounted) setState(() => _checks = c);
  }

  Future<void> _run(Future<void> Function() f, String ok) async {
    setState(() => _busy = true);
    try {
      await f();
      if (mounted) toast(context, ok);
    } catch (e) {
      if (mounted) toast(context, errorText(e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final a = (widget.delivery['donation_allocation'] ?? {}) as Map;
    final charity = (a['charity_profile'] ?? {}) as Map;
    final branch = ((a['donation'] ?? {}) as Map)['branch'] as Map? ?? {};
    final idx = steps.indexOf(_status);
    final passed = _checks.any((c) => c['compliance_status'] == 'passed');
    return Scaffold(
      appBar: AppBar(title: Text('${widget.delivery['tracking_number']}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(children: [
                for (final (i, s) in steps.indexed)
                  Row(children: [
                    Icon(i <= idx ? Icons.check_circle : Icons.radio_button_unchecked, color: i <= idx ? W2W.primary : W2W.outline),
                    const SizedBox(width: 10),
                    Text(pretty(s), style: TextStyle(fontWeight: i == idx ? FontWeight.w700 : FontWeight.w400)),
                  ]),
              ]),
            ),
          ),
          SectionTitle(t('Route')),
          Card(
            child: Column(children: [
              ListTile(
                leading: const Icon(Icons.storefront, color: W2W.primary),
                title: Text('${branch['name'] ?? ''}'),
                subtitle: Text('${branch['street'] ?? ''}, ${branch['city'] ?? ''}'),
              ),
              ListTile(
                leading: const Icon(Icons.volunteer_activism, color: W2W.primary),
                title: Text('${charity['name'] ?? ''}'),
                subtitle: Text('${charity['street'] ?? ''}, ${charity['city'] ?? ''}'),
              ),
              ListTile(
                leading: const Icon(Icons.scale, color: W2W.primary),
                title: Text(tf('{qty} kg of food', {'qty': fmt(n(a['quantity']))})),
                subtitle: Text(t('Keep chilled items below 5 °C during transport')),
              ),
            ]),
          ),
          SectionTitle(t('Food safety checks')),
          if (_checks.isEmpty) Text(t('No check recorded yet. Check the food at pickup before loading.')),
          for (final c in _checks)
            Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: Icon(c['compliance_status'] == 'passed' ? Icons.verified : Icons.dangerous,
                    color: c['compliance_status'] == 'passed' ? W2W.primary : W2W.error),
                title: Text('${pretty(c['compliance_status'])} · ${c['temperature_c']} °C'),
                subtitle: Text(tf('Packaging {p} · food {f} · {date}', {'p': pretty(c['packaging_condition']), 'f': pretty(c['food_condition']), 'date': fmtDateTime(c['check_time'])})),
              ),
            ),
          const SizedBox(height: 20),
          if (widget.delivery['driver_id'] == null && !_mine)
            FilledButton.icon(
              onPressed: _busy
                  ? null
                  : () => _run(() async {
                        await Repo.claimDelivery(_id, widget.profile);
                        setState(() => _mine = true);
                      }, t('Job accepted')),
              icon: const Icon(Icons.check),
              label: Text(t('Accept this job')),
            )
          else if (_mine && _status != 'delivered') ...[
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
              onPressed: _busy ? null : _safetyCheck,
              icon: const Icon(Icons.health_and_safety_outlined),
              label: Text(t('Record food safety check')),
            ),
            const SizedBox(height: 10),
            FilledButton(
              onPressed: _busy || (_status == 'scheduled' && !passed)
                  ? null
                  : () {
                      final next = steps[idx + 1];
                      _run(() async {
                        await Repo.setDeliveryStatus(_id, next);
                        setState(() => _status = next);
                      }, tf('Status: {s}', {'s': pretty(next)}));
                    },
              child: Text(switch (_status) {
                'scheduled' => passed ? t('Confirm pickup') : t('Pass a safety check to pick up'),
                'picked_up' => t('Start trip'),
                _ => t('Confirm delivery'),
              }),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _safetyCheck() async {
    final temp = TextEditingController(text: '4');
    String packaging = 'good', food = 'fresh';
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, set) => AlertDialog(
          title: Text(t('Food safety check')),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(
              controller: temp,
              keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
              decoration: InputDecoration(labelText: t('Temperature'), suffixText: '°C'),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              initialValue: packaging,
              decoration: InputDecoration(labelText: t('Packaging')),
              items: [for (final v in ['good', 'acceptable', 'damaged']) DropdownMenuItem(value: v, child: Text(pretty(v)))],
              onChanged: (v) => set(() => packaging = v!),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              initialValue: food,
              decoration: InputDecoration(labelText: t('Food condition')),
              items: [for (final v in ['fresh', 'acceptable', 'unsafe']) DropdownMenuItem(value: v, child: Text(pretty(v)))],
              onChanged: (v) => set(() => food = v!),
            ),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: Text(t('Cancel'))),
            FilledButton(style: FilledButton.styleFrom(minimumSize: const Size(90, 44)), onPressed: () => Navigator.pop(c, true), child: Text(t('Save'))),
          ],
        ),
      ),
    );
    if (ok != true) return;
    final tempValue = num.tryParse(temp.text);
    if (tempValue == null) {
      if (mounted) toast(context, t('Enter a valid temperature'), error: true);
      return;
    }
    final passed = food != 'unsafe' && packaging != 'damaged' && tempValue <= 8;
    await _run(() async {
      await Repo.addSafetyCheck({
        'delivery_id': _id,
        'temperature_c': tempValue,
        'packaging_condition': packaging,
        'food_condition': food,
        'compliance_status': passed ? 'passed' : 'failed',
      });
      await _loadChecks();
    }, passed ? t('Check passed') : t('Check failed – do not deliver this food'));
  }
}
