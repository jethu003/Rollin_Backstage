class Show {
  String id;
  String date;
  String time;
  String posterUrl;
  List<Tier> tiers;

  Show({
    required this.id,
    required this.date,
    required this.time,
    required this.posterUrl,
    required this.tiers,
  });

  factory Show.fromMap(String id, Map<String, dynamic> map) {
    return Show(
      id: id,
      date: map['date'] ?? '',
      time: map['time'] ?? '',
      posterUrl: map['posterUrl'] ?? '',
      tiers: (map['tiers'] as List<dynamic>? ?? [])
          .map((e) => Tier.fromMap(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'date': date,
      'time': time,
      'posterUrl': posterUrl,
      'tiers': tiers.map((e) => e.toMap()).toList(),
    };
  }
}

class Tier {
  String tierName;
  int rows;
  int cols;
  double price;

  Tier({
    required this.tierName,
    required this.rows,
    required this.cols,
    required this.price,
  });

  factory Tier.fromMap(Map<String, dynamic> map) {
    return Tier(
      tierName: map['tierName'] ?? '',
      rows: map['rows'] ?? 0,
      cols: map['cols'] ?? 0,
      price: (map['price'] as num?)?.toDouble() ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'tierName': tierName,
      'rows': rows,
      'cols': cols,
      'price': price,
    };
  }
}
