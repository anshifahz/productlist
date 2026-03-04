import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:productlists/models/product_model.dart';
import 'package:productlists/providers/product_provider.dart';
import 'package:productlists/screens/edit_product_screen.dart';
import 'package:productlists/utils/image_utils.dart';

class UIProductDetailScreen extends StatefulWidget {
  final int productId;

  const UIProductDetailScreen({super.key, required this.productId});

  @override
  State<UIProductDetailScreen> createState() => _UIProductDetailScreenState();
}

class _UIProductDetailScreenState extends State<UIProductDetailScreen> {
  Product? _product;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProductDetails();
  }

  Future<void> _loadProductDetails() async {
    final product = await context.read<ProductProvider>().getProductById(
      widget.productId,
    );
    if (mounted) {
      setState(() {
        _product = product;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_product == null) {
      return const Scaffold(body: Center(child: Text("Product not found")));
    }

    final product = _product!;

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      body: Stack(
        children: [
          Positioned(
            top: 40,
            left: 20,
            right: 20,
            child: Center(
              child: Container(
                width: 320,
                height: 320,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.black.withOpacity(0.03),
                    width: 1,
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                _buildHeader(context, product),
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildProductGallery(product),
                        const SizedBox(height: 10),
                        _buildPriceSection(product),
                        _buildMainInfo(product),
                        const SizedBox(height: 24),
                        _buildTabs(product),
                        const SizedBox(height: 20),
                        _buildDescription(product),
                        const SizedBox(height: 30),
                        _buildLocationTile(),
                        const SizedBox(height: 150),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          _buildBottomSection(),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, Product product) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: const Icon(
                Icons.arrow_back_ios_new,
                size: 20,
                color: Colors.black87,
              ),
            ),
          ),
          Row(
            children: [
              IconButton(
                icon: const Icon(
                  Icons.edit_outlined,
                  size: 24,
                  color: Colors.blue,
                ),
                onPressed: () async {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => EditProductScreen(product: product),
                    ),
                  );
                  if (result == true) {
                    _loadProductDetails();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Product updated successfully!'),
                      ),
                    );
                  }
                },
              ),
              const Icon(
                Icons.favorite_border,
                size: 28,
                color: Colors.black87,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProductGallery(Product product) {
    final thumbColors = [
      const Color(0xFFE0F2F1), 
      const Color(0xFFE8EAF6), 
      const Color(0xFFFCE4EC), 
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Hero(
            tag: 'product_${product.id}',
            child: ResponsiveImage(
              imageUrl: product.images.isNotEmpty
                  ? product.images[0]
                  : product.thumbnail,
              height: 240,
              fit: BoxFit.contain,
              placeholder: const Icon(
                Icons.image,
                size: 100,
                color: Colors.grey,
              ),
            ),
          ),
          Positioned(
            right: 0,
            child: Column(
              children: List.generate(
                product.images.take(3).length,
                (index) => _buildStyledThumb(
                  product.images[index],
                  thumbColors[index % thumbColors.length],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStyledThumb(String url, Color bgColor) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ResponsiveImage(
        imageUrl: url,
        width: 40,
        height: 40,
        fit: BoxFit.cover,
        placeholder: const Icon(Icons.image, size: 20, color: Colors.grey),
      ),
    );
  }

  Widget _buildPriceSection(Product product) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Text(
        '\$ ${product.price}',
        style: const TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.w900,
          color: Color(0xFF2196F3),
          letterSpacing: -1,
        ),
      ),
    );
  }

  Widget _buildMainInfo(Product product) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  product.title,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    color: Colors.black,
                  ),
                ),
              ),
              if (product.rating > 4.0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF48FB1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    'Best Seller',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'About the item',
            style: TextStyle(
              fontSize: 14,
              color: Colors.black26,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabs(Product product) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          _buildTabItem('Full Specification', true),
          const SizedBox(width: 20),
          _buildTabItem('Reviews', false),
        ],
      ),
    );
  }

  Widget _buildTabItem(String label, bool active) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: active ? const Color(0xFFE8EAF6) : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w800,
          color: active ? Colors.black87 : Colors.black26,
        ),
      ),
    );
  }

  Widget _buildDescription(Product product) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Text(
        product.description,
        style: TextStyle(
          fontSize: 14,
          color: Colors.black.withOpacity(0.6),
          height: 1.6,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildLocationTile() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          const Divider(height: 1, color: Colors.black12),
          const SizedBox(height: 20),
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: Colors.black, 
                ),
                child: ResponsiveImage(
                  imageUrl:
                      'https://www.maptechnica.com/img/map-dark.png', 
                  fit: BoxFit.cover,
                  placeholder: Container(
                    color: const Color(0xFF1A1A1A),
                    child: const Icon(
                      Icons.map_outlined,
                      color: Colors.white24,
                      size: 24,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Aghmashenebeli Ave 75',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 15,
                        color: Colors.black,
                        letterSpacing: -0.2,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      '1 item is in the way',
                      style: TextStyle(
                        color: Colors.black26,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                size: 14,
                color: Colors.black.withOpacity(0.8),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBottomSection() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        height: 120,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        decoration: BoxDecoration(
          color: const Color(
            0xFFB0BEC5,
          ).withOpacity(0.4), 
        ),
        child: Container(
          height: 60,
          decoration: BoxDecoration(
            color: const Color(0xFF4527A0),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF4527A0).withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: const Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.shopping_cart_outlined,
                  color: Colors.white,
                  size: 24,
                ),
                SizedBox(width: 12),
                Text(
                  'ADD TO CART',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
