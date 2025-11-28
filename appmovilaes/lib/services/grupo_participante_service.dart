import 'dart:convert';
import 'package:appmovilaes/models/grupo_participante_model.dart';
import 'package:appmovilaes/services/api_config.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class GrupoParticipanteService {
  static const String _baseUrl = ApiConfig.baseUrl;

  Future<List<GrupoParticipante>> getParticipantesPorGrupo(int grupoId, String token) async {
    final url = Uri.parse('$_baseUrl/grupo-participantes/grupo/$grupoId');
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
        return data.map((json) => GrupoParticipante.fromJson(json)).toList();
      } else {
        if (kDebugMode) {
          print('Error body: ${response.body}');
        }
        throw Exception('Error al cargar los participantes del grupo (${response.statusCode})');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error en getParticipantesPorGrupo: $e');
      }
      throw Exception('No se pudo conectar al servidor.');
    }
  }

  Future<bool> removerParticipante(int grupoParticipanteId, String token) async {
    final url = Uri.parse('$_baseUrl/grupo-participantes/remover/$grupoParticipanteId');
    if (kDebugMode) {
      print('PUT: $url');
    }

    try {
      final response = await http.put(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 20));

      return response.statusCode == 200;
    } catch (e) {
      if (kDebugMode) {
        print('Error en removerParticipante: $e');
      }
      return false;
    }
  }

  Future<bool> agregarParticipante(int grupoId, int personaId, String token) async {
    final url = Uri.parse('$_baseUrl/grupo-participantes');
    if (kDebugMode) {
      print('POST: $url');
    }

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({
          'grupoPequenoId': grupoId,
          'personaId': personaId,
        }),
      ).timeout(const Duration(seconds: 20));

      return response.statusCode == 201; // 201 Created
    } catch (e) {
      if (kDebugMode) {
        print('Error en agregarParticipante: $e');
      }
      return false;
    }
  }
}
