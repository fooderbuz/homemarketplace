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

  void _showAlertsSheet(BuildContext context) {
    var pickupAlerts = true;
    var dropAlerts = true;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surfaceContainerLowest,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Pickup & Drop Alerts', style: AppTypography.headlineMd()),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Choose which local order updates you want to receive.',
                style: AppTypography.bodySm(),
              ),
              const SizedBox(height: AppSpacing.sm),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                activeColor: AppColors.primary,
                title: Text('Pickup reminders',
                    style: AppTypography.titleMd()),
                subtitle: Text('When your order is ready to collect',
                    style: AppTypography.bodySm()),
                value: pickupAlerts,
                onChanged: (v) => setSheetState(() => pickupAlerts = v),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                activeColor: AppColors.primary,
                title: Text('Drop-off updates', style: AppTypography.titleMd()),
                subtitle: Text('When the courier is nearby',
                    style: AppTypography.bodySm()),
                value: dropAlerts,
                onChanged: (v) => setSheetState(() => dropAlerts = v),
              ),
              const SizedBox(height: AppSpacing.sm),
              PrimaryButton(
                label: 'Save Alert Preferences',
                onPressed: () {
                  Navigator.pop(ctx);
                  showAppToast(context, 'Alert preferences saved');
                },
              ),
            ],
          ),
        ),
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
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: AppSpacing.xs,
                        runSpacing: 2,
                        children: [
                          Text(
                            state.userName,
                            style: AppTypography.headlineMd(),
                          ),
                          MonoTagBadge(
                            text: state.roleLabel,
                            backgroundColor: AppColors.secondaryContainer,
                            textColor: AppColors.onSecondaryContainer,
                            borderColor: null,
                          ),
                        ],
                      ),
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
                  onTap: () => Navigator.pushNamed(
                    context,
                    AppRoutes.paymentMethods,
                  ),
                ),
                const Divider(height: 1, color: AppColors.outlineVariant),
                _ProfileNavTile(
                  icon: Icons.notifications_outlined,
                  label: 'Pickup & Drop Alerts',
                  onTap: () => _showAlertsSheet(context),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          // Become a Maker CTA
          WireframeCard(
            color: AppColors.surfaceContainerLow,
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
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
                        'Create a vendor account to open a local storefront.',
                        style: AppTypography.bodySm(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                OutlinedButton(
                  onPressed: () => Navigator.pushNamed(
                    context,
                    AppRoutes.signUp,
                    arguments: UserRole.vendor,
                  ),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: AppColors.surfaceContainerLowest,
                    side: const BorderSide(color: AppColors.outlineVariant),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                  ),
                  child: Text(
                    'Become a Maker',
                    style: AppTypography.labelLg(),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          SecondaryButton(
            label: 'Sign Out',
            onPressed: () {
              state.signOut();
              Navigator.pushNamedAndRemoveUntil(
                context,
                AppRoutes.login,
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
