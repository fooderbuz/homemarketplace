import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/wireframe_widgets.dart';

class SignUpScreen extends StatefulWidget {
  final UserRole initialRole;

  const SignUpScreen({super.key, this.initialRole = UserRole.buyer});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  late UserRole _role = widget.initialRole;

  final _nameController = TextEditingController(text: 'Meera Nair');
  final _emailController =
      TextEditingController(text: 'meera.nair@bengaluru.in');
  final _phoneController = TextEditingController(text: '+91 98450 12345');

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _createAccount() {
    final state = AppStateScope.of(context);

    if (_nameController.text.trim().isEmpty ||
        _emailController.text.trim().isEmpty) {
      showAppToast(context, 'Enter your name and email to continue');
      return;
    }

    state.signUp(
      name: _nameController.text,
      email: _emailController.text,
      phone: _phoneController.text,
      role: _role,
    );

    if (_role == UserRole.vendor) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.vendorOnboarding,
        (r) => false,
      );
    } else {
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.location,
        (r) => false,
        arguments: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isVendor = _role == UserRole.vendor;

    return WireframeShell(
      appBar: const ContextualHeader(
        title: 'Create Account',
        subtitle: 'Join as a buyer or a local maker',
        trailingBadge: 'SIGN UP',
      ),
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.pageMargin),
        children: [
          Text('How will you use Homemade?',
              style: AppTypography.titleMd()),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'This decides the screens and tools you see after signing in.',
            style: AppTypography.bodySm(),
          ),
          const SizedBox(height: AppSpacing.sm),

          _RoleCard(
            icon: Icons.shopping_bag_outlined,
            title: "I'm shopping",
            subtitle: 'Discover local food, bakes, and handmade crafts.',
            selected: !isVendor,
            onTap: () => setState(() => _role = UserRole.buyer),
          ),
          const SizedBox(height: AppSpacing.sm),
          _RoleCard(
            icon: Icons.storefront_outlined,
            title: "I'm selling",
            subtitle: 'Open a storefront, list products, and manage orders.',
            selected: isVendor,
            onTap: () => setState(() => _role = UserRole.vendor),
          ),

          const SizedBox(height: AppSpacing.lg),

          Text('Your Details', style: AppTypography.titleMd()),
          const SizedBox(height: AppSpacing.sm),

          Text('Full Name', style: AppTypography.labelLg()),
          const SizedBox(height: AppSpacing.xs),
          TextField(
            controller: _nameController,
            style: AppTypography.bodyMd(),
            decoration: const InputDecoration(hintText: 'Meera Nair'),
          ),

          const SizedBox(height: AppSpacing.sm),

          Text('Email', style: AppTypography.labelLg()),
          const SizedBox(height: AppSpacing.xs),
          TextField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            style: AppTypography.bodyMd(),
            decoration: const InputDecoration(hintText: 'you@example.com'),
          ),

          const SizedBox(height: AppSpacing.sm),

          Text('Mobile (+91)', style: AppTypography.labelLg()),
          const SizedBox(height: AppSpacing.xs),
          TextField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            style: AppTypography.monoMd(),
          ),

          const SizedBox(height: AppSpacing.md),

          WireframeCard(
            color: isVendor
                ? AppColors.secondaryContainer
                : AppColors.surfaceContainerLow,
            borderColor:
                isVendor ? AppColors.primary : AppColors.outlineVariant,
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  isVendor
                      ? Icons.fact_check_outlined
                      : Icons.local_shipping_outlined,
                  size: 20,
                  color: AppColors.primary,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    isVendor
                        ? 'Vendor accounts need a short seller onboarding and admin approval before the dashboard unlocks.'
                        : 'Buyer accounts go straight to area selection and the local items feed.',
                    style: AppTypography.bodySm(
                      color: isVendor
                          ? AppColors.onSecondaryContainer
                          : AppColors.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          PrimaryButton(
            label: isVendor
                ? 'Continue to Seller Onboarding'
                : 'Create Buyer Account',
            onPressed: _createAccount,
          ),

          const SizedBox(height: AppSpacing.sm),

          TextButton(
            onPressed: () => Navigator.pushNamedAndRemoveUntil(
              context,
              AppRoutes.login,
              (r) => false,
            ),
            child: Text(
              'Already have an account? Sign In',
              style: AppTypography.labelLg(color: AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _RoleCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return WireframeCard(
      onTap: onTap,
      color: selected
          ? AppColors.secondaryContainer
          : AppColors.surfaceContainerLowest,
      borderColor: selected ? AppColors.primary : AppColors.outlineVariant,
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected
                  ? AppColors.primary
                  : AppColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(
                color: selected ? AppColors.primary : AppColors.outlineVariant,
              ),
            ),
            child: Icon(
              icon,
              size: 22,
              color: selected ? AppColors.onPrimary : AppColors.onSurface,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.titleMd(
                    color: selected
                        ? AppColors.onSecondaryContainer
                        : AppColors.onSurface,
                  ),
                ),
                Text(
                  subtitle,
                  style: AppTypography.bodySm(
                    color: selected
                        ? AppColors.onSecondaryContainer
                        : AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            selected ? Icons.check_circle : Icons.radio_button_unchecked,
            color: selected ? AppColors.primary : AppColors.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}
