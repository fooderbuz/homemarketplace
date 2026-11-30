import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/wireframe_widgets.dart';

class VendorAdminDashboardScreen extends StatefulWidget {
  const VendorAdminDashboardScreen({super.key});

  @override
  State<VendorAdminDashboardScreen> createState() =>
      _VendorAdminDashboardScreenState();
}

class _VendorAdminDashboardScreenState
    extends State<VendorAdminDashboardScreen> {
  int _navIndex = 0; // 0: Dashboard, 1: Orders, 2: Products, 3: Payouts

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final listings = state.items.take(4).toList();

    return WireframeShell(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(64),
        child: Container(
          color: AppColors.surface,
          child: SafeArea(
            bottom: false,
            child: Container(
              height: 64,
              padding:
                  const EdgeInsets.symmetric(horizontal: AppSpacing.pageMargin),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(
                  bottom: BorderSide(color: AppColors.outlineVariant),
                ),
              ),
              child: Row(
                children: [
                  WireframeIconButton(
                    icon: Icons.arrow_back,
                    onPressed: () => Navigator.pushNamedAndRemoveUntil(
                      context,
                      AppRoutes.profile,
                      (r) => false,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                state.vendorShopName,
                                style: AppTypography.headlineMd(),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            GestureDetector(
                              onTap: state.toggleVendorShopOpen,
                              child: MonoTagBadge(
                                text: state.vendorShopOpen ? 'OPEN' : 'PAUSED',
                                backgroundColor: state.vendorShopOpen
                                    ? AppColors.secondaryContainer
                                    : AppColors.tertiaryContainer,
                                textColor: state.vendorShopOpen
                                    ? AppColors.onSecondaryContainer
                                    : AppColors.onTertiaryContainer,
                                borderColor: null,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          '${state.selectedArea}, ${state.vendorCity} · ${state.vendorRangeKm} km zone',
                          style: AppTypography.bodySm(),
                        ),
                      ],
                    ),
                  ),
                  WireframeIconButton(
                    icon: Icons.add,
                    onPressed: () =>
                        Navigator.pushNamed(context, AppRoutes.addProduct),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.surfaceContainerLowest,
          border: Border(
            top: BorderSide(color: AppColors.outlineVariant),
          ),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 62,
            child: Row(
              children: [
                _VendorNavItem(
                  icon: Icons.dashboard,
                  label: 'Dashboard',
                  active: _navIndex == 0,
                  onTap: () => setState(() => _navIndex = 0),
                ),
                _VendorNavItem(
                  icon: Icons.receipt_long,
                  label: 'Orders',
                  active: _navIndex == 1,
                  onTap: () => setState(() => _navIndex = 1),
                ),
                _VendorNavItem(
                  icon: Icons.inventory_2_outlined,
                  label: 'Products',
                  active: _navIndex == 2,
                  onTap: () =>
                      Navigator.pushNamed(context, AppRoutes.addProduct),
                ),
                _VendorNavItem(
                  icon: Icons.account_balance_wallet_outlined,
                  label: 'Payouts',
                  active: _navIndex == 3,
                  onTap: () => setState(() => _navIndex = 3),
                ),
              ],
            ),
          ),
        ),
      ),
      child: _navIndex == 3
          ? _PayoutsView(state: state)
          : ListView(
              padding: const EdgeInsets.all(AppSpacing.pageMargin),
              children: [
                // Today's Summary Metrics
                Row(
                  children: [
                    const Expanded(
                      child: _MetricCard(label: 'SALES TODAY', value: '₹4,860'),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: _MetricCard(
                        label: 'ORDERS',
                        value: '${state.orders.length + 4}',
                        valueColor: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    const Expanded(
                      child: _MetricCard(label: 'RATING', value: '4.9 ★'),
                    ),
                  ],
                ),

                const SizedBox(height: AppSpacing.md),

                // Active Orders Queue
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Incoming Orders (${state.orders.length})',
                      style: AppTypography.titleMd(),
                    ),
                    GestureDetector(
                      onTap: () => setState(() => _navIndex = 1),
                      child: Text(
                        'View All',
                        style: AppTypography.labelLg(color: AppColors.primary),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),

                for (final order in state.orders.take(_navIndex == 1 ? 10 : 2)) ...[
                  WireframeCard(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '#${order.id} · ${order.timeLabel}',
                              style: AppTypography.labelSm(),
                            ),
                            MonoTagBadge(
                              text: order.status,
                              backgroundColor: order.status == 'PREPARING'
                                  ? AppColors.tertiaryContainer
                                  : AppColors.secondaryContainer,
                              textColor: order.status == 'PREPARING'
                                  ? AppColors.onTertiaryContainer
                                  : AppColors.onSecondaryContainer,
                              borderColor: null,
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(order.summary, style: AppTypography.titleMd()),
                        Text(
                          '${order.customerName} · ${order.customerArea} · ${order.paymentMethod}',
                          style: AppTypography.bodySm(),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Container(
                          padding: const EdgeInsets.only(top: AppSpacing.xs),
                          decoration: const BoxDecoration(
                            border: Border(
                              top: BorderSide(color: AppColors.outlineVariant),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('₹${order.totalInr}',
                                  style: AppTypography.monoMd()),
                              if (order.status == 'PREPARING')
                                ElevatedButton(
                                  onPressed: () {
                                    state.markVendorOrderReady(order.id);
                                    showAppToast(
                                      context,
                                      'Order #${order.id} marked ready for delivery',
                                    );
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    foregroundColor: AppColors.onPrimary,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(
                                          AppRadius.md),
                                    ),
                                  ),
                                  child: Text(
                                    'Mark Ready',
                                    style: AppTypography.labelLg(
                                      color: AppColors.onPrimary,
                                    ),
                                  ),
                                )
                              else
                                OutlinedButton(
                                  onPressed: () => Navigator.pushNamed(
                                    context,
                                    AppRoutes.deliveryStatus,
                                    arguments: order.id,
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    backgroundColor:
                                        AppColors.surfaceContainerLow,
                                    side: const BorderSide(
                                        color: AppColors.outlineVariant),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(
                                          AppRadius.md),
                                    ),
                                  ),
                                  child: Text('Track Rider',
                                      style: AppTypography.labelLg()),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],

                if (_navIndex == 0) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Your Listings', style: AppTypography.titleMd()),
                      Text('${state.items.length} ACTIVE',
                          style: AppTypography.labelSm()),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(color: AppColors.outlineVariant),
                    ),
                    child: Column(
                      children: [
                        for (int i = 0; i < listings.length; i++) ...[
                          if (i > 0)
                            const Divider(
                                height: 1, color: AppColors.outlineVariant),
                          Padding(
                            padding: const EdgeInsets.all(AppSpacing.sm),
                            child: Row(
                              children: [
                                WireframeImage(
                                  url: listings[i].imageUrl,
                                  width: 48,
                                  height: 48,
                                  borderRadius: AppRadius.sm,
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(listings[i].title,
                                          style: AppTypography.titleMd()),
                                      Text(
                                        '₹${listings[i].priceInr} · ${listings[i].stock} in stock · ${state.vendorRangeKm} km',
                                        style: AppTypography.bodySm(),
                                      ),
                                    ],
                                  ),
                                ),
                                OutlinedButton(
                                  onPressed: () => Navigator.pushNamed(
                                    context,
                                    AppRoutes.addProduct,
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    backgroundColor:
                                        AppColors.surfaceContainerLow,
                                    side: const BorderSide(
                                        color: AppColors.outlineVariant),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(
                                          AppRadius.md),
                                    ),
                                  ),
                                  child: Text('Edit',
                                      style: AppTypography.labelSm()),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  PrimaryButton(
                    icon: Icons.add,
                    label: 'List New Homemade Item',
                    onPressed: () =>
                        Navigator.pushNamed(context, AppRoutes.addProduct),
                  ),
                ],
              ],
            ),
    );
  }
}

class _PayoutsView extends StatelessWidget {
  final AppState state;

  const _PayoutsView({required this.state});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.pageMargin),
      children: [
        WireframeCard(
          color: AppColors.primary,
          borderColor: AppColors.primary,
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('WEEKLY SETTLEMENT',
                  style: AppTypography.labelSm(color: AppColors.onPrimary)),
              const SizedBox(height: 4),
              Text('₹18,420',
                  style: AppTypography.headlineLg(color: AppColors.onPrimary)),
              const SizedBox(height: 4),
              Text(
                'Payout UPI: ${state.vendorUpiId} · Next payout Fri 6 PM',
                style: AppTypography.bodySm(color: AppColors.onPrimary),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _MetricCard({
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return WireframeCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTypography.labelSm()),
          const SizedBox(height: 2),
          Text(
            value,
            style: AppTypography.monoHeadlineMd(
              color: valueColor ?? AppColors.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

class _VendorNavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _VendorNavItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.primary : AppColors.onSurfaceVariant;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 22, color: color),
            const SizedBox(height: 3),
            Text(label, style: AppTypography.labelSm(color: color)),
          ],
        ),
      ),
    );
  }
}
