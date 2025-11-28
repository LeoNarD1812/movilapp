// user_service.dart - VERSIÓN CORREGIDA
import 'dart:async';
import 'dart:convert';
import 'package:appmovilaes/models/user_model.dart';
import 'package:appmovilaes/services/api_config.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class UserService {
  static const String _baseUrl = ApiConfig.baseUrl;

  Future<UserModel> getMiPerfil(String token) async {
    final url = Uri.parse('$_baseUrl/personas/my-profile');

    if (kDebugMode) {
      print('GET: $url');
      print('Token: $token');
    }

    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 20));

      if (kDebugMode) {
        print('Response status: ${response.statusCode}');
        print('Response body: ${response.body}');
      }

      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));

        // DEBUG: Verificar la estructura completa de la respuesta
        if (kDebugMode) {
          print('=== ESTRUCTURA COMPLETA DE LA RESPUESTA ===');
          print(data);
          print('==========================================');

          // Verificar campos específicos
          if (data is Map<String, dynamic>) {
            print('correo: ${data['correo']}');
            print('correoInstitucional: ${data['correoInstitucional']}');
            print('celular: ${data['celular']}');
            print('Keys disponibles: ${data.keys}');
          }
        }

        // CORRECCIÓN: El backend devuelve directamente el objeto Persona
        // No necesitamos anidarlo bajo 'persona'
        return UserModel.fromJson({
          ...data, // Incluimos todos los datos de la persona directamente
          'token': token,
        });
      } else {
        throw Exception('Error al cargar el perfil (${response.statusCode})');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error en getMiPerfil: $e');
      }
      throw Exception('No se pudo conectar al servidor.');
    }
  }

  // ... el resto del código se mantiene igual
  Future<Map<String, dynamic>> actualizarPerfil({
    required int userId,
    required UserModel user,
    required String token,
  }) async {
    final url = Uri.parse('$_baseUrl/personas/$userId');

    if (kDebugMode) {
      print('PUT: $url');
      print('Token: $token');
    }

    try {
      // Construimos el cuerpo de la solicitud para que coincida con la entidad Persona del backend
      final body = {
        'idPersona': user.id,
        'nombreCompleto': user.nombreCompleto,
        'documento': user.documento,
        'correo': user.correo,
        'celular': user.celular,
        'correoInstitucional': user.correoInstitucional,
        'codigoEstudiante': user.codigoEstudiante,
        'pais': user.pais,
        'religion': user.religion,
        'fechaNacimiento': user.fechaNacimiento?.isEmpty ?? true ? null : user.fechaNacimiento,
        'tipoPersona': user.tipoPersona ?? 'ESTUDIANTE', // Valor por defecto
      };

      if (kDebugMode) {
        print('Request body: ${json.encode(body)}');
      }

      final response = await http
          .put(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode(body),
      )
          .timeout(const Duration(seconds: 20));

      if (kDebugMode) {
        print('Response status: ${response.statusCode}');
        print('Response body: ${response.body}');
      }

      final responseBody = json.decode(utf8.decode(response.bodyBytes));

      if (response.statusCode == 200) {
        return {'success': true, 'data': responseBody};
      } else {
        String errorMessage =
            responseBody['detail'] ?? responseBody['message'] ?? 'Error desconocido del servidor.';
        return {'success': false, 'message': errorMessage};
      }
    } on TimeoutException catch (_) {
      return {'success': false, 'message': 'El servidor no respondió a tiempo.'};
    } catch (e) {
      if (kDebugMode) {
        print('Error en actualizarPerfil: $e');
      }
      return {'success': false, 'message': 'No se pudo conectar al servidor.'};
    }
  }
}