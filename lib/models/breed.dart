/// Model satu ras kucing dari endpoint GET /v1/breeds TheCatAPI.
class Breed {
  final String id;
  final String name;
  final String origin;
  final String temperament;
  final String description;
  final String history;
  final String breedGroup;
  final String altNames;
  final String lifeSpan; // contoh: "14-17" (tahun)
  final String weightMetric; // contoh: "3.6-5.4" (kg)
  final String heightMetric; // contoh: "25-30" (cm)
  final String? imageUrl;

  const Breed({
    required this.id,
    required this.name,
    required this.origin,
    required this.temperament,
    required this.description,
    required this.history,
    required this.breedGroup,
    required this.altNames,
    required this.lifeSpan,
    required this.weightMetric,
    required this.heightMetric,
    this.imageUrl,
  });

  factory Breed.fromJson(Map<String, dynamic> json) {
    // Gambar: pakai image.url jika ada. Jika tidak, susun URL dari
    // reference_image_id. Tidak semua ras punya gambar, jadi boleh null.
    String? imageUrl;
    final image = json['image'];
    if (image is Map<String, dynamic> && image['url'] is String) {
      imageUrl = image['url'] as String;
    } else if (json['reference_image_id'] is String) {
      imageUrl =
          'https://cdn2.thecatapi.com/images/${json['reference_image_id']}.jpg';
    }

    return Breed(
      id: json['id'] as String,
      name: json['name'] as String? ?? 'Tanpa nama',
      origin: json['origin'] as String? ?? '-',
      temperament: json['temperament'] as String? ?? '-',
      description: json['description'] as String? ?? '',
      history: json['history'] as String? ?? '',
      breedGroup: json['breed_group'] as String? ?? '-',
      altNames: json['alt_names'] as String? ?? '-',
      lifeSpan: json['life_span'] as String? ?? '-',
      weightMetric: _metric(json['weight']),
      heightMetric: _metric(json['height']),
      imageUrl: imageUrl,
    );
  }

  /// Bentuknya sengaja sama dengan JSON API, sehingga hasilnya bisa dibaca
  /// kembali oleh fromJson. Dipakai untuk menyimpan favorit ke SQLite.
  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'origin': origin,
        'temperament': temperament,
        'description': description,
        'history': history,
        'breed_group': breedGroup,
        'alt_names': altNames,
        'life_span': lifeSpan,
        'weight': {'metric': weightMetric},
        'height': {'metric': heightMetric},
        if (imageUrl != null) 'image': {'url': imageUrl},
      };

  // weight dan height berbentuk {"imperial": "...", "metric": "..."}.
  static String _metric(dynamic value) {
    if (value is Map<String, dynamic>) {
      return value['metric'] as String? ?? '-';
    }
    return '-';
  }
}