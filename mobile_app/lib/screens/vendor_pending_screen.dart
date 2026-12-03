import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/wireframe_widgets.dart';

class VendorPendingScreen extends StatelessWidget {
  const VendorPendingScreen({super.key});

  void _signOut(BuildContext context, AppState state) {
    state.signOut();
    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (r) => false);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final application = state.currentVendorApplication;
    final approved = state.vendorStatus == VendorStatus.approved;
    final pending = state.vendorStatus == VendorStatus.pending;

    return WireframeShell(
      appBar: const ContextualHeader(
        title: 'Seller Application',
        subtitle: 'Homemade maker review',
        trailingBadge: 'VENDOR',
      ),
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.pageMargin),
        children: [
          WireframeCard(
            color: approved
                ? AppColors.secondaryContainer
                : AppColors.tertiaryContainer,
            borderColor: approved ? AppColors.primary : AppColors.outline,
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      approved
                          ? Icons.verified_outlined
                          : Icons.hourglass_top_outlined,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        approved
                            ? 'Your storefront is approved'
                            : pending
                                ? 'Application under review'
                                : 'Start your seller application',
                        style: AppTypography.titleMd(),
                      ),
                    ),
                    MonoTagBadge(
                      text: approved
                          ? 'APPROVED'
                          : pending
                              ? 'PENDING'
                              : 'NOT STARTED',
                      backgroundColor: AppColors.surfaceContainerLowest,
                      textColor: AppColors.primary,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  approved
                      ? 'The vendor dashboard is unlocked. You can publish listings and manage orders.'
                      : pending
                          ? 'Our team checks your shop details, FSSAI / maker ID, and payout UPI before unlocking the dashboard.'
                          : 'Complete the seller onboarding form to submit your shop for approval.',
                  style: AppTypography.bodySm(),
                ),
              ],
            ),
          ),

          if (application != null) ...[
            const SizedBox(height: AppSpacing.md),
            Text('Application Summary', style: AppTypography.titleMd()),
            const SizedBox(height: AppSpacing.sm),
            WireframeCard(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SummaryRow(label: 'SHOP', value: application.shopName),
                  _SummaryRow(label: 'MAKER', value: application.ownerName),
                  _SummaryRow(label: 'CATEGORY', value: application.category),
                  _SummaryRow(
                    label: 'AREA',
                    value: '${application.area} · ${application.pincode}',
                  ),
                  _SummaryRow(
                    label: 'RANGE',
                    value: '${application.rangeKm} km delivery radius',
                  ),
                  _SummaryRow(
                    label: 'VERIFICATION',
                    value: application.badgeLabel,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    application.verificationSummary,
                    style: AppTypography.bodySm(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text('Review Timeline', style: AppTypography.titleMd()),
            const SizedBox(height: AppSpacing.sm),
            WireframeCard(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                children: [
                  _TimelineStep(
                    icon: Icons.check_circle,
                    title: 'Application submitted',
                    subtitle: 'Shop details and payout UPI received',
                    active: true,
                  ),
                  _TimelineStep(
                    icon: pending
                        ? Icons.radio_button_checked
                        : Icons.check_circle,
                    title: 'Verification in progress',
                    subtitle: 'Admin reviews documents and local coverage',
                    active: true,
                  ),
                  _TimelineStep(
                    icon: approved
                        ? Icons.check_circle
                        : Icons.radio_button_unchecked,
                    title: 'Storefront approved',
                    subtitle: 'Vendor dashboard and listings unlock',
                    active: approved,
                    last: true,
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: AppSpacing.md),

          if (approved)
            PrimaryButton(
              icon: Icons.dashboard,
              label: 'Open Vendor Dashboard',
              onPressed: () => Navigator.pushNamedAndRemoveUntil(
                context,
                AppRoutes.vendorDashboard,
                (r) => false,
              ),
            )
          else
            PrimaryButton(
              icon: Icons.edit_outlined,
              label: application == null
                  ? 'Start Seller Onboarding'
                  : 'Edit Application',
              onPressed: () => Navigator.pushNamed(
                context,
                AppRoutes.vendorOnboarding,
              ),
            ),

          const SizedBox(height: AppSpacing.sm),

          SecondaryButton(
            icon: Icons.workspace_premium_outlined,
            label: 'View Seller Plans',
            onPressed: () =>
                Navigator.pushNamed(context, AppRoutes.sellerPlans),
          ),

          const SizedBox(height: AppSpacing.sm),

          TextButton(
            onPressed: () => _signOut(context, state),
            child: Text(
              'Sign Out',
              style: AppTypography.labelLg(color: AppColors.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;

  const _SummaryRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 94,
            child: Text(label, style: AppTypography.labelSm()),
          ),
          Expanded(
            child: Text(value, style: AppTypography.bodySm()),
          ),
        ],
      ),
    );
  }
}

class _TimelineStep extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool active;
  final bool last;

  const _TimelineStep({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.active,
    this.last = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: last ? 0 : AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 20,
            color: active ? AppColors.primary : AppColors.onSurfaceVariant,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.titleMd(
                    color: active
                        ? AppColors.onSurface
                        : AppColors.onSurfaceVariant,
                  ),
                ),
                Text(subtitle, style: AppTypography.bodySm()),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
