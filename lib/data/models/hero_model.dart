class HeroModel {
  final int id;
  final String? name;
  final Map<String, dynamic>? powerstats;
  final Map<String, dynamic>? images;
  final Map<String, dynamic>? appearance; // NOVO: aparência tipada

  HeroModel({
    required this.id,
    this.name,
    this.powerstats,
    this.images,
    this.appearance, // NOVO
  });

  factory HeroModel.fromJson(Map<String, dynamic> json) {
    return HeroModel(
      id: int.tryParse(json['id'].toString()) ?? 0,
      name: json['name'] ?? 'Desconhecido',
      powerstats: json['powerstats'] != null
          ? Map<String, dynamic>.from(json['powerstats'])
          : {},
      images: json['images'] != null
          ? Map<String, dynamic>.from(json['images'])
          : {},
      appearance: json['appearance'] != null // NOVO
          ? Map<String, dynamic>.from(json['appearance'])
          : {},
    );
  }
}

