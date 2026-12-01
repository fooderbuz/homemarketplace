import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Shows catalog loading progress or an API error with a retry action.
///
/// Renders nothing once the catalog has loaded successfully, so screens stay
/// unchanged when seed data or the API is available.
class CatalogStatusBanner extends StatelessWidget {
  final bool loading;
  final String? error;
  final VoidCallback? onRetry;

  const CatalogStatusBanner({
    super.key,
    this.loading = false,
    this.error,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final message = error;
    if (message == null && !loading) return const SizedBox.shrink();

    final isError = message != null;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: isError
              ? AppColors.errorContainer
              : AppColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: isError ? AppColors.error : AppColors.outlineVariant,
          ),
        ),
        child: Row(
          children: [
            if (loading)
              const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else
              const Icon(
                Icons.cloud_off_outlined,
                size: 18,
                color: AppColors.error,
              ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                message ?? 'Loading local catalog…',
                style: AppTypography.bodySm(
                  color: isError
                      ? AppColors.onErrorContainer
                      : AppColors.onSurfaceVariant,
                ),
              ),
            ),
            if (isError && onRetry != null)
              TextButton(
                onPressed: onRetry,
                child: Text('Retry', style: AppTypography.labelSm()),
              ),
          ],
        ),
      ),
    );
  }
}
