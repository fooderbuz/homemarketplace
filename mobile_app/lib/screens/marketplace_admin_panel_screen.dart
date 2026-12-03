import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/wireframe_widgets.dart';

class MarketplaceAdminPanelScreen extends StatefulWidget {
  const MarketplaceAdminPanelScreen({super.key});

  @override
  State<MarketplaceAdminPanelScreen> createState() =>
      _MarketplaceAdminPanelScreenState();
}

class _MarketplaceAdminPanelScreenState
    extends State<MarketplaceAdminPanelScreen> {
  int _navIndex = 0; // 0: Overview, 1: Vendors, 2: Catalog, 3: Zones
  int _tabIndex = 0; // 0: Approvals, 1: Listings, 2: Reports, 3: Zones

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final pendingApps = state.vendorApplications;

    return WireframeShell(
      appBar: ContextualHeader(
        title: 'Homemade Admin',
        subtitle: 'Bengaluru, Karnataka · 5 Active Zones',
        trailingBadge: 'ADMIN',
        onBack: () => Navigator.maybePop(context),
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
                _AdminNavTile(
                  icon: Icons.admin_panel_settings,
                  label: 'Overview',
                  active: _navIndex == 0,
                  onTap: () => setState(() {
                    _navIndex = 0;
                    _tabIndex = 0;
                  }),
                ),
                _AdminNavTile(
                  icon: Icons.groups_outlined,
                  label: 'Vendors',
                  active: _navIndex == 1,
                  onTap: () => setState(() {
                    _navIndex = 1;
                    _tabIndex = 0;
                  }),
                ),
                _AdminNavTile(
                  icon: Icons.inventory_2_outlined,
                  label: 'Catalog',
                  active: _navIndex == 2,
                  onTap: () => setState(() {
                    _navIndex = 2;
                    _tabIndex = 1;
                  }),
                ),
                _AdminNavTile(
                  icon: Icons.map_outlined,
                  label: 'Zones',
                  active: _navIndex == 3,
                  onTap: () => setState(() {
                    _navIndex = 3;
                    _tabIndex = 3;
                  }),
                ),
              ],
            ),
          ),
        ),
      ),
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.pageMargin),
        children: [
          // Platform KPIs
          Row(
            children: [
              Expanded(
                child: _KpiTile(
                  label: 'MAKERS',
                  value: '${state.totalApprovedMakers}',
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _KpiTile(
                  label: 'PENDING KYC',
                  value: '${state.pendingKycCount}',
                  valueColor: AppColors.primary,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              const Expanded(
                child: _KpiTile(label: 'GMV TODAY', value: '₹1.42L'),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.md),

          // Moderation Tabs
          Container(
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: AppColors.outlineVariant),
              ),
            ),
            child: Row(
              children: [
                _AdminTab(
                  label: 'Approvals (${state.pendingKycCount})',
                  selected: _tabIndex == 0,
                  onTap: () => setState(() => _tabIndex = 0),
                ),
                _AdminTab(
                  label: 'Listings',
                  selected: _tabIndex == 1,
                  onTap: () => setState(() => _tabIndex = 1),
                ),
                _AdminTab(
                  label: 'Reports (2)',
                  selected: _tabIndex == 2,
                  onTap: () => setState(() => _tabIndex = 2),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          if (_tabIndex == 0)
            for (final app in pendingApps) ...[
              WireframeCard(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        WireframeImage(
                          url: app.imageUrl,
                          width: 48,
                          height: 48,
                          borderRadius: AppRadius.sm,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(app.shopName, style: AppTypography.titleMd()),
                              Text(
                                '${app.area} · ${app.pincode} · ${app.rangeKm} km',
                                style: AppTypography.bodySm(),
                              ),
                            ],
                          ),
                        ),
                        MonoTagBadge(
                          text: app.approved ? 'APPROVED' : app.badgeLabel,
                          backgroundColor: app.approved || app.badgeLabel == 'ID OK'
                              ? AppColors.secondaryContainer
                              : AppColors.tertiaryContainer,
                          textColor: app.approved || app.badgeLabel == 'ID OK'
                              ? AppColors.onSecondaryContainer
                              : AppColors.onTertiaryContainer,
                          borderColor: null,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(app.verificationSummary, style: AppTypography.bodySm()),
                    const SizedBox(height: AppSpacing.sm),
                    Container(
                      padding: const EdgeInsets.only(top: AppSpacing.xs),
                      decoration: const BoxDecoration(
                        border: Border(
                          top: BorderSide(color: AppColors.outlineVariant),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: SecondaryButton(
                              minHeight: 38,
                              label: 'Review Docs',
                              onPressed: () => showAppToast(
                                context,
                                '${app.shopName}: ${app.badgeLabel} verified',
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: PrimaryButton(
                              minHeight: 38,
                              label: app.approved ? 'Approved ✓' : 'Approve Maker',
                              onPressed: app.approved
                                  ? null
                                  : () {
                                      state.approveVendorApplication(app.id);
                                      showAppToast(
                                        context,
                                        'Approved ${app.shopName}',
                                      );
                                    },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
            ]
          else if (_tabIndex == 1)
            for (final item in state.items) ...[
              WireframeCard(
                onTap: () => Navigator.pushNamed(
                  context,
                  AppRoutes.itemDetails,
                  arguments: item.id,
                ),
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Row(
                  children: [
                    WireframeImage(
                      url: item.imageUrl,
                      width: 44,
                      height: 44,
                      borderRadius: AppRadius.sm,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.title, style: AppTypography.titleMd()),
                          Text(
                            '${item.vendorName} · ₹${item.priceInr} · ${item.stock} left',
                            style: AppTypography.bodySm(),
                          ),
                        ],
                      ),
                    ),
                    const MonoTagBadge(text: 'LIVE'),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
            ]
          else if (_tabIndex == 2)
            Column(
              children: const [
                WireframeCard(
                  padding: EdgeInsets.all(AppSpacing.sm),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Report #R-104 · Late Pickup'),
                          MonoTagBadge(text: 'OPEN'),
                        ],
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Pickup window adjusted from 5 PM to 6 PM for Order #HH-4812.',
                      ),
                    ],
                  ),
                ),
                SizedBox(height: AppSpacing.sm),
                WireframeCard(
                  padding: EdgeInsets.all(AppSpacing.sm),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Report #R-103 · Photo Check'),
                          MonoTagBadge(text: 'RESOLVED'),
                        ],
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Verified homemade product photography for Clay & Kiln.',
                      ),
                    ],
                  ),
                ),
              ],
            )
          else
            Column(
              children: [
                for (final zone in state.neighborhoods) ...[
                  WireframeCard(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 20,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(zone.name, style: AppTypography.titleMd()),
                              Text(
                                '${zone.pincode} · ${zone.activeMakers} active makers',
                                style: AppTypography.bodySm(),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '${zone.distanceKm} km',
                          style: AppTypography.labelSm(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
              ],
            ),

          const SizedBox(height: AppSpacing.sm),

          // Active Bengaluru Service Zones
          WireframeCard(
            color: AppColors.surfaceContainerLow,
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Bengaluru Service Zones',
                        style: AppTypography.titleMd()),
                    Text(
                      '5 ACTIVE',
                      style: AppTypography.labelSm(color: AppColors.primary),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Indiranagar (560038), Koramangala (560034), Jayanagar (560011), HSR Layout (560102), Malleshwaram (560003)',
                  style: AppTypography.bodySm(),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          SecondaryButton(
            icon: Icons.logout,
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

class _KpiTile extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _KpiTile({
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

class _AdminTab extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _AdminTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: selected ? AppColors.primary : Colors.transparent,
                width: 2,
              ),
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: AppTypography.labelLg(
              color: selected ? AppColors.primary : AppColors.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

class _AdminNavTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _AdminNavTile({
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
