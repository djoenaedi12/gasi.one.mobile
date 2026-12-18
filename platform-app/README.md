# platform-app

Host Flutter yang dibuild untuk Android dan iOS. Package ini memiliki startup,
sesi lintas fitur, navigasi, aset platform, dan konfigurasi native.

Mulai dari [AppShell](lib/app/app_shell.dart) untuk startup dan perakitan modul,
atau [SessionCoordinator](lib/app/session/session_coordinator.dart) untuk
pemulihan sesi dan bridge EPC. Gunakan [panduan arsitektur](../docs/startup-flow.md)
untuk menelusuri alur dan [panduan pengembangan](../docs/development.md#build-dan-rilis)
untuk build.
