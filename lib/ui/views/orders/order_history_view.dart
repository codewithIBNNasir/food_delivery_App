import 'package:dinedrop/app/app_router.dart';
import 'package:dinedrop/ui/widgets/app_widgets.dart';
import 'package:dinedrop/viewmodels/orders_viewmodels.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:stacked/stacked.dart';

class OrderHistoryView extends StatelessWidget {
  const OrderHistoryView({super.key});

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<OrderHistoryViewModel>.reactive(
      viewModelBuilder: OrderHistoryViewModel.new,
      builder: (context, model, child) => ScreenScaffold(
        title: 'Order History',
        showBackButton: true,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            if (model.orders.isEmpty)
              const GlassPanel(child: Text('Your future comfort food will appear here.'))
            else
              ...model.orders.map(
                (order) => Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: GlassPanel(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          order.restaurantName,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        const SizedBox(height: 8),
                        Text(DateFormat.yMMMd().add_jm().format(order.createdAt)),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 10,
                          children: [
                            FilledButton.tonal(
                              onPressed: () => model.reorder(order),
                              child: const Text('Reorder'),
                            ),
                            FilledButton.tonal(
                              onPressed: () => Navigator.pushNamed(
                                context,
                                AppRoutes.tracking,
                                arguments: order,
                              ),
                              child: const Text('Track'),
                            ),
                            FilledButton.tonal(
                              onPressed: () => model.submitReview(
                                orderId: order.id,
                                rating: 5,
                                note: 'Loved the timing and the textures.',
                              ),
                              child: const Text('Rate & review'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
