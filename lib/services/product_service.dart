import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product_model.dart';
import 'auth_service.dart';

class ProductService {
  static const String baseUrl = 'https://task.itprojects.web.id';

  static Future<Map<String, String>> _headers() async {
    final token = await AuthService.getToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  static Future<List<ProductModel>> getProducts() async {
    try {
      final url = Uri.parse('$baseUrl/api/products');
      final response = await http.get(url, headers: await _headers());
      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        final List products = data['data']['products'] ?? [];
        return products.map((p) => ProductModel.fromJson(p)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  static Future<Map<String, dynamic>> addProduct(ProductModel product) async {
    try {
      final url = Uri.parse('$baseUrl/api/products');
      final response = await http.post(
        url,
        headers: await _headers(),
        body: jsonEncode(product.toJson()),
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        return {'success': true, 'message': data['message'] ?? 'Produk berhasil ditambahkan'};
      }
      return {'success': false, 'message': data['message'] ?? 'Gagal menambahkan produk'};
    } catch (e) {
      return {'success': false, 'message': 'Gagal terhubung ke server: $e'};
    }
  }

  static Future<Map<String, dynamic>> deleteProduct(int id) async {
    try {
      final url = Uri.parse('$baseUrl/api/products/$id');
      final response = await http.delete(url, headers: await _headers());
      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {'success': true, 'message': data['message'] ?? 'Produk dihapus'};
      }
      return {'success': false, 'message': data['message'] ?? 'Gagal menghapus'};
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  static Future<Map<String, dynamic>> submitTugas({
    required String name,
    required int price,
    required String description,
    required String githubUrl,
  }) async {
    try {
      final url = Uri.parse('$baseUrl/api/products/submit');
      final response = await http.post(
        url,
        headers: await _headers(),
        body: jsonEncode({
          'name': name,
          'price': price,
          'description': description,
          'github_url': githubUrl,
        }),
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        return {'success': true, 'message': data['message'] ?? 'Tugas berhasil disubmit!'};
      }
      return {'success': false, 'message': data['message'] ?? 'Gagal submit tugas'};
    } catch (e) {
      return {'success': false, 'message': 'Gagal terhubung ke server: $e'};
    }
  }
}