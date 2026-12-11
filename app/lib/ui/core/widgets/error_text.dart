import 'package:flutter/cupertino.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';

/// Kiremit ikonlu hata metni.
// ÖĞREN: Kontrast kuralı! Açık modda kiremit (#C4513A) krem zemin üstünde
// ≈ 4,1:1; küçük metin için 4,5 sınırının altında. Bu yüzden METİN ana metin
// renginde, "hata" anlamını kiremit renkli İKON taşıyor (ikonlar için
// sınır 3:1, kiremit bunu geçiyor). Renk tek başına anlam taşımamalı.
class ErrorText extends StatelessWidget {
  const ErrorText(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(CupertinoIcons.exclamationmark_circle_fill, size: 16, color: c.danger),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Text(
            message,
            style: TextStyle(color: c.textPrimary, fontSize: 13),
          ),
        ),
      ],
    );
  }
}
