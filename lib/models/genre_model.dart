class GenreModel {
  final int id;
  final String name;
  const GenreModel({required this.id, required this.name});
  factory GenreModel.fromJson(Map<String, dynamic> json) {
    return GenreModel(id: json['id'] ?? 0, name: json['name'] ?? '');
  }
  Map<String, dynamic> toJson() => {'id': id, 'name': name};
  // ── Static Genre Lists ────────────────────────
  static const List<GenreModel> movieGenres = [
    GenreModel(id: 28,    name: 'أكشن'),
    GenreModel(id: 12,    name: 'مغامرة'),
    GenreModel(id: 16,    name: 'أنيمي'),
    GenreModel(id: 35,    name: 'كوميديا'),
    GenreModel(id: 80,    name: 'جريمة'),
    GenreModel(id: 99,    name: 'وثائقي'),
    GenreModel(id: 18,    name: 'دراما'),
    GenreModel(id: 10751, name: 'عائلي'),
    GenreModel(id: 14,    name: 'فانتازيا'),
    GenreModel(id: 36,    name: 'تاريخي'),
    GenreModel(id: 27,    name: 'رعب'),
    GenreModel(id: 10402, name: 'موسيقى'),
    GenreModel(id: 9648,  name: 'غموض'),
    GenreModel(id: 10749, name: 'رومانسي'),
    GenreModel(id: 878,   name: 'خيال علمي'),
    GenreModel(id: 53,    name: 'إثارة'),
    GenreModel(id: 10752, name: 'حرب'),
    GenreModel(id: 37,    name: 'غرب'),
  ];
  static const List<GenreModel> seriesGenres = [
    GenreModel(id: 10759, name: 'أكشن'),
    GenreModel(id: 16,    name: 'أنيمي'),
    GenreModel(id: 35,    name: 'كوميديا'),
    GenreModel(id: 80,    name: 'جريمة'),
    GenreModel(id: 99,    name: 'وثائقي'),
    GenreModel(id: 18,    name: 'دراما'),
    GenreModel(id: 10751, name: 'عائلي'),
    GenreModel(id: 10762, name: 'أطفال'),
    GenreModel(id: 9648,  name: 'غموض'),
    GenreModel(id: 10763, name: 'أخبار'),
    GenreModel(id: 10764, name: 'واقعي'),
    GenreModel(id: 10765, name: 'خيال علمي'),
    GenreModel(id: 10766, name: 'مسلسل'),
    GenreModel(id: 10767, name: 'حوارية'),
    GenreModel(id: 10768, name: 'حرب'),
    GenreModel(id: 37,    name: 'غرب'),
  ];
}