import 'package:flutter/material.dart';
import '../models/marketplace_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/wireframe_widgets.dart';

class ItemDetailsScreen extends StatefulWidget {
  final String? itemId;

  const ItemDetailsScreen({super.key, this.itemId});

  @override
  State<ItemDetailsScreen> createState() => _ItemDetailsScreenState();
}

class _ItemDetailsScreenState extends State<ItemDetailsScreen> {
  int _quantity = 1;
  bool _isDelivery = false;
  int _galleryIndex = 0;
  bool _requested = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_requested) return;
    _requested = true;

    final state = AppStateScope.of(context);
    final id = widget.itemId ?? 'item-sourdough';
    state.loadItem(id);
    state.loadItemReviews(id);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final itemId = widget.itemId ?? 'item-sourdough';
    final item = state.itemById(itemId);
    if (item == null) {
      return WireframeShell(
        appBar: const ContextualHeader(title: 'Item Details'),
        child: Center(
          child: state.isItemLoading(itemId)
              ? const CircularProgressIndicator()
              : const Text('Item not found'),
        ),
      );
    }

    final vendor =
        state.vendorById(item.vendorId) ?? state.findVendorById(item.vendorId);
    final reviews = state.itemReviewsById(item.id);
    final isSaved = state.savedItemIds.contains(item.id);
    final totalInr =
        (item.priceInr * _quantity) + (_isDelivery ? item.deliveryFeeInr : 0);

    final galleryUrls = [
      item.imageUrl,
      AppImages.jam,
      AppImages.tote,
    ];

    return WireframeShell(
      appBar: ContextualHeader(
        title: 'Item Details',
        trailingWidget: WireframeIconButton(
          icon: isSaved ? Icons.favorite : Icons.favorite_border,
          iconColor: isSaved ? AppColors.primary : AppColors.onSurface,
          onPressed: () {
            state.toggleSavedItem(item.id);
            showAppToast(
              context,
              isSaved ? 'Removed from saved' : 'Saved ${item.title}',
            );
          },
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(AppSpacing.pageMargin),
        decoration: const BoxDecoration(
          color: AppColors.surfaceContainerLowest,
          border: Border(
            top: BorderSide(color: AppColors.outlineVariant, width: 1),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Row(
            children: [
              Container(
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: AppColors.outlineVariant),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      onPressed: () {
                        if (_quantity > 1) setState(() => _quantity--);
                      },
                      icon: const Icon(Icons.remove, size: 18),
                      constraints:
                          const BoxConstraints(minWidth: 36, minHeight: 40),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text('$_quantity', style: AppTypography.monoMd()),
                    ),
                    IconButton(
                      onPressed: () {
                        if (_quantity < item.stock) setState(() => _quantity++);
                      },
                      icon: const Icon(Icons.add, size: 18),
                      constraints:
                          const BoxConstraints(minWidth: 36, minHeight: 40),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: PrimaryButton(
                  label: 'Add to Cart — ₹$totalInr',
                  onPressed: () {
                    state.addItemToCart(
                      item,
                      quantity: _quantity,
                      isDelivery: _isDelivery,
                    );
                    Navigator.pushNamedAndRemoveUntil(
                      context,
                      AppRoutes.cart,
                      (r) => false,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.pageMargin),
        children: [
          // Product Image Gallery
          GestureDetector(
            onTap: () =>
                setState(() => _galleryIndex = (_galleryIndex + 1) % 3),
            child: Stack(
              children: [
                SizedBox(
                  height: 192,
                  width: double.infinity,
                  child: WireframeImage(
                    url: galleryUrls[_galleryIndex],
                    height: 192,
                    borderRadius: AppRadius.md,
                  ),
                ),
                Positioned(
                  bottom: AppSpacing.sm,
                  right: AppSpacing.sm,
                  child: MonoTagBadge(
                    text: '${_galleryIndex + 1} / 3',
                    backgroundColor: AppColors.surfaceContainerLowest,
                    textColor: AppColors.onSurface,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          // Title, Price & Availability
          Container(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: AppColors.outlineVariant),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    MonoTagBadge(text: item.category.toUpperCase()),
                    Text(
                      '${item.stock} LEFT TODAY',
                      style: AppTypography.labelSm(color: AppColors.onSurface),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(item.title, style: AppTypography.headlineLg()),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      '₹${item.priceInr}',
                      style: AppTypography.monoHeadlineMd(),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    Text(
                      '${item.rating} ★ (${item.reviewCount} reviews)',
                      style: AppTypography.labelSm(color: AppColors.onSurface),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text('· ${item.weightOrSpec}', style: AppTypography.bodySm()),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          // Maker Row
          WireframeCard(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Row(
              children: [
                WireframeImage(
                  url: vendor.avatarUrl,
                  width: 44,
                  height: 44,
                  borderRadius: AppRadius.full,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(vendor.name, style: AppTypography.titleMd()),
                      Text(
                        '${vendor.area} · ${vendor.distanceKm} km away',
                        style: AppTypography.bodySm(),
                      ),
                    ],
                  ),
                ),
                OutlinedButton(
                  onPressed: () => Navigator.pushNamed(
                    context,
                    AppRoutes.vendorProfile,
                    arguments: vendor.id,
                  ),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: AppColors.surfaceContainerLow,
                    side: const BorderSide(color: AppColors.outlineVariant),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                  ),
                  child: Text('View Shop', style: AppTypography.labelLg()),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          // Fulfillment Toggle
          Text('Fulfillment', style: AppTypography.titleMd()),
          const SizedBox(height: AppSpacing.xs),
          Container(
            padding: const EdgeInsets.all(AppSpacing.xs),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: AppColors.outlineVariant),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _FulfillmentTab(
                    icon: Icons.storefront,
                    label: 'Pickup (Free)',
                    selected: !_isDelivery,
                    onTap: () => setState(() => _isDelivery = false),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: _FulfillmentTab(
                    icon: Icons.local_shipping_outlined,
                    label: 'Delivery (₹${item.deliveryFeeInr})',
                    selected: _isDelivery,
                    onTap: () => setState(() => _isDelivery = true),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            _isDelivery
                ? 'Local courier handoff within ${vendor.deliveryRangeKm} km today.'
                : item.pickupWindow,
            style: AppTypography.bodySm(),
          ),

          const SizedBox(height: AppSpacing.md),

          // Description & Ingredients
          Container(
            padding: const EdgeInsets.only(top: AppSpacing.md),
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: AppColors.outlineVariant),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('About this item', style: AppTypography.titleMd()),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  item.description,
                  style: AppTypography.bodyMd(color: AppColors.onSurfaceVariant),
                ),
                const SizedBox(height: AppSpacing.sm),
                WireframeCard(
                  color: AppColors.surfaceContainerLow,
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.department == ItemDepartment.food
                            ? 'INGREDIENTS'
                            : 'MATERIALS & CARE',
                        style: AppTypography.labelSm(color: AppColors.onSurface),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        item.ingredientsOrCare,
                        style: AppTypography.bodySm(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          // Reviews from /items/{id}/reviews
          Container(
            padding: const EdgeInsets.only(top: AppSpacing.md),
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: AppColors.outlineVariant),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Reviews', style: AppTypography.titleMd()),
                    if (reviews.isNotEmpty)
                      Text(
                        '${reviews.length} TOTAL',
                        style: AppTypography.labelSm(
                          color: AppColors.onSurface,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                if (state.isItemReviewsLoading(item.id))
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (reviews.isEmpty)
                  Text(
                    state.itemReviewsError(item.id) ??
                        'No reviews yet. Be the first to share yours.',
                    style: AppTypography.bodySm(),
                  )
                else
                  ...reviews.map(
                    (review) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: WireframeCard(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    review.authorName,
                                    style: AppTypography.titleMd(),
                                  ),
                                ),
                                Text(
                                  '${review.rating} ★',
                                  style: AppTypography.labelSm(
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                            if (review.dateLabel.isNotEmpty)
                              Text(
                                review.dateLabel,
                                style: AppTypography.labelSm(),
                              ),
                            if (review.body.isNotEmpty) ...[
                              const SizedBox(height: AppSpacing.xs),
                              Text(review.body, style: AppTypography.bodySm()),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FulfillmentTab extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FulfillmentTab({
    required this.icon,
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
          color: selected
              ? AppColors.surfaceContainerLowest
              : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          border: selected
              ? Border.all(color: AppColors.outlineVariant)
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: selected
                  ? AppColors.onSurface
                  : AppColors.onSurfaceVariant,
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.labelLg(
                  color: selected
                      ? AppColors.onSurface
                      : AppColors.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
