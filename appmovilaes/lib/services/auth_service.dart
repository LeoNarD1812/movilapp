import 'dart:convert';
import 'package:appmovilaes/models/user_model.dart';
import 'package:appmovilaes/services/api_config.dart';
import 'package:http/http.dart' as http;

class AuthService {
  static const String _baseUrl = ApiConfig.baseUrl;

  Future<UserModel?> login(String username, String clave) async {
    final url = Uri.parse('$_baseUrl/users/login');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'user': username, 'clave': clave}),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return UserModel.fromJson(json.decode(response.body));
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }

  // --- NUEVO: Método de Registro ---
  Future<Map<String, dynamic>> register({
    required String user,
    required String nombreCompleto,
    required String correo,
    required String documento,
    required String clave,
  }) async {
    final url = Uri.parse('$_baseUrl/users/register');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'user': user,
          'nombreCompleto': nombreCompleto,
          'correo': correo,
          'documento': documento,
          'clave': clave,
        }),
      ).timeout(const Duration(seconds: 15));

      final data = json.decode(response.body);

      if (response.statusCode == 201) { // 201 Created
        // Después de registrar, el backend devuelve el usuario con su token
        return {'success': true, 'data': UserModel.fromJson(data)};
      } else {
        // Si hay un error de validación (ej. usuario ya existe)
        return {'success': false, 'message': data['message'] ?? 'Error desconocido'};
      }
    } catch (e) {
      return {'success': false, 'message': 'No se pudo conectar al servidor.'};
    }
  }
}
