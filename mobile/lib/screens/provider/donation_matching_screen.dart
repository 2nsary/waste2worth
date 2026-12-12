import 'package:material_ui/material_ui.dart';
import '../../l10n.dart';
import '../../data/repo.dart';
import '../../theme.dart';
import '../../widgets/common.dart';

/// FR 5: rank charities by need, distance and capacity (database function match_charities) and allocate.
class DonationMatchingScreen extends StatelessWidget {
  const DonationMatchingScreen({super.key, required this.donation});
  final Json donation;

  num get _qty => (donation['donation_item'] as List).fold<num>(0, (s, i) => s + n(i['quantity']));

  Future<List<Json>> _load() async {
    final matches = await Repo.matchCharities(donation['donation_id'] as int);
    final charities = {for (final c in await Repo.charities()) c['charity_id']: c};
    return [for (final m in matches) {...m, 'profile': charities[m['charity_id']]}];
  }

  @override
  Widget build(BuildContext context) {
    final cats = (donation['donation_item'] as List)
        .map((i) => (((i['inventory'] as Map?)?['food_item'] as Map?)?['food_category'] as Map?)?['name'])
        .whereType<String>()
        .toSet();
    return Scaffold(
      appBar: AppBar(title: Text(t('Donation matching'))),
      body: AsyncView<List<Json>>(
        load: _load,
        builder: (context, matches, reload) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(children: [
              Icon(Icons.auto_awesome, color: W2W.primary, size: 18),
              Text(' ${t('ACTIVE MATCHMAKING')}', style: TextStyle(color: W2W.primary, fontWeight: FontWeight.w700, letterSpacing: .5)),
            ]),
            Text(t('The most suitable charities for this surplus batch'), style: TextStyle(color: W2W.onSurfaceVariant)),
            const SizedBox(height: 12),
            Card(
              color: W2W.surfaceLow,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
                  _info(t('Batch'), '#DON-${donation['donation_id']}'),
                  _info(t('Category'), cats.map(t).join('، ')),
                  _info(t('Quantity'), '${fmt(_qty)} ${t('kg')}'),
                ]),
              ),
            ),
            SectionTitle(tf('Top recommended ({n})', {'n': matches.length}),
                trailing: const Text('score = need 40 · distance 35 · capacity 25', style: TextStyle(fontSize: 11, color: W2W.onSurfaceVariant))),
            if (matches.isEmpty) Text(t('No verified charities with a location yet.')),
            for (final (i, m) in matches.indexed) _MatchCard(m: m, rank: i + 1, donation: donation, qty: _qty, cats: cats),
          ],
        ),
      ),
    );
  }

  Widget _info(String label, String value) => Column(children: [
        Text(label, style: const TextStyle(fontSize: 12, color: W2W.onSurfaceVariant)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
      ]);
}

class _MatchCard extends StatelessWidget {
  const _MatchCard({required this.m, required this.rank, required this.donation, required this.qty, required this.cats});
  final Json m;
  final int rank;
  final Json donation;
  final num qty;
  final Set<String> cats;

  @override
  Widget build(BuildContext context) {
    final p = (m['profile'] ?? {}) as Map;
    final needs = List<String>.from(p['needed_categories'] ?? const []);
    final overlap = needs.where(cats.contains).toList();
    final score = n(m['score']);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              CircleAvatar(backgroundColor: rank == 1 ? W2W.primary : W2W.surfaceLow,
                  child: Text('$rank', style: TextStyle(color: rank == 1 ? Colors.white : W2W.primary, fontWeight: FontWeight.w700))),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${m['charity']}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                  Text('${p['city'] ?? ''} · ${tf('{km} km away', {'km': fmt(n(m['distance_km']))})}', style: const TextStyle(color: W2W.onSurfaceVariant, fontSize: 13)),
                ]),
              ),
              StatusChip(tf('{n}% match', {'n': score.toStringAsFixed(0)}), color: score >= 70 ? W2W.primary : W2W.tertiary),
            ]),
            const SizedBox(height: 10),
            Wrap(spacing: 6, runSpacing: 6, children: [
              for (final c in needs) StatusChip(t(c), color: overlap.contains(c) ? W2W.primary : W2W.onSurfaceVariant),
              StatusChip(tf('{n} beneficiaries', {'n': p['beneficiary_capacity'] ?? 0}), color: W2W.tertiary),
            ]),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: W2W.surfaceLow, borderRadius: BorderRadius.circular(10)),
              child: Text(
                tf('Why this match: {reason}; {km} km from the branch.', {
                  'reason': overlap.isEmpty ? t('close by and has capacity') : tf('needs {cats}', {'cats': overlap.map(t).join('، ')}),
                  'km': fmt(n(m['distance_km'])),
                }),
                style: const TextStyle(fontSize: 13),
              ),
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(minimumSize: const Size(0, 42)),
                onPressed: () async {
                  final ok = await confirm(context, tf('Offer to {name}?', {'name': m['charity']}),
                      tf('{qty} kg will be offered. The charity confirms and a driver is assigned.', {'qty': fmt(qty)}), ok: t('Offer'));
                  if (!ok) return;
                  try {
                    await Repo.allocate(donationId: donation['donation_id'] as int, charityId: m['charity_id'] as int, quantity: qty, score: score);
                    if (context.mounted) {
                      toast(context, tf('Donation offered to {name}', {'name': m['charity']}));
                      Navigator.pop(context);
                    }
                  } catch (e) {
                    if (context.mounted) toast(context, errorText(e), error: true);
                  }
                },
                icon: const Icon(Icons.arrow_forward, size: 18),
                label: Text(t('Select charity')),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
