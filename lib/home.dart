import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'brew.dart';
import 'brew_timer.dart';
import 'brew_dock.dart';
import 'recipe_summary.dart';
import 'dial_control.dart';
import 'palette.dart';
import 'selection.dart';
import 'source_links.dart';

class BrewCadence extends StatefulWidget {
  const BrewCadence(this.storage, {super.key});
  final SharedPreferences storage;

  @override
  State<BrewCadence> createState() => _BrewCadenceState();
}

class _BrewCadenceState extends State<BrewCadence> {
  static final light = brewTheme(Brightness.light);
  static final dark = brewTheme(Brightness.dark);
  late ThemeMode mode = ThemeMode.values.firstWhere(
    (value) => value.name == widget.storage.getString('appearance'),
    orElse: () => ThemeMode.system,
  );

  Future<void> changeMode(ThemeMode value) async {
    setState(() => mode = value);
    await widget.storage.setString('appearance', value.name);
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'BrewCadence',
    theme: light,
    darkTheme: dark,
    themeMode: mode,
    builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
      value: Theme.of(context).brightness == Brightness.dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: child!,
    ),
    home: Home(widget.storage, mode, changeMode),
  );
}

class Home extends StatefulWidget {
  const Home(this.storage, this.mode, this.onModeChanged, {super.key});
  final SharedPreferences storage;
  final ThemeMode mode;
  final ValueChanged<ThemeMode> onModeChanged;
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  late final stars = (widget.storage.getStringList('stars') ?? []).toSet();
  int page = 0, clicks = 45;
  String filter = '';
  Grinder source = Grinder.q2, target = Grinder.xPro;
  late Grinder grinder = Grinder.values.firstWhere(
    (g) => stars.contains(g.name),
    orElse: () => Grinder.q2,
  );
  Recipe recipe = recipes.first;
  late int grams = recipe.dose;

  Widget picker(String label, Grinder value, ValueChanged<Grinder> change) =>
      SelectionField<Grinder>(
        label: label,
        hint: label == 'Grinder'
            ? grinder.setting(recipe.reference.convert(recipe.clicks, grinder))
            : null,
        searchNoun: 'grinder',
        contextLabel: label == 'Grinder' ? 'Choose grinder' : '$label grinder',
        icon: Icons.tune_rounded,
        current: value,
        options: [
          for (final starred in [true, false])
            for (final g in Grinder.values)
              if (stars.contains(g.name) == starred) g,
        ],
        title: (g) => '${stars.contains(g.name) ? "★ " : ""}${g.label}',
        detail: (g) => g.specification,
        onChanged: (g) => setState(() => change(g)),
      );

  Widget adjust(
    String unit,
    int value,
    int min,
    int max,
    ValueChanged<int> change,
  ) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      IconButton.filledTonal(
        tooltip: 'Decrease $unit',
        onPressed: value > min ? () => setState(() => change(value - 1)) : null,
        icon: const Icon(Icons.remove),
      ),
      Flexible(
        child: Text(
          '$value $unit',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
      IconButton.filledTonal(
        tooltip: 'Increase $unit',
        onPressed: value < max ? () => setState(() => change(value + 1)) : null,
        icon: const Icon(Icons.add),
      ),
    ],
  );

