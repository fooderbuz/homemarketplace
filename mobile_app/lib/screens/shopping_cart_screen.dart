import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/wireframe_widgets.dart';

class ShoppingCartScreen extends StatelessWidget {
  const ShoppingCartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final entries = state.cart;

    return WireframeShell(
      appBar: const BuyerAppHeader(),
      bottomNavigationBar: const BuyerBottomNav(currentIndex: 2),
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.pageMargin),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Your Cart', style: AppTypography.headlineLg()),
              Text(
                '${state.cartItemCount} ITEMS · ${state.cartVendorCount} MAKERS',
                style: AppTypography.labelSm(),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),

          if (entries.isEmpty)
            WireframeCard(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                children: [
                  const Icon(
                    Icons.shopping_bag_outlined,
                    size: 36,
                    color: AppColors.onSurfaceVariant,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text('Your cart is empty', style: AppTypography.titleMd()),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Explore fresh bakes, preserves, and crafts from local makers.',
                    textAlign: TextAlign.center,
                    style: AppTypography.bodySm(),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  PrimaryButton(
                    label: 'Browse Local Items',
                    onPressed: () => Navigator.pushNamedAndRemoveUntil(
                      context,
                      AppRoutes.feed,
                      (r) => false,
                    ),
                  ),
                ],
              ),
            )
          else ...[
            for (int i = 0; i < entries.length; i++) ...[
              WireframeCard(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                      decoration: const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: AppColors.outlineVariant),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(
                                entries[i].isDelivery
                                    ? Icons.local_shipping_outlined
                                    : Icons.storefront,
                                size: 18,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Text(
                                entries[i].vendorName,
                                style: AppTypography.titleMd(),
                              ),
                            ],
                          ),
                          Text(
                            '${entries[i].isDelivery ? 'DELIVERY' : 'PICKUP'} · ${entries[i].vendorDistanceKm} KM',
                            style: AppTypography.labelSm(),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        WireframeImage(
                          url: entries[i].imageUrl,
                          width: 64,
                          height: 64,
                          borderRadius: AppRadius.sm,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Text(
                                      entries[i].title,
                                      style: AppTypography.titleMd(),
                                    ),
                                  ),
                                  InkWell(
                                    onTap: () => state.removeCartItem(i),
                                    child: const Icon(
                                      Icons.delete_outline,
                                      size: 18,
                                      color: AppColors.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                entries[i].subtitle,
                                style: AppTypography.bodySm(),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Container(
                                    decoration: BoxDecoration(
                                      color: AppColors.surfaceContainerLow,
                                      borderRadius:
                                          BorderRadius.circular(AppRadius.md),
                                      border: Border.all(
                                        color: AppColors.outlineVariant,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        InkWell(
                                          onTap: () =>
                                              state.updateCartQty(i, -1),
                                          child: const SizedBox(
                                            width: 32,
                                            height: 32,
                                            child: Icon(Icons.remove, size: 16),
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 6),
                                          child: Text(
                                            '${entries[i].quantity}',
                                            style: AppTypography.monoMd(),
                                          ),
                                        ),
                                        InkWell(
                                          onTap: () =>
                                              state.updateCartQty(i, 1),
                                          child: const SizedBox(
                                            width: 32,
                                            height: 32,
                                            child: Icon(Icons.add, size: 16),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    '₹${entries[i].lineTotalInr}',
                                    style: AppTypography.monoMd(),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
            ],

            // Order Summary
            WireframeCard(
              color: AppColors.surfaceContainerLow,
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Items subtotal',
                        style: AppTypography.bodyMd(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        '₹${state.cartSubtotalInr}',
                        style: AppTypography.monoMd(),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Local courier delivery',
                        style: AppTypography.bodyMd(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        '₹${state.cartDeliveryFeeInr}',
                        style: AppTypography.monoMd(),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    padding: const EdgeInsets.only(top: AppSpacing.sm),
                    decoration: const BoxDecoration(
                      border: Border(
                        top: BorderSide(color: AppColors.outlineVariant),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Total', style: AppTypography.titleMd()),
                        Text(
                          '₹${state.cartTotalInr}',
                          style: AppTypography.monoHeadlineMd(),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.md),

            PrimaryButton(
              label: 'Proceed to Checkout — ₹${state.cartTotalInr}',
              onPressed: () =>
                  Navigator.pushNamed(context, AppRoutes.payment),
            ),
          ],
        ],
      ),
    );
  }
}
