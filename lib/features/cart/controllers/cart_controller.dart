import 'package:flutter/material.dart';
import 'package:flutter_application_1/features/home/models/products_model.dart';
import 'package:flutter_application_1/shared/Analytics/App_Analytics.dart';

class ProductCart extends Product {
  ProductCart({
    required super.brand,
    required super.name,
    required super.imageUrl,
    required super.price,
    required super.category,
    required super.description,
    required this.quantity,
  });

  int quantity;

  factory ProductCart.fromProduct(Product product, {int quantity = 1}) {
    return ProductCart(
      brand: product.brand,
      name: product.name,
      imageUrl: product.imageUrl,
      price: product.price,
      category: product.category,
      description: product.description,
      quantity: quantity,
    );
  }

  ProductCart copyWith({int? quantity}) {
    return ProductCart(
      brand: brand,
      name: name,
      imageUrl: imageUrl,
      price: price,
      category: category,
      description: description,
      quantity: quantity ?? this.quantity,
    );
  }

  double get totalPrice => price * quantity;
}

class CartController extends ChangeNotifier {
  int pageViewIndex = 0;
  List<ProductCart> carrinho = [];

  int get itemCount => carrinho.fold<int>(0, (sum, item) => sum + item.quantity);

  double get subTotal => carrinho.fold<double>(0, (sum, item) => sum + item.totalPrice);

  void changePageViewIndex(int index) {
    pageViewIndex = index;
    notifyListeners();
  }

  bool existeProdutoPeloNome(String nome) {
    final nomeLower = nome.toLowerCase();
    return carrinho.any((p) => p.name.toLowerCase() == nomeLower);
  }

  ProductCart? getProductCartByProduct(Product product) {
    return carrinho
        .where((element) => element.name == product.name)
        .firstOrNull;
  }

  void increment(Product product) {
    ProductCart? productCart = getProductCartByProduct(product);
    if (productCart != null) {
      productCart.quantity++;
      carrinho[carrinho.indexOf(productCart)] = productCart;
      _logAddToCart(productCart);
    }
    notifyListeners();
  }

  void decrement(Product product) {
    ProductCart? productCart = getProductCartByProduct(product);
    if (productCart != null) {
      productCart.quantity--;
      if (productCart.quantity <= 0) {
        carrinho.remove(productCart);
      } else {
        carrinho[carrinho.indexOf(productCart)] = productCart;
      }
    }
    notifyListeners();
  }

  void removeProduct(Product product) {
    ProductCart? productCart = getProductCartByProduct(product);
    if (productCart != null) {
      carrinho.remove(productCart);
    }
    notifyListeners();
  }

  void addProduct(Product product) {
    final existingProduct = getProductCartByProduct(product);
    if (existingProduct != null) {
      existingProduct.quantity++;
      carrinho[carrinho.indexOf(existingProduct)] = existingProduct;
      _logAddToCart(existingProduct);
    } else {
      final productCart = ProductCart.fromProduct(product, quantity: 1);
      carrinho.add(productCart);
      _logAddToCart(productCart);
    }
    notifyListeners();
  }

  void _logAddToCart(ProductCart productCart) {
    AppAnalytics.instance.logAddToCart(
      itemId: productCart.name.toLowerCase().replaceAll(' ', '_'),
      itemName: productCart.name,
      itemBrand: productCart.brand,
      itemCategory: productCart.category,
      price: productCart.price,
      quantity: productCart.quantity,
      currency: 'BRL',
    );
  }

  void clearCart() {
    carrinho.clear();
    notifyListeners();
  }
}