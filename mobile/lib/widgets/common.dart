import 'package:material_ui/material_ui.dart';
import '../l10n.dart';
import 'package:intl/intl.dart';
import '../theme.dart';
import '../data/repo.dart' show n;

final _num = NumberFormat('#,##0.#');
String fmt(num? v) => _num.format(v ?? 0);
const _arMonths = ['يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو', 'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'];

/// "12 Dec 2026" in English, "12 ديسمبر 2026" in Arabic (western digits in both, so numbers read the same).
String fmtDate(dynamic v, {bool year = true}) {
  if (v == null) return '-';
  final d = DateTime.tryParse('$v')?.toLocal();
  if (d == null) return '$v';
  if (isAr) return '${d.day} ${_arMonths[d.month - 1]}${year ? ' ${d.year}' : ''}';
  return DateFormat(year ? 'd MMM yyyy' : 'd MMM').format(d);
}

String fmtDateTime(dynamic v) {
  if (v == null) return '-';
  final d = DateTime.tryParse('$v')?.toLocal();
  if (d == null) return '$v';
  final hm = DateFormat('HH:mm').format(d);
  return isAr ? '${d.day} ${_arMonths[d.month - 1]}، $hm' : DateFormat('d MMM, HH:mm').format(d);
}

/// Unit shown to the user: kg → كيلو, meal → وجبة …
String unitLabel(dynamic u) => t('unit:${u ?? ''}') == 'unit:${u ?? ''}' ? '${u ?? ''}' : t('unit:$u');

/// "8 kg" / "8 كيلو"
String qtyText(dynamic q, dynamic unit) => '${fmt(n(q))} ${unitLabel(unit)}';

/// Total of donation items: "76.6 liters" when all items share a unit, "12 kg + 5 l" otherwise.
String itemsTotal(List items) {
  final by = <String, num>{};
  for (final i in items) {
    by.update('${i['unit'] ?? 'kg'}', (v) => v + n(i['quantity']), ifAbsent: () => n(i['quantity']));
  }
  return by.entries.map((e) => qtyText(e.value, e.key)).join(' + ');
}

String pretty(String? s) => s == null || s.isEmpty ? '-' : t((s[0].toUpperCase() + s.substring(1)).replaceAll('_', ' '));

/// Short result message after an action. Green with a tick for success, red with the reason for errors.
void toast(BuildContext context, String msg, {bool error = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Row(children: [
        Icon(error ? Icons.error_outline : Icons.check_circle_outline, color: Colors.white, size: 20),
        const SizedBox(width: 10),
        Expanded(child: Text(msg)),
      ]),
      backgroundColor: error ? W2W.error : W2W.primary,
      duration: Duration(seconds: error ? 5 : 3),
    ));
}

/// Turns database / network errors into a sentence that says what went wrong and how to fix it.
String errorText(Object e) {
  final s = e.toString();
  final raw = RegExp(r'message: ([^,]+(?:,[^:]+)?)(?:, code|, details|\)$)').firstMatch(s)?.group(1) ??
      RegExp(r'message: ([^,]+)').firstMatch(s)?.group(1) ??
      s.replaceFirst('Exception: ', '');
  RegExpMatch? m;
  if ((m = RegExp(r'Only ([\d.]+) left in this batch').firstMatch(raw)) != null) {
    return tf('Only {n} left in this batch – the rest is already in other donations. Lower the quantity.', {'n': fmt(num.parse(m!.group(1)!))});
  }
  if (raw.contains('Expired food cannot be donated')) return t('This food has expired, so it cannot be donated. Record it as waste instead.');
  if (raw.contains('before the pickup deadline')) return t('This batch expires before the pickup time. Choose a shorter pickup time.');
  if (raw.contains('more than the stock')) return t('The quantity is more than what is in stock. Lower it.');
  if (raw.contains('Pickup needs a passed food safety check')) return t('Record a food-safety check that passes before pickup.');
  if (raw.contains('Invalid login credentials')) return t('Wrong email or password. Check them and try again.');
  if (raw.contains('Failed host lookup') || raw.contains('SocketException') || raw.contains('Failed to fetch')) {
    return t('No internet connection. Check your connection and try again.');
  }
  if (raw.contains('duplicate key') && raw.contains('batch')) return t('This batch number already exists in this branch. Use another number.');
  if (raw.contains('violates check constraint')) return t('Some values are not valid. Check the numbers and dates.');
  return raw;
}

/// Loads data with a FutureBuilder, shows loading / error / content and supports pull-to-refresh.
class AsyncView<T> extends StatefulWidget {
  const AsyncView({super.key, required this.load, required this.builder, this.empty});
  final Future<T> Function() load;
  final Widget Function(BuildContext, T data, Future<void> Function() reload) builder;
  final bool Function(T data)? empty;

  @override
  State<AsyncView<T>> createState() => AsyncViewState<T>();
}

class AsyncViewState<T> extends State<AsyncView<T>> {
  late Future<T> _future = widget.load();
  T? _last;
  bool _hasLast = false;