  Widget panel(String title, String detail) => Container(
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.inverseSurface,
      borderRadius: BorderRadius.circular(24),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            letterSpacing: -0.7,
            fontSize: 27,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.onInverseSurface,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          detail,
          style: TextStyle(
            color: Theme.of(context).colorScheme.inversePrimary,
            fontSize: 16,
          ),
        ),
      ],
    ),
  );

  List<Widget> converter() {
    final result = source.convert(clicks, target);
    final targetDial = target.dial;
    return [
      picker('From', source, (g) {
        source = g;
        clicks = clicks.clamp(2, source.inputLimit);
      }),
      if (source.dial case final dial?)
        DialControl(
          dial: dial,
          limit: source.inputLimit,
          clicks: clicks,
          onChanged: (v) => setState(() => clicks = v),
        )
      else
        adjust(
          '${source.unit}s',
          clicks,
          2,
          source.inputLimit,
          (v) => clicks = v,
        ),
      Slider(
        min: 2,
        divisions: source.inputLimit - 2,
        max: source.inputLimit.toDouble(),
        value: clicks.toDouble(),
        onChanged: (v) => setState(() => clicks = v.round()),
      ),
      picker('To', target, (g) => target = g),
      if (targetDial != null && result > 0)
        panel(
          '≈ ${targetDial.describe(result)}',
          '$result ${result == 1 ? "click" : "clicks"}  ·  ${target.label}',
        )
      else
        panel(target.setting(result), target.label),
      if (result > target.inputLimit)
        Text(
          'This setting exceeds the input range for ${target.label}. Check the grinder manual before adjusting.',
        ),
      const Text(
        'Count from calibrated zero. Use whole divisions for Kinu. '
        'This estimates burr movement. Different burrs can produce different grind sizes at the same setting.',
      ),
    ];
  }

  static final byBrewer = <String, List<Recipe>>{
    for (final brewer in recipes.map((r) => r.brewer).toSet())
      brewer: recipes.where((r) => r.brewer == brewer).toList(),
  };

  void selectRecipe(Recipe selected) {
    setState(() {
      recipe = selected;
      grams = selected.dose;
    });
  }

  List<Widget> brew() => [
    BrewSurface(
      child: Column(
        children: [
          SelectionField<String>(
            label: 'Brewer',
            icon: Icons.coffee_outlined,
            current: recipe.brewer,
            options: byBrewer.keys.toList(),
            title: (brewer) => brewer,
            detail: (brewer) => '${byBrewer[brewer]!.length} recipes',
            onChanged: (brewer) => selectRecipe(byBrewer[brewer]!.first),
          ),
          const Divider(height: 1, indent: 68, endIndent: 16),
          SelectionField<Recipe>(
            label: 'Recipe',
            contextLabel: '${recipe.brewer} recipes',
            icon: Icons.menu_book_outlined,
            current: recipe,
            options: byBrewer[recipe.brewer]!,
            title: (r) => r.name,
            detail: (r) =>
                '${r.dose} g   •   1:${r.ratioLabel}   •   ${clock(r.steps.last.$1)}',
            onChanged: selectRecipe,
          ),
        ],
      ),
    ),
    RecipeSummary(
      recipe: recipe,
      grams: grams,
      adjuster: adjust(
        'g coffee',
        grams,
        8,
        recipe.brewer == 'AeroPress' ? 16 : 20,
        (v) => grams = v,
      ),
    ),
    picker('Grinder', grinder, (g) => grinder = g),
    StepPlan(recipe: recipe, grams: grams),
    if (recipe.source != null)
      ExpansionTile(
        key: ValueKey(recipe.name),
        title: const Text('Recipe notes & source'),
        children: [
          Text(recipe.notes!),
          SourceLink(recipe.source!),
          if (recipe.videoId case final id?) RecipeVideo(id),
        ],
      ),
  ];

  Widget startButton() => FilledButton.icon(
    style: FilledButton.styleFrom(
      backgroundColor: periwinkle,
      foregroundColor: midnight,
    ),
    onPressed: () => Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) =>
            BrewTimer(recipe: recipe, grams: grams, storage: widget.storage),
      ),
    ),
    icon: const Icon(Icons.play_arrow_rounded),
    label: const Text('Start brewing'),
  );

  bool matchesFilter(Grinder g) =>
      g.label.toLowerCase().contains(filter.trim().toLowerCase());

  List<Widget> equipment() => [
    TextFormField(
      initialValue: filter,
      onChanged: (value) => setState(() => filter = value),
      decoration: InputDecoration(
        prefixIcon: const Icon(Icons.search_rounded),
        hintText: 'Search ${Grinder.values.length} grinders',
        filled: true,
        fillColor: Theme.of(context).colorScheme.surfaceContainerLow,
        border: OutlineInputBorder(
          borderSide: BorderSide.none,
          borderRadius: BorderRadius.circular(18),
        ),
      ),
    ),
    Text(
      '${stars.length} starred  ·  Tap a grinder to save it',
      style: Theme.of(context).textTheme.labelMedium,
    ),
    if (!Grinder.values.any(matchesFilter))
      const Text('No grinders found. Try another name.'),
    for (final g in Grinder.values.where(matchesFilter))
      BrewSurface(
        child: ListTile(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(g.label, style: Theme.of(context).textTheme.titleMedium),
          subtitle: Text(g.specification),
          leading: IconButton(
            tooltip: 'Source for ${g.label}',
            icon: const Icon(Icons.info_outline),
            onPressed: () => showDialog<void>(
              context: context,
              builder: (context) => AlertDialog(
                title: Text(g.label),
                scrollable: true,
                content: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('${g.attribution} • ${g.travel} μm per ${g.unit}'),
                    SourceLink(g.sourceUrl),
                    if (g.dial != null)
                      const SourceLink(Dial.chart, label: 'Dial guide'),
                    if (g.extraSource case final link?)
                      SourceLink(link, label: 'Estimate'),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Close'),
                  ),
                ],
              ),
            ),
          ),
          trailing: Icon(
            stars.contains(g.name) ? Icons.star : Icons.star_outline,
            color: stars.contains(g.name)
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          onTap: () async {
            setState(() {
              if (!stars.remove(g.name)) {
                stars.add(g.name);
                grinder = g;
              }
            });
            await widget.storage.setStringList('stars', stars.toList());
          },
        ),
      ),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      bottom: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            key: ValueKey(page),
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 14),
            children: [
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(11),
                    child: Image.asset(
                      'assets/brand.png',
                      width: 34,
                      height: 34,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'BrewCadence',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                        letterSpacing: -.7,
                      ),
                    ),
                  ),
                  PopupMenuButton<ThemeMode>(
                    tooltip: 'Appearance',
                    style: IconButton.styleFrom(
                      backgroundColor: Theme.of(context)
                          .colorScheme
                          .surfaceContainerLow,
                    ),
                    icon: Icon(switch (widget.mode) {
                      ThemeMode.dark => Icons.dark_mode_outlined,
                      ThemeMode.light => Icons.light_mode_outlined,
                      ThemeMode.system => Icons.brightness_auto_outlined,
                    }),
                    onSelected: widget.onModeChanged,
                    itemBuilder: (_) => [
                      for (final mode in ThemeMode.values)
                        CheckedPopupMenuItem<ThemeMode>(
                          value: mode,
                          checked: mode == widget.mode,
                          child: Text(switch (mode) {
                            ThemeMode.system => 'Use device setting',
                            ThemeMode.light => 'Light',
                            ThemeMode.dark => 'Dark',
                          }),
                        ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                ['Brew setup', 'Convert grind', 'My grinders'][page],
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              for (final item in [brew, converter, equipment][page]())
                Padding(padding: const EdgeInsets.only(top: 12), child: item),
            ],
          ),
        ),
      ),
    ),
    bottomNavigationBar: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (page == 0)
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 6, 18, 5),
            child: SizedBox(width: 520, child: startButton()),
          ),
        BrewDock(index: page, onSelect: (i) => setState(() => page = i)),
      ],
    ),
  );
}
