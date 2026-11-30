import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/wireframe_widgets.dart';

class UserProfileScreen extends StatelessWidget {
  const UserProfileScreen({super.key});

  void _editProfileDialog(BuildContext context, AppState state) {
    final nameCtrl = TextEditingController(text: state.userName);
    final emailCtrl = TextEditingController(text: state.userEmail);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceContainerLowest,
        title: Text('Edit Profile', style: AppTypography.headlineMd()),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Full Name'),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: emailCtrl,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              state.updateProfile(
                name: nameCtrl.text.trim(),
                email: emailCtrl.text.trim(),
                address: state.deliveryAddress,
                cityPin: state.deliveryCityPin,
              );
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.onPrimary,
            ),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final initials = state.userName
        .split(' ')
        .where((p) => p.isNotEmpty)
        .take(2)
        .map((p) => p[0].toUpperCase())
        .join();
    final activeOrdersCount =
        state.orders.where((o) => o.status != 'DELIVERED').length;

    return WireframeShell(
      appBar: const BuyerAppHeader(),
      bottomNavigationBar: const BuyerBottomNav(currentIndex: 3),
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.pageMargin),
        children: [
          // Identity Block
          WireframeCard(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.secondaryContainer,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.outlineVariant),
                  ),
                  child: Text(
                    initials.isEmpty ? 'MN' : initials,
                    style: AppTypography.headlineMd(
                      color: AppColors.onSecondaryContainer,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(state.userName, style: AppTypography.headlineMd()),
                      Text(
                        '${state.userEmail} · ${state.selectedArea}',
                        style: AppTypography.bodySm(),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                OutlinedButton(
                  onPressed: () => _editProfileDialog(context, state),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: AppColors.surfaceContainerLow,
                    side: const BorderSide(color: AppColors.outlineVariant),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                  ),
                  child: Text('Edit', style: AppTypography.labelLg()),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          // Activity Stats
          Row(
            children: [
              Expanded(
                child: _StatBox(
                  value: '${11 + state.orders.length}',
                  label: 'ORDERS',
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _StatBox(
                  value: '${state.vendors.length}',
                  label: 'MAKERS',
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _StatBox(
                  value: '$activeOrdersCount',
                  label: 'ACTIVE',
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.md),

          // Account Navigation List
          Container(
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: AppColors.outlineVariant),
            ),
            child: Column(
              children: [
                _ProfileNavTile(
                  icon: Icons.local_shipping_outlined,
                  label: 'Orders & Delivery Tracking',
                  onTap: () => Navigator.pushNamed(
                    context,
                    AppRoutes.deliveryStatus,
                  ),
                ),
                const Divider(height: 1, color: AppColors.outlineVariant),
                _ProfileNavTile(
                  icon: Icons.location_on_outlined,
                  label: 'Saved Cities & Areas',
                  onTap: () =>
                      Navigator.pushNamed(context, AppRoutes.location),
                ),
                const Divider(height: 1, color: AppColors.outlineVariant),
                _ProfileNavTile(
                  icon: Icons.credit_card,
                  label: 'Payment Methods',
                  onTap: () => Navigator.pushNamed(context, AppRoutes.payment),
                ),
                const Divider(height: 1, color: AppColors.outlineVariant),
                _ProfileNavTile(
                  icon: Icons.notifications_outlined,
                  label: 'Pickup & Drop Alerts',
                  onTap: () => Navigator.pushNamed(
                    context,
                    AppRoutes.deliveryStatus,
                  ),
                ),
                const Divider(height: 1, color: AppColors.outlineVariant),
                _ProfileNavTile(
                  icon: Icons.admin_panel_settings_outlined,
                  label: 'Marketplace Admin Panel',
                  onTap: () =>
                      Navigator.pushNamed(context, AppRoutes.adminPanel),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          // Sell Homemade Items CTA
          WireframeCard(
            color: AppColors.surfaceContainerLow,
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Sell your homemade goods',
                            style: AppTypography.titleMd(),
                          ),
                          Text(
                            'Open a local vendor storefront',
                            style: AppTypography.bodySm(),
                          ),
                        ],
                      ),
                    ),
                    OutlinedButton(
                      onPressed: () => Navigator.pushNamed(
                        context,
                        AppRoutes.vendorDashboard,
                      ),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: AppColors.surfaceContainerLowest,
                        side: const BorderSide(color: AppColors.outlineVariant),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                      ),
                      child: Text('Vendor Mode', style: AppTypography.labelLg()),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                GestureDetector(
                  onTap: () => Navigator.pushNamed(
                    context,
                    AppRoutes.vendorOnboarding,
                  ),
                  child: Text(
                    'New maker? Complete Seller Onboarding →',
                    style: AppTypography.labelLg(color: AppColors.primary)
                        .copyWith(decoration: TextDecoration.underline),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          SecondaryButton(
            label: 'Sign Out / View Splash',
            onPressed: () {
              state.signOut();
              Navigator.pushNamedAndRemoveUntil(
                context,
                AppRoutes.splash,
                (r) => false,
              );
            },
          ),
        ],
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String value;
  final String label;

  const _StatBox({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return WireframeCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        children: [
          Text(value, style: AppTypography.monoHeadlineMd()),
          const SizedBox(height: 2),
          Text(label, style: AppTypography.labelSm()),
        ],
      ),
    );
  }
}

class _ProfileNavTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ProfileNavTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm + 4,
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: AppColors.onSurfaceVariant),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: Text(label, style: AppTypography.titleMd())),
            const Icon(
              Icons.chevron_right,
              size: 20,
              color: AppColors.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}
