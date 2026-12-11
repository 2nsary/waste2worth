import 'package:material_ui/material_ui.dart';
import '../../l10n.dart';
import '../../data/repo.dart';
import '../../theme.dart';
import '../../widgets/common.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _email = TextEditingController();
  bool _sent = false;
  bool _busy = false;

  Future<void> _send() async {
    if (!_email.text.contains('@')) return toast(context, t('Enter a valid email'), error: true);
    setState(() => _busy = true);
    try {
      await Repo.resetPassword(_email.text);
      setState(() => _sent = true);
    } catch (e) {
      if (mounted) toast(context, errorText(e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Icon(Icons.lock_reset, size: 64, color: W2W.primary),
          const SizedBox(height: 16),
          Text(t('Reset your password'), textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 8),
          Text(
            _sent ? t('Check your inbox – we sent you a link to choose a new password.') : t('Enter the email you registered with and we will send you a reset link.'),
            textAlign: TextAlign.center,
            style: const TextStyle(color: W2W.onSurfaceVariant),
          ),
          const SizedBox(height: 28),
          if (!_sent) ...[
            TextField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(labelText: t('Email'), prefixIcon: Icon(Icons.mail_outline)),
            ),
            const SizedBox(height: 20),
            FilledButton(onPressed: _busy ? null : _send, child: Text(t('Send reset link'))),
          ] else
            FilledButton(onPressed: () => Navigator.pop(context), child: Text(t('Back to login'))),
        ],
      ),
    );
  }
}
