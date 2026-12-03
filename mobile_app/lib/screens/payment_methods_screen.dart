import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/wireframe_widgets.dart';

class PaymentMethodsScreen extends StatelessWidget {
  const PaymentMethodsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return WireframeShell(
      appBar: const ContextualHeader(
        title: 'Payment Methods',
        subtitle: 'Saved ways to pay local makers',
        trailingBadge: 'SECURE',
      ),
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.pageMargin),
        children: [
          Text('Saved Methods', style: AppTypography.titleMd()),
          const SizedBox(height: AppSpacing.sm),
          _PaymentMethodTile(
            icon: Icons.qr_code_2,
            title: 'UPI · meera@okaxis',
            subtitle: 'GPay / PhonePe / Paytm · Instant settlement',
            badge: 'PRIMARY',
            onTap: () => showAppToast(context, 'UPI is your primary method'),
          ),
          const SizedBox(height: AppSpacing.sm),
          _PaymentMethodTile(
            icon: Icons.credit_card,
            title: 'Visa ending in 4242',
            subtitle: 'Expires 08/28 · Saved card',
            onTap: () => showAppToast(context, 'Visa 4242 selected'),
          ),
          const SizedBox(height: AppSpacing.sm),
          _PaymentMethodTile(
            icon: Icons.payments_outlined,
            title: 'Cash on Pickup / Delivery',
            subtitle: 'Pay the maker directly at handoff',
            onTap: () => showAppToast(context, 'Cash on handoff selected'),
          ),
          const SizedBox(height: AppSpacing.md),
          WireframeCard(
            onTap: () => showAppToast(
              context,
              'Card vault ready — add a card for local checkout',
            ),
            color: AppColors.surfaceContainerLow,
            borderColor: AppColors.outline,
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm + 2),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.add, size: 18),
                const SizedBox(width: AppSpacing.xs),
                Text('Add New Card', style: AppTypography.labelLg()),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Payments are collected at checkout. No card is charged from this settings screen.',
            textAlign: TextAlign.center,
            style: AppTypography.bodySm(color: AppColors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _PaymentMethodTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String? badge;
  final VoidCallback onTap;

  const _PaymentMethodTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    return WireframeCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Row(
        children: [
          Icon(icon, size: 22, color: AppColors.primary),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTypography.titleMd()),
                Text(subtitle, style: AppTypography.bodySm()),
              ],
            ),
          ),
          if (badge != null) MonoTagBadge(text: badge!),
          const SizedBox(width: AppSpacing.xs),
          const Icon(
            Icons.chevron_right,
            size: 20,
            color: AppColors.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}
