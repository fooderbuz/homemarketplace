import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/wireframe_widgets.dart';

class ServiceDetailsScreen extends StatefulWidget {
  final String? serviceId;

  const ServiceDetailsScreen({super.key, this.serviceId});

  @override
  State<ServiceDetailsScreen> createState() => _ServiceDetailsScreenState();
}

class _ServiceDetailsScreenState extends State<ServiceDetailsScreen> {
  bool _homeVisit = false;
  int _selectedSlotIndex = 1; // Sat 3 PM
  int _guests = 1;
  bool _loading = true;
  bool _requested = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_requested) return;
    _requested = true;

    final state = AppStateScope.of(context);
    final id = widget.serviceId ??
        (state.services.isNotEmpty ? state.services.first.id : null);
    if (id == null) {
      _loading = false;
      return;
    }

    final existing = state.serviceById(id);
    if (existing != null && existing.timeSlots.isNotEmpty) {
      _loading = false;
      return;
    }

    state.loadService(id).whenComplete(() {
      if (mounted) setState(() => _loading = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final id = widget.serviceId ??
        (state.services.isNotEmpty ? state.services.first.id : null);
    final service = id == null ? null : state.serviceById(id);

    if (service == null) {
      return WireframeShell(
        appBar: const ContextualHeader(title: 'Service Details'),
        child: Center(
          child: _loading
              ? const CircularProgressIndicator()
              : Text('Service not found', style: AppTypography.bodyMd()),
        ),
      );
    }

    final slots = service.timeSlots;
    final selectedSlot = slots.isEmpty
        ? -1
        : _selectedSlotIndex.clamp(0, slots.length - 1);
    final isSaved = state.savedItemIds.contains(service.id);
    final unitPrice =
        service.priceInr + (_homeVisit ? service.homeVisitExtraInr : 0);
    final totalPrice = unitPrice * _guests;

    return WireframeShell(
      appBar: ContextualHeader(
        title: 'Service Details',
        trailingWidget: WireframeIconButton(
          icon: isSaved ? Icons.favorite : Icons.favorite_border,
          iconColor: isSaved ? AppColors.primary : AppColors.onSurface,
          onPressed: () {
            state.toggleSavedItem(service.id);
            showAppToast(
              context,
              isSaved ? 'Removed from saved' : 'Saved ${service.title}',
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
                        if (_guests > 1) setState(() => _guests--);
                      },
                      icon: const Icon(Icons.remove, size: 18),
                      constraints:
                          const BoxConstraints(minWidth: 36, minHeight: 40),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text('$_guests', style: AppTypography.monoMd()),
                    ),
                    IconButton(
                      onPressed: () {
                        if (_guests < 6) setState(() => _guests++);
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
                  label: 'Book Slot — ₹$totalPrice',
                  onPressed: selectedSlot < 0
                      ? null
                      : () {
                          state.bookServiceToCart(
                            service,
                            guests: _guests,
                            homeVisit: _homeVisit,
                            slot: slots[selectedSlot],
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
          Stack(
            children: [
              SizedBox(
                height: 192,
                width: double.infinity,
                child: WireframeImage(
                  url: service.imageUrl,
                  height: 192,
                  borderRadius: AppRadius.md,
                ),
              ),
              const Positioned(
                bottom: AppSpacing.sm,
                right: AppSpacing.sm,
                child: MonoTagBadge(
                  text: '1 / 3',
                  backgroundColor: AppColors.surfaceContainerLowest,
                  textColor: AppColors.onSurface,
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.md),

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
                    const MonoTagBadge(
                      text: 'LOCAL SERVICE',
                      backgroundColor: AppColors.surfaceContainerLowest,
                    ),
                    Text(
                      service.slotsLeftLabel,
                      style: AppTypography.labelSm(color: AppColors.onSurface),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child:
                          Text(service.title, style: AppTypography.headlineLg()),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      '₹$unitPrice',
                      style: AppTypography.monoHeadlineMd(),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    Text(
                      '${service.rating} ★ (${service.reviewCount} reviews)',
                      style: AppTypography.labelSm(color: AppColors.onSurface),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      '· ${service.durationLabel}',
                      style: AppTypography.bodySm(),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          // Provider Row
          WireframeCard(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Row(
              children: [
                const WireframeImage(
                  url: AppImages.makerAvatar,
                  width: 44,
                  height: 44,
                  borderRadius: AppRadius.full,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(service.vendorName, style: AppTypography.titleMd()),
                      Text(
                        '${service.area} · ${service.distanceKm} km · ${service.rangeKm} km range',
                        style: AppTypography.bodySm(),
                      ),
                    ],
                  ),
                ),
                OutlinedButton(
                  onPressed: () => Navigator.pushNamed(
                    context,
                    AppRoutes.vendorProfile,
                    arguments: service.vendorId,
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

          // Session Location
          Text('Session Location', style: AppTypography.titleMd()),
          const SizedBox(height: AppSpacing.xs),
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
                  child: _SessionTab(
                    icon: Icons.storefront,
                    label: 'At Studio (Free)',
                    selected: !_homeVisit,
                    onTap: () => setState(() => _homeVisit = false),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: _SessionTab(
                    icon: Icons.home_outlined,
                    label: 'Home Visit (+₹${service.homeVisitExtraInr})',
                    selected: _homeVisit,
                    onTap: () => setState(() => _homeVisit = true),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          // Time Slot Selection
          Text('Choose a Time Slot', style: AppTypography.titleMd()),
          const SizedBox(height: AppSpacing.xs),
          if (slots.isEmpty)
            Text(
              _loading
                  ? 'Loading time slots...'
                  : 'No upcoming slots available.',
              style: AppTypography.bodySm(),
            )
          else
            Row(
              children: List.generate(slots.length, (i) {
                final selected = selectedSlot == i;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: i < slots.length - 1 ? AppSpacing.xs : 0,
                    ),
                    child: InkWell(
                      onTap: () => setState(() => _selectedSlotIndex = i),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.sm,
                          horizontal: AppSpacing.xs,
                        ),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.primary
                              : AppColors.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          border: Border.all(
                            color: selected
                                ? AppColors.primary
                                : AppColors.outlineVariant,
                          ),
                        ),
                        child: Text(
                          slots[i],
                          style: AppTypography.labelSm(
                            color: selected
                                ? AppColors.onPrimary
                                : AppColors.onSurface,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),

          const SizedBox(height: AppSpacing.md),

          // What's Included
          WireframeCard(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "WHAT'S INCLUDED",
                  style: AppTypography.labelSm(color: AppColors.onSurface),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  service.includedDetails,
                  style: AppTypography.bodySm(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SessionTab extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SessionTab({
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
          color: selected ? AppColors.secondaryContainer : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          border: selected ? Border.all(color: AppColors.primary) : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: selected
                  ? AppColors.onSecondaryContainer
                  : AppColors.onSurfaceVariant,
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.labelLg(
                  color: selected
                      ? AppColors.onSecondaryContainer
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
