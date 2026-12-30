import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_spacing.dart';

class CategoryChipBar extends StatelessWidget {
  const CategoryChipBar({
    super.key,
    required this.categories,
    required this.selectedCategory,
    required this.onSelected,
    this.includeAll = true,
  });

  final List<String> categories;
  final String? selectedCategory;
  final ValueChanged<String?> onSelected;
  final bool includeAll;

  @override
  Widget build(BuildContext context) {
    final items = <String?>[
      if (includeAll) null,
      ...categories,
    ];

    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.xs),
        itemBuilder: (context, index) {
          final item = items[index];
          final isSelected = item == selectedCategory;
          return FilterChip(
            label: Text(item ?? 'All'),
            selected: isSelected,
            onSelected: (_) => onSelected(isSelected && item != null ? null : item),
            showCheckmark: false,
          );
        },
      ),
    );
  }
}
