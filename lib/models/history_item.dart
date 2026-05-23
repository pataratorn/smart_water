class HistoryItem {
  final String imageUrl;
  final DateTime createdAt;
  final int total;
  final int pet;
  final int pp;

  HistoryItem({
    required this.imageUrl,
    required this.createdAt,
    required this.total,
    required this.pet,
    required this.pp,
  });

  Map<String, dynamic> toJson() => {
        'imageUrl': imageUrl,
        'createdAt': createdAt.toIso8601String(),
        'total': total,
        'pet': pet,
        'pp': pp,
      };

  factory HistoryItem.fromJson(Map<String, dynamic> json) {
    return HistoryItem(
      imageUrl: json['imageUrl'],
      createdAt: DateTime.parse(json['createdAt']),
      total: json['total'],
      pet: json['pet'],
      pp: json['pp'],
    );
  }
}
