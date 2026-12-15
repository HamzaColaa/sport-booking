// Fajl: lib/services/teren_service.dart

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:sport_booking/models/teren_model.dart';

class TerenService {
  TerenService({http.Client? client, String? baseUrl})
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

  static const List<TerenModel> fallbackTereni = [
    TerenModel(
      id: '1',
      naziv: 'Zlatni Teren Otoka',
      sport: 'Fudbal',
      cijena: 40,
      lokacija: 'Sarajevo - Otoka',
      slika: '/images/teren1.jpg',
      podloga: 'Prirodna trava',
      parking: true,
      svlacionice: true,
      rasvjeta: true,
    ),
    TerenModel(
      id: '2',
      naziv: 'Premium Arena Skenderija',
      sport: 'Košarka',
      cijena: 35,
      lokacija: 'Sarajevo - Centar',
      slika: '/images/teren2.jpg',
      podloga: 'Tartan',
      parking: true,
      svlacionice: true,
      rasvjeta: true,
    ),
    TerenModel(
      id: '3',
      naziv: 'Olimpijski Zemljani Teren',
      sport: 'Tenis',
      cijena: 25,
      lokacija: 'Sarajevo - Koševo',
      slika: '/images/teren3.jpg',
      podloga: 'Šljaka',
      parking: true,
      rasvjeta: true,
    ),
    TerenModel(
      id: '4',
      naziv: 'Sportski Centar Ilidža',
      sport: 'Fudbal',
      cijena: 50,
      lokacija: 'Sarajevo - Ilidža',
      slika: '/images/teren4.jpg',
      podloga: 'Umjetna trava',
      parking: true,
      svlacionice: true,
      rasvjeta: true,
    ),
    TerenModel(
      id: '5',
      naziv: 'Vistafon Park',
      sport: 'Košarka',
      cijena: 30,
      lokacija: 'Sarajevo - Otoka',
      slika: '/images/teren5.jpg',
      podloga: 'Beton',
      parking: true,
      svlacionice: true,
    ),
  ];

  Future<List<TerenModel>> getTereni({
    String? sport,
    String? lokacija,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl/tereni').replace(
        queryParameters: {
          if (sport != null && sport.isNotEmpty && sport != 'Svi')
            'sport': sport,
          if (lokacija != null && lokacija.trim().isNotEmpty)
            'lokacija_like': lokacija.trim(),
        },
      );
      final response = await _client.get(uri);
      if (response.statusCode != 200) {
        return _applyFilters(fallbackTereni, sport: sport, lokacija: lokacija);
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! List) {
        return _applyFilters(fallbackTereni, sport: sport, lokacija: lokacija);
      }

      final tereni = decoded
          .whereType<Map>()
          .map(
            (item) => TerenModel.fromJson(
              item.map((key, value) => MapEntry(key.toString(), value)),
            ),
          )
          .toList();
      return _applyFilters(tereni, sport: sport, lokacija: lokacija);
    } catch (_) {
      return _applyFilters(fallbackTereni, sport: sport, lokacija: lokacija);
    }
  }

  Future<TerenModel?> getTerenById(String id) async {
    try {
      final response = await _client.get(Uri.parse('$baseUrl/tereni/$id'));
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map) {
          return TerenModel.fromJson(
            decoded.map((key, value) => MapEntry(key.toString(), value)),
          );
        }
      }
    } catch (_) {}

    for (final teren in fallbackTereni) {
      if (teren.id == id) {
        return teren;
      }
    }
    return null;
  }

  Future<TerenModel> createTeren(TerenModel teren) async {
    final response = await _client.post(
      Uri.parse('$baseUrl/tereni'),
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode(teren.toJson()..remove('id')),
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Teren nije moguće kreirati.');
    }
    final decoded = jsonDecode(response.body);
    if (decoded is Map) {
      return TerenModel.fromJson(
        decoded.map((key, value) => MapEntry(key.toString(), value)),
      );
    }
    return teren;
  }

  Future<TerenModel> updateTeren(TerenModel teren) async {
    final response = await _client.put(
      Uri.parse('$baseUrl/tereni/${teren.id}'),
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode(teren.toJson()),
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Teren nije moguće ažurirati.');
    }
    final decoded = jsonDecode(response.body);
    if (decoded is Map) {
      return TerenModel.fromJson(
        decoded.map((key, value) => MapEntry(key.toString(), value)),
      );
    }
    return teren;
  }

  Future<void> deleteTeren(String id) async {
    final response = await _client.delete(Uri.parse('$baseUrl/tereni/$id'));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Teren nije moguće obrisati.');
    }
  }

  List<TerenModel> _applyFilters(
    List<TerenModel> tereni, {
    String? sport,
    String? lokacija,
  }) {
    return tereni.where((teren) {
      final matchesSport =
          sport == null || sport.isEmpty || sport == 'Svi'
              ? true
              : teren.sport.toLowerCase() == sport.toLowerCase();
      final matchesLocation = lokacija == null || lokacija.trim().isEmpty
          ? true
          : teren.naziv
                  .toLowerCase()
                  .contains(lokacija.trim().toLowerCase()) ||
              teren.lokacija
                  .toLowerCase()
                  .contains(lokacija.trim().toLowerCase());
      return matchesSport && matchesLocation;
    }).toList();
  }

  void dispose() {
    _client.close();
  }
}
