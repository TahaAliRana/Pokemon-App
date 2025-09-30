class PokemonDetail {
  final int id;
  final String name;
  final String imageUrl;
  final String? type; // Single string for now (or change to List<String>? types)
  final String? height; // e.g., "0.7" from API
  final String? weight; // e.g., "6.9" from API
  final List<String>? abilities; // New: e.g., ["overgrow", "chlorophyll"]
  final List<Stat>? stats; // New: e.g., [Stat(name: "hp", baseStat: 45), ...]

  PokemonDetail({
    required this.id,
    required this.name,
    required this.imageUrl,
    this.type,
    this.height,
    this.weight,
    this.abilities,
    this.stats,
  });

  factory PokemonDetail.fromJson(Map<String, dynamic> json) {
    // Your existing parsing...
    List<String> abilities = (json['abilities'] as List<dynamic>?)
        ?.map((a) => a['ability']['name'] as String)
        .toList() ?? [];

    List<Stat> stats = (json['stats'] as List<dynamic>?)
        ?.map((s) => Stat(
              name: s['stat']['name'] as String,
              baseStat: s['base_stat'] as int,
            ))
        .toList() ?? [];

    return PokemonDetail(
      id: json['id'] as int,
      name: json['name'] as String,
      imageUrl: json['sprites']['front_default'] as String? ?? '',
      type: json['types']?[0]?['type']?['name'] as String?,
      height: json['height']?.toString(),
      weight: json['weight']?.toString(),
      abilities: abilities,
      stats: stats,
    );
  }
}

class Stat {
  final String name;
  final int baseStat;

  Stat({required this.name, required this.baseStat});
}