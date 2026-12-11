import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/error_text.dart';
import '../../core/widgets/primary_button.dart';
import '../view_models/sign_in_view_model.dart';
import 'auth_messages.dart';
import 'sign_up_screen.dart';

class SignInScreen extends StatelessWidget {
  const SignInScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // ÖĞREN: watch = "bu ViewModel değişince beni yeniden çiz" (abone ol).
    // read = "bir kez al, abone olma"; buton tıklaması gibi olaylarda kullanılır.
    // build içinde watch, olay işleyicilerinde read: provider'ın temel kuralı.
    final vm = context.watch<SignInViewModel>();
    final l10n = AppLocalizations.of(context);
    final c = context.colors;

    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          CupertinoSliverNavigationBar(largeTitle: Text(l10n.signInTitle)),
          SliverPadding(
            padding: AppSpacing.page,
            sliver: SliverList.list(
              children: [
                Text(l10n.slogan, style: TextStyle(color: c.textSecondary)),
                const SizedBox(height: AppSpacing.xl),
                // ÖĞREN: AutofillGroup, iOS'a "bu alanlar aynı giriş formuna
                // ait" der; şifre yöneticisi e-posta ve şifreyi birlikte doldurur.
                AutofillGroup(
                  child: Column(
                    children: [
                      AppTextField(
                        label: l10n.authEmailLabel,
                        onChanged: vm.emailChanged,
                        errorText: l10n.fieldError(vm.emailError),
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.email],
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      AppTextField(
                        label: l10n.authPasswordLabel,
                        onChanged: vm.passwordChanged,
                        errorText: l10n.fieldError(vm.passwordError),
                        obscureText: true,
                        textInputAction: TextInputAction.done,
                        autofillHints: const [AutofillHints.password],
                        onSubmitted: (_) => vm.submit(),
                      ),
                    ],
                  ),
                ),
                if (vm.failure case final failure?) ...[
                  const SizedBox(height: AppSpacing.lg),
                  ErrorText(l10n.authFailure(failure)),
                ],
                const SizedBox(height: AppSpacing.xl),
                PrimaryButton(
                  label: l10n.signInTitle,
                  isLoading: vm.isSubmitting,
                  onPressed: vm.submit,
                ),
                const SizedBox(height: AppSpacing.sm),
                CupertinoButton(
                  onPressed: () => Navigator.of(context).push(SignUpScreen.route()),
                  child: Text(l10n.signInNoAccount),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
