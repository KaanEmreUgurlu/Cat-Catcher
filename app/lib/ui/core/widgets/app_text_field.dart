import 'package:flutter/cupertino.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import 'error_text.dart';

/// Etiketli, iOS tarzı metin alanı. Altında isteğe bağlı hata metni.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.label,
    required this.onChanged,
    this.placeholder,
    this.errorText,
    this.keyboardType,
    this.textInputAction = TextInputAction.next,
    this.autofillHints,
    this.obscureText = false,
    this.onSubmitted,
  });

  final String label;
  final ValueChanged<String> onChanged;
  final String? placeholder;
  final String? errorText;
  final TextInputType? keyboardType;
  final TextInputAction textInputAction;
  final Iterable<String>? autofillHints;
  final bool obscureText;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final hasError = errorText != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: c.textSecondary,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        CupertinoTextField(
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          placeholder: placeholder,
          placeholderStyle: TextStyle(color: c.textSecondary),
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          // ÖĞREN: autofillHints iOS'un şifre yöneticisini (Anahtar Zinciri)
          // devreye sokar: e-posta/şifre önerir, kayıtta güçlü şifre üretir.
          autofillHints: autofillHints,
          obscureText: obscureText,
          autocorrect: false,
          enableSuggestions: !obscureText,
          padding: AppSpacing.listTile,
          decoration: BoxDecoration(
            borderRadius: AppRadius.input,
            border: Border.all(
              color: hasError ? c.danger : c.border,
              width: hasError ? 1.5 : 1,
            ),
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: AppSpacing.xs),
          ErrorText(errorText!),
        ],
      ],
    );
  }
}
