import 'package:flutter/material.dart';
import '../core/route_access.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/wireframe_widgets.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  int _authTab = 0; // 0: Email & Password, 1: Phone (+91 OTP)
  bool _obscurePassword = true;
  bool _otpSent = false;
  UserRole _selectedRole = UserRole.buyer;

  final _emailController =
      TextEditingController(text: 'meera.nair@bengaluru.in');
  final _passwordController = TextEditingController(text: 'password123');
  final _phoneController = TextEditingController(text: '+91 98450 12345');
  final _otpController = TextEditingController(text: '4821');

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  void _completeSignIn() {
    final state = AppStateScope.of(context);
    state.signIn(email: _emailController.text, role: _selectedRole);

    if (_selectedRole == UserRole.vendor) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        roleHomeRoute(state),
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
    return WireframeShell(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.pageMargin,
          vertical: AppSpacing.lg,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Top Brand Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                      child: const Icon(
                        Icons.storefront,
                        color: AppColors.onPrimary,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text('Homemade', style: AppTypography.titleMd()),
                  ],
                ),
                const MonoTagBadge(text: 'AUTH'),
              ],
            ),

            const SizedBox(height: AppSpacing.xl),

            Text('Welcome back', style: AppTypography.displayLgMobile()),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Sign in to order local homemade goods or manage your shop.',
              style: AppTypography.bodyMd(color: AppColors.onSurfaceVariant),
            ),

            const SizedBox(height: AppSpacing.md),

            // Account Type
            Text('Sign in as', style: AppTypography.labelLg()),
            const SizedBox(height: AppSpacing.xs),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: AppColors.outlineVariant),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _RoleChoice(
                      icon: Icons.shopping_bag_outlined,
                      label: 'Buyer',
                      selected: _selectedRole == UserRole.buyer,
                      onTap: () =>
                          setState(() => _selectedRole = UserRole.buyer),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: _RoleChoice(
                      icon: Icons.storefront_outlined,
                      label: 'Vendor',
                      selected: _selectedRole == UserRole.vendor,
                      onTap: () =>
                          setState(() => _selectedRole = UserRole.vendor),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.md),

            // Auth Method Tabs
            Container(
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: AppColors.outlineVariant),
                ),
              ),
              child: Row(
                children: [
                  _AuthTab(
                    label: 'Email & Password',
                    selected: _authTab == 0,
                    onTap: () => setState(() => _authTab = 0),
                  ),
                  _AuthTab(
                    label: 'Phone (+91 OTP)',
                    selected: _authTab == 1,
                    onTap: () => setState(() => _authTab = 1),
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.md),

            if (_authTab == 0) ...[
              Text('Email or Mobile (+91)', style: AppTypography.labelLg()),
              const SizedBox(height: AppSpacing.xs),
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                style: AppTypography.bodyMd(),
                decoration: const InputDecoration(
                  hintText: 'you@example.com or +91 98450 12345',
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Password', style: AppTypography.labelLg()),
                  GestureDetector(
                    onTap: () => showAppToast(
                      context,
                      'Password reset link sent to ${_emailController.text}',
                    ),
                    child: Text(
                      'Forgot password?',
                      style: AppTypography.bodySm(color: AppColors.primary)
                          .copyWith(decoration: TextDecoration.underline),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              TextField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                style: AppTypography.bodyMd(),
                decoration: InputDecoration(
                  suffixIcon: IconButton(
                    onPressed: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility
                          : Icons.visibility_off,
                      color: AppColors.onSurfaceVariant,
                      size: 20,
                    ),
                  ),
                ),
              ),
            ] else ...[
              Text('Mobile Number (+91)', style: AppTypography.labelLg()),
              const SizedBox(height: AppSpacing.xs),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      style: AppTypography.monoMd(),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  SizedBox(
                    height: 44,
                    child: OutlinedButton(
                      onPressed: () {
                        setState(() => _otpSent = true);
                        showAppToast(context, 'OTP 4821 sent to mobile');
                      },
                      style: OutlinedButton.styleFrom(
                        backgroundColor: AppColors.surfaceContainerLowest,
                        side: const BorderSide(color: AppColors.outlineVariant),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                      ),
                      child: Text(
                        _otpSent ? 'Resend' : 'Send OTP',
                        style: AppTypography.labelLg(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text('4-Digit OTP', style: AppTypography.labelLg()),
              const SizedBox(height: AppSpacing.xs),
              TextField(
                controller: _otpController,
                keyboardType: TextInputType.number,
                style: AppTypography.monoMd(),
                decoration: const InputDecoration(hintText: 'Enter OTP'),
              ),
            ],

            const SizedBox(height: AppSpacing.md),

            PrimaryButton(
              label: _authTab == 0 ? 'Sign In' : 'Verify & Sign In',
              onPressed: _completeSignIn,
            ),

            const SizedBox(height: AppSpacing.lg),

            // Divider
            Row(
              children: [
                const Expanded(
                    child: Divider(color: AppColors.outlineVariant, height: 1)),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                  child: Text(
                    'OR CONTINUE WITH',
                    style: AppTypography.labelSm(),
                  ),
                ),
                const Expanded(
                    child: Divider(color: AppColors.outlineVariant, height: 1)),
              ],
            ),

            const SizedBox(height: AppSpacing.md),

            Row(
              children: [
                Expanded(
                  child: SecondaryButton(
                    label: 'Google',
                    icon: Icons.account_circle_outlined,
                    onPressed: _completeSignIn,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: SecondaryButton(
                    label: 'Phone OTP',
                    icon: Icons.sms_outlined,
                    onPressed: () => setState(() => _authTab = 1),
                  ),
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.xl),

            // Bottom Sign Up Link
            Container(
              padding: const EdgeInsets.only(top: AppSpacing.md),
              decoration: const BoxDecoration(
                border: Border(
                  top: BorderSide(color: AppColors.outlineVariant),
                ),
              ),
              child: Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text('New to Homemade? ', style: AppTypography.bodySm()),
                  GestureDetector(
                    onTap: () => Navigator.pushNamed(
                      context,
                      AppRoutes.signUp,
                    ),
                    child: Text(
                      'Create Account',
                      style: AppTypography.labelLg(color: AppColors.primary)
                          .copyWith(decoration: TextDecoration.underline),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.sm),

            TextButton(
              onPressed: () {
                final state = AppStateScope.of(context);
                state.signIn(
                  email: 'admin@homemade.in',
                  role: UserRole.admin,
                );
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  AppRoutes.adminPanel,
                  (r) => false,
                );
              },
              child: Text(
                'Open Admin Demo',
                style: AppTypography.labelSm(color: AppColors.onSurfaceVariant),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AuthTab extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _AuthTab({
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

class _RoleChoice extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _RoleChoice({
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
          color: selected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: selected ? AppColors.onPrimary : AppColors.onSurface,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: AppTypography.labelLg(
                color: selected ? AppColors.onPrimary : AppColors.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
