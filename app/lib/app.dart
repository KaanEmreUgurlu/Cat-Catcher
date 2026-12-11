import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/sighting_repository.dart';
import 'data/services/location_service.dart';
import 'data/services/photo_service.dart';
import 'l10n/app_localizations.dart';
import 'ui/auth/view_models/sign_in_view_model.dart';
import 'ui/auth/widgets/sign_in_screen.dart';
import 'ui/home/home_screen.dart';

class CatCatcherApp extends StatelessWidget {
  // ÖĞREN: Repository dışarıdan verilir. main.dart gerçeğini
  // (SupabaseAuthRepository), testler sahtesini (FakeAuthRepository) verir.
  const CatCatcherApp({
    super.key,
    required this.authRepository,
    required this.sightingRepository,
    required this.photoService,
    required this.locationService,
  });

  final AuthRepository authRepository;
  final SightingRepository sightingRepository;
  final PhotoService photoService;
  final LocationService locationService;

  @override
  Widget build(BuildContext context) {
    // ÖĞREN: Provider.value, var olan nesneyi ağaca koyar; altındaki her
    // widget context.read<AuthRepository>() ile ona ulaşır. (Nesneyi biz
    // oluşturmadığımız için `.value` kullanılır; dispose provider'ın işi değil.)
    // ÖĞREN: MultiProvider = iç içe birden çok Provider'ı düz bir listeyle
    // yazmanın kısayolu. Hepsi uygulamanın tepesinde; her ekran ihtiyacını
    // context.read<T>() ile alır (C#'taki DI container'dan servis istemek gibi).
    return MultiProvider(
      providers: [
        Provider<AuthRepository>.value(value: authRepository),
        Provider<SightingRepository>.value(value: sightingRepository),
        Provider<PhotoService>.value(value: photoService),
        Provider<LocationService>.value(value: locationService),
      ],
      child: MaterialApp(
        // CupertinoApp yerine MaterialApp: bkz. OGRENME_NOTLARI, Sprint 1 · Adım 1.
        onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.system,
        // ÖĞREN: Çeviri "delegate"leri: bizim metinlerimiz + Material/Cupertino
        // bileşenlerinin kendi metinleri (ör. "Kes/Kopyala/Yapıştır" menüsü).
        // Telefonun dili desteklenmiyorsa listedeki ilk dil (en) kullanılır.
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => DefaultTextStyle(
          style: CupertinoTheme.of(context).textTheme.textStyle,
          child: child!,
        ),
        home: const AuthGate(),
      ),
    );
  }
}

/// Oturum açıksa ana ekranı, değilse giriş ekranını gösterir.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late final AuthRepository _authRepository;
  late final Stream<bool> _signedInChanges;

  // ÖĞREN: Stream'i build içinde değil initState'te bir kez alıyoruz.
  // build her çağrıldığında yeni bir stream oluşsaydı StreamBuilder her
  // seferinde yeniden abone olur, olay kaçırabilirdi.
  @override
  void initState() {
    super.initState();
    _authRepository = context.read<AuthRepository>();
    _signedInChanges = _authRepository.signedInChanges;
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<bool>(
      stream: _signedInChanges,
      initialData: _authRepository.isSignedIn,
      builder: (context, snapshot) {
        if (snapshot.data ?? false) return const HomeScreen();
        return ChangeNotifierProvider(
          create: (context) =>
              SignInViewModel(authRepository: context.read<AuthRepository>()),
          child: const SignInScreen(),
        );
      },
    );
  }
}
