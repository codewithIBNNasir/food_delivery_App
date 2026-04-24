import 'package:dinedrop/app/app_router.dart';
import 'package:dinedrop/models/models.dart';
import 'package:dinedrop/ui/widgets/app_widgets.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class PlacingOrderView extends StatefulWidget {
  const PlacingOrderView({super.key, required this.order});

  final FoodOrder order;

  @override
  State<PlacingOrderView> createState() => _PlacingOrderViewState();
}

class _PlacingOrderViewState extends State<PlacingOrderView> {
  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(seconds: 5), () async {
      if (!mounted) {
        return;
      }
      await Navigator.pushReplacementNamed(
        context,
        AppRoutes.orderSummary,
        arguments: widget.order,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return ScreenScaffold(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: GlassPanel(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: 180,
                  child: Lottie.network(
                    'https://assets2.lottiefiles.com/packages/lf20_usmfx6bp.json',
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Confirming your order...',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                ),
                const SizedBox(height: 10),
                Text(
                  'We are sending your order to ${widget.order.restaurantName}.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
