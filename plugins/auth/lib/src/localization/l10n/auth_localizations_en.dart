// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'auth_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AuthLocalizationsEn extends AuthLocalizations {
  AuthLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get companyWelcome => 'Which company do you work for?';

  @override
  String get companyDescription =>
      'Enter the company code from your HR. You only need to do this once on this device.';

  @override
  String get companyCode => 'Company code';

  @override
  String get companyContinue => 'Continue';

  @override
  String loginWelcome(String companyName) {
    return 'Welcome to $companyName';
  }

  @override
  String get username => 'Username';

  @override
  String get usernameHint => 'Enter your username';

  @override
  String get password => 'Password';

  @override
  String get passwordHint => 'Enter your password';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get signIn => 'Sign in';

  @override
  String get changeCompany => 'Change company';

  @override
  String get invalidCredentials => 'Incorrect username or password.';

  @override
  String get deviceNotSame =>
      'This account is already active on another device.';

  @override
  String get mfaTitle => 'Verify your email';

  @override
  String mfaDescription(String receiver) {
    return 'Enter the verification code sent to $receiver.';
  }

  @override
  String get mfaCodeSent => 'We sent a 6-digit code to';

  @override
  String mfaCodeExpires(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'The code expires in $minutes minutes.',
      one: 'The code expires in 1 minute.',
    );
    return '$_temp0';
  }

  @override
  String get otpCode => 'Verification code';

  @override
  String get otpLength => 'Enter the 6-digit verification code.';

  @override
  String get verify => 'Verify';

  @override
  String get resendCode => 'Resend code';

  @override
  String resendIn(int seconds) {
    return 'Resend in $seconds seconds';
  }

  @override
  String resendCountdown(String duration) {
    return 'Resend code in $duration';
  }

  @override
  String get otpNotArriving => 'Code not arriving? Check your spam folder';

  @override
  String get otpResent => 'The verification code has been resent.';

  @override
  String get otpInvalid => 'The verification code is incorrect.';

  @override
  String get otpLocked =>
      'Too many incorrect attempts. Sign in again to request a new code.';

  @override
  String get otpExpired =>
      'The verification code has expired. Resend it or sign in again.';

  @override
  String get otpTransactionInvalid =>
      'This verification request is no longer valid. Sign in again.';

  @override
  String get forgotPasswordTitle => 'Forgot password';

  @override
  String get forgotPasswordDescription =>
      'Enter the username on your account. We will send a link that lets you set a new password.';

  @override
  String get sendResetInstructions => 'Send reset link';

  @override
  String get passwordResetSent =>
      'If the account can receive reset instructions, we have sent a link to its email.';

  @override
  String get passwordResetLinkSentTitle => 'We sent you a link';

  @override
  String get passwordResetEmailInstruction =>
      'Open the email registered to this user and tap the link to set a new password.';

  @override
  String get openEmailApp => 'Open email app';

  @override
  String get openEmailAppFailed => 'No email application could be opened.';

  @override
  String get resendLink => 'Resend link';

  @override
  String resendLinkCountdown(String duration) {
    return 'Resend link in $duration';
  }

  @override
  String get passwordResetNotArriving =>
      'Link not arriving? Check your spam folder';

  @override
  String get backToLogin => 'Back to sign in';

  @override
  String get enterPin => 'Enter your PIN';

  @override
  String get pin => 'PIN';

  @override
  String get pinIncorrect => 'The PIN you entered is incorrect.';

  @override
  String get biometricReason => 'Place your finger on the fingerprint sensor.';

  @override
  String get biometricReasonWithFace =>
      'Use your fingerprint or look at the screen.';

  @override
  String get biometricPrompt =>
      'Use your fingerprint to unlock the application.';

  @override
  String get biometricPromptWithFace =>
      'Use your fingerprint or Face ID to unlock the application.';

  @override
  String get biometricFailed => 'Biometric verification was not completed.';

  @override
  String get tryAgain => 'Try again';

  @override
  String get setupVerification => 'How do you want to unlock the app?';

  @override
  String get setupVerificationDescription =>
      'Pick one for this phone. You can change this later in Settings.';

  @override
  String get fingerprint => 'Fingerprint';

  @override
  String get fingerprintOrFace => 'Fingerprint / Face ID';

  @override
  String get newPin => 'New PIN';

  @override
  String get confirmPin => 'Confirm PIN';

  @override
  String get confirmCredentials =>
      'Confirm your account credentials before saving this verification method.';

  @override
  String get verificationSetupFailed =>
      'Verification could not be saved. Check the values and try again.';

  @override
  String get continueAction => 'Continue';

  @override
  String get companyLabel => 'Company';

  @override
  String get change => 'Change';

  @override
  String get recentCompanies => 'Recently used on this device';

  @override
  String get noSavedAccounts => 'No account on this device yet';

  @override
  String accountCount(int count) {
    return '$count account(s) on this device';
  }

  @override
  String get companyRequired => 'Enter your company code.';

  @override
  String get usernameRequired => 'Enter your username to continue.';

  @override
  String get passwordRequired => 'Enter your password to continue.';

  @override
  String get companyNotFound => 'Company code not found.';

  @override
  String welcomeBack(String name) {
    return 'Welcome back, $name';
  }

  @override
  String get whoIsSigningIn => 'Who is signing in?';

  @override
  String get savedAccountsDescription =>
      'These accounts have signed in on this device before. You’ll still need your password.';

  @override
  String get differentUser => 'Sign in as a different user';

  @override
  String get removeAccount => 'Remove';

  @override
  String get removeAccountTitle => 'Remove this account from this device?';

  @override
  String removeAccountMessage(String name) {
    return '$name will no longer appear on this device. You can sign in again later.';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String get help => 'Help';

  @override
  String get signInHelp => 'Trouble signing in';

  @override
  String get helpDescription =>
      'Contact your HR for your company code or username. Use Forgot password to request a reset link for your account.';

  @override
  String get helpSupport => 'Help & Support';

  @override
  String get helpContact => 'Contact';

  @override
  String get helpFirstSignInQuestion => 'I\'m signing in for the first time.';

  @override
  String get helpFirstSignInAnswer =>
      'Open the activation link in the email from HR. The app fills in your company and username, then lets you choose a password. If the app asks for a code, enter the 6 digits sent to your email.';

  @override
  String get helpForgotPasswordQuestion => 'I forgot my password.';

  @override
  String get helpForgotPasswordAnswer =>
      'Tap Forgot password on the sign-in screen and enter your username. The app sends a reset link to the email registered for your account. If that email is no longer available, contact HR Service.';

  @override
  String get helpUsernameQuestion => 'What do I enter as username?';

  @override
  String get helpUsernameAnswer =>
      'Enter the username registered by HR. It may be your work email, employee ID, or another assigned name. If you are unsure, contact HR Service and mention your employee ID.';

  @override
  String get helpCompanyCodeQuestion => 'Where do I find the company code?';

  @override
  String get helpCompanyCodeAnswer =>
      'The company code is in the letter or message HR sent when your account was created. You only enter it once on this phone; afterward, previously used companies appear as options.';

  @override
  String get helpPasswordInsteadOfPinQuestion =>
      'The app asked for my password instead of my PIN.';

  @override
  String get helpPasswordInsteadOfPinAnswer =>
      'Your PIN or fingerprint unlocks the app while your session is active. After signing out, when the session expires, or after too many incorrect PIN attempts, sign in with your password.';

  @override
  String get helpTooManyAttemptsQuestion => 'The app says too many attempts.';

  @override
  String get helpTooManyAttemptsAnswer =>
      'Too many incorrect attempts may temporarily pause sign-in. Wait briefly and try again, or use Forgot password to set a new password.';

  @override
  String get helpMultipleCompaniesQuestion =>
      'I work for two companies in the group.';

  @override
  String get helpMultipleCompaniesAnswer =>
      'Each company has its own account. Sign in to one, then use Add account to add the other. Afterward, you can switch accounts without signing out.';

  @override
  String get helpEmailHr => 'Email HR Service';

  @override
  String get helpCallHr => 'Call HR Service';

  @override
  String get helpHrAvailability => 'Mon–Fri 08:00–17:00';

  @override
  String get companyContact => 'Can’t sign in? Contact your company HR.';

  @override
  String get usePin => 'Use a PIN';

  @override
  String get pinDescription => 'Six digits you type in';

  @override
  String get useBiometric => 'Use fingerprint or face';

  @override
  String get biometricDescription =>
      'Uses the fingerprints or face saved on this phone';

  @override
  String get skipVerification => 'Skip — use my password each time';

  @override
  String get usePassword => 'Use password';

  @override
  String get forgotPin => 'Forgot your PIN?';

  @override
  String get forgotPinDescription =>
      'Remove this PIN and sign in with your password.';

  @override
  String get pinAttemptsExceeded =>
      'Too many attempts. Sign in with your password.';

  @override
  String get createPin => 'Create your PIN';

  @override
  String get confirmYourPin => 'Confirm your PIN';

  @override
  String get createPinReady => 'Your account is ready.';

  @override
  String get createPinDescription =>
      'Pick 6 digits. You’ll use this to unlock the app on this phone.';

  @override
  String get confirmPinDescription => 'Enter the same 6 digits again.';

  @override
  String get pinMismatch => 'PINs don’t match. Try again.';

  @override
  String get noBiometricSensor =>
      'This phone can’t use fingerprint or face. Use a PIN to unlock the app.';

  @override
  String get checkEmail => 'Check your email';

  @override
  String get verificationType => 'Verification type';

  @override
  String get accounts => 'Accounts';

  @override
  String get close => 'Close';

  @override
  String get switchAccount => 'Switch account';

  @override
  String get addAccount => 'Add account';

  @override
  String get newPassword => 'New password';

  @override
  String get confirmPassword => 'Confirm password';

  @override
  String get passwordMismatch => 'Passwords do not match.';

  @override
  String get invalidResetLink => 'This reset link is invalid or has expired.';
}
