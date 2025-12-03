class AnimeResponse {

  int? id;
  String? name;
  String? image;
  int? value;
  List<String>? category;
  String? description;
  String? status;


  AnimeResponse({
    this.id,
    this.name,
    this.image,
    this.value,
    this.category,
    this.description,
    this.status,
  });

  factory AnimeResponse.fromJson(Map<String, dynamic> json) {
    return AnimeResponse(
      id: json['id'] is int ? json['id'] : (json['id'] as double?)?.toInt(),
      name: json['name'],
      image: json['image'],
      value: json['value'] is int ? json['value'] : (json['value'] as double?)?.toInt(),
      category: List<String>.from(json['category'] ?? []),
      description: json['description'],
      status: json['status'],
    );
  }
}