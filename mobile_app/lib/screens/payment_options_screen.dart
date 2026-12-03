import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/wireframe_widgets.dart';

class PaymentOptionsScreen extends StatefulWidget {
  const PaymentOptionsScreen({super.key});

  @override
  State<PaymentOptionsScreen> createState() => _PaymentOptionsScreenState();
}

class _PaymentOptionsScreenState extends State<PaymentOptionsScreen> {
  String _selectedMethod = 'UPI'; // UPI, CARD, CASH
  String _selectedUpiApp = 'GPay';
  final _upiIdController = TextEditingController(text: 'meera@okaxis');
  bool _upiVerified = false;

  @override
  void dispose() {
    _upiIdController.dispose();
    super.dispose();
  }

  void _editAddressDialog(AppState state) {
    final addrCtrl = TextEditingController(text: state.deliveryAddress);
    final cityCtrl = TextEditingController(text: state.deliveryCityPin);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceContainerLowest,
        title: Text('Delivery Address', style: AppTypography.headlineMd()),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: addrCtrl,
              decoration: const InputDecoration(labelText: 'Street / Flat'),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: cityCtrl,
              decoration: const InputDecoration(labelText: 'City & Pincode'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              state.updateProfile(
                name: state.userName,
                email: state.userEmail,
                address: addrCtrl.text.trim(),
                cityPin: cityCtrl.text.trim(),
              );
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.onPrimary,
            ),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);

