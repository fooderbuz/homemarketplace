import 'package:flutter/material.dart';
import '../models/marketplace_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/wireframe_widgets.dart';

class AddHomemadeProductScreen extends StatefulWidget {
  final String? itemId;

  const AddHomemadeProductScreen({super.key, this.itemId});

  @override
  State<AddHomemadeProductScreen> createState() =>
      _AddHomemadeProductScreenState();
}

class _AddHomemadeProductScreenState extends State<AddHomemadeProductScreen> {
  bool _isFood = true;
  bool _initialized = false;
  final _titleCtrl = TextEditingController(text: 'Country Sourdough Loaf');
  final _priceCtrl = TextEditingController(text: '320');
  final _stockCtrl = TextEditingController(text: '6');
  final _descCtrl = TextEditingController(
    text:
        '24-hour fermented country loaf (900g). Organic bread flour, whole wheat, sea salt.',
  );

  String _category = 'Baked Goods';
  double _rangeKm = 5;
  bool _localPickup = true;
  bool _deliveryAvailable = true;
  String _selectedImage = AppImages.sourdough;

  static const _categories = [
    'Baked Goods',
    'Jams & Pantry',
    'Home Meals',
    'Ceramics',
    'Candles & Soaps',
    'Textiles & Bags',
  ];

