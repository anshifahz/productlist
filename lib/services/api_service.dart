import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product_model.dart';

class ApiService {
  static const String baseUrl = 'https://dummyjson.com/products';
  Future<List<Product>> fetchProducts({int skip = 0, int limit = 30}) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl?limit=$limit&skip=$skip'),
      );if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final List<dynamic> productsJson = data['products'];
        return productsJson.map((json) => Product.fromJson(json)).toList();
      } 
      else {
        throw Exception('Failed to load products');}
    } catch (e) {
      throw Exception('Error: $e');
    }
  }
Future<Product> fetchProductById(int id) async {try {
      final response = await http.get(Uri.parse('$baseUrl/$id'));

      if (response.statusCode == 200) {
        return Product.fromJson(json.decode(response.body));} else {
        throw Exception('Failed to load product details');
      } } catch (e) {
      throw Exception('Error: $e');
    }}


  Future<Product> updateProduct(int id, Map<String, dynamic> updateData) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/$id'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(updateData),
      );

      if (response.statusCode == 200) {
        return Product.fromJson(json.decode(response.body));
      } else {
        throw Exception('Failed to update product');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }
}
