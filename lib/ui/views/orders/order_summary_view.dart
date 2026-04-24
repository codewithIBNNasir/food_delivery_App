import 'package:dinedrop/core/constants/currency_constants.dart';
import 'package:dinedrop/models/models.dart';
import 'package:dinedrop/ui/widgets/app_widgets.dart';
import 'package:dinedrop/viewmodels/order_summary_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:stacked/stacked.dart';

class OrderSummaryView extends StatelessWidget {
  const OrderSummaryView({super.key, required this.order});

  final FoodOrder order;

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<OrderSummaryViewModel>.reactive(
      viewModelBuilder: () => OrderSummaryViewModel(order),
      builder: (context, model, child) {
        final etaTime = order.createdAt.add(Duration(minutes: order.estimatedDeliveryMinutes));
        return ScreenScaffold(
          title: 'Order Summary',
          showBackButton: true,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              GlassPanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Order Confirmed',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w900,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Your food is being prepared',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              GlassPanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionTitle('Order Details'),
                    const SizedBox(height: 14),
                    _detailRow('Order ID', order.id),
                    _detailRow('Restaurant', order.restaurantName),
                    _detailRow('Date & Time', DateFormat.yMMMd().add_jm().format(order.createdAt)),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              GlassPanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionTitle('Items'),
                    const SizedBox(height: 14),
                    ...order.items.map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text('${item.item.title} x${item.quantity}'),
                            ),
                            const SizedBox(width: 12),
                            Text(CurrencyConstants.format(item.total)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              GlassPanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionTitle('Bill Breakdown'),
                    const SizedBox(height: 14),
                    _detailRow('Subtotal', CurrencyConstants.format(order.subtotal)),
                    _detailRow('Delivery Fee', CurrencyConstants.format(order.deliveryFee)),
                    _detailRow('Tax', CurrencyConstants.format(order.tax)),
                    if (order.tipAmount > 0)
                      _detailRow('Tip', CurrencyConstants.format(order.tipAmount)),
                    _detailRow('Total Amount', CurrencyConstants.format(order.total), isBold: true),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              GlassPanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionTitle('Estimated Delivery Time'),
                    const SizedBox(height: 14),
                    Text(
                      model.deliveryRangeLabel,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w900,
                          ),
                    ),
                    const SizedBox(height: 6),
                    Text('Expected by ${DateFormat.jm().format(etaTime)}'),
                    const SizedBox(height: 8),
                    Text(
                      'Your rider will be assigned soon',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              PremiumButton(
                label: 'Track Order',
                onPressed: model.openTrackOrder,
              ),
              const SizedBox(height: 12),
              FilledButton.tonal(
                onPressed: model.backToHome,
                child: const Text('Back to Home'),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _detailRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 96, child: Text(label)),
          Expanded(
            child: Text(
              value,
              style: TextStyle(fontWeight: isBold ? FontWeight.w800 : FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