    if (state.cart.isEmpty) {
      return WireframeShell(
        appBar: const ContextualHeader(
          title: 'Payment Options',
          trailingBadge: 'SECURE',
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.pageMargin),
            child: WireframeCard(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                mainAxisSize: MainAxisSize.min,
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
                    'Add something from a local maker before checking out.',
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
            ),
          ),
        ),
      );
    }

    final total = state.cartTotalInr > 0 ? state.cartTotalInr : 1010;
    final subtotal = state.cartSubtotalInr > 0 ? state.cartSubtotalInr : 970;
    final fee = state.cart.isNotEmpty ? state.cartDeliveryFeeInr : 40;
    final itemCount = state.cartItemCount > 0 ? state.cartItemCount : 2;
    final makerCount = state.cartVendorCount > 0 ? state.cartVendorCount : 2;

    return WireframeShell(
      appBar: const ContextualHeader(
        title: 'Payment Options',
        trailingBadge: 'SECURE',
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
            icon: Icons.lock_outline,
            label: 'Pay ₹$total',
            onPressed: () {
              final label = switch (_selectedMethod) {
                'UPI' => 'UPI ($_selectedUpiApp)',
                'CARD' => 'Visa · 4242',
                _ => 'Cash on Delivery',
              };
              final order = state.placeOrder(paymentMethod: label);
              Navigator.pushNamedAndRemoveUntil(
                context,
                AppRoutes.deliveryStatus,
                (r) => false,
                arguments: order.id,
              );
            },
          ),
        ),
      ),
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.pageMargin),
        children: [
          // Delivery Address
          WireframeCard(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 2),
                  child: Icon(
                    Icons.location_on_outlined,
                    size: 20,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(state.deliveryAddress,
                          style: AppTypography.titleMd()),
                      Text(state.deliveryCityPin, style: AppTypography.bodySm()),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () => _editAddressDialog(state),
                  child: Text(
                    'Edit',
                    style: AppTypography.labelLg(color: AppColors.primary)
                        .copyWith(decoration: TextDecoration.underline),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          Text('Choose Payment Method', style: AppTypography.titleMd()),
          const SizedBox(height: AppSpacing.sm),

          // Option 1: UPI
          WireframeCard(
            onTap: () => setState(() => _selectedMethod = 'UPI'),
            color: _selectedMethod == 'UPI'
                ? AppColors.secondaryContainer
                : AppColors.surfaceContainerLowest,
            borderColor: _selectedMethod == 'UPI'
                ? AppColors.primary
                : AppColors.outlineVariant,
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Radio<String>(
                      value: 'UPI',
                      groupValue: _selectedMethod,
                      activeColor: AppColors.primary,
                      onChanged: (v) => setState(() => _selectedMethod = v!),
                    ),
                    const Icon(Icons.qr_code_2,
                        size: 22, color: AppColors.primary),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'UPI (Instant Pay)',
                            style: AppTypography.titleMd(
                              color: _selectedMethod == 'UPI'
                                  ? AppColors.onSecondaryContainer
                                  : AppColors.onSurface,
                            ),
                          ),
                          Text(
                            'GPay, PhonePe, Paytm, BHIM',
                            style: AppTypography.bodySm(),
                          ),
                        ],
                      ),
                    ),
                    if (_selectedMethod == 'UPI')
                      Text(
                        'ACTIVE',
                        style: AppTypography.labelSm(color: AppColors.primary),
                      ),
                  ],
                ),
                if (_selectedMethod == 'UPI') ...[
                  const SizedBox(height: AppSpacing.xs),
                  Padding(
                    padding: const EdgeInsets.only(left: 24),
                    child: Wrap(
                      spacing: AppSpacing.xs,
                      children: ['GPay', 'PhonePe', 'Paytm'].map((app) {
                        final selected = _selectedUpiApp == app;
                        return ChoiceChip(
                          label: Text(
                            app,
                            style: AppTypography.labelSm(
                              color: selected
                                  ? AppColors.onPrimary
                                  : AppColors.onSurface,
                            ),
                          ),
                          selected: selected,
                          showCheckmark: false,
                          selectedColor: AppColors.primary,
                          backgroundColor: AppColors.surfaceContainerLowest,
                          shape: const StadiumBorder(),
                          onSelected: (_) =>
                              setState(() => _selectedUpiApp = app),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Padding(
                    padding: const EdgeInsets.only(left: 24),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _upiIdController,
                            style: AppTypography.bodySm(
                              color: AppColors.onSurface,
                            ),
                            decoration: const InputDecoration(
                              isDense: true,
                              hintText: 'Enter UPI ID (e.g. meera@okaxis)',
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        ElevatedButton(
                          onPressed: () {
                            setState(() => _upiVerified = true);
                            showAppToast(
                              context,
                              'Verified ${_upiIdController.text}',
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: AppColors.onPrimary,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.sm,
                              vertical: AppSpacing.xs,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(AppRadius.md),
                            ),
                          ),
                          child: Text(
                            _upiVerified ? 'VERIFIED' : 'VERIFY',
                            style: AppTypography.labelSm(
                              color: AppColors.onPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.sm),

          // Option 2: Card
          WireframeCard(
            onTap: () => setState(() => _selectedMethod = 'CARD'),
            color: _selectedMethod == 'CARD'
                ? AppColors.secondaryContainer
                : AppColors.surfaceContainerLowest,
            borderColor: _selectedMethod == 'CARD'
                ? AppColors.primary
                : AppColors.outlineVariant,
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Row(
              children: [
                Radio<String>(
                  value: 'CARD',
                  groupValue: _selectedMethod,
                  activeColor: AppColors.primary,
                  onChanged: (v) => setState(() => _selectedMethod = v!),
                ),
                const Icon(Icons.credit_card,
                    size: 22, color: AppColors.onSurfaceVariant),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Visa ending in 4242',
                          style: AppTypography.titleMd()),
                      Text('Expires 08/28 · Saved card',
                          style: AppTypography.bodySm()),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.sm),

          // Option 3: Cash
          WireframeCard(
            onTap: () => setState(() => _selectedMethod = 'CASH'),
            color: _selectedMethod == 'CASH'
                ? AppColors.secondaryContainer
                : AppColors.surfaceContainerLowest,
            borderColor: _selectedMethod == 'CASH'
                ? AppColors.primary
                : AppColors.outlineVariant,
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Row(
              children: [
                Radio<String>(
                  value: 'CASH',
                  groupValue: _selectedMethod,
                  activeColor: AppColors.primary,
                  onChanged: (v) => setState(() => _selectedMethod = v!),
                ),
                const Icon(Icons.payments_outlined,
                    size: 22, color: AppColors.onSurfaceVariant),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Cash on Pickup / Delivery',
                          style: AppTypography.titleMd()),
                      Text('Pay maker directly at handoff',
                          style: AppTypography.bodySm()),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.sm),

          WireframeCard(
            onTap: () => showAppToast(
              context,
              'Card vault ready — select Visa 4242 or UPI for local test',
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

          const SizedBox(height: AppSpacing.lg),

          // Order Breakdown
          WireframeCard(
            color: AppColors.surfaceContainerLow,
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '$itemCount items from $makerCount makers',
                      style: AppTypography.bodySm(),
                    ),
                    Text('₹$subtotal', style: AppTypography.monoMd()),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Local courier fee', style: AppTypography.bodySm()),
                    Text('₹$fee', style: AppTypography.monoMd()),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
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
                      Text('Total Due', style: AppTypography.titleMd()),
                      Text('₹$total', style: AppTypography.monoHeadlineMd()),
                    ],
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
