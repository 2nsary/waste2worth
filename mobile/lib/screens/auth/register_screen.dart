import 'package:material_ui/material_ui.dart';
import '../../l10n.dart';
import '../../data/repo.dart';
import '../../theme.dart';
import '../../widgets/common.dart';

/// Step 1: choose account type, Step 2: account details (matches the Stitch "Choose account type" + "Create account" screens)
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  int _step = 0;
  String _role = 'food_provider';
  final _form = GlobalKey<FormState>();
  final _first = TextEditingController();
  final _last = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _org = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;

  static List<(String, IconData, String, String, List<String>)> get _types => [
    ('food_provider', Icons.storefront, t('Food Provider'), t('Track inventory and surplus, forecast demand and donate before food goes to waste.'),
        [t('Restaurants'), t('Supermarkets'), t('Hotels & Cafes'), t('Homes')]),
    ('charity', Icons.volunteer_activism, t('Charity Organization'), t('Receive ready-to-pickup food donations and support people in need.'),
        [t('Food banks'), t('Shelters'), t('NGOs')]),
    ('driver', Icons.local_shipping, t('Delivery Driver'), t('Pick up surplus food and deliver it safely to charities.'), [t('Volunteers'), t('Couriers')]),
  ];

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      final signedIn = await Repo.signUp(
        email: _email.text,
        password: _password.text,
        firstName: _first.text,
        lastName: _last.text,
        role: _role,
        phone: _phone.text,
        orgName: _org.text,
      );
      if (!mounted) return;
      if (signedIn) {
        Navigator.popUntil(context, (r) => r.isFirst);
      } else {
        await showDialog(
          context: context,
          builder: (c) => AlertDialog(
            title: Text(t('Confirm your email')),
            content: Text(tf('We sent a confirmation link to {email}. Open it, then log in.', {'email': _email.text})),
            actions: [FilledButton(onPressed: () => Navigator.pop(c), child: Text(t('OK')))],
          ),
        );
        if (mounted) Navigator.pop(context);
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
      appBar: AppBar(
        leading: BackButton(onPressed: () => _step == 0 ? Navigator.pop(context) : setState(() => _step = 0)),
        title: Text(tf('Step {n} of 2', {'n': _step + 1})),
      ),
      body: SafeArea(child: _step == 0 ? _chooseType() : _details()),
    );
  }

  Widget _chooseType() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        LinearProgressIndicator(value: .5, borderRadius: BorderRadius.circular(4)),
        const SizedBox(height: 20),
        Text(t('Join Waste2Worth'), style: Theme.of(context).textTheme.headlineLarge, textAlign: TextAlign.center),
        const SizedBox(height: 6),
        Text(t('Choose how you want to make an impact'), textAlign: TextAlign.center, style: TextStyle(color: W2W.onSurfaceVariant)),
        const SizedBox(height: 20),
        for (final ty in _types) ...[
          InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => setState(() => _role = ty.$1),
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: _role == ty.$1 ? W2W.primary : W2W.outline, width: _role == ty.$1 ? 2 : 1),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  CircleAvatar(backgroundColor: W2W.surfaceLow, child: Icon(ty.$2, color: W2W.primary)),
                  const Spacer(),
                  Icon(_role == ty.$1 ? Icons.check_circle : Icons.radio_button_unchecked,
                      color: _role == ty.$1 ? W2W.primary : W2W.outline),
                ]),
                const SizedBox(height: 12),
                Text(ty.$3, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 4),
                Text(ty.$4, style: const TextStyle(color: W2W.onSurfaceVariant)),
                const SizedBox(height: 10),
                Wrap(spacing: 6, runSpacing: 6, children: [for (final tag in ty.$5) StatusChip(tag)]),
              ]),
            ),
          ),
          const SizedBox(height: 12),
        ],
        const SizedBox(height: 8),
        FilledButton.icon(
          onPressed: () => setState(() => _step = 1),
          icon: const Icon(Icons.arrow_forward),
          label: Text(t('Continue')),
        ),
      ],
    );
  }

  Widget _details() {
    final isCharity = _role == 'charity';
    return Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          LinearProgressIndicator(value: 1, borderRadius: BorderRadius.circular(4)),
          const SizedBox(height: 20),
          Text(t('Create your account'), style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 20),
          Row(children: [
            Expanded(child: _field(_first, t('First name'), Icons.person_outline)),
            const SizedBox(width: 12),
            Expanded(child: _field(_last, t('Last name'), null)),
          ]),
          if (isCharity) ...[const SizedBox(height: 14), _field(_org, t('Charity name'), Icons.volunteer_activism_outlined)],
          const SizedBox(height: 14),
          TextFormField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(labelText: t('Email'), prefixIcon: Icon(Icons.mail_outline)),
            validator: (v) => RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v ?? '') ? null : 'Enter a valid email',
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _phone,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(labelText: t('Phone (e.g. +201012345678)'), prefixIcon: Icon(Icons.phone_outlined)),
            validator: (v) => (v == null || v.isEmpty || RegExp(r'^\+?[0-9]{8,15}$').hasMatch(v)) ? null : 'Digits only, 8–15',
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _password,
            obscureText: true,
            decoration: InputDecoration(labelText: t('Password'), prefixIcon: Icon(Icons.lock_outline)),
            validator: (v) => (v == null || v.length < 8) ? t('At least 8 characters') : null,
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _busy ? null : _submit,
            child: _busy
                ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : Text(t('Create account')),
          ),
        ],
      ),
    );
  }

  Widget _field(TextEditingController c, String label, IconData? icon) => TextFormField(
        controller: c,
        decoration: InputDecoration(labelText: label, prefixIcon: icon == null ? null : Icon(icon)),
        validator: (v) => (v == null || v.trim().isEmpty) ? t('Required') : null,
      );
}
