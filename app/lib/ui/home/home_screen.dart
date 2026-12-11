import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../data/repositories/auth_repository.dart';
import '../../l10n/app_localizations.dart';

/// GEÇİCİ ana ekran. Sprint 2–4'te tab bar (Keşfet, KediDex, Kamera...) gelecek;
/// gerçek içerik gelince bu ekrana bir ViewModel eklenecek.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;

    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          CupertinoSliverNavigationBar(
            largeTitle: Text(l10n.appTitle),
            trailing: CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: () => context.read<AuthRepository>().signOut(),
              child: Text(l10n.signOut),
            ),
          ),
          SliverPadding(
            padding: AppSpacing.page,
            sliver: SliverToBoxAdapter(
              child: Text(l10n.homeSignedIn, style: TextStyle(color: c.textSecondary)),
            ),
          ),
        ],
      ),
    );
  }
}
