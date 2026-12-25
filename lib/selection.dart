import 'package:material_ui/material_ui.dart';

class SelectionField<T extends Object> extends StatelessWidget {
  const SelectionField({
    super.key,
    required this.label,
    required this.icon,
    required this.current,
    required this.options,
    required this.title,
    required this.detail,
    required this.onChanged,
    this.contextLabel,
    this.hint,
    this.searchNoun,
  });

  final String label;
  final String? contextLabel, searchNoun, hint;
  final IconData icon;
  final T current;
  final List<T> options;
  final String Function(T) title, detail;
  final ValueChanged<T> onChanged;

  Future<void> _open(BuildContext context) async {
    final ordered = [current, ...options.where((item) => item != current)];
    final picked = await showModalBottomSheet<T>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      clipBehavior: Clip.antiAlias,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: FractionallySizedBox(
          heightFactor: .88,
          child: SafeArea(
            top: false,
            child: _ChoiceList<T>(field: this, items: ordered),
          ),
        ),
      ),
    );
    if (context.mounted && picked != null && picked != current) {
      onChanged(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Material(
      color: colors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _open(context),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, color: colors.onSurface, size: 21),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: text.labelMedium),
                    Text(title(current), style: text.titleMedium),
                    if (hint != null)
                      Text(
                        hint!,
                        style: text.bodySmall?.copyWith(
                          color: colors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.unfold_more_rounded,
                color: colors.onSurfaceVariant,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChoiceList<T extends Object> extends StatefulWidget {
  const _ChoiceList({required this.field, required this.items});
  final SelectionField<T> field;
  final List<T> items;

  @override
  State<_ChoiceList<T>> createState() => _ChoiceListState<T>();
}

class _ChoiceListState<T extends Object> extends State<_ChoiceList<T>> {
  final search = TextEditingController();

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final field = widget.field;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final query = search.text.trim().toLowerCase();
    final matches = widget.items
        .where((item) => field.title(item).toLowerCase().contains(query))
        .toList();
    return Column(
      children: [
        const SizedBox(height: 10),
        Container(
          height: 4,
          width: 36,
          decoration: BoxDecoration(
            color: colors.outlineVariant,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 6, 8, 6),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  field.contextLabel ?? 'Choose ${field.label.toLowerCase()}',
                  style: theme.textTheme.titleLarge,
                ),
              ),
              IconButton(
                tooltip: 'Close',
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
          child: TextField(
            controller: search,
            onChanged: (_) => setState(() {}),
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText:
                  'Search ${widget.items.length} ${field.searchNoun ?? field.label.toLowerCase()}s',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              suffixIcon: search.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear search',
                      icon: const Icon(Icons.cancel_outlined),
                      onPressed: () => setState(search.clear),
                    ),
            ),
          ),
        ),
        Expanded(
          child: matches.isEmpty
              ? const Center(child: Text('No matches. Try another name.'))
              : ListView.builder(
                  key: ValueKey(query),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  itemCount: matches.length,
                  itemBuilder: (context, index) {
                    final item = matches[index];
                    final selected = item == field.current;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Material(
                        color: selected
                            ? colors.primaryContainer
                            : colors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(16),
                        clipBehavior: Clip.antiAlias,
                        child: ListTile(
                          tileColor: Colors.transparent,
                          selected: selected,
                          selectedColor: colors.onPrimaryContainer,
                          title: Text(
                            field.title(item),
                            style: theme.textTheme.titleMedium,
                          ),
                          subtitle: Text(field.detail(item)),
                          trailing: selected
                              ? const Icon(Icons.check_circle)
                              : null,
                          onTap: () => Navigator.pop(context, item),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
