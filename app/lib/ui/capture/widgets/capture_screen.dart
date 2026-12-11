import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../data/repositories/sighting_repository.dart';
import '../../../data/services/location_service.dart';
import '../../../data/services/photo_service.dart';
import '../../../l10n/app_localizations.dart';
import '../../core/widgets/error_text.dart';
import '../../core/widgets/primary_button.dart';
import '../view_models/capture_view_model.dart';

/// "Kedi yakala": fotoğraf çek ya da seç → konum → yükle.
class CaptureScreen extends StatelessWidget {
  const CaptureScreen({super.key});

  static Route<void> route() => CupertinoPageRoute(
    builder: (_) => ChangeNotifierProvider(
      create: (context) => CaptureViewModel(
        photoService: context.read<PhotoService>(),
        locationService: context.read<LocationService>(),
        sightingRepository: context.read<SightingRepository>(),
      ),
      child: const CaptureScreen(),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final vm = context.watch<CaptureViewModel>();

    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(middle: Text(l10n.captureTitle)),
      child: SafeArea(
        child: ListView(
          padding: AppSpacing.page,
          children: [
            _Preview(vm: vm),
            const SizedBox(height: AppSpacing.xl),
            ..._content(context, vm, l10n),
            const SizedBox(height: AppSpacing.xl),
            Text(
              l10n.capturePrivacyNote,
              style: TextStyle(color: c.textSecondary, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _content(BuildContext context, CaptureViewModel vm, AppLocalizations l10n) {
    // ÖĞREN: Dart 3 switch ifadesi: her enum değeri için ne çizileceği tek
    // yerde. Yeni bir CaptureStep eklenirse derleyici burayı "eksik durum"
    // diye uyarır (exhaustive switch); unutmak mümkün değil.
    return switch (vm.step) {
      CaptureStep.idle || CaptureStep.picking => [
        PrimaryButton(
          label: l10n.captureTakePhoto,
          isLoading: vm.step == CaptureStep.picking,
          onPressed: () => vm.capture(PhotoSource.camera),
        ),
        const SizedBox(height: AppSpacing.sm),
        CupertinoButton(
          onPressed: vm.isBusy ? null : () => vm.capture(PhotoSource.gallery),
          child: Text(l10n.capturePickFromGallery),
        ),
      ],
      CaptureStep.locating => [_Status(l10n.captureLocating)],
      CaptureStep.uploading => [_Status(l10n.captureUploading)],
      CaptureStep.done => [
        Text(l10n.captureDone, textAlign: TextAlign.center),
        const SizedBox(height: AppSpacing.lg),
        PrimaryButton(label: l10n.captureAnother, onPressed: vm.reset),
      ],
      CaptureStep.failed => [
        ErrorText(_failureText(l10n, vm.failure)),
        const SizedBox(height: AppSpacing.lg),
        PrimaryButton(label: l10n.captureAnother, onPressed: vm.reset),
      ],
    };
  }

  String _failureText(AppLocalizations l10n, CaptureFailure? failure) => switch (failure) {
    CaptureFailure.locationOff => l10n.captureErrorLocationOff,
    CaptureFailure.locationDenied => l10n.captureErrorLocationDenied,
    CaptureFailure.locationDeniedForever => l10n.captureErrorLocationDeniedForever,
    CaptureFailure.locationUnavailable => l10n.captureErrorLocationUnavailable,
    CaptureFailure.upload || null => l10n.captureErrorUpload,
  };
}

class _Preview extends StatelessWidget {
  const _Preview({required this.vm});

  final CaptureViewModel vm;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final photo = vm.photo;
    return AspectRatio(
      aspectRatio: 3 / 4,
      child: ClipRRect(
        borderRadius: AppRadius.card,
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(color: c.border),
            borderRadius: AppRadius.card,
          ),
          // ÖĞREN: Image.memory, EXIF'i silinmiş baytları gösterir; yani
          // ekranda gördüğün tam olarak sunucuya gidecek olan dosyadır.
          child: photo == null
              ? Icon(CupertinoIcons.camera, size: 48, color: c.textSecondary)
              : Image.memory(photo, fit: BoxFit.cover, gaplessPlayback: true),
        ),
      ),
    );
  }
}

class _Status extends StatelessWidget {
  const _Status(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const CupertinoActivityIndicator(),
        const SizedBox(width: AppSpacing.sm),
        Text(text),
      ],
    );
  }
}
