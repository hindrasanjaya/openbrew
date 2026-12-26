import 'package:material_ui/material_ui.dart';

import 'brew.dart';
import 'palette.dart';

class RecipeSummary extends StatelessWidget {
  const RecipeSummary({
    super.key,
    required this.recipe,
    required this.grams,
    required this.adjuster,
  });
  final Recipe recipe;
  final int grams;
  final Widget adjuster;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    Widget stat(IconData icon, String value, String label) => Expanded(
      child: Column(
        children: [
          Icon(icon, size: 20, color: colors.primary),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: theme.textTheme.titleMedium?.copyWith(fontSize: 18),
            ),
          ),
          Text(label, style: theme.textTheme.labelMedium),
        ],
      ),
    );
    final line = Container(width: 1, height: 40, color: colors.outlineVariant);
    return BrewSurface(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 18),
      child: Column(
        children: [
          adjuster,
          const Divider(height: 26),
          Row(
            children: [
              stat(
                Icons.water_drop_outlined,
                '${recipe.water(grams)} g',
                'Water',
              ),
              line,
              stat(Icons.balance_outlined, '1:${recipe.ratioLabel}', 'Ratio'),
              line,
              stat(
                Icons.thermostat_rounded,
                '${recipe.temperature}°C',
                'Start temp',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class StepPlan extends StatelessWidget {
  const StepPlan({super.key, required this.recipe, required this.grams});
  final Recipe recipe;
  final int grams;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return BrewSurface(
      padding: const EdgeInsets.all(18),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text('Brew steps', style: theme.textTheme.titleMedium),
              ),
              Icon(Icons.schedule_rounded, size: 17, color: colors.primary),
              const SizedBox(width: 6),
              Text(
                clock(recipe.steps.last.$1),
                style: theme.textTheme.labelLarge,
              ),
            ],
          ),
          const SizedBox(height: 16),
          for (final (i, step) in recipe.steps.indexed)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 52,
                    child: Text(
                      clock(step.$1),
                      style: theme.textTheme.labelLarge,
                    ),
                  ),
                  Column(
                    children: [
                      const SizedBox(height: 5),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: i == 0 ? periwinkle : colors.outlineVariant,
                        ),
                        child: const SizedBox.square(dimension: 9),
                      ),
                      if (i < recipe.steps.length - 1)
                        Expanded(
                          child: Container(
                            width: 1,
                            color: colors.outlineVariant,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        bottom: i == recipe.steps.length - 1 ? 0 : 16,
                      ),
                      child: Text(recipe.instruction(i, grams)),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
