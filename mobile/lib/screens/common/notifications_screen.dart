import 'package:material_ui/material_ui.dart';
import '../../l10n.dart';
import '../../data/repo.dart';
import '../../theme.dart';
import '../../widgets/common.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  static IconData _icon(String? t) => switch (t) {
        'expiry' => Icons.timer_outlined,
        'waste_spike' => Icons.warning_amber_rounded,
        'donation' => Icons.volunteer_activism,
        'delivery' => Icons.local_shipping,
        _ => Icons.notifications,
      };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(t('Notifications'))),
      body: AsyncView<List<Json>>(
        load: Repo.notifications,
        builder: (context, rows, reload) {
          if (rows.isEmpty) {
            return EmptyState(icon: Icons.notifications_none, title: t("You're all caught up"), message: t('Alerts about expiry, waste spikes and donations show here.'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: rows.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, i) {
              final r = rows[i];
              final unread = r['is_read'] != true;
              return Card(
                color: unread ? W2W.surfaceLow : Colors.white,
                child: ListTile(
                  leading: Icon(_icon(r['type']), color: r['type'] == 'waste_spike' ? W2W.error : W2W.primary),
                  title: Text('${r['title']}', style: TextStyle(fontWeight: unread ? FontWeight.w700 : FontWeight.w500)),
                  subtitle: Text('${r['body'] ?? ''}\n${fmtDateTime(r['created_at'])}'),
                  isThreeLine: true,
                  onTap: unread
                      ? () async {
                          await Repo.markRead(r['notification_id'] as int);
                          reload();
                        }
                      : null,
                ),
              );
            },
          );
        },
      ),
    );
  }
}
