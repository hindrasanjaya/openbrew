import 'package:material_ui/material_ui.dart';

import 'brew.dart';

class DialControl extends StatelessWidget {
  const DialControl({
    super.key,
    required this.dial,
    required this.limit,
    this.minimum = 2,
    required this.clicks,
    required this.onChanged,
  });

  final Dial dial;
  final int minimum, limit, clicks;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final (turns, number, extra) = dial.parts(clicks);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    Widget stepper(String label, int value, int jump) => Expanded(
      child: Column(
        children: [
          Text(label, style: theme.textTheme.labelLarge),
          IconButton(
            tooltip: 'Increase $label',
            onPressed: clicks + jump > limit
                ? null
                : () => onChanged(clicks + jump),
            icon: const Icon(Icons.keyboard_arrow_up_rounded),
          ),
          Text(
            '$value',
            style: theme.textTheme.headlineMedium?.copyWith(
              color: colors.primary,
            ),
          ),
          IconButton(
            tooltip: 'Decrease $label',
            onPressed: clicks - jump < minimum
                ? null
                : () => onChanged(clicks - jump),
            icon: const Icon(Icons.keyboard_arrow_down_rounded),
          ),
        ],
      ),
    );

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        children: [
          Row(
            children: [
              stepper('Turns', turns, dial.perTurn),
              stepper('Number', number, dial.perNumber),
              stepper('Clicks', extra, 1),
            ],
          ),
          Text(
            '$clicks total clicks  ·  ${dial.perNumber} per number',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
