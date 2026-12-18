// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'auth_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AuthLocalizationsId extends AuthLocalizations {
  AuthLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get companyWelcome => 'Di perusahaan mana Anda bekerja?';

  @override
  String get companyDescription =>
      'Masukkan kode perusahaan dari HR Anda. Anda hanya perlu melakukannya sekali di perangkat ini.';

  @override
  String get companyCode => 'Kode perusahaan';

  @override
  String get companyContinue => 'Lanjutkan';

  @override
  String loginWelcome(String companyName) {
    return 'Selamat datang di $companyName';
  }

  @override
  String get username => 'Nama pengguna';

  @override
  String get usernameHint => 'Masukkan nama pengguna';

  @override
  String get password => 'Kata sandi';

  @override
  String get passwordHint => 'Masukkan kata sandi';

  @override
  String get showPassword => 'Tampilkan kata sandi';

  @override
  String get hidePassword => 'Sembunyikan kata sandi';

  @override
  String get forgotPassword => 'Lupa kata sandi?';

  @override
  String get signIn => 'Masuk';

  @override
  String get changeCompany => 'Ganti perusahaan';

  @override
  String get invalidCredentials => 'Username atau password salah.';

  @override
  String get deviceNotSame => 'Akun ini sudah aktif di perangkat lain.';

  @override
  String get mfaTitle => 'Verifikasi email Anda';

  @override
  String mfaDescription(String receiver) {
    return 'Masukkan kode verifikasi yang dikirim ke $receiver.';
  }

  @override
  String get mfaCodeSent => 'Kami mengirim kode 6 digit ke';

  @override
  String mfaCodeExpires(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Kode akan kedaluwarsa dalam $minutes menit.',
      one: 'Kode akan kedaluwarsa dalam 1 menit.',
    );
    return '$_temp0';
  }

  @override
  String get otpCode => 'Kode verifikasi';

  @override
  String get otpLength => 'Masukkan 6 digit kode verifikasi.';

  @override
  String get verify => 'Verifikasi';

  @override
  String get resendCode => 'Kirim ulang kode';

  @override
  String resendIn(int seconds) {
    return 'Kirim ulang dalam $seconds detik';
  }

  @override
  String resendCountdown(String duration) {
    return 'Kirim ulang kode dalam $duration';
  }

  @override
  String get otpNotArriving => 'Kode belum diterima? Periksa folder spam Anda';

  @override
  String get otpResent => 'Kode verifikasi telah dikirim ulang.';

  @override
  String get otpInvalid => 'Kode verifikasi salah.';

  @override
  String get otpLocked =>
      'Terlalu banyak percobaan yang salah. Masuk kembali untuk meminta kode baru.';

  @override
  String get otpExpired =>
      'Kode verifikasi telah kedaluwarsa. Kirim ulang atau masuk kembali.';

  @override
  String get otpTransactionInvalid =>
      'Permintaan verifikasi ini tidak berlaku lagi. Silakan masuk kembali.';

  @override
  String get forgotPasswordTitle => 'Lupa kata sandi';

  @override
  String get forgotPasswordDescription =>
      'Masukkan nama pengguna pada akun Anda. Kami akan mengirim tautan untuk membuat kata sandi baru.';

  @override
  String get sendResetInstructions => 'Kirim tautan reset';

  @override
  String get passwordResetSent =>
      'Jika akun dapat menerima instruksi reset, tautan telah dikirim ke email akun tersebut.';

  @override
  String get passwordResetLinkSentTitle => 'Kami telah mengirimkan tautan';

  @override
  String get passwordResetEmailInstruction =>
      'Buka email yang terdaftar atas pengguna tersebut, lalu ketuk tautannya untuk membuat kata sandi baru.';

  @override
  String get openEmailApp => 'Buka aplikasi email';

  @override
  String get openEmailAppFailed => 'Aplikasi email tidak dapat dibuka.';

  @override
  String get resendLink => 'Kirim ulang tautan';

  @override
  String resendLinkCountdown(String duration) {
    return 'Kirim ulang tautan dalam $duration';
  }

  @override
  String get passwordResetNotArriving =>
      'Tautan belum diterima? Periksa folder spam Anda';

  @override
  String get backToLogin => 'Kembali ke halaman masuk';

  @override
  String get enterPin => 'Masukkan PIN Anda';

  @override
  String get pin => 'PIN';

  @override
  String get pinIncorrect => 'PIN yang Anda masukkan salah.';

  @override
  String get biometricReason => 'Tempelkan jari Anda pada sensor sidik jari.';

  @override
  String get biometricReasonWithFace =>
      'Gunakan sidik jari atau lihat ke layar.';

  @override
  String get biometricPrompt => 'Gunakan sidik jari untuk membuka aplikasi.';

  @override
  String get biometricPromptWithFace =>
      'Gunakan sidik jari atau Face ID untuk membuka aplikasi.';

  @override
  String get biometricFailed => 'Verifikasi biometrik tidak selesai.';

  @override
  String get tryAgain => 'Coba lagi';

  @override
  String get setupVerification => 'Bagaimana Anda ingin membuka aplikasi?';

  @override
  String get setupVerificationDescription =>
      'Pilih satu untuk ponsel ini. Anda dapat mengubahnya nanti di Pengaturan.';

  @override
  String get fingerprint => 'Sidik jari';

  @override
  String get fingerprintOrFace => 'Sidik jari / Face ID';

  @override
  String get newPin => 'PIN baru';

  @override
  String get confirmPin => 'Konfirmasi PIN';

  @override
  String get confirmCredentials =>
      'Konfirmasikan kredensial akun sebelum menyimpan metode verifikasi ini.';

  @override
  String get verificationSetupFailed =>
      'Verifikasi tidak dapat disimpan. Periksa data dan coba lagi.';

  @override
  String get continueAction => 'Lanjutkan';

  @override
  String get companyLabel => 'Perusahaan';

  @override
  String get change => 'Ubah';

  @override
  String get recentCompanies => 'Terakhir dipakai di perangkat ini';

  @override
  String get noSavedAccounts => 'Belum ada akun di perangkat ini';

  @override
  String accountCount(int count) {
    return '$count akun di perangkat ini';
  }

  @override
  String get companyRequired => 'Masukkan kode perusahaan Anda.';

  @override
  String get usernameRequired => 'Masukkan username untuk melanjutkan.';

  @override
  String get passwordRequired => 'Masukkan password untuk melanjutkan.';

  @override
  String get companyNotFound => 'Kode perusahaan tidak ditemukan.';

  @override
  String welcomeBack(String name) {
    return 'Selamat datang kembali, $name';
  }

  @override
  String get whoIsSigningIn => 'Siapa yang akan masuk?';

  @override
  String get savedAccountsDescription =>
      'Akun berikut pernah masuk di perangkat ini. Anda tetap memerlukan password.';

  @override
  String get differentUser => 'Masuk sebagai pengguna lain';

  @override
  String get removeAccount => 'Hapus';

  @override
  String get removeAccountTitle => 'Hapus akun ini dari perangkat?';

  @override
  String removeAccountMessage(String name) {
    return '$name tidak akan ditampilkan lagi di perangkat ini. Anda dapat masuk kembali nanti.';
  }

  @override
  String get cancel => 'Batal';

  @override
  String get help => 'Bantuan';

  @override
  String get signInHelp => 'Kesulitan masuk';

  @override
  String get helpDescription =>
      'Hubungi HR untuk mengetahui kode perusahaan atau username Anda. Gunakan Lupa password untuk meminta tautan reset akun Anda.';

  @override
  String get helpSupport => 'Bantuan & Dukungan';

  @override
  String get helpContact => 'Kontak';

  @override
  String get helpFirstSignInQuestion => 'Saya masuk untuk pertama kali.';

  @override
  String get helpFirstSignInAnswer =>
      'Buka tautan aktivasi dalam email dari HR. Aplikasi akan mengisi perusahaan dan username Anda, lalu meminta Anda membuat password. Jika aplikasi meminta kode, masukkan 6 digit yang dikirim ke email Anda.';

  @override
  String get helpForgotPasswordQuestion => 'Saya lupa password.';

  @override
  String get helpForgotPasswordAnswer =>
      'Ketuk Lupa password pada halaman masuk dan masukkan username Anda. Aplikasi akan mengirim tautan reset ke email yang terdaftar pada akun. Jika email tersebut sudah tidak dapat digunakan, hubungi HR Service.';

  @override
  String get helpUsernameQuestion => 'Apa yang harus diisi sebagai username?';

  @override
  String get helpUsernameAnswer =>
      'Masukkan username yang didaftarkan oleh HR. Username dapat berupa email kantor, ID karyawan, atau nama lain yang ditentukan. Jika tidak yakin, hubungi HR Service dan sampaikan ID karyawan Anda.';

  @override
  String get helpCompanyCodeQuestion =>
      'Di mana saya menemukan kode perusahaan?';

  @override
  String get helpCompanyCodeAnswer =>
      'Kode perusahaan tersedia dalam surat atau pesan dari HR saat akun Anda dibuat. Anda hanya perlu memasukkannya sekali di ponsel ini; setelah itu, perusahaan yang pernah digunakan akan muncul sebagai pilihan.';

  @override
  String get helpPasswordInsteadOfPinQuestion =>
      'Aplikasi meminta password, bukan PIN saya.';

  @override
  String get helpPasswordInsteadOfPinAnswer =>
      'PIN atau sidik jari digunakan untuk membuka aplikasi selama sesi masih aktif. Setelah keluar, saat sesi kedaluwarsa, atau setelah terlalu banyak kesalahan PIN, masuklah menggunakan password.';

  @override
  String get helpTooManyAttemptsQuestion =>
      'Aplikasi menampilkan terlalu banyak percobaan.';

  @override
  String get helpTooManyAttemptsAnswer =>
      'Terlalu banyak percobaan yang salah dapat menghentikan proses masuk sementara. Tunggu sebentar lalu coba lagi, atau gunakan Lupa password untuk membuat password baru.';

  @override
  String get helpMultipleCompaniesQuestion =>
      'Saya bekerja untuk dua perusahaan dalam grup.';

  @override
  String get helpMultipleCompaniesAnswer =>
      'Setiap perusahaan memiliki akun tersendiri. Masuk ke salah satunya, lalu gunakan Tambah akun untuk menambahkan akun lainnya. Setelah itu, Anda dapat berganti akun tanpa keluar.';

  @override
  String get helpEmailHr => 'Email HR Service';

  @override
  String get helpCallHr => 'Hubungi HR Service';

  @override
  String get helpHrAvailability => 'Sen–Jum 08.00–17.00';

  @override
  String get companyContact => 'Tidak bisa masuk? Hubungi HR perusahaan Anda.';

  @override
  String get usePin => 'Gunakan PIN';

  @override
  String get pinDescription => 'Enam digit yang Anda masukkan';

  @override
  String get useBiometric => 'Gunakan sidik jari atau wajah';

  @override
  String get biometricDescription =>
      'Menggunakan sidik jari atau wajah yang tersimpan di ponsel ini';

  @override
  String get skipVerification => 'Lewati — gunakan password setiap kali';

  @override
  String get usePassword => 'Gunakan password';

  @override
  String get forgotPin => 'Lupa PIN Anda?';

  @override
  String get forgotPinDescription =>
      'Hapus PIN ini dan masuk dengan password Anda.';

  @override
  String get pinAttemptsExceeded =>
      'Terlalu banyak percobaan. Masuk dengan password Anda.';

  @override
  String get createPin => 'Buat PIN Anda';

  @override
  String get confirmYourPin => 'Konfirmasi PIN Anda';

  @override
  String get createPinReady => 'Akun Anda sudah siap.';

  @override
  String get createPinDescription =>
      'Pilih 6 digit untuk membuka aplikasi di ponsel ini.';

  @override
  String get confirmPinDescription => 'Masukkan kembali 6 digit yang sama.';

  @override
  String get pinMismatch => 'PIN tidak cocok. Coba lagi.';

  @override
  String get noBiometricSensor =>
      'Ponsel ini tidak mendukung sidik jari atau wajah. Gunakan PIN untuk membuka aplikasi.';

  @override
  String get checkEmail => 'Periksa email Anda';

  @override
  String get verificationType => 'Jenis verifikasi';

  @override
  String get accounts => 'Akun';

  @override
  String get close => 'Tutup';

  @override
  String get switchAccount => 'Ganti akun';

  @override
  String get addAccount => 'Tambah akun';

  @override
  String get newPassword => 'Password baru';

  @override
  String get confirmPassword => 'Konfirmasi password';

  @override
  String get passwordMismatch => 'Password tidak cocok.';

  @override
  String get invalidResetLink =>
      'Tautan reset tidak valid atau sudah kedaluwarsa.';
}
