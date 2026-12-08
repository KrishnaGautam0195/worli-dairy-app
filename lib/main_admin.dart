import 'package:flutter/material.dart';

import 'app/app.dart';
import 'core/utils/http_overrides_stub.dart'
    if (dart.library.io) 'core/utils/http_overrides_io.dart';
import 'core/utils/url_strategy_stub.dart'
    if (dart.library.js_interop) 'core/utils/url_strategy_web.dart';
import 'initializer.dart';

/// Optional explicit entrypoint launching the Admin Web portal directly.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  configureHttpOverrides();
  configureWebUrlStrategy();

  await Initializer.init();
  runApp(const WorliDairyApp(isWebOverride: true));
}
