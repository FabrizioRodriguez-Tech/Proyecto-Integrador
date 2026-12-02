import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

//H2.B Todas las llamadas a Spring Boot en un solo lugar (GET, POST, PUT, DELETE)
class ProductApi {
  // - Emulador Android: http://10.0.2.2:8090
  // - Simulador iOS: http://localhost:8090
  // - Celular físico (misma Wi-Fi): http://IP_DE_TU_PC:8090
  static const String baseUrl = 'http://localhost:8090';

  //Si el servidor no responde en 8 segundos, lo tratamos como apagado
  static const Duration _timeout = Duration(seconds: 8);
  static const Map<String, String> _headers = {
    'Content-Type': 'application/json',
  };

  //GET /products -> lista de productos activos
  static Future<List<dynamic>> getProducts() async {
    final res = await http.get(Uri.parse('$baseUrl/products')).timeout(_timeout);
    _check(res, [200]);
    //utf8.decode para que los acentos se vean bien
    return jsonDecode(utf8.decode(res.bodyBytes)) as List<dynamic>;
  }

  //POST /products -> alta
  static Future<void> createProduct(Map<String, dynamic> data) async {
    final res = await http
        .post(Uri.parse('$baseUrl/products'), headers: _headers, body: jsonEncode(data))
        .timeout(_timeout);
    _check(res, [200, 201]);
  }

  //PUT /products/{id} -> edición
  static Future<void> updateProduct(int id, Map<String, dynamic> data) async {
    final res = await http
        .put(Uri.parse('$baseUrl/products/$id'), headers: _headers, body: jsonEncode(data))
        .timeout(_timeout);
    _check(res, [200]);
  }

  //DELETE /products/{id} -> eliminación
  static Future<void> deleteProduct(int id) async {
    final res = await http.delete(Uri.parse('$baseUrl/products/$id')).timeout(_timeout);
    _check(res, [200, 204]);
  }

  static void _check(http.Response res, List<int> ok) {
    if (!ok.contains(res.statusCode)) {
      throw Exception('El servidor respondió ${res.statusCode}');
    }
  }
}
