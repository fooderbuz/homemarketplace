import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/catalog_status.dart';
import '../widgets/wireframe_widgets.dart';

class LocationSelectionScreen extends StatefulWidget {
  final bool launchFlow;

  const LocationSelectionScreen({super.key, this.launchFlow = false});

  @override
  State<LocationSelectionScreen> createState() =>
      _LocationSelectionScreenState();
}

class _LocationSelectionScreenState extends State<LocationSelectionScreen> {
  final _searchController = TextEditingController();
  late String _selectedArea;
  late String _selectedRadius;
  bool _initialized = false;

  static const _radiusOptions = ['1 km', '3 km', '5 km', 'City-wide'];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final state = AppStateScope.of(context);
      _selectedArea = state.selectedArea;
      _selectedRadius = state.selectedRadius;
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final query = _searchController.text.trim().toLowerCase();
    final filtered = state.neighborhoods.where((n) {
      if (query.isEmpty) return true;
      return n.name.toLowerCase().contains(query) ||
          n.pincode.contains(query);
    }).toList();

    final selectedNeighborhood = state.neighborhoods.firstWhere(
      (n) => n.name == _selectedArea,
      orElse: () => state.neighborhoods.first,
    );

    return WireframeShell(
      appBar: const ContextualHeader(
        title: 'Select Location',
        subtitle: 'Browse makers near your area',
        trailingBadge: 'WIREFRAME',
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
          child: PrimaryButton(
            icon: Icons.location_on_outlined,
            label: 'Confirm Area — $_selectedArea ($_selectedRadius)',
            onPressed: () {
              state.setArea(_selectedArea, _selectedRadius);
              if (widget.launchFlow || !Navigator.canPop(context)) {
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  AppRoutes.feed,
                  (r) => false,
                );
              } else {
                Navigator.pop(context, true);
              }
            },
          ),
        ),
      ),
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.pageMargin),
        children: [
          CatalogStatusBanner(
            loading: state.neighborhoodsLoading,
            error: state.neighborhoodsError,
            onRetry: () => state.loadNeighborhoods(force: true),
          ),
          Text('City or Neighborhood', style: AppTypography.labelLg()),
          const SizedBox(height: AppSpacing.xs),
          TextField(
            controller: _searchController,
            onChanged: (_) => setState(() {}),
            style: AppTypography.bodyMd(),
            decoration: InputDecoration(
              fillColor: AppColors.surfaceContainerLow,
              hintText: 'Search city, PIN code, or area (Bengaluru)...',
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
                      icon: const Icon(
                        Icons.close,
                        color: AppColors.onSurfaceVariant,
                        size: 18,
                      ),
                    )
                  : null,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),

          // GPS Location Action
          WireframeCard(
            onTap: () {
              setState(() {
                _selectedArea = 'Indiranagar';
                _selectedRadius = '3 km';
              });
              showAppToast(
                context,
                'GPS detected: Indiranagar, Bengaluru (560038)',
              );
            },
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm + 2,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      const Icon(
                        Icons.my_location,
                        color: AppColors.primary,
                        size: 20,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          'Use current GPS location',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.labelLg(),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Text('AUTO', style: AppTypography.labelSm()),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.lg),

          // Search Radius
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Search Radius',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.titleMd(),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                '${_selectedRadius.toUpperCase()} SELECTED',
                style: AppTypography.labelSm(),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: _radiusOptions.map((radius) {
              final selected = _selectedRadius == radius;
              return ChoiceChip(
                label: Text(
                  radius,
                  style: AppTypography.labelLg(
                    color: selected ? AppColors.onPrimary : AppColors.onSurface,
                  ),
                ),
                selected: selected,
                showCheckmark: false,
                selectedColor: AppColors.primary,
                backgroundColor: AppColors.surfaceContainerLowest,
                side: BorderSide(
                  color:
                      selected ? AppColors.primary : AppColors.outlineVariant,
                ),
                shape: const StadiumBorder(),
                onSelected: (_) => setState(() => _selectedRadius = radius),
              );
            }).toList(),
          ),

          const SizedBox(height: AppSpacing.lg),

          // Areas list
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Areas in Bengaluru, Karnataka',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.titleMd(),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Text('${filtered.length} areas', style: AppTypography.bodySm()),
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
                for (int i = 0; i < filtered.length; i++) ...[
                  if (i > 0)
                    const Divider(height: 1, color: AppColors.outlineVariant),
                  _AreaTile(
                    name: filtered[i].name,
                    subtitle:
                        '${filtered[i].pincode} · ${filtered[i].activeMakers} active makers',
                    distanceLabel: '${filtered[i].distanceKm} km',
                    selected: _selectedArea == filtered[i].name,
                    onTap: () =>
                        setState(() => _selectedArea = filtered[i].name),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.lg),

          // Wireframe Map Preview Placeholder
          Container(
            constraints: const BoxConstraints(minHeight: 112),
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: AppColors.outline),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.map_outlined,
                  size: 28,
                  color: AppColors.onSurfaceVariant,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'COVERAGE ZONE: ${_selectedArea.toUpperCase()} · ${_selectedRadius.toUpperCase()} RADIUS (${selectedNeighborhood.activeMakers} MAKERS)',
                  textAlign: TextAlign.center,
                  style: AppTypography.labelSm(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AreaTile extends StatelessWidget {
  final String name;
  final String subtitle;
  final String distanceLabel;
  final bool selected;
  final VoidCallback onTap;

  const _AreaTile({
    required this.name,
    required this.subtitle,
    required this.distanceLabel,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        color: selected
            ? AppColors.secondaryContainer
            : AppColors.surfaceContainerLowest,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm + 2,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Row(
                children: [
                  Icon(
                    selected ? Icons.location_on : Icons.location_on_outlined,
                    size: 20,
                    color: selected
                        ? AppColors.primary
                        : AppColors.onSurfaceVariant,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: AppTypography.titleMd(
                            color: selected
                                ? AppColors.onSecondaryContainer
                                : AppColors.onSurface,
                          ),
                        ),
                        Text(subtitle, style: AppTypography.bodySm()),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (selected)
              const Icon(
                Icons.check_circle,
                size: 20,
                color: AppColors.primary,
              )
            else
              Text(distanceLabel, style: AppTypography.labelSm()),
          ],
        ),
      ),
    );
  }
}
