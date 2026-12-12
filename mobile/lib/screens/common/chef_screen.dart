import 'package:material_ui/material_ui.dart';
import '../../l10n.dart';
import '../../data/repo.dart';
import '../../data/ingredients.dart';
import '../../theme.dart';
import '../../widgets/common.dart';

/// "Ask the Chef" chatbot: the user says what food they have, the bot suggests recipes
/// from the recipe knowledge base (database function suggest_recipes).
class ChefScreen extends StatefulWidget {
  const ChefScreen({super.key, this.canUseInventory = false});
  final bool canUseInventory;

  @override
  State<ChefScreen> createState() => _ChefScreenState();
}

class _Msg {
  _Msg.user(this.text) : fromUser = true, recipes = const [], have = const [];
  _Msg.bot(this.text, {this.recipes = const [], this.have = const []}) : fromUser = false;
  final bool fromUser;
  final String text;
  final List<Json> recipes;
  final List<String> have;
}

class _ChefScreenState extends State<ChefScreen> {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  final List<_Msg> _msgs = [];
  bool _busy = false;
  bool _quick = false;
  String? _tag;

  static const _tags = [('breakfast', 'Breakfast'), ('main-dish', 'Main dish'), ('desserts', 'Desserts'), ('vegetarian', 'Vegetarian')];

  @override
  void initState() {
    super.initState();
    _msgs.add(_Msg.bot(t("Hi! I'm your Waste2Worth chef Tell me what food you have and I'll suggest what you can cook with it, so nothing goes to waste.")));
    _msgs.add(_Msg.bot(t('Recipes with pork or alcohol are hidden, and you can filter by breakfast, main dish, desserts or vegetarian below.')));
  }

  String _label(String en) => isAr ? arabicLabel(en) : en;

  Future<void> _ask(String text, {List<String>? have}) async {
    final items = have ?? parseIngredients(text);
    final unknown = have == null ? unsupportedIn(text) : <String>[];
    setState(() {
      _msgs.add(_Msg.user(text));
      if (unknown.isNotEmpty) {
        _msgs.add(_Msg.bot(tf("I don't have recipes with {items} yet – my recipe book is international, so I'll suggest using the rest.", {'items': unknown.join('، ')})));
      }
      _busy = true;
    });
    _toBottom();
    if (items.isEmpty) {
      setState(() {
        if (unknown.isEmpty) _msgs.add(_Msg.bot(t("I didn't recognise any ingredients Try something like: eggs, tomatoes and cheese.")));
        _busy = false;
      });
      _toBottom();
      return;
    }
    try {
      final recipes = await Repo.suggestRecipes(items, maxMinutes: _quick ? 30 : null, tag: _tag);
      final list = items.map(_label).join('، ');
      setState(() {
        _msgs.add(recipes.isEmpty
            ? _Msg.bot(tf("I couldn't find a recipe with {items} Add one or two more ingredients.", {'items': list}))
            : _Msg.bot(tf('Here is what you can cook with {items}:', {'items': list}), recipes: recipes, have: items));
      });
    } catch (e) {
      setState(() => _msgs.add(_Msg.bot(errorText(e))));
    } finally {
      setState(() => _busy = false);
      _toBottom();
    }
  }

  Future<void> _useExpiring() async {
    try {
      final names = await Repo.expiringItemNames();
      final keys = names.map(keywordForFoodItem).whereType<String>().toSet().toList();
      if (keys.isEmpty) {
        setState(() => _msgs.add(_Msg.bot(t('Nothing is close to expiry'))));
        return;
      }
      await _ask(tf('Use what is expiring soon: {items}', {'items': keys.map(_label).join('، ')}), have: keys);
      setState(() => _msgs.add(_Msg.bot(t('Check the food is still good (smell, look, storage) before cooking. Expired food is never suggested.'))));
      _toBottom();
    } catch (e) {
      if (mounted) toast(context, errorText(e), error: true);
    }
  }

  void _toBottom() => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scroll.hasClients) _scroll.animateTo(_scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
      });

  void _send() {
    final text = _input.text.trim();
    if (text.isEmpty || _busy) return;
    _input.clear();
    _ask(text);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(children: [
          const CircleAvatar(backgroundColor: W2W.surfaceLow, child: Icon(Icons.soup_kitchen_outlined, color: W2W.primary, size: 20)),
          const SizedBox(width: 10),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t('Ask the Chef')),
            Text(t('Recipes from what you have'), style: const TextStyle(fontSize: 12, color: W2W.onSurfaceVariant)),
          ]),
        ]),
      ),
      body: Column(children: [
        Expanded(
          child: ListView.builder(
            controller: _scroll,
            padding: const EdgeInsets.all(12),
            itemCount: _msgs.length + (_busy ? 1 : 0),
            itemBuilder: (context, i) {
              if (i == _msgs.length) return const _Typing();
              final m = _msgs[i];
              return Column(
                crossAxisAlignment: m.fromUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                children: [
                  _Bubble(text: m.text, fromUser: m.fromUser),
                  for (final r in m.recipes) _RecipeCard(r: r, have: m.have, label: _label),
                ],
              );
            },
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(children: [
            if (widget.canUseInventory)
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: ActionChip(avatar: const Icon(Icons.timer_outlined, size: 18), label: Text(t('Use what is expiring')), onPressed: _busy ? null : _useExpiring),
              ),
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: FilterChip(label: Text(t('Quick (≤ 30 min)')), selected: _quick, onSelected: (v) => setState(() => _quick = v)),
            ),
            for (final tg in _tags)
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: FilterChip(label: Text(t(tg.$2)), selected: _tag == tg.$1, onSelected: (v) => setState(() => _tag = v ? tg.$1 : null)),
              ),
            for (final ex in [t('Eggs, tomatoes, cheese'), t('Chicken, rice, onion'), t('Bananas, milk')])
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: ActionChip(label: Text(ex), onPressed: _busy ? null : () => _ask(ex)),
              ),
          ]),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            child: Row(children: [
              Expanded(
                child: TextField(
                  controller: _input,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _send(),
                  decoration: InputDecoration(hintText: t('e.g. I have eggs, potatoes and onion'), isDense: true),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(onPressed: _busy ? null : _send, icon: const Icon(Icons.send)),
            ]),
          ),
        ),
      ]),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.text, required this.fromUser});
  final String text;
  final bool fromUser;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * .8),
      decoration: BoxDecoration(
        color: fromUser ? W2W.primary : Colors.white,
        border: fromUser ? null : Border.all(color: const Color(0xFFDCEFE7)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(text, style: TextStyle(color: fromUser ? Colors.white : W2W.onSurface, fontSize: 15)),
    );
  }
}

