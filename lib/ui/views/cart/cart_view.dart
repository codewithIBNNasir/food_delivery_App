import 'package:dinedrop/app/app_router.dart';
import 'package:dinedrop/core/constants/currency_constants.dart';
import 'package:dinedrop/ui/widgets/app_widgets.dart';
import 'package:dinedrop/viewmodels/cart_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

class CartView extends StatefulWidget {
  const CartView({super.key});

  @override
  State<CartView> createState() => _CartViewState();
}

class _CartViewState extends State<CartView> {
  final promoController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<CartViewModel>.reactive(
      viewModelBuilder: CartViewModel.new,
      builder: (context, model, child) => ScreenScaffold(
        title: 'Your Cart',
        showBackButton: true,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            if (model.items.isEmpty)
              const GlassPanel(child: Text('Add something beautiful first.'))
            else
              ...model.items.map(
                (entry) => Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: GlassPanel(
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                entry.item.title,
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                              const SizedBox(height: 6),
                              Text(CurrencyConstants.format(entry.total)),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => model.updateQuantity(
                            entry.item.id,
                            entry.quantity - 1,
                          ),
                          icon: const Icon(Icons.remove_circle_outline_rounded),
                        ),
                        Text('${entry.quantity}'),
                        IconButton(
                          onPressed: () => model.updateQuantity(
                            entry.item.id,
                            entry.quantity + 1,
                          ),
                          icon: const Icon(Icons.add_circle_outline_rounded),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 18),
            GlassPanel(
              child: Column(
                children: [
                  TextField(
                    controller: promoController,
                    decoration: const InputDecoration(
                      hintText: 'Promo code',
                      prefixIcon: Icon(Icons.local_offer_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.tonal(
                    onPressed: () => model.applyPromo(promoController.text),
                    child: const Text('Apply code'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            GlassPanel(
              child: Column(
                children: [
                  _summary('Subtotal', CurrencyConstants.format(model.subtotal)),
                  _summary('Discount', '-${CurrencyConstants.format(model.discount)}'),
                  _summary('Delivery', CurrencyConstants.format(model.deliveryFee)),
                  const Divider(),
                  _summary('Total', CurrencyConstants.format(model.total), isTotal: true),
                ],
              ),
            ),
            const SizedBox(height: 20),
            PremiumButton(
              label: 'Checkout',
              onPressed: model.items.isEmpty
                  ? null
                  : () => Navigator.pushNamed(context, AppRoutes.checkout),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summary(String label, String value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Text(label),
          const Spacer(),
          Text(
            value,
            style: TextStyle(fontWeight: isTotal ? FontWeight.w800 : FontWeight.w500),
          ),
        ],
      ),
    );
  }
}
