import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../services/api_service.dart';

class ProductProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
 List<Product> _products = [];
  bool _isLoading = false;
  String? _errorMessage;
 List<Product> get products => _products;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
Future<void> fetchAllProducts() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _products = await _apiService.fetchProducts();
      _isLoading = false;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
    } notifyListeners();
  }
 Future<Product?> getProductById(int id) async {

    final localMatch = _products.where((p) => p.id == id);
    if (localMatch.isNotEmpty) {
      return localMatch.first;}try {
      final product = await _apiService.fetchProductById(id);
      return product;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return null;
    }}
  Future<bool> updateProductDetails(int id, Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();try {
      final updatedProduct = await _apiService.updateProduct(id, data);

      
      final index = _products.indexWhere((p) => p.id == id);
      if (index != -1) {
        _products[index] = updatedProduct;
      } else {
        _products.add(updatedProduct);}

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return false;}
  }}
