import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'core/constants.dart';

/// Composition root: initializes bindings, registers bundled font licenses,
/// installs error handlers, and mounts [ProviderScope] with fail-loud retry.
void bootstrap() {
  WidgetsFlutterBinding.ensureInitialized();

  LicenseRegistry.addLicense(() async* {
    final spaceOfl = await rootBundle.loadString(
      AppConstants.spaceGroteskLicensePath,
    );
    yield LicenseEntryWithLineBreaks(const ['SpaceGrotesk'], spaceOfl);
    final interOfl = await rootBundle.loadString(AppConstants.interLicensePath);
    yield LicenseEntryWithLineBreaks(const ['Inter'], interOfl);
  });

  FlutterError.onError = FlutterError.presentError;
  PlatformDispatcher.instance.onError = (error, stack) {
    FlutterError.reportError(
      FlutterErrorDetails(exception: error, stack: stack),
    );
    return true;
  };

  runApp(
    ProviderScope(
      retry: (count, error) => null,
      child: const StageSeatApp(),
    ),
  );
}
