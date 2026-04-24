import 'package:dinedrop/app/app_router.dart';
import 'package:dinedrop/models/models.dart';
import 'package:dinedrop/ui/widgets/app_widgets.dart';
import 'package:dinedrop/viewmodels/restaurant_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

class RestaurantView extends StatelessWidget {
  const RestaurantView({super.key, required this.restaurant});

  final Restaurant restaurant;

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<RestaurantViewModel>.reactive(
      viewModelBuilder: () => RestaurantViewModel(restaurant),
      builder: (context, model, child) => ScreenScaffold(
        title: restaurant.name,
        showBackButton: true,
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => Navigator.pushNamed(context, AppRoutes.cart),
          icon: const Icon(Icons.shopping_cart_checkout_rounded),
          label: const Text('View cart'),
        ),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Stack(
              children: [
                HeroImage(
                  tag: 'restaurant-${restaurant.id}',
                  imageUrl: restaurant.coverUrl,
                  height: 260,
                ),
                Positioned(
                  right: 18,
                  top: 18,
                  child: IconButton.filledTonal(
                    onPressed: model.toggleRestaurantFavorite,
                    icon: Icon(
                      model.isRestaurantFavorite()
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              restaurant.name,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
            ),
            const SizedBox(height: 8),
            Text(restaurant.description),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                Chip(label: Text('${restaurant.rating} rating')),
                Chip(label: Text(restaurant.deliveryTime)),
                Chip(label: Text(restaurant.isOpen ? 'Open now' : 'Closed')),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 42,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: model.tabs.length,
                separatorBuilder: (context, index) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final tab = model.tabs[index];
                  return ChoiceChip(
                    label: Text(tab),
                    selected: model.selectedTab == tab,
                    onSelected: (_) => model.selectTab(tab),
                  );
                },
              ),
            ),
            const SizedBox(height: 18),
            ...model.visibleItems.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: FoodTile(
                  item: item,
                  isFavorite: model.isFoodFavorite(item.id),
                  onFavorite: () => model.toggleFoodFavorite(item.id),
                  onAdd: () => model.addToCart(item),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
