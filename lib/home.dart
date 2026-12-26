import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'brew.dart';
import 'catalog.dart';
import 'catalog_sync.dart';
import 'brew_timer.dart';
import 'brew_dock.dart';
import 'recipe_summary.dart';
import 'dial_control.dart';
import 'palette.dart';
import 'particle_size.dart';
import 'selection.dart';
import 'source_links.dart';

class BrewCadence extends StatefulWidget {
  const BrewCadence(this.catalog, this.storage, {super.key, this.refresh});
  final Future<Catalog?> Function(Catalog)? refresh;
  final Catalog catalog;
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
    home: CatalogSync(
      initial: widget.catalog,
      refresh: widget.refresh,
      builder: (active) => Home(active, widget.storage, mode, changeMode),
    ),
  );
}

class Home extends StatefulWidget {
  const Home(
    this.catalog,
    this.storage,
    this.mode,
    this.onModeChanged, {
    super.key,
  });
  final Catalog catalog;
  final SharedPreferences storage;
  final ThemeMode mode;
  final ValueChanged<ThemeMode> onModeChanged;
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  late final stars = (widget.storage.getStringList('stars') ?? []).toSet();
  Catalog get catalog => widget.catalog;
  Map<Grinder, ParticleProfile> get particleProfiles => catalog.profiles;
  Iterable<Grinder> get grinders => catalog.grinders.values;
  Grinder model(String id) => catalog.grinders[id]!;
  int page = 0, clicks = 45;
  bool particles = false;
  String filter = '';
  late Grinder source = model('q2'), target = model('xPro');
  late Grinder grinder = grinders.firstWhere(
    (g) => stars.contains(g.name),
    orElse: () => model('q2'),
  );
  late Recipe recipe = catalog.recipes.first;
  late int grams = recipe.dose;

