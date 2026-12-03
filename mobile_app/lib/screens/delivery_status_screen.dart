import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/wireframe_widgets.dart';

class DeliveryStatusScreen extends StatelessWidget {
  final String? orderId;
  final bool fromVendor;

  const DeliveryStatusScreen({
    super.key,
    this.orderId,
    this.fromVendor = false,
  });

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final order = orderId != null
        ? state.orders.firstWhere(
            (o) => o.id == orderId,
            orElse: () => state.latestBuyerOrder,
          )
        : state.latestBuyerOrder;

    final isDelivered = order.completedSteps >= 3;

    return WireframeShell(
      appBar: ContextualHeader(
        title: 'Delivery Status',
        subtitle: 'ORDER #${order.id}',
        trailingBadge: order.status,
        onBack: () {
          if (Navigator.canPop(context)) {
            Navigator.pop(context);
          } else {
            Navigator.pushNamedAndRemoveUntil(
              context,
              fromVendor ? AppRoutes.vendorDashboard : AppRoutes.feed,
              (r) => false,
            );
          }
        },
      ),
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.pageMargin),
        children: [
          // ETA Banner
          WireframeCard(
            color: AppColors.primary,
            borderColor: AppColors.primary,
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isDelivered ? 'ORDER DELIVERED' : 'ESTIMATED ARRIVAL',
                      style: AppTypography.labelSm(color: AppColors.onPrimary),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isDelivered ? 'Delivered safely' : order.timeLabel,
                      style: AppTypography.headlineLg(
                        color: AppColors.onPrimary,
                      ),
                    ),
                  ],
                ),
                const Icon(
                  Icons.local_shipping_outlined,
                  size: 28,
                  color: AppColors.onPrimary,
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          // Wireframe Route Placeholder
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
                  Icons.route,
                  size: 28,
                  color: AppColors.onSurfaceVariant,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'LIVE ROUTE: ${state.selectedArea.toUpperCase()} · 0.8 KM TO DROP-OFF',
                  textAlign: TextAlign.center,
                  style: AppTypography.labelSm(),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          // Timeline Steps
          WireframeCard(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Order Timeline', style: AppTypography.titleMd()),
                const SizedBox(height: AppSpacing.sm),
                _TimelineRow(
                  icon: Icons.check_circle,
                  iconColor: AppColors.primary,
                  title: 'Order Confirmed',
                  subtitle: 'Paid via ${order.paymentMethod}',
                  timeLabel: '2:10 PM',
                  timeColor: AppColors.onSurfaceVariant,
                ),
                const SizedBox(height: AppSpacing.sm),
                _TimelineRow(
                  icon: Icons.check_circle,
                  iconColor: AppColors.primary,
                  title: 'Packed by Makers',
                  subtitle: 'Hearth & Crumb, Clay & Kiln',
                  timeLabel: '2:45 PM',
                  timeColor: AppColors.onSurfaceVariant,
                ),
                const SizedBox(height: AppSpacing.sm),
                _TimelineRow(
                  icon: isDelivered
                      ? Icons.check_circle
                      : Icons.radio_button_checked,
                  iconColor: AppColors.primary,
                  title: 'Out for Local Delivery',
                  subtitle: 'Courier Arjun is 4 stops away',
                  timeLabel: isDelivered ? '3:55 PM' : 'NOW',
                  timeColor: isDelivered
                      ? AppColors.onSurfaceVariant
                      : AppColors.primary,
                ),
                const SizedBox(height: AppSpacing.sm),
                _TimelineRow(
                  icon: isDelivered
                      ? Icons.check_circle
                      : Icons.radio_button_unchecked,
                  iconColor: isDelivered
                      ? AppColors.primary
                      : AppColors.onSurfaceVariant,
                  title: 'Delivered',
                  subtitle: order.customerArea,
                  timeLabel: isDelivered ? 'DONE' : '~4:15 PM',
                  titleColor: isDelivered
                      ? AppColors.onSurface
                      : AppColors.onSurfaceVariant,
                  timeColor: isDelivered
                      ? AppColors.primary
                      : AppColors.onSurfaceVariant,
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          // Courier & Items Summary
          WireframeCard(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Arjun · Local Courier',
                          style: AppTypography.titleMd()),
                      Text(
                        '${order.summary} · ₹${order.totalInr}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.bodySm(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                OutlinedButton.icon(
                  onPressed: () => showAppToast(
                    context,
                    'Message sent to courier: "Please ring bell on arrival."',
                  ),
                  icon: const Icon(Icons.chat_outlined, size: 18),
                  label: Text('Message', style: AppTypography.labelLg()),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: AppColors.surfaceContainerLow,
                    foregroundColor: AppColors.onSurface,
                    side: const BorderSide(color: AppColors.outlineVariant),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          SecondaryButton(
            label: isDelivered
                ? 'Reset Status to In Transit (Test)'
                : 'Simulate Delivery Complete (Test)',
            onPressed: () => state.advanceDeliveryStatus(order.id),
          ),
          const SizedBox(height: AppSpacing.sm),
          PrimaryButton(
            label: fromVendor
                ? 'Back to Vendor Dashboard'
                : 'Back to Discover Feed',
            onPressed: () => Navigator.pushNamedAndRemoveUntil(
              context,
              fromVendor ? AppRoutes.vendorDashboard : AppRoutes.feed,
              (r) => false,
            ),
          ),
        ],
      ),
    );
  }
}

class _TimelineRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final String timeLabel;
  final Color? titleColor;
  final Color timeColor;

  const _TimelineRow({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.timeLabel,
    this.titleColor,
    required this.timeColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: iconColor),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTypography.titleMd(
                  color: titleColor ?? AppColors.onSurface,
                ),
              ),
              Text(subtitle, style: AppTypography.bodySm()),
            ],
          ),
        ),
        Text(timeLabel, style: AppTypography.labelSm(color: timeColor)),
      ],
    );
  }
}
