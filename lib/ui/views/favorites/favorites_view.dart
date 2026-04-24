import 'package:dinedrop/app/app_router.dart';
import 'package:dinedrop/ui/widgets/app_widgets.dart';
import 'package:dinedrop/viewmodels/orders_viewmodels.dart';
import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

class FavoritesView extends StatelessWidget {
  const FavoritesView({super.key});

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<FavoritesViewModel>.reactive(
      viewModelBuilder: FavoritesViewModel.new,
      onViewModelReady: (model) => model.initialise(),
      builder: (context, model, child) => ScreenScaffold(
        title: 'Favorites',
        showBackButton: true,
        child: model.isBusy
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  const SectionTitle('Saved restaurants'),
                  const SizedBox(height: 14),
                  if (model.favoriteRestaurants.isEmpty)
                    const GlassPanel(child: Text('Favorite restaurants will collect here.'))
                  else
                    ...model.favoriteRestaurants.map(
                      (restaurant) => Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: RestaurantCard(
                          restaurant: restaurant,
                          onTap: () => Navigator.pushNamed(
                            context,
                            AppRoutes.restaurant,
                            arguments: restaurant,
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(height: 20),
                  const SectionTitle('Saved dishes'),
                  const SizedBox(height: 14),
                  if (model.favoriteFoods.isEmpty)
                    const GlassPanel(child: Text('Tap the heart on any dish to save it.'))
                  else
                    ...model.favoriteFoods.map(
                      (food) => Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: GlassPanel(
                          child: ListTile(
                            title: Text(food.title),
                            subtitle: Text(food.description),
                            trailing: const Icon(Icons.favorite_rounded),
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