class _Typing extends StatelessWidget {
  const _Typing();

  @override
  Widget build(BuildContext context) => Align(
        alignment: AlignmentDirectional.centerStart,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
            const SizedBox(width: 8),
            Text(t('The chef is thinking…'), style: const TextStyle(color: W2W.onSurfaceVariant)),
          ]),
        ),
      );
}

class _RecipeCard extends StatelessWidget {
  const _RecipeCard({required this.r, required this.have, required this.label});
  final Json r;
  final List<String> have;
  final String Function(String) label;

  @override
  Widget build(BuildContext context) {
    final missing = List<String>.from(r['missing'] ?? const []);
    return Container(
      width: MediaQuery.of(context).size.width * .85,
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => RecipeScreen(id: r['recipe_id'] as int, have: have))),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(_title(r['name']), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
              const SizedBox(height: 6),
              Wrap(spacing: 6, runSpacing: 6, children: [
                StatusChip('${r['minutes']} ${t('min')}', color: W2W.tertiary, icon: Icons.schedule_rounded),
                StatusChip(tf('{n}% you have', {'n': r['match_pct']})),
                if (r['rating_avg'] != null) StatusChip('${n(r['rating_avg']).toStringAsFixed(1)}', color: W2W.warning, icon: Icons.star_rounded),
              ]),
              const SizedBox(height: 6),
              Text(
                missing.isEmpty ? t('You have everything you need') : tf('You still need: {items}', {'items': missing.take(5).join(', ')}),
                style: const TextStyle(fontSize: 13, color: W2W.onSurfaceVariant),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

String _title(dynamic s) {
  final v = '${s ?? ''}'.trim();
  return v.split(' ').map((w) => w.isEmpty ? w : w[0].toUpperCase() + w.substring(1)).join(' ');
}

/// Recipe details: ingredients (✓ have / ○ need) and numbered steps.
class RecipeScreen extends StatelessWidget {
  const RecipeScreen({super.key, required this.id, required this.have});
  final int id;
  final List<String> have;

  bool _has(String ing) => have.any((h) => RegExp('\\b${RegExp.escape(h)}(s|es)?\\b', caseSensitive: false).hasMatch(ing));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(t('Recipe'))),
      body: AsyncView<Json?>(
        load: () => Repo.recipe(id),
        builder: (context, r, reload) {
          if (r == null) return EmptyState(icon: Icons.no_food, title: t('Recipe not found'));
          final ings = List<String>.from(r['ingredients'] ?? const []);
          final steps = List<String>.from(r['steps'] ?? const []);
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(_title(r['name']), style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 8),
              Wrap(spacing: 6, children: [
                StatusChip('${r['minutes']} ${t('min')}', color: W2W.tertiary, icon: Icons.schedule_rounded),
                if (r['rating_avg'] != null) StatusChip('${n(r['rating_avg']).toStringAsFixed(1)} (${r['rating_count']})', color: W2W.warning, icon: Icons.star_rounded),
              ]),
              if ((r['description'] ?? '').toString().isNotEmpty) ...[
                const SizedBox(height: 10),
                Text('${r['description']}', style: const TextStyle(color: W2W.onSurfaceVariant)),
              ],
              SectionTitle(t('Ingredients')),
              Card(
                child: Column(children: [
                  for (final i in ings)
                    ListTile(
                      dense: true,
                      leading: Icon(_has(i) ? Icons.check_circle : Icons.radio_button_unchecked, color: _has(i) ? W2W.primary : W2W.outline),
                      title: Text(i),
                    ),
                ]),
              ),
              SectionTitle(t('Steps')),
              for (final (k, s) in steps.indexed)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    CircleAvatar(radius: 13, backgroundColor: W2W.primary, child: Text('${k + 1}', style: const TextStyle(color: Colors.white, fontSize: 12))),
                    const SizedBox(width: 10),
                    Expanded(child: Text(s.isEmpty ? s : s[0].toUpperCase() + s.substring(1))),
                  ]),
                ),
              const SizedBox(height: 8),
              Text(t('Recipe source: food.com (via Hugging Face retrieval-cook-50k)'), style: const TextStyle(fontSize: 11, color: W2W.onSurfaceVariant)),
            ],
          );
        },
      ),
    );
  }
}
