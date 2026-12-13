import 'package:flutter/material.dart';
import 'package:planmyweekend/core/constants/app_constants.dart';

class CategoryChipBar extends StatelessWidget {
  final String selected; // 'All' or a category
  final ValueChanged<String> onSelected;

  const CategoryChipBar({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final items = ['All', ...AppConstants.categories];
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) => ChoiceChip(
          label: Text(items[i]),
          selected: items[i] == selected,
          onSelected: (_) => onSelected(items[i]),
        ),
      ),
    );
  }
}
