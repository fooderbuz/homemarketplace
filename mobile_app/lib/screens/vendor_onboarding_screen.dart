import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/wireframe_widgets.dart';

class VendorOnboardingScreen extends StatefulWidget {
  const VendorOnboardingScreen({super.key});

  @override
  State<VendorOnboardingScreen> createState() => _VendorOnboardingScreenState();
}

class _VendorOnboardingScreenState extends State<VendorOnboardingScreen> {
  final _shopNameCtrl = TextEditingController(text: 'Hearth & Crumb');
  final _cityCtrl = TextEditingController(text: 'Bengaluru');
  final _pincodeCtrl = TextEditingController(text: '560038');
  final _streetCtrl =
      TextEditingController(text: '100 Feet Road, Indiranagar');
  final _upiCtrl = TextEditingController(text: 'hearthcrumb@okaxis');

  bool _isFood = true;
  double _rangeKm = 5;
  bool _docUploaded = false;
  bool _photoPicked = false;

  @override
  void dispose() {
    _shopNameCtrl.dispose();
    _cityCtrl.dispose();
    _pincodeCtrl.dispose();
    _streetCtrl.dispose();
    _upiCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);

    return WireframeShell(
      appBar: const ContextualHeader(
        title: 'Become a Maker',
        subtitle: 'Homemade Seller Setup',
        trailingBadge: 'STEP 1 / 3',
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
              Expanded(
                flex: 1,
                child: SecondaryButton(
                  label: 'Save Draft',
                  onPressed: () => showAppToast(
                    context,
                    'Draft saved for ${_shopNameCtrl.text}',
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                flex: 2,
                child: PrimaryButton(
                  label: 'Submit for Approval',
                  onPressed: () {
                    state.updateVendorOnboarding(
                      shopName: _shopNameCtrl.text.trim(),
                      city: _cityCtrl.text.trim(),
                      pincode: _pincodeCtrl.text.trim(),
                      street: _streetCtrl.text.trim(),
                      rangeKm: _rangeKm.round(),
                      upiId: _upiCtrl.text.trim(),
                      category: _isFood ? 'Homemade Food' : 'Handmade Craft',
                    );
                    Navigator.pushNamedAndRemoveUntil(
                      context,
                      state.vendorStatus == VendorStatus.approved
                          ? AppRoutes.vendorDashboard
                          : AppRoutes.vendorPending,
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
          // Step Progress Indicator
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 6,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Container(
                  height: 6,
                  decoration: BoxDecoration(
                    color: _docUploaded
                        ? AppColors.primary
                        : AppColors.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Container(
                  height: 6,
                  decoration: BoxDecoration(
                    color: _upiCtrl.text.isNotEmpty
                        ? AppColors.primary
                        : AppColors.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Expanded(
                child: Text(
                  '1. SHOP & ZONE',
                  style: AppTypography.labelSm(color: AppColors.primary),
                ),
              ),
              Expanded(
                child: Text(
                  '2. VERIFICATION',
                  textAlign: TextAlign.center,
                  style: AppTypography.labelSm(),
                ),
              ),
              Expanded(
                child: Text(
                  '3. UPI PAYOUT',
                  textAlign: TextAlign.end,
                  style: AppTypography.labelSm(),
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.md),

          // Shop Logo Upload
          WireframeCard(
            onTap: () {
              setState(() => _photoPicked = true);
              showAppToast(context, 'Sample maker photo selected');
            },
            color: AppColors.surfaceContainerLow,
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Row(
              children: [
                if (_photoPicked)
                  const WireframeImage(
                    url: AppImages.makerAvatar,
                    width: 56,
                    height: 56,
                    borderRadius: AppRadius.full,
                  )
                else
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLowest,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.outline),
                    ),
                    child: const Icon(
                      Icons.add_a_photo_outlined,
                      color: AppColors.onSurfaceVariant,
                      size: 22,
                    ),
                  ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Shop Logo or Maker Photo',
                          style: AppTypography.titleMd()),
                      Text(
                        'Visible to nearby buyers on Homemade',
                        style: AppTypography.bodySm(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.sm),

          Text('Kitchen or Studio Name', style: AppTypography.labelLg()),
          const SizedBox(height: AppSpacing.xs),
          TextField(
            controller: _shopNameCtrl,
            style: AppTypography.bodyMd(),
            decoration: const InputDecoration(
              hintText: "e.g. Ananya's Home Bakery",
            ),
          ),

          const SizedBox(height: AppSpacing.sm),

          Text('What do you make?', style: AppTypography.labelLg()),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Expanded(
                child: _TypeChoiceButton(
                  icon: Icons.bakery_dining,
                  label: 'Homemade Food',
                  selected: _isFood,
                  onTap: () => setState(() => _isFood = true),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _TypeChoiceButton(
                  icon: Icons.palette_outlined,
                  label: 'Handmade Craft',
                  selected: !_isFood,
                  onTap: () => setState(() => _isFood = false),
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.sm),

          // Seller Plan
          WireframeCard(
            onTap: () => Navigator.pushNamed(context, AppRoutes.sellerPlans),
            color: AppColors.secondaryContainer,
            borderColor: AppColors.primary,
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Row(
              children: [
                const Icon(
                  Icons.workspace_premium_outlined,
                  color: AppColors.primary,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'SELLER PLAN',
                        style: AppTypography.labelSm(
                          color: AppColors.onSecondaryContainer,
                        ),
                      ),
                      Text(
                        '${state.sellerPlan} selected',
                        style: AppTypography.titleMd(
                          color: AppColors.onSecondaryContainer,
                        ),
                      ),
                      Text(
                        'Compare plans and choose what fits your storefront.',
                        style: AppTypography.bodySm(
                          color: AppColors.onSecondaryContainer,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: AppColors.primary),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          // Pickup Address & Range
          WireframeCard(
            color: AppColors.surfaceContainerLow,
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Pickup Address & Range',
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.titleMd(),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Text('KARNATAKA', style: AppTypography.labelSm()),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('CITY', style: AppTypography.labelSm()),
                          const SizedBox(height: 4),
                          TextField(
                            controller: _cityCtrl,
                            style: AppTypography.bodyMd(),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('PINCODE', style: AppTypography.labelSm()),
                          const SizedBox(height: 4),
                          TextField(
                            controller: _pincodeCtrl,
                            keyboardType: TextInputType.number,
                            style: AppTypography.monoMd(),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text('NEIGHBORHOOD / STREET', style: AppTypography.labelSm()),
                const SizedBox(height: 4),
                TextField(
                  controller: _streetCtrl,
                  style: AppTypography.bodyMd(),
                ),
                const SizedBox(height: AppSpacing.sm),
                Container(
                  padding: const EdgeInsets.only(top: AppSpacing.xs),
                  decoration: const BoxDecoration(
                    border: Border(
                      top: BorderSide(color: AppColors.outlineVariant),
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              'Default Delivery Range',
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.labelLg(),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Text(
                            '${_rangeKm.round()} KM RADIUS',
                            style: AppTypography.labelSm(
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                      Slider(
                        value: _rangeKm,
                        min: 1,
                        max: 25,
                        divisions: 24,
                        activeColor: AppColors.primary,
                        onChanged: (v) => setState(() => _rangeKm = v),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          // Verification & UPI Payout
          WireframeCard(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Row(
              children: [
                const Icon(Icons.upload_file,
                    size: 20, color: AppColors.primary),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('FSSAI / Maker ID Proof',
                          style: AppTypography.titleMd()),
                      Text(
                        _docUploaded
                            ? 'Uploaded: FSSAI_Maker_Cert.pdf'
                            : 'Required for homemade food sellers',
                        style: AppTypography.bodySm(),
                      ),
                    ],
                  ),
                ),
                OutlinedButton(
                  onPressed: () {
                    setState(() => _docUploaded = true);
                    showAppToast(context, 'Certificate attached');
                  },
                  style: OutlinedButton.styleFrom(
                    backgroundColor: AppColors.surfaceContainerLow,
                    side: const BorderSide(color: AppColors.outlineVariant),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                  ),
                  child: Text(
                    _docUploaded ? 'Done' : 'Upload',
                    style: AppTypography.labelLg(),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.sm),

          Text('Payout UPI ID', style: AppTypography.labelLg()),
          const SizedBox(height: AppSpacing.xs),
          TextField(
            controller: _upiCtrl,
            style: AppTypography.monoMd(),
            decoration: const InputDecoration(hintText: 'yourname@okicici'),
          ),
        ],
      ),
    );
  }
}

class _TypeChoiceButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TypeChoiceButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color:
              selected ? AppColors.primary : AppColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.outlineVariant,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: selected ? AppColors.onPrimary : AppColors.onSurface,
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.labelLg(
                  color: selected ? AppColors.onPrimary : AppColors.onSurface,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
