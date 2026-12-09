import 'package:flutter/material.dart';
import '../data/store_sections.dart';

class SectionsBar extends StatelessWidget {
  final String selectedSectionId;
  final List<String> subCategories;
  final String selectedSubCategory;
  final ValueChanged<String> onSectionSelected;
  final ValueChanged<String> onSubCategorySelected;

  const SectionsBar({
    super.key,
    required this.selectedSectionId,
    required this.subCategories,
    required this.selectedSubCategory,
    required this.onSectionSelected,
    required this.onSubCategorySelected,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 10, 16, 6),
          child: Row(
            children: [
              Icon(Icons.category_rounded, size: 18, color: Colors.teal),
              SizedBox(width: 6),
              Text('أقسام المغازة', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
        SizedBox(
          height: 86,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: storeSections.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final section = storeSections[index];
              final isSelected = selectedSectionId == section.id;
              return GestureDetector(
                onTap: () => onSectionSelected(section.id),
                child: Container(
                  width: 88,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isSelected ? section.color : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected ? section.color : Colors.grey.shade300,
                      width: 1.5,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(section.icon, size: 26, color: isSelected ? Colors.white : section.color),
                      const SizedBox(height: 6),
                      Text(
                        section.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: isSelected ? Colors.white : Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        if (subCategories.length > 1)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: subCategories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final sub = subCategories[index];
                  return FilterChip(
                    label: Text(sub, style: const TextStyle(fontSize: 12)),
                    selected: selectedSubCategory == sub,
                    selectedColor: Colors.teal.shade100,
                    onSelected: (_) => onSubCategorySelected(sub),
                  );
                },
              ),
            ),
          ),
      ],
    );
  }
}
