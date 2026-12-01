import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/wireframe_widgets.dart';

class VendorProfileScreen extends StatefulWidget {
  final String? vendorId;

  const VendorProfileScreen({super.key, this.vendorId});

  @override
  State<VendorProfileScreen> createState() => _VendorProfileScreenState();
}

class _VendorProfileScreenState extends State<VendorProfileScreen> {
  int _tabIndex = 0; // 0: Items, 1: Kitchen Info, 2: Reviews
  bool _requested = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_requested) return;
    _requested = true;
    AppStateScope.of(context).loadVendorProfile(
      widget.vendorId ?? 'vendor-hearth',
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final vendorId = widget.vendorId ?? 'vendor-hearth';
    final vendor = state.vendorById(vendorId) ??
        state.findVendorById(vendorId);
    final apiItems = state.vendorItemsById(vendor.id);
    final fallbackItems =
        state.items.where((i) => i.vendorId == vendor.id).toList();
    final displayItems =
        apiItems.isNotEmpty ? apiItems : fallbackItems;
    final reviews = state.vendorReviewsById(vendor.id);
    final isFollowed = state.followedVendorIds.contains(vendor.id);

    return WireframeShell(
      appBar: ContextualHeader(
        title: 'Maker Storefront',
        subtitle: '${vendor.area} · ${vendor.distanceKm} km away',
        trailingWidget: WireframeIconButton(
          icon: isFollowed ? Icons.favorite : Icons.favorite_border,
          iconColor: isFollowed ? AppColors.primary : AppColors.onSurface,
          onPressed: () {
            state.toggleFollowVendor(vendor.id);
            showAppToast(
              context,
              isFollowed
                  ? 'Unfollowed ${vendor.name}'
                  : 'Saved ${vendor.name} to favorites',
            );
          },
        ),
      ),
      bottomNavigationBar: const BuyerBottomNav(currentIndex: 0),
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.pageMargin),
        children: [
          // Maker Identity Card
          WireframeCard(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    WireframeImage(
                      url: vendor.avatarUrl,
                      width: 64,
                      height: 64,
                      borderRadius: AppRadius.full,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  vendor.name,
                                  style: AppTypography.headlineMd(),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (vendor.verified) ...[
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.verified,
                                  size: 18,
                                  color: AppColors.primary,
                                ),
                              ],
                            ],
                          ),
                          Text(
                            'By ${vendor.ownerName} · ${vendor.tagline}',
                            style: AppTypography.bodySm(),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${vendor.rating} ★ (${vendor.reviewCount}) · DELIVERS UP TO ${vendor.deliveryRangeKm} KM',
                            style: AppTypography.labelSm(
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  vendor.bio,
                  style: AppTypography.bodyMd(color: AppColors.onSurfaceVariant),
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: PrimaryButton(
                        label: isFollowed ? 'Following' : 'Follow Maker',
                        onPressed: () {
                          state.toggleFollowVendor(vendor.id);
                        },
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: SecondaryButton(
                        label: 'Message',
                        icon: Icons.chat_bubble_outline,
                        onPressed: () => showAppToast(
                          context,
                          'Chat started with ${vendor.name}',
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          // Storefront Tabs
          Container(
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: AppColors.outlineVariant),
              ),
            ),
            child: Row(
              children: [
                _StoreTab(
                  label: 'Items (${displayItems.length})',
                  selected: _tabIndex == 0,
                  onTap: () => setState(() => _tabIndex = 0),
                ),
                _StoreTab(
                  label: 'Kitchen Info',
                  selected: _tabIndex == 1,
                  onTap: () => setState(() => _tabIndex = 1),
                ),
                _StoreTab(
                  label: 'Reviews',
                  selected: _tabIndex == 2,
                  onTap: () => setState(() => _tabIndex = 2),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          if (_tabIndex == 0)
            state.isVendorItemsLoading(vendor.id) && displayItems.isEmpty
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
                    child: Center(child: CircularProgressIndicator()),
                  )
                : displayItems.isEmpty
                    ? Text(
                        state.vendorItemsError(vendor.id) ??
                            'No items listed yet.',
                        style: AppTypography.bodySm(),
                      )
                    : GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: displayItems.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: AppSpacing.sm,
                          mainAxisSpacing: AppSpacing.sm,
                          childAspectRatio: 0.72,
                        ),
                        itemBuilder: (context, index) {
                          final item = displayItems[index];
                          return WireframeCard(
                            onTap: () => Navigator.pushNamed(
                              context,
                              AppRoutes.itemDetails,
                              arguments: item.id,
                            ),
                            padding: const EdgeInsets.all(AppSpacing.sm),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                AspectRatio(
                                  aspectRatio: 1,
                                  child: WireframeImage(
                                    url: item.imageUrl,
                                    borderRadius: AppRadius.sm,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                Text(
                                  item.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.titleMd(),
                                ),
                                Text(
                                  '${item.stock} left today · ${vendor.deliveryRangeKm} km',
                                  style: AppTypography.bodySm(),
                                ),
                                const Spacer(),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '₹${item.priceInr}',
                                      style: AppTypography.monoMd(),
                                    ),
                                    Text(
                                      '${item.rating} ★',
                                      style: AppTypography.labelSm(),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      )
          else if (_tabIndex == 1)
            WireframeCard(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('HYGIENE & PICKUP DETAILS',
                      style: AppTypography.labelSm(color: AppColors.primary)),
                  const SizedBox(height: AppSpacing.xs),
                  Text(vendor.kitchenInfo, style: AppTypography.bodyMd()),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Pickup Address: ${vendor.area}, ${vendor.pincode}',
                    style: AppTypography.bodySm(),
                  ),
                ],
              ),
            )
          else if (state.isVendorReviewsLoading(vendor.id) && reviews.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (reviews.isEmpty)
            Text(
              state.vendorReviewsError(vendor.id) ??
                  'No reviews yet. Be the first to review this maker.',
              style: AppTypography.bodySm(),
            )
          else
            Column(
              children: reviews
                  .map(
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
                  )
                  .toList(),
            ),
        ],
      ),
    );
  }
}

class _StoreTab extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _StoreTab({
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