  Future<void> reload() async {
    final f = widget.load();
    setState(() => _future = f);
    await f.catchError((_) => null as T);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<T>(
      future: _future,
      builder: (context, snap) {
        final loading = snap.connectionState != ConnectionState.done;
        if (!loading && snap.hasData) {
          _last = snap.data;
          _hasLast = true;
        }
        if (loading && !_hasLast) {
          return const Center(child: Padding(padding: EdgeInsets.all(32), child: CircularProgressIndicator()));
        }
        if (!loading && snap.hasError) {
          return EmptyState(
            icon: Icons.cloud_off,
            title: t('Could not load data'),
            message: errorText(snap.error!),
            action: TextButton(onPressed: reload, child: Text(t('Try again'))),
          );
        }
        // While refreshing, the old content stays on screen (same scroll position) with a thin progress bar on top.
        return Stack(children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: RefreshIndicator(onRefresh: reload, child: widget.builder(context, _last as T, reload)),
          ),
          if (loading) const Positioned(left: 0, right: 0, top: 0, child: LinearProgressIndicator(minHeight: 2)),
        ]);
      },
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.title, this.message, this.action});
  final IconData icon;
  final String title;
  final String? message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(40),
      children: [
        Icon(icon, size: 56, color: W2W.primaryContainer),
        const SizedBox(height: 12),
        Text(title, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleLarge),
        if (message != null) ...[
          const SizedBox(height: 6),
          Text(message!, textAlign: TextAlign.center, style: const TextStyle(color: W2W.onSurfaceVariant)),
        ],
        if (action != null) Center(child: action!),
      ],
    );
  }
}

class StatCard extends StatelessWidget {
  const StatCard({super.key, required this.icon, required this.value, required this.label, this.badge, this.color = W2W.primary});
  final IconData icon;
  final String value;
  final String label;
  final String? badge;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: color.withValues(alpha: .12), borderRadius: BorderRadius.circular(10)),
                child: Icon(icon, color: color, size: 20),
              ),
              const Spacer(),
              if (badge != null) StatusChip(badge!, color: color),
            ]),
            const SizedBox(height: 12),
            Text(value, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
            Text(label, style: const TextStyle(color: W2W.onSurfaceVariant, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}

class StatusChip extends StatelessWidget {
  const StatusChip(this.text, {super.key, this.color = W2W.primary, this.icon});
  final String text;
  final IconData? icon;
  final Color color;

  factory StatusChip.forStatus(String? status) {
    final s = status ?? '';
    final c = switch (s) {
      'expired' || 'critical' || 'rejected' || 'failed' || 'cancelled' || 'unsafe' => W2W.error,
      'warning' || 'proposed' || 'suggested' || 'scheduled' || 'available' || 'pending' => W2W.tertiary,
      _ => W2W.primary,
    };
    return StatusChip(pretty(s), color: c);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color.withValues(alpha: .12), borderRadius: BorderRadius.circular(20)),
      child: icon == null
          ? Text(text, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12))
          : Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 4),
              Text(text, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12)),
            ]),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key, this.trailing});
  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 20, 0, 10),
      child: Row(children: [
        Expanded(child: Text(title, style: Theme.of(context).textTheme.titleLarge)),
        ?trailing,
      ]),
    );
  }
}

class CategoryIcon extends StatelessWidget {
  const CategoryIcon(this.category, {super.key});
  final String? category;

  static IconData iconFor(String? c) => switch (c) {
        'Bakery' => Icons.bakery_dining,
        'Dairy' => Icons.water_drop,
        'Fruits' => Icons.apple,
        'Meat' => Icons.set_meal,
        'Vegetables' => Icons.eco,
        'Prepared Food' => Icons.ramen_dining,
        _ => Icons.inventory_2,
      };

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      backgroundColor: W2W.surfaceLow,
      foregroundColor: W2W.primary,
      child: Icon(iconFor(category), size: 20),
    );
  }
}

/// Branch dropdown shown in the app bar of provider screens.
class BranchPicker extends StatelessWidget {
  const BranchPicker({super.key, required this.branches, required this.selected, required this.onChanged});
  final List<Map<String, dynamic>> branches;
  final int? selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonHideUnderline(
      child: DropdownButton<int>(
        value: selected,
        isExpanded: true,
        icon: Icon(Icons.expand_more),
        items: [
          for (final b in branches)
            DropdownMenuItem(
              value: b['branch_id'] as int,
              child: Text(b['name'] as String, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.w600)),
            ),
        ],
        onChanged: (v) => v == null ? null : onChanged(v),
      ),
    );
  }
}

Future<bool> confirm(BuildContext context, String title, String message, {String? ok}) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: Text(t('Cancel'))),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(90, 44)),
          onPressed: () => Navigator.pop(c, true),
          child: Text(ok ?? t('Confirm')),
        ),
      ],
    ),
  );
  return r ?? false;
}
