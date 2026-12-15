// Fajl: lib/models/rezervacija_model.dart

class RezervacijaModel {
  const RezervacijaModel({
    required this.id,
    required this.korisnikEmail,
    required this.terenNaziv,
    required this.sport,
    required this.datum,
    required this.vrijeme,
    required this.ukupnoPlatiti,
    this.status = 'Aktivna',
  });

  final String id;
  final String korisnikEmail;
  final String terenNaziv;
  final String sport;
  final DateTime datum;
  final String vrijeme;
  final double ukupnoPlatiti;
  final String status;

  factory RezervacijaModel.fromJson(Map<String, dynamic> json) {
    return RezervacijaModel(
      id: json['id']?.toString() ?? '',
      korisnikEmail: json['korisnikEmail']?.toString() ?? '',
      terenNaziv: json['terenNaziv']?.toString() ?? '',
      sport: json['sport']?.toString() ?? '',
      datum: DateTime.tryParse(json['datum']?.toString() ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      vrijeme: json['vrijeme']?.toString() ?? '',
      ukupnoPlatiti: _readTotal(json['ukupnoPlatiti']),
      status: json['status']?.toString() ?? 'Aktivna',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'korisnikEmail': korisnikEmail,
      'terenNaziv': terenNaziv,
      'sport': sport,
      'datum':
          '${datum.year}-${datum.month.toString().padLeft(2, '0')}-${datum.day.toString().padLeft(2, '0')}',
      'vrijeme': vrijeme,
      'ukupnoPlatiti': '$ukupnoPlatiti KM',
      'status': status,
    };
  }

  RezervacijaModel copyWith({
    String? id,
    String? korisnikEmail,
    String? terenNaziv,
    String? sport,
    DateTime? datum,
    String? vrijeme,
    double? ukupnoPlatiti,
    String? status,
  }) {
    return RezervacijaModel(
      id: id ?? this.id,
      korisnikEmail: korisnikEmail ?? this.korisnikEmail,
      terenNaziv: terenNaziv ?? this.terenNaziv,
      sport: sport ?? this.sport,
      datum: datum ?? this.datum,
      vrijeme: vrijeme ?? this.vrijeme,
      ukupnoPlatiti: ukupnoPlatiti ?? this.ukupnoPlatiti,
      status: status ?? this.status,
    );
  }

  static double _readTotal(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }
    final text = value?.toString() ?? '';
    final match = RegExp(r'\d+(?:[.,]\d+)?').firstMatch(text);
    if (match == null) {
      return 0;
    }
    return double.tryParse(match.group(0)!.replaceAll(',', '.')) ?? 0;
  }
}
