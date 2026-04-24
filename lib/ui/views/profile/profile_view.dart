import 'package:dinedrop/models/models.dart';
import 'package:dinedrop/ui/widgets/app_widgets.dart';
import 'package:dinedrop/viewmodels/profile_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:stacked/stacked.dart';

class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ViewModelBuilder<ProfileViewModel>.reactive(
      viewModelBuilder: ProfileViewModel.new,
      builder: (context, model, child) => Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          leading: IconButton(
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          title: const BrandedAppBarTitle(title: 'Profile'),
        ),
        body: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                theme.colorScheme.primary.withValues(alpha: 0.10),
                theme.scaffoldBackgroundColor,
              ],
            ),
          ),
          child: SafeArea(
            top: false,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                GlassPanel(
                  child: Row(
                    children: [
                      const BrandMark(size: 72),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              model.displayName,
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(model.email, style: theme.textTheme.bodyLarge),
                            const SizedBox(height: 4),
                            Text(
                              model.phone,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ).animate().fadeIn().slideY(begin: 0.04),
                const SizedBox(height: 12),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: BrandBadge(label: 'Trusted Dine&Drop member'),
                ),
                const SizedBox(height: 18),
                _ProfileOptionTile(
                  icon: Icons.favorite_border_rounded,
                  title: 'Favorites',
                  onTap: model.openFavorites,
                ),
                const SizedBox(height: 14),
                _ProfileOptionTile(
                  icon: Icons.receipt_long_outlined,
                  title: 'Orders',
                  onTap: model.openOrders,
                ),
                const SizedBox(height: 14),
                _ProfileOptionTile(
                  icon: Icons.location_on_outlined,
                  title: 'Saved Addresses',
                  onTap: () => _showAddresses(context, model.addresses),
                ),
                const SizedBox(height: 28),
                PremiumButton(
                  label: 'Logout',
                  icon: Icons.logout_rounded,
                  onPressed: model.logout,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showAddresses(
    BuildContext context,
    List<Address> addresses,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => GlassPanel(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Saved Addresses',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 16),
            if (addresses.isEmpty)
              const Text('No saved addresses')
            else
              ...addresses.map(
                (address) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      color: Theme.of(context)
                          .colorScheme
                          .surfaceContainerHighest
                          .withValues(alpha: 0.8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          address.label,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        Text(address.fullText),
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

class _ProfileOptionTile extends StatelessWidget {
  const _ProfileOptionTile({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      padding: EdgeInsets.zero,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 10,
        ),
        leading: Icon(icon, size: 28),
        title: Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        trailing: const Icon(Icons.chevron_right_rounded, size: 30),
        onTap: onTap,
      ),
    ).animate().fadeIn().slideX(begin: 0.03);
  }
}
