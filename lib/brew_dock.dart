import 'package:material_ui/material_ui.dart';

import 'palette.dart';

class BrewDock extends StatelessWidget {
  const BrewDock({super.key, required this.index, required this.onSelect});
  final int index;
  final ValueChanged<int> onSelect;

  static const tabs = [
    (Icons.menu_book_rounded, 'Recipes'),
    (Icons.swap_horiz_rounded, 'Convert'),
    (Icons.star_outline_rounded, 'Grinders'),
  ];

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    minimum: const EdgeInsets.fromLTRB(16, 6, 16, 10),
    child: Align(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Material(
          color: Theme.of(context).brightness == Brightness.dark
              ? const Color(0xff25272d)
              : midnight,
          borderRadius: BorderRadius.circular(24),
          clipBehavior: Clip.antiAlias,
          child: Row(
            children: [
              for (final (i, tab) in tabs.indexed)
                Expanded(
                  child: Semantics(
                    selected: index == i,
                    button: true,
                    child: InkWell(
                      onTap: () => onSelect(i),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              tab.$1,
                              color: index == i
                                  ? periwinkle
                                  : const Color(0xffb9bcc6),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              tab.$2,
                              style: TextStyle(
                                color: index == i
                                    ? Colors.white
                                    : const Color(0xffb9bcc6),
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}
