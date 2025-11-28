import 'dart:convert';
import 'package:appmovilaes/models/grupo_pequeno_model.dart';
import 'package:appmovilaes/models/participante_disponible_model.dart';
import 'package:appmovilaes/services/api_config.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class GrupoPequenoService {
  static const String _baseUrl = ApiConfig.baseUrl;

  Future<List<GrupoPequeno>> getGruposPorLider(int liderId, String token) async {
    final url = Uri.parse('$_baseUrl/grupos-pequenos/lider/$liderId');
    if (kDebugMode) {
      print('GET: $url');
    }

    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 20));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(utf8.decode(response.bodyBytes));
        return data.map((json) => GrupoPequeno.fromJson(json)).toList();
      } else {
        if (kDebugMode) {
          print('Error body: ${response.body}');
        }
        throw Exception('Error al cargar los grupos del líder (${response.statusCode})');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error en getGruposPorLider: $e');
      }
      throw Exception('No se pudo conectar al servidor.');
    }
  }

  Future<List<ParticipanteDisponible>> getParticipantesDisponibles(int eventoGeneralId, String token) async {
    final url = Uri.parse('$_baseUrl/grupos-pequenos/disponibles/$eventoGeneralId');
    if (kDebugMode) {
      print('GET: $url');
    }

    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 20));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(utf8.decode(response.bodyBytes));
        return data.map((json) => ParticipanteDisponible.fromJson(json)).toList();
      } else {
        if (kDebugMode) {
          print('Error body: ${response.body}');
        }
        throw Exception('Error al cargar participantes disponibles (${response.statusCode})');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error en getParticipantesDisponibles: $e');
      }
      throw Exception('No se pudo conectar al servidor.');
    }
  }
}
