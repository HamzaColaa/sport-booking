// Fajl: lib/models/teren_model.dart

class TerenModel {
  const TerenModel({
    required this.id,
    required this.naziv,
    required this.sport,
    required this.cijena,
    required this.lokacija,
    required this.slika,
    this.opis,
    this.podloga,
    this.parking = false,
    this.svlacionice = false,
    this.rasvjeta = false,
  });

  final String id;
  final String naziv;
  final String sport;
  final double cijena;
  final String lokacija;
  final String slika;
  final String? opis;
  final String? podloga;
  final bool parking;
  final bool svlacionice;
  final bool rasvjeta;

  factory TerenModel.fromJson(Map<String, dynamic> json) {
    return TerenModel(
      id: json['id']?.toString() ?? '',
      naziv: json['naziv']?.toString() ?? '',
      sport: json['sport']?.toString() ?? '',
      cijena: _readDouble(json['cijena']),
      lokacija: json['lokacija']?.toString() ?? '',
      slika: json['slika']?.toString() ?? '',
      opis: json['opis']?.toString(),
      podloga: json['podloga']?.toString(),
      parking: json['parking'] == true,
      svlacionice: json['svlacionice'] == true,
      rasvjeta: json['rasvjeta'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'naziv': naziv,
      'sport': sport,
      'cijena': cijena,
      'lokacija': lokacija,
      'slika': slika,
      'opis': opis,
      'podloga': podloga,
      'parking': parking,
      'svlacionice': svlacionice,
      'rasvjeta': rasvjeta,
    };
  }

  TerenModel copyWith({
    String? id,
    String? naziv,
    String? sport,
    double? cijena,
    String? lokacija,
    String? slika,
    String? opis,
    String? podloga,
    bool? parking,
    bool? svlacionice,
    bool? rasvjeta,
  }) {
    return TerenModel(
      id: id ?? this.id,
      naziv: naziv ?? this.naziv,
      sport: sport ?? this.sport,
      cijena: cijena ?? this.cijena,
      lokacija: lokacija ?? this.lokacija,
      slika: slika ?? this.slika,
      opis: opis ?? this.opis,
      podloga: podloga ?? this.podloga,
      parking: parking ?? this.parking,
      svlacionice: svlacionice ?? this.svlacionice,
      rasvjeta: rasvjeta ?? this.rasvjeta,
    );
  }

  static double _readDouble(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }
}
