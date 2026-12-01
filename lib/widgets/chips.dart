import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

class ChoiceChipRow extends StatelessWidget {
  final List<String> items;
  final String selected;
  final ValueChanged<String> onSelected;

  const ChoiceChipRow({
    super.key,
    required this.items,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final unselectedColor = Theme.of(context).brightness == Brightness.dark
        ? AppColors.cream
        : AppColors.coffee;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: items.map((item) {
          final isSelected = item == selected;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(item),
              selected: isSelected,
              onSelected: (_) => onSelected(item),
              showCheckmark: false,
              labelStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: isSelected ? Colors.white : unselectedColor,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class CategoryChips extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onSelected;

  const CategoryChips({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChipRow(
      items: const ['All', 'Hot', 'Cold', 'Others'],
      selected: selected,
      onSelected: onSelected,
    );
  }
}

class MoodChips extends StatelessWidget {
  final List<String> moods;
  final String? selected;
  final ValueChanged<String?> onSelected;

  const MoodChips({
    super.key,
    required this.moods,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final unselectedColor = Theme.of(context).brightness == Brightness.dark
        ? AppColors.cream
        : AppColors.coffee;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: const Text('Semua'),
              selected: selected == null,
              onSelected: (_) => onSelected(null),
              showCheckmark: false,
              labelStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: selected == null ? Colors.white : unselectedColor,
                fontWeight:
                    selected == null ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ),
          ...moods.map((mood) {
            final isSelected = mood == selected;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(mood),
                selected: isSelected,
                onSelected: (_) => onSelected(isSelected ? null : mood),
                showCheckmark: false,
                labelStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: isSelected ? Colors.white : unselectedColor,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
