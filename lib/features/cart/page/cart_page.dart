import 'package:flutter/material.dart';
import 'package:flutter_application_1/features/cart/controllers/cart_controller.dart';
import 'package:flutter_application_1/shared/Analytics/App_Analytics.dart';
import 'package:provider/provider.dart';

class CartPage extends StatefulWidget {
  static String route = '/cart';

  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  bool _viewCartLogged = false;

  @override
  void initState() {
    super.initState();
    _logViewCart();
  }

  Future<void> _logViewCart() async {
    if (_viewCartLogged) return;

    // Aguarda o próximo frame para garantir que o controller está disponível
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final controller = context.read<CartController>();
      if (controller.carrinho.isNotEmpty) {
        final items = controller.carrinho.map((cartItem) {
          return CartItem(
            itemId: cartItem.name.toLowerCase().replaceAll(' ', '_'),
            itemName: cartItem.name,
            itemBrand: cartItem.brand,
            itemCategory: cartItem.category,
            price: cartItem.price,
            quantity: cartItem.quantity,
          );
        }).toList();

        AppAnalytics.instance.logViewCart(
          items: items,
          value: controller.subTotal,
          currency: 'BRL',
        );
        _viewCartLogged = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Carrinho')),
      body: Consumer<CartController>(
        builder: (context, controller, child) {
          if (controller.carrinho.isEmpty) {
            return const Center(child: Text('Carrinho vazio'));
          }

          return Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 157,
                  child: PageView.builder(
                    onPageChanged: (value) {
                      controller.changePageViewIndex(value);
                    },
                    itemCount: controller.carrinho.length,
                    scrollDirection: Axis.horizontal,
                    pageSnapping: true,
                    itemBuilder: (context, pagePosition) {
                      final productCart = controller.carrinho[pagePosition];

                      return Container(
                        margin: const EdgeInsets.all(10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Image.network(productCart.imageUrl),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [Text(productCart.name)],
                            ),
                            ElevatedButton(
                              onPressed: () {
                                final currentProductCart = controller
                                    .getProductCartByProduct(productCart);
                                if (currentProductCart != null) {
                                  if (currentProductCart.quantity == 1) {
                                    showDialog<void>(
                                      context: context,
                                      builder: (BuildContext context) {
                                        return AlertDialog(
                                          title: const Text("Remover item"),
                                          content: const Text(
                                            'Deseja remover este item do carrinho?',
                                          ),
                                          actions: <Widget>[
                                            TextButton(
                                              style: TextButton.styleFrom(
                                                textStyle: Theme.of(
                                                  context,
                                                ).textTheme.labelLarge,
                                              ),
                                              child: const Text('Cancelar'),
                                              onPressed: () {
                                                Navigator.of(context).pop();
                                              },
                                            ),
                                            TextButton(
                                              style: TextButton.styleFrom(
                                                textStyle: Theme.of(
                                                  context,
                                                ).textTheme.labelLarge,
                                              ),
                                              child: const Text('Remover'),
                                              onPressed: () {
                                                controller.removeProduct(
                                                  productCart,
                                                );
                                                Navigator.of(context).pop();
                                              },
                                            ),
                                          ],
                                        );
                                      },
                                    );
                                  }
                                  controller.decrement(productCart);
                                }
                              },
                              child: Text("-", style: TextStyle(fontSize: 24)),
                            ),
                            SizedBox(width: 8),
                            Text(
                              productCart.quantity.toString(),
                              style: TextStyle(fontSize: 24),
                            ),
                            SizedBox(width: 8),
                            ElevatedButton(
                              onPressed: () {
                                controller.increment(productCart);
                              },
                              child: Text("+", style: TextStyle(fontSize: 24)),
                            ),
                            Spacer(),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}