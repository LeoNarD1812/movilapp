import 'dart:async';
import 'dart:convert';
import 'package:appmovilaes/models/participante_asistencia_model.dart';
import 'package:appmovilaes/models/sesion_model.dart';
import 'package:appmovilaes/services/api_config.dart';
import 'package:appmovilaes/models/asistencia.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class AsistenciaService {
  static const String _baseUrl = ApiConfig.baseUrl;

  // ... (Funcionalidad de Alumno sin cambios) ...

  Future<Map<String, dynamic>> registrarAsistenciaPorQR({
    required int eventoEspecificoId,
    required int personaId,
    required String token,
    double? latitud,
    double? longitud,
  }) async {
    final url = Uri.parse('$_baseUrl/asistencias/registrar-qr');
    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({
          'eventoEspecificoId': eventoEspecificoId,
          'personaId': personaId,
          'latitud': latitud,
          'longitud': longitud,
          'observacion': 'Registro por QR desde app móvil'
        }),
      ).timeout(const Duration(seconds: 20));

      final responseBody = json.decode(utf8.decode(response.bodyBytes));

      if (response.statusCode == 201 || response.statusCode == 200) {
        return {'success': true, 'data': responseBody};
      } else {
        String errorMessage = responseBody['mensaje'] ?? 'Error desconocido.';
        return {'success': false, 'message': errorMessage};
      }
    } on TimeoutException catch (_) {
      return {'success': false, 'message': 'El servidor no respondió a tiempo.'};
    } catch (e) {
      return {'success': false, 'message': 'No se pudo conectar al servidor.'};
    }
  }

  Future<List<Asistencia>> getHistorialAsistencias(int personaId, String token) async {
    final url = Uri.parse('$_baseUrl/asistencias/persona/$personaId');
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
        return data.map((json) => Asistencia.fromJson(json)).toList();
      } else {
        throw Exception('Error al cargar historial (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('No se pudo conectar al servidor.');
    }
  }

  // --- FUNCIONALIDAD LÍDER (CORREGIDA PARA ERROR 404) ---

  /// CORREGIDO: Obtiene TODAS las sesiones y se filtrarán en el cliente.
  Future<List<Sesion>> getTodasLasSesiones(String token) async {
    // Apunta al endpoint que sí existe
    final url = Uri.parse('$_baseUrl/eventos-especificos');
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
        return data.map((json) => Sesion.fromJson(json)).toList();
      } else {
        // Lanza una excepción clara con el código de estado
        throw Exception('Error al cargar sesiones (${response.statusCode})');
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Genera el QR (SIN CAMBIOS, ya estaba corregido)
  Future<Map<String, dynamic>> generarQR({
    required int eventoEspecificoId,
    required int liderId,
    required String token,
  }) async {
    final url = Uri.parse('$_baseUrl/asistencias/generar-qr/$eventoEspecificoId/lider/$liderId');
    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
      if (response.statusCode == 200) {
        return json.decode(utf8.decode(response.bodyBytes));
      } else {
        throw Exception('Error al generar QR: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('No se pudo generar el QR.');
    }
  }

  /// Obtiene la lista de alumnos para el llamado manual. (SIN CAMBIOS)
  Future<List<ParticipanteAsistencia>> getListaLlamado({
    required int eventoEspecificoId,
    required int liderId,
    required String token,
  }) async {
    final url = Uri.parse('$_baseUrl/asistencias/lista-llamado/$eventoEspecificoId/lider/$liderId');
    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(utf8.decode(response.bodyBytes));
        return data.map((json) => ParticipanteAsistencia.fromJson(json)).toList();
      } else {
        throw Exception('Error al cargar lista de llamado');
      }
    } catch (e) {
      throw Exception('Error de conexión al cargar lista.');
    }
  }

  /// Permite al líder marcar asistencia manualmente. (SIN CAMBIOS)
  Future<Map<String, dynamic>> marcarAsistenciaManual(
      Map<String, dynamic> payload,
      String token
      ) async {
    final url = Uri.parse('$_baseUrl/asistencias/marcar-manual');
    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode(payload),
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        return {'success': true};
      } else {
        final body = json.decode(utf8.decode(response.bodyBytes));
        return {'success': false, 'message': body['mensaje'] ?? 'Error servidor: ${response.statusCode}'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Error de conexión'};
    }
  }
}
