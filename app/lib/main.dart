import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'core/theme/app_colors.dart';
import 'core/theme/app_radius.dart';
import 'core/theme/app_spacing.dart';
import 'core/theme/app_theme.dart';

void main() {
  runApp(const CatCatcherApp());
}

class CatCatcherApp extends StatelessWidget {
  const CatCatcherApp({super.key});

  @override
  Widget build(BuildContext context) {
    // ÖĞREN: CupertinoApp yerine MaterialApp, çünkü kendi renklerimiz
    // (ThemeExtension) yalnızca Material'ın ThemeData'sında yaşayabiliyor.
    // MaterialApp içinde Cupertino widget'ları kullanmak serbest.
    return MaterialApp(
      title: 'Cat Catcher',
      debugShowCheckedModeBanner: false,
      // ÖĞREN: Flutter telefonun ayarına bakıp iki temadan birini seçer ve
      // değişince AppColors.lerp ile yumuşak geçiş yapar.
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      // ÖĞREN: Tuzak! MaterialApp, üstünde Material zemin (Scaffold vb.)
      // olmayan Text'leri bilerek sarı çift alt çizgiyle gösterir. Cupertino
      // sayfaları kullanacağımız için tüm uygulamaya Cupertino metin stilini
      // varsayılan olarak veriyoruz.
      builder: (context, child) => DefaultTextStyle(
        style: CupertinoTheme.of(context).textTheme.textStyle,
        child: child!,
      ),
      home: const ThemePreviewPage(),
    );
  }
}

/// GEÇİCİ: Temanın çalıştığını görmek için.
/// Giriş ekranı gelince silinecek; metinler bu yüzden l10n'a taşınmadı.
class ThemePreviewPage extends StatelessWidget {
  const ThemePreviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    // Record listesi: C#'taki (string, Color, Color) tuple'ı gibi.
    final swatches = <(String, Color, Color)>[
      ('brand', c.brand, c.onBrand),
      ('accent', c.accent, c.onAccent),
      ('danger', c.danger, c.onDanger),
    ];

    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          // ÖĞREN: iOS'un büyük kalın başlığı. Aşağı kaydırınca küçülüp üst
          // çubuğa yerleşir. "Sliver" = kaydırılabilir alanın bir parçası.
          const CupertinoSliverNavigationBar(largeTitle: Text('Tema')),
          SliverPadding(
            padding: AppSpacing.page,
            sliver: SliverList.separated(
              itemCount: swatches.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
              itemBuilder: (context, i) {
                final (name, bg, fg) = swatches[i];
                return Container(
                  height: 64,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: AppRadius.card,
                  ),
                  child: Text(
                    name,
                    style: TextStyle(color: fg, fontWeight: FontWeight.w600),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
