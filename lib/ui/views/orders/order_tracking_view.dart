import 'package:dinedrop/models/models.dart';
import 'package:dinedrop/ui/widgets/app_widgets.dart';
import 'package:dinedrop/viewmodels/orders_viewmodels.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:stacked/stacked.dart';

class OrderTrackingView extends StatelessWidget {
  const OrderTrackingView({super.key, required this.order});

  final FoodOrder order;

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<OrderTrackingViewModel>.reactive(
      viewModelBuilder: () => OrderTrackingViewModel(order),
      builder: (context, model, child) {
        final liveOrder = model.liveOrder;
        final stages = OrderStage.values;
        final currentIndex = stages.indexOf(liveOrder.stage);

        return ScreenScaffold(
          title: 'Order Tracking',
          showBackButton: true,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              SizedBox(
                height: 280,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: _isNativeMobile
                      ? GoogleMap(
                          initialCameraPosition: CameraPosition(
                            target: LatLng(order.address.latitude, order.address.longitude),
                            zoom: 13,
                          ),
                          markers: {
                            Marker(
                              markerId: const MarkerId('destination'),
                              position:
                                  LatLng(order.address.latitude, order.address.longitude),
                            ),
                            Marker(
                              markerId: const MarkerId('rider'),
                              position: LatLng(liveOrder.riderLat, liveOrder.riderLng),
                              icon: BitmapDescriptor.defaultMarkerWithHue(
                                BitmapDescriptor.hueAzure,
                              ),
                            ),
                          },
                        )
                      : Container(
                          color: Theme.of(context).colorScheme.surfaceContainerHighest,
                          child: Center(
                            child: Text(
                              'Map preview is enabled on Android and iOS builds.',
                              style: Theme.of(context).textTheme.titleMedium,
                              textAlign: TextAlign.center,
                            ),
                          ),
                          ),
                        ),
                ),
              const SizedBox(height: 20),
              ...stages.asMap().entries.map(
                (entry) => ListTile(
                  leading: CircleAvatar(
                    backgroundColor: entry.key <= currentIndex
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).colorScheme.surfaceContainerHighest,
                    child: Icon(
                      entry.key <= currentIndex ? Icons.check_rounded : Icons.circle_outlined,
                      color: entry.key <= currentIndex
                          ? Colors.white
                          : Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  title: Text(_label(entry.value)),
                  subtitle: Text(
                    entry.key == currentIndex
                        ? 'Current step in motion'
                        : entry.key < currentIndex
                            ? 'Completed'
                            : 'Waiting',
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _label(OrderStage stage) {
    switch (stage) {
      case OrderStage.placed:
        return 'Order placed';
      case OrderStage.preparing:
        return 'Preparing';
      case OrderStage.riderAssigned:
        return 'Rider assigned';
      case OrderStage.onTheWay:
        return 'On the way';
      case OrderStage.delivered:
        return 'Delivered';
    }
  }
}

bool get _isNativeMobile =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS);
