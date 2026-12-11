import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../l10n/app_localizations.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/error_text.dart';
import '../../core/widgets/primary_button.dart';
import '../view_models/sign_up_view_model.dart';
import 'auth_messages.dart';

class SignUpScreen extends StatelessWidget {
  const SignUpScreen({super.key});

  /// Ekranı ViewModel'iyle birlikte kuran rota.
  // ÖĞREN: ChangeNotifierProvider ViewModel'i oluşturur (create) ve ekran
  // kapanınca dispose eder. ViewModel'in ihtiyaç duyduğu repository
  // context.read ile ağacın yukarısından alınır: Flutter'daki bağımlılık
  // enjeksiyonu (C#'taki constructor injection + DI konteyneri).
  static Route<void> route() => CupertinoPageRoute(
        builder: (_) => ChangeNotifierProvider(
          create: (context) =>
              SignUpViewModel(authRepository: context.read<AuthRepository>()),
          child: const SignUpScreen(),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SignUpViewModel>();
    final l10n = AppLocalizations.of(context);

    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          CupertinoSliverNavigationBar(largeTitle: Text(l10n.signUpTitle)),
          SliverPadding(
            padding: AppSpacing.page,
            sliver: SliverList.list(
              children: vm.confirmationSentTo != null
                  ? _confirmation(context, l10n, vm.confirmationSentTo!)
                  : _form(context, l10n, vm),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _form(
    BuildContext context,
    AppLocalizations l10n,
    SignUpViewModel vm,
  ) {
    Future<void> submit() async {
      final result = await vm.submit();
      // ÖĞREN: `await`ten sonra ekran kapanmış olabilir; context'i kullanmadan
      // önce `mounted` kontrolü şart (C#'ta dispose edilmiş nesneye erişim gibi).
      if (result == SignUpResult.signedIn && context.mounted) {
        // Oturum açıldı: AuthGate ana ekrana geçti, üstteki kayıt sayfasını kapat.
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    }

    return [
      AutofillGroup(
        child: Column(
          children: [
            AppTextField(
              label: l10n.authUsernameLabel,
              placeholder: l10n.authUsernameHint,
              onChanged: vm.usernameChanged,
              errorText: l10n.fieldError(vm.usernameError),
              autofillHints: const [AutofillHints.newUsername],
            ),
            const SizedBox(height: AppSpacing.lg),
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
              autofillHints: const [AutofillHints.newPassword],
              onSubmitted: (_) => submit(),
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
        label: l10n.signUpTitle,
        isLoading: vm.isSubmitting,
        onPressed: submit,
      ),
    ];
  }

  List<Widget> _confirmation(
    BuildContext context,
    AppLocalizations l10n,
    String email,
  ) {
    final c = context.colors;
    return [
      Icon(CupertinoIcons.envelope_badge, size: 48, color: c.brandText),
      const SizedBox(height: AppSpacing.lg),
      Text(
        l10n.signUpCheckEmailTitle,
        style: TextStyle(
          color: c.textPrimary,
          fontSize: 22,
          fontWeight: FontWeight.w700,
        ),
      ),
      const SizedBox(height: AppSpacing.sm),
      Text(l10n.signUpCheckEmailBody(email), style: TextStyle(color: c.textSecondary)),
      const SizedBox(height: AppSpacing.xl),
      PrimaryButton(
        label: l10n.signUpBackToSignIn,
        onPressed: () => Navigator.of(context).pop(),
      ),
    ];
  }
}
