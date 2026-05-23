class DetectionItem {
  final String id;
  final String imageUrl;
  final String location;
  final String waterType;
  final DateTime sampleDate;
  final int pet;
  final int pp;
  final int total;

  DetectionItem({
    required this.id,
    required this.imageUrl,
    required this.location,
    required this.waterType,
    required this.sampleDate,
    required this.pet,
    required this.pp,
    required this.total,
  });

  factory DetectionItem.fromJson(Map<String, dynamic> json) {
    return DetectionItem(
      id: json['id'],
      imageUrl: json['image_url'],
      location: json['location'],
      waterType: json['water_type'],
      sampleDate: DateTime.parse(json['sample_date']),
      pet: json['pet'] ?? 0,
      pp: json['pp'] ?? 0,
      total: json['total'] ?? 0,
    );
  }
}
