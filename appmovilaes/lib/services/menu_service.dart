import 'dart:async';
import 'dart:convert';
import 'package:appmovilaes/models/menu_group_model.dart';
import 'package:appmovilaes/services/api_config.dart';
import 'package:http/http.dart' as http;

class MenuService {
  static const String _baseUrl = ApiConfig.baseUrl;

  Future<List<MenuGroupModel>> getMenuByUser(String username) async {
    // CORREGIDO: Apuntar al nuevo endpoint para el móvil
    final url = Uri.parse('$_baseUrl/accesos/menu-movil');
    print('Obteniendo menú para $username desde: $url');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'text/plain'},
        body: username,
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) {
        print('Error en la respuesta del servidor. Código: ${response.statusCode}');
        print('Cuerpo del error: ${response.body}');
        throw Exception('Error del servidor: ${response.statusCode}. Revisa los logs del backend.');
      }

      List<dynamic> body = json.decode(utf8.decode(response.bodyBytes));
      List<MenuGroupModel> menu = body.map((dynamic item) => MenuGroupModel.fromJson(item)).toList();
      return menu;

    } on TimeoutException catch (_) {
      print('Error: Timeout. El servidor no respondió a tiempo.');
      throw Exception('El servidor tardó demasiado en responder.');
    } catch (e) {
      print('Error de conexión al obtener el menú: ${e.toString()}');
      throw Exception('No se pudo conectar al servidor para obtener el menú.');
    }
  }
}
