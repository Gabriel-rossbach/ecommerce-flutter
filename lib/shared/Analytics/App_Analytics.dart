import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';

class AppAnalytics {
  static final AppAnalytics instance = AppAnalytics._internal();

  AppAnalytics._internal();

  FirebaseAnalytics? _analytics;
  bool _initialized = false;
  bool _initFailed = false;

  Future<FirebaseAnalytics?> _getAnalytics() async {
    if (_initialized) return _analytics;
    if (_initFailed) return null;

    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }
      _analytics = FirebaseAnalytics.instance;
      _initialized = true;
      return _analytics;
    } catch (e) {
      _initFailed = true;
      print('AppAnalytics: Erro ao inicializar Firebase: $e');
      return null;
    }
  }

  Future<void> logScreenView(String screenName) async {
    final analytics = await _getAnalytics();
    if (analytics != null) {
      await analytics.logScreenView(screenName: screenName);
    }
  }

  Future<void> logButtonClick(String buttonName, {String? screenName}) async {
    print('🔥 Analytics: Tentando enviar button_click...');
    final analytics = await _getAnalytics();
    if (analytics != null) {
      final parameters = <String, Object>{
        'button_name': buttonName,
        'screen_name': screenName ?? 'unknown',
      };
      print('🔥 Analytics: Enviando -> $parameters');
      try {
        await analytics.logEvent(name: 'button_click', parameters: parameters);
        print('✅ Analytics: Evento enviado com sucesso!');
      } catch (e) {
        print('❌ Analytics: Erro ao enviar evento: $e');
      }
    } else {
      print(
        '⚠️ Analytics: Firebase não disponível (_initFailed=$_initFailed, apps=${Firebase.apps.length})',
      );
    }
  }

  /// Log Firebase Ecommerce `add_to_cart` event
  /// https://developers.google.com/analytics/devguides/collection/ga4/reference/events#add_to_cart
  Future<void> logAddToCart({
    required String itemId,
    required String itemName,
    required String itemBrand,
    required String itemCategory,
    required double price,
    required int quantity,
    String currency = 'BRL',
    String? itemVariant,
  }) async {
    print('🔥 Analytics: Tentando enviar add_to_cart...');
    final analytics = await _getAnalytics();
    if (analytics != null) {
      final value = price * quantity;
      final parameters = <String, Object>{
        'currency': currency,
        'value': value,
        'items': [
          <String, Object>{
            'item_id': itemId,
            'item_name': itemName,
            'item_brand': itemBrand,
            'item_category': itemCategory,
            'price': price,
            'quantity': quantity,
            if (itemVariant != null) 'item_variant': itemVariant,
          },
        ],
      };
      print('🔥 Analytics: add_to_cart -> $parameters');
      try {
        await analytics.logAddToCart(
          currency: currency,
          value: value,
          items: [
            AnalyticsEventItem(
              itemId: itemId,
              itemName: itemName,
              itemBrand: itemBrand,
              itemCategory: itemCategory,
              price: price,
              quantity: quantity,
              itemVariant: itemVariant,
              currency: currency,
            ),
          ],
        );
        print('✅ Analytics: add_to_cart enviado com sucesso!');
      } catch (e) {
        print('❌ Analytics: Erro ao enviar add_to_cart: $e');
      }
    } else {
      print(
        '⚠️ Analytics: Firebase não disponível (_initFailed=$_initFailed, apps=${Firebase.apps.length})',
      );
    }
  }

  /// Log Firebase Ecommerce `view_cart` event
  /// https://developers.google.com/analytics/devguides/collection/ga4/reference/events#view_cart
  Future<void> logViewCart({
    required List<CartItem> items,
    required double value,
    String currency = 'BRL',
  }) async {
    print('🔥 Analytics: Tentando enviar view_cart...');
    final analytics = await _getAnalytics();
    if (analytics != null) {
      final parameters = <String, Object>{
        'currency': currency,
        'value': value,
        'items': items
            .map(
              (item) => <String, Object>{
                'item_id': item.itemId,
                'item_name': item.itemName,
                'quantity': item.quantity,
                'price': item.price,
                'item_brand': item.itemBrand,
                'item_category': item.itemCategory,
                if (item.itemVariant != null) 'item_variant': item.itemVariant!,
              },
            )
            .toList(),
      };
      print('🔥 Analytics: view_cart -> $parameters');
      try {
        await analytics.logViewCart(
          currency: currency,
          value: value,
          items: items
              .map(
                (item) => AnalyticsEventItem(
                  itemId: item.itemId,
                  itemName: item.itemName,
                  itemBrand: item.itemBrand,
                  itemCategory: item.itemCategory,
                  price: item.price,
                  quantity: item.quantity,
                  itemVariant: item.itemVariant,
                  currency: currency,
                ),
              )
              .toList(),
        );
        print('✅ Analytics: view_cart enviado com sucesso!');
      } catch (e) {
        print('❌ Analytics: Erro ao enviar view_cart: $e');
      }
    } else {
      print(
        '⚠️ Analytics: Firebase não disponível (_initFailed=$_initFailed, apps=${Firebase.apps.length})',
      );
    }
  }

  /// Log Firebase Ecommerce `view_item_list` event
  /// https://developers.google.com/analytics/devguides/collection/ga4/reference/events#view_item_list
  Future<void> logViewItemList({
    required String itemListName,
    required List<ViewItem> items,
    String currency = 'BRL',
  }) async {
    print('🔥 Analytics: Tentando enviar view_item_list...');
    final analytics = await _getAnalytics();
    if (analytics != null) {
      final parameters = <String, Object>{
        'item_list_name': itemListName,
        'items': items
            .map(
              (item) => <String, Object>{
                'item_id': item.itemId,
                'item_name': item.itemName,
                'item_brand': item.itemBrand,
                'item_category': item.itemCategory,
                'price': item.price,
                if (item.itemVariant != null) 'item_variant': item.itemVariant!,
              },
            )
            .toList(),
      };
      print('🔥 Analytics: view_item_list -> $parameters');
      try {
        await analytics.logViewItemList(
          itemListName: itemListName,
          items: items
              .map(
                (item) => AnalyticsEventItem(
                  itemId: item.itemId,
                  itemName: item.itemName,
                  itemBrand: item.itemBrand,
                  itemCategory: item.itemCategory,
                  price: item.price,
                  itemVariant: item.itemVariant,
                  currency: currency,
                ),
              )
              .toList(),
        );
        print('✅ Analytics: view_item_list enviado com sucesso!');
      } catch (e) {
        print('❌ Analytics: Erro ao enviar view_item_list: $e');
      }
    } else {
      print(
        '⚠️ Analytics: Firebase não disponível (_initFailed=$_initFailed, apps=${Firebase.apps.length})',
      );
    }
  }

  /// Log Firebase Ecommerce `view_item` event
  /// https://developers.google.com/analytics/devguides/collection/ga4/reference/events#view_item
  Future<void> logViewItem({
    required String itemId,
    required String itemName,
    required String itemBrand,
    required String itemCategory,
    required double price,
    String currency = 'BRL',
    String? itemVariant,
    String? itemListName,
  }) async {
    print('🔥 Analytics: Tentando enviar view_item...');
    final analytics = await _getAnalytics();
    if (analytics != null) {
      final parameters = <String, Object>{
        'item_list_name': itemListName ?? itemCategory,
      };
      print('🔥 Analytics: view_item -> item=$itemName, price=$price, currency=$currency');
      try {
        await analytics.logViewItem(
          currency: currency,
          value: price,
          items: [
            AnalyticsEventItem(
              itemId: itemId,
              itemName: itemName,
              itemBrand: itemBrand,
              itemCategory: itemCategory,
              price: price,
              itemVariant: itemVariant,
              currency: currency,
            ),
          ],
          parameters: parameters,
        );
        print('✅ Analytics: view_item enviado com sucesso!');
      } catch (e) {
        print('❌ Analytics: Erro ao enviar view_item: $e');
      }
    } else {
      print(
        '⚠️ Analytics: Firebase não disponível (_initFailed=$_initFailed, apps=${Firebase.apps.length})',
      );
    }
  }
}

class CartItem {
  final String itemId;
  final String itemName;
  final String itemBrand;
  final String itemCategory;
  final double price;
  final int quantity;
  final String? itemVariant;

  CartItem({
    required this.itemId,
    required this.itemName,
    required this.itemBrand,
    required this.itemCategory,
    required this.price,
    required this.quantity,
    this.itemVariant,
  });
}

class ViewItem {
  final String itemId;
  final String itemName;
  final String itemBrand;
  final String itemCategory;
  final double price;
  final String? itemVariant;

  ViewItem({
    required this.itemId,
    required this.itemName,
    required this.itemBrand,
    required this.itemCategory,
    required this.price,
    this.itemVariant,
  });
}