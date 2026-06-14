import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/filter_model.dart';
import '../../models/genre_model.dart';
import '../../providers/filter_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/genre_chip.dart';

class FilterSheet extends ConsumerStatefulWidget {
  const FilterSheet({super.key});

  @override
  ConsumerState<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends ConsumerState<FilterSheet> {
  late FilterModel _tempFilter;

  @override
  void initState() {
    super.initState();
    _tempFilter = ref.read(filterProvider);
  }

  void _apply() {
    ref.read(filterProvider.notifier).state = _tempFilter;
    Navigator.pop(context);
  }

  void _reset() => setState(() => _tempFilter = const FilterModel());

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.85, maxChildSize: 0.95, minChildSize: 0.5, expand: false,
      builder: (_, scrollController) => Column(children: [
        Container(margin: const EdgeInsets.only(top: 12), width: 40, height: 4,
            decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2))),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('Filters', style: AppTextStyles.headlineSmall),
            TextButton(onPressed: _reset, child: const Text('Clear All')),
          ]),
        ),
        const Divider(color: AppColors.border, height: 1),
        Expanded(
          child: ListView(controller: scrollController, padding: const EdgeInsets.all(20), children: [
            _FilterSection(title: 'Sort By', child: Wrap(spacing: 8, runSpacing: 8,
                children: SortBy.values.map((s) => GenreChip(label: _sortLabel(s),
                    isSelected: _tempFilter.sortBy == s,
                    onTap: () => setState(() => _tempFilter = _tempFilter.copyWith(sortBy: s)))).toList())),
            const SizedBox(height: 20),
            _FilterSection(title: 'Genre', child: Wrap(spacing: 8, runSpacing: 8,
                children: GenreModel.movieGenres.map((g) {
                  final isSelected = _tempFilter.selectedGenres.contains(g.id);
                  return GenreChip(label: g.name, isSelected: isSelected, onTap: () {
                    final genres = List<int>.from(_tempFilter.selectedGenres);
                    isSelected ? genres.remove(g.id) : genres.add(g.id);
                    setState(() => _tempFilter = _tempFilter.copyWith(selectedGenres: genres));
                  });
                }).toList())),
            const SizedBox(height: 20),
            _FilterSection(title: 'Release Year', child: Row(children: [
              Expanded(child: _YearDropdown(hint: 'From', value: _tempFilter.yearFrom,
                  onChanged: (y) => setState(() => _tempFilter = _tempFilter.copyWith(yearFrom: y)))),
              const Padding(padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Text('—', style: TextStyle(color: AppColors.textMuted))),
              Expanded(child: _YearDropdown(hint: 'To', value: _tempFilter.yearTo,
                  onChanged: (y) => setState(() => _tempFilter = _tempFilter.copyWith(yearTo: y)))),
            ])),
            const SizedBox(height: 20),
            _FilterSection(title: 'Minimum Rating', child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Icon(Icons.star_rounded, color: AppColors.rating, size: 18),
                const SizedBox(width: 6),
                Text(_tempFilter.minRating != null
                    ? '${_tempFilter.minRating!.toStringAsFixed(1)}+ stars' : 'All',
                    style: AppTextStyles.titleSmall),
              ]),
              Slider(value: _tempFilter.minRating ?? 0, min: 0, max: 9, divisions: 9,
                  activeColor: AppColors.primaryLight, inactiveColor: AppColors.border,
                  onChanged: (v) => setState(() => _tempFilter = _tempFilter.copyWith(minRating: v == 0 ? null : v))),
            ])),
            const SizedBox(height: 20),
            _FilterSection(title: 'Language', child: Wrap(spacing: 8, runSpacing: 8,
                children: _languages.entries.map((e) => GenreChip(label: e.value,
                    isSelected: _tempFilter.language == e.key,
                    onTap: () => setState(() => _tempFilter = _tempFilter.copyWith(
                        language: _tempFilter.language == e.key ? null : e.key)))).toList())),
            const SizedBox(height: 32),
          ]),
        ),
        Padding(
            padding: EdgeInsets.fromLTRB(20, 8, 20, MediaQuery.of(context).padding.bottom + 16),
            child: SizedBox(width: double.infinity,
                child: ElevatedButton(onPressed: _apply, child: const Text('Show Results')))),
      ]),
    );
  }

  String _sortLabel(SortBy s) {
    switch (s) {
      case SortBy.popularity: return 'Most Popular';
      case SortBy.rating: return 'Highest Rated';
      case SortBy.newest: return 'Newest';
      case SortBy.oldest: return 'Oldest';
    }
  }

  static const _languages = {
    'ar': 'Arabic', 'en': 'English', 'tr': 'Turkish',
    'ko': 'Korean', 'ja': 'Japanese', 'fr': 'French', 'hi': 'Hindi',
  };
}

class _FilterSection extends StatelessWidget {
  final String title;
  final Widget child;
  const _FilterSection({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title.toUpperCase(), style: AppTextStyles.labelSmall.copyWith(color: AppColors.textMuted, letterSpacing: 1)),
      const SizedBox(height: 10),
      child,
    ]);
  }
}

class _YearDropdown extends StatelessWidget {
  final String hint;
  final int? value;
  final ValueChanged<int?> onChanged;
  const _YearDropdown({required this.hint, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final years = List.generate(35, (i) => DateTime.now().year - i);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(color: AppColors.bgSurface, borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border)),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<int>(value: value, hint: Text(hint, style: AppTextStyles.labelMedium),
            isExpanded: true, dropdownColor: AppColors.bgSurface,
            style: AppTextStyles.bodySmall.copyWith(color: AppColors.textPrimary),
            icon: const Icon(Icons.expand_more_rounded, color: AppColors.textMuted, size: 18),
            items: [
              DropdownMenuItem<int>(value: null, child: Text(hint, style: AppTextStyles.labelMedium)),
              ...years.map((y) => DropdownMenuItem(value: y, child: Text('$y'))),
            ],
            onChanged: onChanged),
      ),
    );
  }
}