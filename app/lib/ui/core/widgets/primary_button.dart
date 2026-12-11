import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';

/// Marka renginde, tam genişlikte ana buton. Yüklenirken döner gösterge.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SizedBox(
      width: double.infinity,
      child: CupertinoButton(
        color: c.brand,
        // Yüklenirken buton pasif ama rengi sönmesin.
        disabledColor: c.brand,
        borderRadius: AppRadius.button,
        minimumSize: const Size.square(AppSpacing.minTapTarget),
        onPressed: isLoading
            ? null
            : () {
                // ÖĞREN: Önemli dokunuşlarda hafif titreşim (CLAUDE.md:
                // premium his). iOS'ta Taptic Engine'i kullanır.
                HapticFeedback.mediumImpact();
                onPressed();
              },
        child: isLoading
            ? CupertinoActivityIndicator(color: c.onBrand)
            : Text(
                label,
                style: TextStyle(color: c.onBrand, fontWeight: FontWeight.w600),
              ),
      ),
    );
  }
}
