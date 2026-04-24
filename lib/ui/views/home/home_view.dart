import 'package:carousel_slider/carousel_slider.dart';
import 'package:dinedrop/app/app_router.dart';
import 'package:dinedrop/ui/widgets/app_widgets.dart';
import 'package:dinedrop/viewmodels/home_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<HomeViewModel>.reactive(
      viewModelBuilder: HomeViewModel.new,
      onViewModelReady: (model) => model.initialise(),
      builder: (context, model, child) => ScreenScaffold(
        bottomNavigationBar: GlassPanel(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          child: NavigationBar(
            selectedIndex: 0,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(Icons.favorite_border_rounded),
                label: 'Saved',
              ),
              NavigationDestination(
                icon: Icon(Icons.receipt_long_outlined),
                label: 'Orders',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline_rounded),
                label: 'Profile',
              ),
            ],
            onDestinationSelected: (index) {
              if (index == 1) {
                Navigator.pushNamed(context, AppRoutes.favorites);
              } else if (index == 2) {
                Navigator.pushNamed(context, AppRoutes.orders);
              } else if (index == 3) {
                Navigator.pushNamed(context, AppRoutes.profile);
              }
            },
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => Navigator.pushNamed(context, AppRoutes.cart),
          icon: const Icon(Icons.shopping_bag_outlined),
          label: const Text('Cart'),
        ),
        child: model.isBusy
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: BrandLockup(
                          iconSize: 46,
                          compact: true,
                          caption: 'Food delivery with a warm modern edge',
                        ),
                      ),
                      // SizedBox(width: 12),
                      // BrandBadge(label: '30 min drop'),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: GlassPanel(
                          child: Row(
                            children: [
                              const Icon(Icons.location_on_outlined),
                              const SizedBox(width: 15),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Current location',
                                      style: Theme.of(
                                        context,
                                      ).textTheme.labelMedium,
                                    ),
                                    Text(
                                      model.currentLocation,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      IconButton.filledTonal(
                        onPressed: () =>
                            Navigator.pushNamed(context, AppRoutes.favorites),
                        icon: const Icon(Icons.favorite_border_rounded),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filledTonal(
                        onPressed: () =>
                            Navigator.pushNamed(context, AppRoutes.orders),
                        icon: const Icon(Icons.receipt_long_outlined),
                      ),
                      const SizedBox(width: 8),
                    ],
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    onChanged: model.updateSearch,
                    decoration: const InputDecoration(
                      hintText: 'Search restaurants or cuisines',
                      prefixIcon: Icon(Icons.search_rounded),
                    ),
                  ),
                  const SizedBox(height: 24),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(28),
                    child: CarouselSlider(
                      options: CarouselOptions(
                        height: 160,
                        autoPlay: true,
                        viewportFraction: 1,
                        enlargeCenterPage: false,
                        autoPlayAnimationDuration: const Duration(
                          milliseconds: 550,
                        ),
                        autoPlayCurve: Curves.easeOutCubic,
                      ),
                      items: const [
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 2),
                          child: PromoBanner(
                            title: '15% off tonight',
                            subtitle: 'Use DROP15 on orders over PKR 2,500.',
                            colors: [Color(0xFFFF6B3D), Color(0xFFFFA94D)],
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 2),
                          child: PromoBanner(
                            title: 'Free delivery',
                            subtitle:
                                'Healthy picks and late-night bowls included.',
                            colors: [Color(0xFF4ECDC4), Color(0xFF2E86AB)],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  const SectionTitle('Categories'),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 48,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemBuilder: (context, index) {
                        final category = model.categories[index];
                        final selected =
                            model.selectedCategory == category.title;
                        return ChoiceChip(
                          label: Text(category.title),
                          selected: selected,
                          onSelected: (_) =>
                              model.updateCategory(category.title),
                        );
                      },
                      separatorBuilder: (context, index) =>
                          const SizedBox(width: 10),
                      itemCount: model.categories.length,
                    ),
                  ),
                  const SizedBox(height: 26),
                  const SectionTitle('Top Restaurants'),
                  const SizedBox(height: 14),
                  ...model.restaurants.map(
                    (restaurant) => Padding(
                      padding: const EdgeInsets.only(bottom: 16),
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
                ],
              ),
      ),
    );
  }
}
