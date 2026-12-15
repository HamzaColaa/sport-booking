// Fajl: lib/services/rezervacija_service.dart

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:sport_booking/models/rezervacija_model.dart';

class RezervacijaService {
  RezervacijaService({http.Client? client, String? baseUrl})
      : _client = client ?? http.Client(),
        _baseUrl = baseUrl ??
            const String.fromEnvironment(
              'API_BASE_URL',
              defaultValue: '',
            );

  final http.Client _client;
  final String _baseUrl;

  String get baseUrl {
    if (_baseUrl.isNotEmpty) {
      return _baseUrl;
    }
    return kIsWeb ? 'http://localhost:5000' : 'http://10.0.2.2:5000';
  }

  static final List<RezervacijaModel> fallbackRezervacije = [
    RezervacijaModel(
      id: 'oOAlv2d6arY',
      korisnikEmail: 'hamza.colaa@gmail.com',
      terenNaziv: 'Premium Arena Skenderija',
      sport: 'Košarka',
      datum: DateTime(2027, 11, 20),
      vrijeme: '12:00 - 13:00',
      ukupnoPlatiti: 35,
    ),
    RezervacijaModel(
      id: 'PX4UpkWGHHY',
      korisnikEmail: 'hamza.colaa@gmail.com',
      terenNaziv: 'Zlatni Teren Otoka',
      sport: 'Fudbal',
      datum: DateTime(2026, 5, 25),
      vrijeme: '20:00 - 21:00',
      ukupnoPlatiti: 40,
      status: 'Završena',
    ),
  ];

  Future<List<RezervacijaModel>> getRezervacije({
    String? korisnikEmail,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl/rezervacije').replace(
        queryParameters: {
          if (korisnikEmail != null && korisnikEmail.isNotEmpty)
            'korisnikEmail': korisnikEmail,
        },
      );
      final response = await _client.get(uri);
      if (response.statusCode != 200) {
        return _applyUserFilter(fallbackRezervacije, korisnikEmail);
      }
      final decoded = jsonDecode(response.body);
      if (decoded is! List) {
        return _applyUserFilter(fallbackRezervacije, korisnikEmail);
      }
      final rezervacije = decoded
          .whereType<Map>()
          .map(
            (item) => RezervacijaModel.fromJson(
              item.map((key, value) => MapEntry(key.toString(), value)),
            ),
          )
          .toList();
      return _applyUserFilter(rezervacije, korisnikEmail);
    } catch (_) {
      return _applyUserFilter(fallbackRezervacije, korisnikEmail);
    }
  }

  Future<RezervacijaModel> createRezervacija(
    RezervacijaModel rezervacija,
  ) async {
    final conflict = await _findConflict(rezervacija);
    if (conflict) {
      throw Exception('Odabrani termin je već rezervisan.');
    }

    final response = await _client.post(
      Uri.parse('$baseUrl/rezervacije'),
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode(rezervacija.toJson()..remove('id')),
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Rezervacija nije uspješna.');
    }
    final decoded = jsonDecode(response.body);
    if (decoded is Map) {
      return RezervacijaModel.fromJson(
        decoded.map((key, value) => MapEntry(key.toString(), value)),
      );
    }
    return rezervacija;
  }

  Future<RezervacijaModel> updateRezervacija(
    RezervacijaModel rezervacija,
  ) async {
    final response = await _client.put(
      Uri.parse('$baseUrl/rezervacije/${rezervacija.id}'),
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode(rezervacija.toJson()),
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Rezervacija nije moguće ažurirati.');
    }
    final decoded = jsonDecode(response.body);
    if (decoded is Map) {
      return RezervacijaModel.fromJson(
        decoded.map((key, value) => MapEntry(key.toString(), value)),
      );
    }
    return rezervacija;
  }

  Future<void> cancelRezervacija(String id) async {
    final response =
        await _client.delete(Uri.parse('$baseUrl/rezervacije/$id'));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Rezervacija nije moguće otkazati.');
    }
  }

  Future<bool> _findConflict(RezervacijaModel rezervacija) async {
    try {
      final datum =
          '${rezervacija.datum.year}-${rezervacija.datum.month.toString().padLeft(2, '0')}-${rezervacija.datum.day.toString().padLeft(2, '0')}';
      final uri = Uri.parse('$baseUrl/rezervacije').replace(
        queryParameters: {
          'terenNaziv': rezervacija.terenNaziv,
          'datum': datum,
          'vrijeme': rezervacija.vrijeme,
        },
      );
      final response = await _client.get(uri);
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        return decoded is List && decoded.isNotEmpty;
      }
    } catch (_) {}

    final datumKey =
        '${rezervacija.datum.year}-${rezervacija.datum.month.toString().padLeft(2, '0')}-${rezervacija.datum.day.toString().padLeft(2, '0')}';
    return fallbackRezervacije.any((item) {
      final itemDatum =
          '${item.datum.year}-${item.datum.month.toString().padLeft(2, '0')}-${item.datum.day.toString().padLeft(2, '0')}';
      return item.terenNaziv == rezervacija.terenNaziv &&
          itemDatum == datumKey &&
          item.vrijeme == rezervacija.vrijeme;
    });
  }

  List<RezervacijaModel> _applyUserFilter(
    List<RezervacijaModel> rezervacije,
    String? korisnikEmail,
  ) {
    if (korisnikEmail == null || korisnikEmail.isEmpty) {
      return rezervacije;
    }
    return rezervacije
        .where(
          (rezervacija) => rezervacija.korisnikEmail.toLowerCase() ==
              korisnikEmail.toLowerCase(),
        )
        .toList();
  }

  void dispose() {
    _client.close();
  }
}