  @override
  void dispose() {
    _titleCtrl.dispose();
    _priceCtrl.dispose();
    _stockCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;

    final itemId = widget.itemId;
    if (itemId == null) return;

    final item = AppStateScope.of(context).itemById(itemId);
    if (item == null) return;

    _titleCtrl.text = item.title;
    _priceCtrl.text = '${item.priceInr}';
    _stockCtrl.text = '${item.stock}';
    _descCtrl.text = item.description;
    _category = item.category.isEmpty ? _category : item.category;
    _isFood = item.department == ItemDepartment.food;
    _deliveryAvailable = item.deliveryAvailable;
    _selectedImage = item.imageUrl.isEmpty ? _selectedImage : item.imageUrl;
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final categoryOptions = _categories.contains(_category)
        ? _categories
        : <String>[_category, ..._categories];

    return WireframeShell(
      appBar: ContextualHeader(
        title: widget.itemId == null ? 'List a Product' : 'Edit Product',
        subtitle: '${state.vendorShopName} · ${state.selectedArea}',
        trailingBadge: 'VENDOR',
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
                    'Saved draft "${_titleCtrl.text}"',
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                flex: 2,
                child: PrimaryButton(
                  label: widget.itemId == null ? 'Publish Product' : 'Save Changes',
                  onPressed: () {
                    final price = int.tryParse(_priceCtrl.text.trim()) ?? 320;
                    final stock = int.tryParse(_stockCtrl.text.trim()) ?? 6;
                    final title = _titleCtrl.text.trim().isEmpty
                        ? 'Homemade Special'
                        : _titleCtrl.text.trim();
                    final department = _isFood
                        ? ItemDepartment.food
                        : ItemDepartment.craft;

                    if (widget.itemId == null) {
                      state.addVendorProduct(
                        title: title,
                        category: _category,
                        department: department,
                        priceInr: price,
                        stock: stock,
                        description: _descCtrl.text.trim(),
                        rangeKm: _rangeKm.round(),
                        deliveryAvailable: _deliveryAvailable,
                        imageUrl: _selectedImage,
                      );
                      showAppToast(context, 'Published "$title"!');
                    } else {
                      state.updateVendorProduct(
                        itemId: widget.itemId!,
                        title: title,
                        category: _category,
                        department: department,
                        priceInr: price,
                        stock: stock,
                        description: _descCtrl.text.trim(),
                        rangeKm: _rangeKm.round(),
                        deliveryAvailable: _deliveryAvailable,
                        imageUrl: _selectedImage,
                      );
                      showAppToast(context, 'Updated "$title"!');
                    }
                    Navigator.pop(context);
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
          // Product Photos Upload
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Product Photos', style: AppTypography.titleMd()),
              Text('1 / 5 UPLOADED', style: AppTypography.labelSm()),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Expanded(
                child: AspectRatio(
                  aspectRatio: 1,
                  child: Stack(
                    children: [
                      WireframeImage(
                        url: _selectedImage,
                        borderRadius: AppRadius.md,
                      ),
                      const Positioned(
                        top: 4,
                        left: 4,
                        child: MonoTagBadge(
                          text: 'MAIN',
                          backgroundColor: AppColors.surfaceContainerLowest,
                          textColor: AppColors.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: AspectRatio(
                  aspectRatio: 1,
                  child: WireframeCard(
                    onTap: () {
                      setState(() => _selectedImage = AppImages.mug);
                      showAppToast(context, 'Switched sample photo');
                    },
                    color: AppColors.surfaceContainerLow,
                    borderColor: AppColors.outline,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.add_a_photo_outlined, size: 22),
                        const SizedBox(height: 4),
                        Text('ADD PHOTO', style: AppTypography.labelSm()),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: AspectRatio(
                  aspectRatio: 1,
                  child: WireframeCard(
                    onTap: () {
                      setState(() => _selectedImage = AppImages.jam);
                      showAppToast(context, 'Picked photo from gallery');
                    },
                    color: AppColors.surfaceContainerLow,
                    borderColor: AppColors.outline,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.add_photo_alternate_outlined, size: 22),
                        const SizedBox(height: 4),
                        Text('GALLERY', style: AppTypography.labelSm()),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.md),

          // Department Split
          Text('Item Type', style: AppTypography.labelLg()),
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
                  child: _DeptChoice(
                    icon: Icons.bakery_dining,
                    label: 'Homemade Food',
                    selected: _isFood,
                    onTap: () => setState(() => _isFood = true),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: _DeptChoice(
                    icon: Icons.palette_outlined,
                    label: 'Handmade Craft',
                    selected: !_isFood,
                    onTap: () => setState(() => _isFood = false),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          Text('Product Title', style: AppTypography.labelLg()),
          const SizedBox(height: AppSpacing.xs),
          TextField(
            controller: _titleCtrl,
            style: AppTypography.bodyMd(),
            decoration: const InputDecoration(
              hintText: 'e.g. Country Sourdough Loaf',
            ),
          ),

          const SizedBox(height: AppSpacing.sm),

          Text('Category', style: AppTypography.labelLg()),
          const SizedBox(height: AppSpacing.xs),
          DropdownButtonFormField<String>(
            value: _category,
            items: categoryOptions
                .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => _category = v);
            },
          ),

          const SizedBox(height: AppSpacing.sm),

          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Price (₹)', style: AppTypography.labelLg()),
                    const SizedBox(height: AppSpacing.xs),
                    TextField(
                      controller: _priceCtrl,
                      keyboardType: TextInputType.number,
                      style: AppTypography.monoMd(),
                      decoration: const InputDecoration(prefixText: '₹ '),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Daily Stock', style: AppTypography.labelLg()),
                    const SizedBox(height: AppSpacing.xs),
                    TextField(
                      controller: _stockCtrl,
                      keyboardType: TextInputType.number,
                      style: AppTypography.monoMd(),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.sm),

          Text('Description & Ingredients', style: AppTypography.labelLg()),
          const SizedBox(height: AppSpacing.xs),
          TextField(
            controller: _descCtrl,
            maxLines: 2,
            style: AppTypography.bodyMd(),
          ),

          const SizedBox(height: AppSpacing.md),

          // Fulfillment & Area
          WireframeCard(
            color: AppColors.surfaceContainerLow,
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Area: ${state.selectedArea}, ${state.vendorCity}',
                      style: AppTypography.titleMd(),
                    ),
                    Text(state.vendorPincode, style: AppTypography.labelSm()),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Available Range (km)', style: AppTypography.labelLg()),
                    Text(
                      '${_rangeKm.round()} KM RADIUS',
                      style: AppTypography.labelSm(color: AppColors.primary),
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
                Wrap(
                  spacing: AppSpacing.xs,
                  children: [2, 5, 10, 25].map((km) {
                    final label = km == 25 ? 'City-wide' : '$km km';
                    final selected = _rangeKm.round() == km;
                    return ChoiceChip(
                      label: Text(
                        label,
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
                          setState(() => _rangeKm = km.toDouble()),
                    );
                  }).toList(),
                ),
                const Divider(color: AppColors.outlineVariant),
                Row(
                  children: [
                    Checkbox(
                      value: _localPickup,
                      activeColor: AppColors.primary,
                      onChanged: (v) =>
                          setState(() => _localPickup = v ?? true),
                    ),
                    Text('Local Pickup', style: AppTypography.bodySm()),
                    const SizedBox(width: AppSpacing.md),
                    Checkbox(
                      value: _deliveryAvailable,
                      activeColor: AppColors.primary,
                      onChanged: (v) =>
                          setState(() => _deliveryAvailable = v ?? true),
                    ),
                    Text('Delivery (₹40)', style: AppTypography.bodySm()),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DeptChoice extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _DeptChoice({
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
