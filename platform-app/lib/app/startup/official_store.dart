import 'dart:io';

import 'package:url_launcher/url_launcher.dart';

final Uri _androidStoreUri = Uri.parse(
  'https://play.google.com/store/apps/details?id=com.gasi.ewf',
);
final Uri _iosStoreUri = Uri.parse('https://apps.apple.com/app/id1568281618');

Future<void> openOfficialStore() async {
  await launchUrl(
    Platform.isIOS ? _iosStoreUri : _androidStoreUri,
    mode: LaunchMode.externalApplication,
  );
}
