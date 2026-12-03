import 'package:flutter/material.dart';
import '../core/route_access.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/wireframe_widgets.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _redirected = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _redirected) return;
      final state = AppStateScope.of(context);
      if (state.isSignedIn) {
        _redirected = true;
        Navigator.pushNamedAndRemoveUntil(
          context,
          roleHomeRoute(state),
          (r) => false,
        );
      }
    });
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
          children: [
            // Top Brand Bar
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                      child: const Icon(
                        Icons.storefront,
                        color: AppColors.onPrimary,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      'HOMEMADE · V1.0',
                      style: AppTypography.labelSm(color: AppColors.onSurface),
                    ),
                  ],
                ),
                const MonoTagBadge(
                  text: 'BENGALURU',
                  backgroundColor: AppColors.secondaryContainer,
                  textColor: AppColors.onSecondaryContainer,
                  borderColor: null,
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.xl),

            // Main Hero & Sample Showcase
            Column(
              children: [
                Row(
                  children: const [
                    Expanded(
                      child: AspectRatio(
                        aspectRatio: 3 / 4,
                        child: WireframeImage(
                          url: AppImages.sourdough,
                          borderRadius: AppRadius.md,
                          fallbackIcon: Icons.bakery_dining,
                          fallbackLabel: 'BREAD',
                        ),
                      ),
                    ),
                    SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: AspectRatio(
                        aspectRatio: 3 / 4,
                        child: WireframeImage(
                          url: AppImages.mug,
                          borderRadius: AppRadius.md,
                          fallbackIcon: Icons.local_cafe_outlined,
                          fallbackLabel: 'CERAMICS',
                        ),
                      ),
                    ),
                    SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: AspectRatio(
                        aspectRatio: 3 / 4,
                        child: WireframeImage(
                          url: AppImages.jam,
                          borderRadius: AppRadius.md,
                          fallbackIcon: Icons.kitchen_outlined,
                          fallbackLabel: 'PANTRY',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  'Homemade',
                  textAlign: TextAlign.center,
                  style: AppTypography.displayLgMobile(),
                ),
                const SizedBox(height: AppSpacing.sm),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 300),
                  child: Text(
                    'Fresh home-cooked food, bakes, and handmade crafts from verified neighbors near you.',
                    textAlign: TextAlign.center,
                    style: AppTypography.bodyMd(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: const [
                    _PillTag(label: 'HOME KITCHENS'),
                    _PillTag(label: 'ARTISAN CRAFTS'),
                    _PillTag(label: 'UPI & LOCAL PICKUP'),
                  ],
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.xl),

            // Bottom Launch Actions
            Container(
              padding: const EdgeInsets.only(top: AppSpacing.md),
              decoration: const BoxDecoration(
                border: Border(
                  top: BorderSide(color: AppColors.outlineVariant, width: 1),
                ),
              ),
              child: Column(
                children: [
                  PrimaryButton(
                    label: 'Get Started',
                    onPressed: () =>
                        Navigator.pushNamed(context, AppRoutes.login),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  SecondaryButton(
                    label: 'Browse Local Makers',
                    onPressed: () => Navigator.pushNamed(
                      context,
                      AppRoutes.location,
                      arguments: true,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PillTag extends StatelessWidget {
  final String label;

  const _PillTag({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Text(
        label,
        style: AppTypography.labelSm(color: AppColors.onSurface),
      ),
    );
  }
}
