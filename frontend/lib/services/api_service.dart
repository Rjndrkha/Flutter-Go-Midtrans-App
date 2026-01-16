import 'dart:convert';
import 'package:frontend/models/category_model.dart';
import 'package:frontend/models/order_model.dart';
import 'package:frontend/models/product_model.dart';
import 'package:frontend/models/user_model.dart';
import 'package:frontend/utils/constants.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart' hide Category;

class ApiService extends ChangeNotifier {
  Future<String?> login(String email, String password) async {
    final response = await http.post(
      Uri.parse("${AppConfig.authBaseUrl}/login"),
      body: jsonEncode({"email": email, "password": password}),
      headers: {"Content-Type": "application/json"},
    );

    final data = jsonDecode(response.body);
    if (response.statusCode == 200 || response.statusCode == 201) {
      return data['token'];
    }
    return null;
  }

  Future<String> register(String nama, String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse("${AppConfig.authBaseUrl}/register"),
        body: jsonEncode({"nama": nama, "email": email, "password": password}),
        headers: {"Content-Type": "application/json"},
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return "true";
      } else {
        return "ERROR: ${data['message'] ?? 'Email atau Password salah'}";
      }
    } catch (e) {
      return "Gagal terhubung ke server";
    }
  }

  Future<List<Product>> getProducts() async {
    final response = await http.get(
      Uri.parse("${AppConfig.apiBaseUrl}/products"),
    );

    if (response.statusCode == 200) {
      List data = jsonDecode(response.body)['data'];
      return data.map((json) => Product.fromJson(json)).toList();
    }
    throw Exception("Gagal mengambil produk");
  }

  Future<User?> fetchProfile(String token) async {
    final response = await http.get(
      Uri.parse("${AppConfig.apiBaseUrl}/profile"),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return User.fromJson(data['data']);
    }
    return null;
  }

  Future<List<Category>> getCategories() async {
    final response = await http.get(
      Uri.parse("${AppConfig.apiBaseUrl}/categories"),
    );
    if (response.statusCode == 200) {
      List data = jsonDecode(response.body)['data'];
      return data.map((json) => Category.fromJson(json)).toList();
    }
    throw Exception("Gagal mengambil kategori");
  }

  Future<List<OrderModel>> getOrders(String token) async {
    final response = await http.get(
      Uri.parse("${AppConfig.apiBaseUrl}/checkout/history"),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
    );

    if (response.statusCode == 200) {
      List data = jsonDecode(response.body)['data'];
      return data.map((json) => OrderModel.fromJson(json)).toList();
    }
    throw Exception("Gagal mengambil riwayat pesanan");
  }

  Future<Map<String, dynamic>?> checkout(
    String token,
    List<Map<String, dynamic>> items,
  ) async {
    try {
      final response = await http.post(
        Uri.parse("${AppConfig.apiBaseUrl}/checkout"),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: jsonEncode({"items": items}),
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200) {
        return data;
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }
}
