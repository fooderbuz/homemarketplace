import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/wireframe_widgets.dart';

class SellerPricingPlansScreen extends StatefulWidget {
  const SellerPricingPlansScreen({super.key});

  @override
  State<SellerPricingPlansScreen> createState() =>
      _SellerPricingPlansScreenState();
}

class _SellerPricingPlansScreenState extends State<SellerPricingPlansScreen> {
  bool _yearly = false;

  static const List<_SellerPlan> _plans = [
    _SellerPlan(
      tag: 'STARTER',
      name: 'Free Plan',
      monthlyInr: 0,
      features: [
        'Up to 5 active homemade listings',
        '3 km neighborhood delivery radius',
        'Direct UPI & Cash on Pickup',
      ],
    ),
    _SellerPlan(
      tag: 'MOST POPULAR',
      name: 'Regular Plan',
      monthlyInr: 499,
      popular: true,
      features: [
        'Up to 30 products & local services',
        'Up to 10 km delivery radius',
        'Priority local search & 0% UPI fee',
      ],
    ),
    _SellerPlan(
      tag: 'PRO MAKER',
      name: 'Premium Plan',
      monthlyInr: 1299,
      features: [
        'Unlimited products & service bookings',
        'City-wide Bengaluru delivery coverage',
        'Featured maker badge & sales analytics',
      ],
    ),
  ];

  int _priceFor(_SellerPlan plan) {
    if (!_yearly || plan.monthlyInr == 0) return plan.monthlyInr;
    return (plan.monthlyInr * 0.8).round();
  }

  void _choosePlan(AppState state, _SellerPlan plan) {
    state.selectSellerPlan(
      plan.name,
      _priceFor(plan),
      yearly: _yearly,
    );
    showAppToast(context, '${plan.name} selected');

    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    } else {
      Navigator.pushReplacementNamed(context, AppRoutes.vendorOnboarding);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);

    return WireframeShell(
      appBar: const ContextualHeader(
        title: 'Seller Plans',
        subtitle: 'Grow your Homemade storefront',
        trailingBadge: '3 PLANS',
      ),
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.pageMargin),
        children: [
          // Billing Cycle Switch
          Container(
            padding: const EdgeInsets.all(AppSpacing.xs),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: AppColors.outlineVariant),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _BillingTab(
                    label: 'Monthly',
                    selected: !_yearly,
                    onTap: () => setState(() => _yearly = false),
                  ),
                ),
                Expanded(
                  child: _BillingTab(
                    label: 'Yearly (Save 20%)',
                    selected: _yearly,
                    onTap: () => setState(() => _yearly = true),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          ..._plans.map(
            (plan) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: _PlanCard(
                plan: plan,
                yearly: _yearly,
                current: state.sellerPlan == plan.name,
                priceInr: _priceFor(plan),
                onChoose: () => _choosePlan(state, plan),
              ),
            ),
          ),

          Text(
            'Switch plans or cancel anytime · Instant UPI settlements',
            textAlign: TextAlign.center,
            style: AppTypography.bodySm(color: AppColors.onSurface),
          ),
        ],
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  final _SellerPlan plan;
  final bool yearly;
  final bool current;
  final int priceInr;
  final VoidCallback onChoose;

  const _PlanCard({
    required this.plan,
    required this.yearly,
    required this.current,
    required this.priceInr,
    required this.onChoose,
  });

  @override
  Widget build(BuildContext context) {
    final price = _formatInr(priceInr);
    final period = plan.monthlyInr == 0
        ? 'free forever'
        : yearly
            ? 'per month · billed yearly'
            : 'per month';
    final cta = plan.monthlyInr == 0
        ? 'Start Free'
        : 'Choose ${plan.name.replaceAll(' Plan', '')} — $price/mo';

    return WireframeCard(
      borderColor:
          plan.popular ? AppColors.primary : AppColors.outlineVariant,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: [
                        if (plan.popular)
                          const MonoTagBadge(
                            text: 'MOST POPULAR',
                            backgroundColor: AppColors.secondaryContainer,
                            textColor: AppColors.onSecondaryContainer,
                            borderColor: null,
                          )
                        else
                          Text(plan.tag, style: AppTypography.labelSm()),
                        if (current)
                          const MonoTagBadge(
                            text: 'CURRENT',
                            backgroundColor: AppColors.tertiaryContainer,
                            textColor: AppColors.onTertiaryContainer,
                            borderColor: null,
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(plan.name, style: AppTypography.headlineMd()),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    price,
                    style: AppTypography.monoHeadlineMd(
                      color: plan.popular
                          ? AppColors.primary
                          : AppColors.onSurface,
                    ),
                  ),
                  Text(period, style: AppTypography.bodySm()),
                ],
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.sm),

          Container(height: 1, color: AppColors.outlineVariant),

          const SizedBox(height: AppSpacing.sm),

          ...plan.features.map(
            (feature) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle,
                    size: 18,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      feature,
                      style: AppTypography.bodySm(color: AppColors.onSurface),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.sm),

          if (plan.popular)
            PrimaryButton(label: cta, onPressed: onChoose)
          else
            SecondaryButton(label: cta, onPressed: onChoose),
        ],
      ),
    );
  }
}

class _BillingTab extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _BillingTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs + 2),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: AppTypography.labelLg(
            color: selected ? AppColors.onPrimary : AppColors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _SellerPlan {
  final String tag;
  final String name;
  final int monthlyInr;
  final List<String> features;
  final bool popular;

  const _SellerPlan({
    required this.tag,
    required this.name,
    required this.monthlyInr,
    required this.features,
    this.popular = false,
  });
}

String _formatInr(int value) {
  final digits = value.toString();
  if (digits.length <= 3) return '₹$digits';

  final lastThree = digits.substring(digits.length - 3);
  final rest = digits.substring(0, digits.length - 3);
  final buffer = StringBuffer();
  for (var i = 0; i < rest.length; i++) {
    if (i > 0 && (rest.length - i) % 2 == 0) buffer.write(',');
    buffer.write(rest[i]);
  }
  return '₹$buffer,$lastThree';
}
