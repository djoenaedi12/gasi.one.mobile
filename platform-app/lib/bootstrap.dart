import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import 'app/app.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  // TRANSITION[LEGACY-LOCALIZATION]: initialize before mounting EasyLocalization.
  await EasyLocalization.ensureInitialized();
  runApp(const GasioneApp());
}
