import 'package:material_ui/material_ui.dart';
import '../../l10n.dart';
import '../../data/repo.dart';
import '../../theme.dart';
import '../../widgets/common.dart';
import '../provider/branches_screen.dart';
import '../provider/staff_screen.dart';
import '../provider/charity_discovery_screen.dart';
import 'notifications_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.profile, this.embedded = false});
  final Json profile;
  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final role = Repo.roleOf(profile);
    final isProvider = ['admin', 'food_provider', 'staff'].contains(role);
    final body = ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(children: [
              CircleAvatar(
                radius: 32,
                backgroundColor: W2W.primary,
                child: Text('${profile['first_name']}'.substring(0, 1).toUpperCase(),
                    style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w700)),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${profile['first_name']} ${profile['last_name']}', style: Theme.of(context).textTheme.titleLarge),
                  Text('${profile['email']}', style: const TextStyle(color: W2W.onSurfaceVariant)),
                  const SizedBox(height: 6),
                  Row(children: [StatusChip(pretty(role)), const SizedBox(width: 6), StatusChip.forStatus(profile['account_status'])]),
                ]),
              ),
            ]),
          ),
        ),
        const SizedBox(height: 16),
        _tile(context, Icons.edit_outlined, t('Edit profile'), () => _edit(context)),
        _tile(context, Icons.translate, '${t('Language')}: ${isAr ? 'العربية' : 'English'}', () => setLanguage(isAr ? 'en' : 'ar')),
        _tile(context, Icons.notifications_outlined, t('Notifications'),
            () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationsScreen()))),
        if (isProvider) ...[
          _tile(context, Icons.store_outlined, t('Organizations & branches'),
              () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BranchesScreen()))),
          _tile(context, Icons.badge_outlined, t('Staff management'),
              () => Navigator.push(context, MaterialPageRoute(builder: (_) => const StaffScreen()))),
          _tile(context, Icons.travel_explore, t('Charity directory'),
              () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CharityDiscoveryScreen()))),
        ],
        const SizedBox(height: 16),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(foregroundColor: W2W.error, minimumSize: const Size.fromHeight(48)),
          onPressed: () async {
            if (await confirm(context, t('Sign out?'), t('You will need to log in again.'), ok: t('Sign out'))) {
              await Repo.signOut();
            }
          },
          icon: const Icon(Icons.logout),
          label: Text(t('Sign out')),
        ),
        const SizedBox(height: 16),
        Center(child: Text(t('Waste2Worth v1.0 · Phase 3'), style: TextStyle(color: W2W.onSurfaceVariant, fontSize: 12))),
      ],
    );
    return embedded ? body : Scaffold(appBar: AppBar(title: Text(t('Profile'))), body: body);
  }

  Widget _tile(BuildContext context, IconData icon, String title, VoidCallback onTap) => Card(
        margin: const EdgeInsets.only(bottom: 8),
        child: ListTile(leading: Icon(icon, color: W2W.primary), title: Text(title), trailing: const Icon(Icons.chevron_right), onTap: onTap),
      );

  Future<void> _edit(BuildContext context) async {
    final first = TextEditingController(text: profile['first_name']);
    final last = TextEditingController(text: profile['last_name']);
    final saved = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(t('Edit profile')),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: first, decoration: InputDecoration(labelText: t('First name'))),
          const SizedBox(height: 10),
          TextField(controller: last, decoration: InputDecoration(labelText: t('Last name'))),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(t('Cancel'))),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(90, 44)),
            onPressed: () => Navigator.pop(c, true),
            child: Text(t('Save')),
          ),
        ],
      ),
    );
    if (saved != true) return;
    if (first.text.trim().isEmpty || last.text.trim().isEmpty) {
      if (context.mounted) toast(context, t('Names cannot be empty'), error: true);
      return;
    }
    try {
      await Repo.updateProfile({'first_name': first.text.trim(), 'last_name': last.text.trim()});
      profile['first_name'] = first.text.trim();
      profile['last_name'] = last.text.trim();
      if (context.mounted) toast(context, t('Profile updated'));
    } catch (e) {
      if (context.mounted) toast(context, errorText(e), error: true);
    }
  }
}