  Widget picker(
    String label,
    Grinder value,
    ValueChanged<Grinder> change,
  ) => SelectionField<Grinder>(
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
        for (final g in grinders)
          if (stars.contains(g.name) == starred &&
              (label == 'Grinder' ||
                  !particles ||
                  particleProfiles.containsKey(g)))
            g,
    ],
    title: (g) => '${stars.contains(g.name) ? "★ " : ""}${g.label}',
    detail: (g) => label == 'Grinder' || !particles
        ? g.specification
        : particleProfiles[g] == null
        ? 'No particle data'
        : '${particleProfiles[g]!.min}–${particleProfiles[g]!.max} clicks · ${particleProfiles[g]!.indirect ? "Sieve estimate" : "Measured"}',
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
    final from = particleProfiles[source];
    final to = particleProfiles[target];
    final size = particles ? from?.microns(clicks) : null;
    final result = particles
        ? (size == null ? null : to?.setting(size))
        : source.convert(clicks, target);
    final targetDial = target.dial;
    final minimum = particles ? from?.min ?? 2 : 2;
    final maximum = particles
        ? from?.max ?? source.inputLimit
        : source.inputLimit;
    final supported = from != null && to != null;
    final inRange = clicks >= minimum && clicks <= maximum;
    return [
      SegmentedButton<bool>(
        showSelectedIcon: false,
        segments: const [
          ButtonSegment(value: false, label: Text('Mechanical')),
          ButtonSegment(value: true, label: Text('Particle size')),
        ],
        selected: {particles},
        onSelectionChanged: (value) => setState(() => particles = value.single),
      ),
      if (particles) ...[
        Text(
          'Match estimated median particle size (D50) across ${particleProfiles.length} supported grinders.',
        ),
        if (!supported)
          BrewSurface(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                Text(
                  'No particle data for ${[if (from == null) source.label, if (to == null) target.label].join(' or ')}.',
                ),
                TextButton(
                  onPressed: () => setState(() {
                    source = model('c40');
                    target = model('kUltra');
                    clicks = 26;
                  }),
                  child: const Text('Try C40 → K-Ultra'),
                ),
              ],
            ),
          ),
      ],
      picker('From', source, (g) {
        source = g;
        final profile = particles ? particleProfiles[g] : null;
        clicks = clicks.clamp(profile?.min ?? 2, profile?.max ?? g.inputLimit);
      }),
      if (particles && from != null && !inRange)
        OutlinedButton(
          onPressed: () =>
              setState(() => clicks = clicks.clamp(minimum, maximum)),
          child: Text(
            '$clicks clicks outside $minimum–$maximum. Use ${clicks.clamp(minimum, maximum)} clicks',
          ),
        )
      else if (!particles || from != null) ...[
        if (source.dial case final dial?)
          DialControl(
            dial: dial,
            minimum: minimum,
            limit: maximum,
            clicks: clicks,
            onChanged: (v) => setState(() => clicks = v),
          )
        else
          adjust(
            '${source.unit}s',
            clicks,
            minimum,
            maximum,
            (v) => clicks = v,
          ),
        Slider(
          min: minimum.toDouble(),
          divisions: maximum - minimum,
          max: maximum.toDouble(),
          value: clicks.toDouble(),
          onChanged: (v) => setState(() => clicks = v.round()),
        ),
      ],
      picker('To', target, (g) => target = g),
      if (result != null) ...[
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
      ] else if (size != null && to != null)
        panel(
          'Outside target range',
          '${target.label} covers about ${to.microns(to.min)!.round()}–${to.microns(to.max)!.round()} μm. Adjust the input or choose another grinder.',
        ),
      if (!particles)
        const Text(
          'Count from calibrated zero. Use whole divisions for Kinu. '
          'This estimates burr movement. Different burrs can produce different grind sizes at the same setting.',
        )
      else if (supported) ...[
        if (size != null)
          Text(
            'Estimated median · ${size.round()} μm',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        Text(
          from.indirect || to.indirect
              ? 'Indirect estimate. A C40 sieve comparison links these settings to K-Ultra measurements. Bean and calibration differences can shift the result.'
              : 'Based on published particle measurements. Settings between tests are interpolated. Beans and calibration affect the result.',
        ),
        ExpansionTile(
          title: const Text('Data & sources'),
          children: [
            for (final g in {source, target})
              Text(
                '${g.label} · ${particleProfiles[g]!.min}–${particleProfiles[g]!.max} clicks',
              ),
            for (final g in {
              source,
              target,
              if (from.indirect || to.indirect) model('kUltra'),
            })
              if (!particleProfiles[g]!.indirect)
                SourceLink(particleProfiles[g]!.url, label: g.label),
            if (from.indirect || to.indirect)
              SourceLink(
                particleProfiles[model('c40')]!.url,
                label: 'C40 sieve test',
              ),
            if (source == model('redClix') || target == model('redClix'))
              SourceLink(model('redClix').sourceUrl, label: 'Red Clix ratio'),
          ],
        ),
      ],
    ];
  }

  Map<String, List<Recipe>> get byBrewer => catalog.byBrewer;

  @override
  void didUpdateWidget(Home oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (identical(oldWidget.catalog, catalog)) return;

    // The new snapshot has new object identities, including profile map keys.
    final selected = catalog.recipes
        .where((r) => r.id == recipe.id)
        .firstOrNull;
    recipe = selected ?? catalog.recipes.first;
    grams = selected == null ? recipe.dose : grams.clamp(8, recipe.maxDose);
    grinder = catalog.grinders[grinder.name] ?? model('q2');
    source = catalog.grinders[source.name] ?? model('q2');
    target = catalog.grinders[target.name] ?? model('xPro');
    clicks = clicks.clamp(2, source.inputLimit);
  }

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
      adjuster: adjust('g coffee', grams, 8, recipe.maxDose, (v) => grams = v),
    ),
    picker('Grinder', grinder, (g) => grinder = g),
    StepPlan(recipe: recipe, grams: grams),
    if (recipe.source != null)
      ExpansionTile(
        key: ValueKey(recipe.id),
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
        hintText: 'Search ${grinders.length} grinders',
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
    if (!grinders.any(matchesFilter))
      const Text('No grinders found. Try another name.'),
    for (final g in grinders.where(matchesFilter))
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
                    if (g.dial != null && g.label.startsWith('1Zpresso '))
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
