class Store {
  final String id;
  final String name;
  final String logo;
  final String accent;
  final String sourceUrl;
  final String snapshotDate;
  final List<String> categories;

  const Store({required this.id, required this.name, required this.logo, required this.accent, required this.sourceUrl, required this.snapshotDate, required this.categories});

  factory Store.fromJson(Map<String, dynamic> json) => Store(
        id: json['id'] as String,
        name: json['name'] as String,
        logo: json['logo'] as String? ?? '',
        accent: json['accent'] as String? ?? '#2F80ED',
        sourceUrl: json['sourceUrl'] as String? ?? '',
        snapshotDate: json['snapshotDate'] as String? ?? '',
        categories: (json['categories'] as List<dynamic>? ?? const []).map((e) => e as String).toList(),
      );
}
