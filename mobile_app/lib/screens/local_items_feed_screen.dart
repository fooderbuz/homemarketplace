import 'package:flutter/material.dart';
import '../models/marketplace_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/catalog_status.dart';
import '../widgets/wireframe_widgets.dart';

class LocalItemsFeedScreen extends StatefulWidget {
  const LocalItemsFeedScreen({super.key});

  @override
  State<LocalItemsFeedScreen> createState() => _LocalItemsFeedScreenState();
}

class _LocalItemsFeedScreenState extends State<LocalItemsFeedScreen> {
  final _searchController = TextEditingController();
  String _chipFilter = 'All Items'; // All Items, Food, Crafts, Pickup Today
  String _sortMode = 'Nearest'; // Nearest, Price, Rating

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _cycleSort() {
    setState(() {
      if (_sortMode == 'Nearest') {
        _sortMode = 'Price';
      } else if (_sortMode == 'Price') {
        _sortMode = 'Rating';
      } else {
        _sortMode = 'Nearest';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final query = _searchController.text.trim().toLowerCase();

    List<MarketplaceItem> filtered = state.items.where((item) {
      if (state.showSavedOnly && !state.savedItemIds.contains(item.id)) {
        return false;
      }
      if (state.activeCategoryFilter != null &&
          item.category != state.activeCategoryFilter) {
        return false;
      }
      if (_chipFilter == 'Food' && item.department != ItemDepartment.food) {
        return false;
      }
      if (_chipFilter == 'Crafts' && item.department != ItemDepartment.craft) {
        return false;
      }
      if (_chipFilter == 'Pickup Today' && !item.pickupToday) {
        return false;
      }
      if (query.isNotEmpty) {
        final match = item.title.toLowerCase().contains(query) ||
            item.vendorName.toLowerCase().contains(query) ||
            item.category.toLowerCase().contains(query);
        if (!match) return false;
      }
      return true;
    }).toList();

    if (_sortMode == 'Nearest') {
      filtered.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
    } else if (_sortMode == 'Price') {
      filtered.sort((a, b) => a.priceInr.compareTo(b.priceInr));
    } else {
      filtered.sort((a, b) => b.rating.compareTo(a.rating));
    }

    return WireframeShell(
      appBar: BuyerAppHeader(
        onSavedPressed: () {
          state.toggleShowSavedOnly();
          showAppToast(
            context,
            state.showSavedOnly
                ? 'Showing saved items only'
                : 'Showing all local items',
          );
        },
      ),
      bottomNavigationBar: const BuyerBottomNav(currentIndex: 0),
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.pageMargin),
        children: [
          CatalogStatusBanner(
            loading: state.catalogLoading,
            error: state.catalogError,
            onRetry: () => state.loadCatalog(force: true),
          ),
          // Search + Filter Trigger
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  style: AppTypography.bodyMd(),
                  decoration: InputDecoration(
                    fillColor: AppColors.surfaceContainerLow,
                    hintText: 'Search homemade items...',
                    prefixIcon: const Icon(
                      Icons.search,
                      color: AppColors.onSurfaceVariant,
                      size: 20,
                    ),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() {});
                            },
                            icon: const Icon(Icons.close, size: 18),
                          )
                        : null,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              WireframeIconButton(
                icon: Icons.tune,
                onPressed: () {
                  showModalBottomSheet<void>(
                    context: context,
                    backgroundColor: AppColors.surfaceContainerLowest,
                    builder: (ctx) => Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Filter & Quick Links',
                              style: AppTypography.headlineMd()),
                          const SizedBox(height: AppSpacing.sm),
                          ListTile(
                            leading: const Icon(Icons.clear_all),
                            title: const Text('Clear all filters'),
                            onTap: () {
                              state.setCategoryFilter(null);
                              if (state.showSavedOnly) {
                                state.toggleShowSavedOnly();
                              }
                              setState(() => _chipFilter = 'All Items');
                              Navigator.pop(ctx);
                            },
                          ),
                          ListTile(
                            leading: const Icon(Icons.palette_outlined),
                            title: const Text('Book Weekend Pottery Workshop'),
                            subtitle: const Text('Clay & Kiln Studio · ₹850'),
                            onTap: () {
                              Navigator.pop(ctx);
                              Navigator.pushNamed(
                                context,
                                AppRoutes.serviceDetails,
                                arguments: state.services.isNotEmpty
                                    ? state.services.first.id
                                    : null,
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.md),

          // Filter Chips Row
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                if (state.activeCategoryFilter != null) ...[
                  Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.sm),
                    child: InputChip(
                      label: Text(
                        state.activeCategoryFilter!,
                        style: AppTypography.labelLg(color: AppColors.onPrimary),
                      ),
                      backgroundColor: AppColors.primary,
                      deleteIconColor: AppColors.onPrimary,
                      onDeleted: () => state.setCategoryFilter(null),
                      shape: const StadiumBorder(),
                    ),
                  ),
                ],
                for (final chip in const [
                  'All Items',
                  'Food',
                  'Crafts',
                  'Pickup Today',
                ])
                  Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.sm),
                    child: ChoiceChip(
                      avatar: chip == 'Pickup Today'
                          ? Icon(
                              Icons.near_me,
                              size: 16,
                              color: _chipFilter == chip
                                  ? AppColors.onPrimary
                                  : AppColors.onSurface,
                            )
                          : null,
                      label: Text(
                        chip,
                        style: AppTypography.labelLg(
                          color: _chipFilter == chip
                              ? AppColors.onPrimary
                              : AppColors.onSurface,
                        ),
                      ),
                      selected: _chipFilter == chip,
                      showCheckmark: false,
                      selectedColor: AppColors.primary,
                      backgroundColor: AppColors.surfaceContainerLowest,
                      side: BorderSide(
                        color: _chipFilter == chip
                            ? AppColors.primary
                            : AppColors.outlineVariant,
                      ),
                      shape: const StadiumBorder(),
                      onSelected: (_) => setState(() => _chipFilter = chip),
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          // Results Count & Sort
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
                Expanded(
                  child: Text(
                    '${filtered.length} ITEMS IN ${state.selectedArea.toUpperCase()} · ${state.selectedRadius.toUpperCase()}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.labelSm(),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                InkWell(
                  onTap: _cycleSort,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _sortMode,
                        style: AppTypography.labelSm(color: AppColors.onSurface),
                      ),
                      const SizedBox(width: 2),
                      const Icon(Icons.swap_vert, size: 16),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          // Featured Local Workshop Banner (connects ServiceDetailsScreen)
          if (state.services.isNotEmpty) ...[
            WireframeCard(
              onTap: () => Navigator.pushNamed(
                context,
                AppRoutes.serviceDetails,
                arguments: state.services.first.id,
              ),
              color: AppColors.secondaryContainer,
              borderColor: AppColors.primary,
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Row(
                children: [
                  WireframeImage(
                    url: state.services.first.imageUrl,
                    width: 56,
                    height: 56,
                    borderRadius: AppRadius.sm,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const MonoTagBadge(
                              text: 'LOCAL SERVICE',
                              backgroundColor: AppColors.surfaceContainerLowest,
                              textColor: AppColors.primary,
                            ),
                            const Spacer(),
                            Text(
                              '₹${state.services.first.priceInr}',
                              style: AppTypography.monoMd(
                                color: AppColors.onSecondaryContainer,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          state.services.first.title,
                          style: AppTypography.titleMd(
                            color: AppColors.onSecondaryContainer,
                          ),
                        ),
                        Text(
                          '${state.services.first.vendorName} · ${state.services.first.slotsLeftLabel}',
                          style: AppTypography.bodySm(),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],

          // 2-Column Homemade Items Grid
          if (filtered.isEmpty)
            WireframeCard(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                children: [
                  const Icon(
                    Icons.search_off,
                    size: 32,
                    color: AppColors.onSurfaceVariant,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text('No matching items found', style: AppTypography.titleMd()),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Try clearing filters or changing your area.',
                    style: AppTypography.bodySm(),
                  ),
                ],
              ),
            )
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: filtered.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: AppSpacing.sm,
                mainAxisSpacing: AppSpacing.sm,
                childAspectRatio: 0.68,
              ),
              itemBuilder: (context, index) {
                final item = filtered[index];
                return _ProductGridCard(
                  item: item,
                  onTap: () => Navigator.pushNamed(
                    context,
                    AppRoutes.itemDetails,
                    arguments: item.id,
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

class _ProductGridCard extends StatelessWidget {
  final MarketplaceItem item;
  final VoidCallback onTap;

  const _ProductGridCard({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final badgeText =
        item.department == ItemDepartment.food ? 'FOOD' : 'CRAFT';
    return WireframeCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              AspectRatio(
                aspectRatio: 1,
                child: WireframeImage(
                  url: item.imageUrl,
                  borderRadius: AppRadius.sm,
                ),
              ),
              Positioned(
                top: AppSpacing.xs,
                left: AppSpacing.xs,
                child: MonoTagBadge(
                  text: badgeText,
                  backgroundColor: AppColors.surfaceContainerLowest,
                  textColor: AppColors.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            item.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.titleMd(),
          ),
          const SizedBox(height: 2),
          Text(
            '${item.vendorName} · ${item.distanceKm} km',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.bodySm(),
          ),
          const Spacer(),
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
                Text('₹${item.priceInr}', style: AppTypography.monoMd()),
                Text('${item.rating} ★', style: AppTypography.labelSm()),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
