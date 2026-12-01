import 'package:flutter/material.dart';
import '../models/marketplace_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/catalog_status.dart';
import '../widgets/wireframe_widgets.dart';

class CategoriesDiscoveryScreen extends StatefulWidget {
  const CategoriesDiscoveryScreen({super.key});

  @override
  State<CategoriesDiscoveryScreen> createState() =>
      _CategoriesDiscoveryScreenState();
}

class _CategoriesDiscoveryScreenState extends State<CategoriesDiscoveryScreen> {
  final _searchController = TextEditingController();
  int _tabIndex = 0; // 0: All, 1: Food, 2: Crafts

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final query = _searchController.text.trim().toLowerCase();

    final filteredCategories = state.categories.where((c) {
      if (_tabIndex == 1 && c.department != ItemDepartment.food) return false;
      if (_tabIndex == 2 && c.department != ItemDepartment.craft) return false;
      if (query.isNotEmpty && !c.name.toLowerCase().contains(query)) {
        return false;
      }
      return true;
    }).toList();

    final featuredVendor = state.vendors.first;

    return WireframeShell(
      appBar: const BuyerAppHeader(),
      bottomNavigationBar: const BuyerBottomNav(currentIndex: 1),
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.pageMargin),
        children: [
          CatalogStatusBanner(
            loading: state.categoriesLoading || state.vendorsLoading,
            error: state.categoriesError ?? state.vendorsError,
            onRetry: () => state.loadCatalog(force: true),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Categories', style: AppTypography.headlineLg()),
              Text(
                '${filteredCategories.length} DEPARTMENTS',
                style: AppTypography.labelSm(),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),

          TextField(
            controller: _searchController,
            onChanged: (_) => setState(() {}),
            style: AppTypography.bodyMd(),
            decoration: const InputDecoration(
              fillColor: AppColors.surfaceContainerLow,
              hintText: 'Search bread, ceramics, candles...',
              prefixIcon: Icon(
                Icons.search,
                color: AppColors.onSurfaceVariant,
                size: 20,
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          // Department Tabs
          Container(
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: AppColors.outlineVariant),
              ),
            ),
            child: Row(
              children: [
                _DeptTab(
                  label: 'All',
                  selected: _tabIndex == 0,
                  onTap: () => setState(() => _tabIndex = 0),
                ),
                _DeptTab(
                  label: 'Food',
                  selected: _tabIndex == 1,
                  onTap: () => setState(() => _tabIndex = 1),
                ),
                _DeptTab(
                  label: 'Crafts',
                  selected: _tabIndex == 2,
                  onTap: () => setState(() => _tabIndex = 2),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: filteredCategories.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: AppSpacing.sm,
              mainAxisSpacing: AppSpacing.sm,
              childAspectRatio: 0.78,
            ),
            itemBuilder: (context, index) {
              final cat = filteredCategories[index];
              final deptLabel =
                  cat.department == ItemDepartment.food ? 'FOOD' : 'CRAFTS';
              return WireframeCard(
                onTap: () {
                  state.setCategoryFilter(cat.name);
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    AppRoutes.feed,
                    (r) => false,
                  );
                },
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AspectRatio(
                      aspectRatio: 1,
                      child: WireframeImage(
                        url: cat.imageUrl,
                        borderRadius: AppRadius.sm,
                        fallbackIcon: Icons.lunch_dining,
                        fallbackLabel: 'SAMPLE SLOT',
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      cat.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.titleMd(),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${cat.itemCount} ITEMS · $deptLabel',
                      style: AppTypography.labelSm(),
                    ),
                  ],
                ),
              );
            },
          ),

          const SizedBox(height: AppSpacing.lg),

          // Nearby Makers Strip
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Makers in ${state.selectedArea}',
                style: AppTypography.titleMd(),
              ),
              GestureDetector(
                onTap: () => Navigator.pushNamed(
                  context,
                  AppRoutes.vendorProfile,
                  arguments: featuredVendor.id,
                ),
                child: Text(
                  'See all',
                  style: AppTypography.labelLg(color: AppColors.primary)
                      .copyWith(decoration: TextDecoration.underline),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),

          WireframeCard(
            onTap: () => Navigator.pushNamed(
              context,
              AppRoutes.vendorProfile,
              arguments: featuredVendor.id,
            ),
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    WireframeImage(
                      url: featuredVendor.avatarUrl,
                      width: 44,
                      height: 44,
                      borderRadius: AppRadius.full,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(featuredVendor.name, style: AppTypography.titleMd()),
                        Text(
                          'Sourdough & pastries · ${featuredVendor.distanceKm} km',
                          style: AppTypography.bodySm(),
                        ),
                      ],
                    ),
                  ],
                ),
                MonoTagBadge(
                  text: '${featuredVendor.rating} ★',
                  textColor: AppColors.onSurface,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DeptTab extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _DeptTab({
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
              color: selected ? AppColors.onSurface : AppColors.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}
