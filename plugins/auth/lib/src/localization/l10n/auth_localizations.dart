import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'auth_localizations_en.dart';
import 'auth_localizations_id.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AuthLocalizations
/// returned by `AuthLocalizations.of(context)`.
///
/// Applications need to include `AuthLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/auth_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AuthLocalizations.localizationsDelegates,
///   supportedLocales: AuthLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AuthLocalizations.supportedLocales
/// property.
abstract class AuthLocalizations {
  AuthLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AuthLocalizations of(BuildContext context) {
    return Localizations.of<AuthLocalizations>(context, AuthLocalizations)!;
  }

  static const LocalizationsDelegate<AuthLocalizations> delegate =
      _AuthLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('id'),
  ];

  /// No description provided for @companyWelcome.
  ///
  /// In en, this message translates to:
  /// **'Which company do you work for?'**
  String get companyWelcome;

  /// No description provided for @companyDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter the company code from your HR. You only need to do this once on this device.'**
  String get companyDescription;

  /// No description provided for @companyCode.
  ///
  /// In en, this message translates to:
  /// **'Company code'**
  String get companyCode;

  /// No description provided for @companyContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get companyContinue;

  /// No description provided for @loginWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome to {companyName}'**
  String loginWelcome(String companyName);

  /// No description provided for @username.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get username;

  /// No description provided for @usernameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your username'**
  String get usernameHint;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get passwordHint;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @changeCompany.
  ///
  /// In en, this message translates to:
  /// **'Change company'**
  String get changeCompany;

  /// No description provided for @invalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Incorrect username or password.'**
  String get invalidCredentials;

  /// No description provided for @deviceNotSame.
  ///
  /// In en, this message translates to:
  /// **'This account is already active on another device.'**
  String get deviceNotSame;

  /// No description provided for @mfaTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify your email'**
  String get mfaTitle;

  /// No description provided for @mfaDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter the verification code sent to {receiver}.'**
  String mfaDescription(String receiver);

  /// No description provided for @mfaCodeSent.
  ///
  /// In en, this message translates to:
  /// **'We sent a 6-digit code to'**
  String get mfaCodeSent;

  /// No description provided for @mfaCodeExpires.
  ///
  /// In en, this message translates to:
  /// **'{minutes, plural, =1{The code expires in 1 minute.} other{The code expires in {minutes} minutes.}}'**
  String mfaCodeExpires(int minutes);

  /// No description provided for @otpCode.
  ///
  /// In en, this message translates to:
  /// **'Verification code'**
  String get otpCode;

  /// No description provided for @otpLength.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit verification code.'**
  String get otpLength;

  /// No description provided for @verify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verify;

  /// No description provided for @resendCode.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get resendCode;

  /// No description provided for @resendIn.
  ///
  /// In en, this message translates to:
  /// **'Resend in {seconds} seconds'**
  String resendIn(int seconds);

  /// No description provided for @resendCountdown.
  ///
  /// In en, this message translates to:
  /// **'Resend code in {duration}'**
  String resendCountdown(String duration);

  /// No description provided for @otpNotArriving.
  ///
  /// In en, this message translates to:
  /// **'Code not arriving? Check your spam folder'**
  String get otpNotArriving;

  /// No description provided for @otpResent.
  ///
  /// In en, this message translates to:
  /// **'The verification code has been resent.'**
  String get otpResent;

  /// No description provided for @otpInvalid.
  ///
  /// In en, this message translates to:
  /// **'The verification code is incorrect.'**
  String get otpInvalid;

  /// No description provided for @otpLocked.
  ///
  /// In en, this message translates to:
  /// **'Too many incorrect attempts. Sign in again to request a new code.'**
  String get otpLocked;

  /// No description provided for @otpExpired.
  ///
  /// In en, this message translates to:
  /// **'The verification code has expired. Resend it or sign in again.'**
  String get otpExpired;

  /// No description provided for @otpTransactionInvalid.
  ///
  /// In en, this message translates to:
  /// **'This verification request is no longer valid. Sign in again.'**
  String get otpTransactionInvalid;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Forgot password'**
  String get forgotPasswordTitle;

  /// No description provided for @forgotPasswordDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter the username on your account. We will send a link that lets you set a new password.'**
  String get forgotPasswordDescription;

  /// No description provided for @sendResetInstructions.
  ///
  /// In en, this message translates to:
  /// **'Send reset link'**
  String get sendResetInstructions;

  /// No description provided for @passwordResetSent.
  ///
  /// In en, this message translates to:
  /// **'If the account can receive reset instructions, we have sent a link to its email.'**
  String get passwordResetSent;

  /// No description provided for @passwordResetLinkSentTitle.
  ///
  /// In en, this message translates to:
  /// **'We sent you a link'**
  String get passwordResetLinkSentTitle;

  /// No description provided for @passwordResetEmailInstruction.
  ///
  /// In en, this message translates to:
  /// **'Open the email registered to this user and tap the link to set a new password.'**
  String get passwordResetEmailInstruction;

  /// No description provided for @openEmailApp.
  ///
  /// In en, this message translates to:
  /// **'Open email app'**
  String get openEmailApp;

  /// No description provided for @openEmailAppFailed.
  ///
  /// In en, this message translates to:
  /// **'No email application could be opened.'**
  String get openEmailAppFailed;

  /// No description provided for @resendLink.
  ///
  /// In en, this message translates to:
  /// **'Resend link'**
  String get resendLink;

  /// No description provided for @resendLinkCountdown.
  ///
  /// In en, this message translates to:
  /// **'Resend link in {duration}'**
  String resendLinkCountdown(String duration);

  /// No description provided for @passwordResetNotArriving.
  ///
  /// In en, this message translates to:
  /// **'Link not arriving? Check your spam folder'**
  String get passwordResetNotArriving;

  /// No description provided for @backToLogin.
  ///
  /// In en, this message translates to:
  /// **'Back to sign in'**
  String get backToLogin;

  /// No description provided for @enterPin.
  ///
  /// In en, this message translates to:
  /// **'Enter your PIN'**
  String get enterPin;

  /// No description provided for @pin.
  ///
  /// In en, this message translates to:
  /// **'PIN'**
  String get pin;

  /// No description provided for @pinIncorrect.
  ///
  /// In en, this message translates to:
  /// **'The PIN you entered is incorrect.'**
  String get pinIncorrect;

  /// No description provided for @biometricReason.
  ///
  /// In en, this message translates to:
  /// **'Place your finger on the fingerprint sensor.'**
  String get biometricReason;

  /// No description provided for @biometricReasonWithFace.
  ///
  /// In en, this message translates to:
  /// **'Use your fingerprint or look at the screen.'**
  String get biometricReasonWithFace;

  /// No description provided for @biometricPrompt.
  ///
  /// In en, this message translates to:
  /// **'Use your fingerprint to unlock the application.'**
  String get biometricPrompt;

  /// No description provided for @biometricPromptWithFace.
  ///
  /// In en, this message translates to:
  /// **'Use your fingerprint or Face ID to unlock the application.'**
  String get biometricPromptWithFace;

  /// No description provided for @biometricFailed.
  ///
  /// In en, this message translates to:
  /// **'Biometric verification was not completed.'**
  String get biometricFailed;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @setupVerification.
  ///
  /// In en, this message translates to:
  /// **'How do you want to unlock the app?'**
  String get setupVerification;

  /// No description provided for @setupVerificationDescription.
  ///
  /// In en, this message translates to:
  /// **'Pick one for this phone. You can change this later in Settings.'**
  String get setupVerificationDescription;

  /// No description provided for @fingerprint.
  ///
  /// In en, this message translates to:
  /// **'Fingerprint'**
  String get fingerprint;

  /// No description provided for @fingerprintOrFace.
  ///
  /// In en, this message translates to:
  /// **'Fingerprint / Face ID'**
  String get fingerprintOrFace;

  /// No description provided for @newPin.
  ///
  /// In en, this message translates to:
  /// **'New PIN'**
  String get newPin;

  /// No description provided for @confirmPin.
  ///
  /// In en, this message translates to:
  /// **'Confirm PIN'**
  String get confirmPin;

  /// No description provided for @confirmCredentials.
  ///
  /// In en, this message translates to:
  /// **'Confirm your account credentials before saving this verification method.'**
  String get confirmCredentials;

  /// No description provided for @verificationSetupFailed.
  ///
  /// In en, this message translates to:
  /// **'Verification could not be saved. Check the values and try again.'**
  String get verificationSetupFailed;

  /// No description provided for @continueAction.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueAction;

  /// No description provided for @companyLabel.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get companyLabel;

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @recentCompanies.
  ///
  /// In en, this message translates to:
  /// **'Recently used on this device'**
  String get recentCompanies;

  /// No description provided for @noSavedAccounts.
  ///
  /// In en, this message translates to:
  /// **'No account on this device yet'**
  String get noSavedAccounts;

  /// No description provided for @accountCount.
  ///
  /// In en, this message translates to:
  /// **'{count} account(s) on this device'**
  String accountCount(int count);

  /// No description provided for @companyRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your company code.'**
  String get companyRequired;

  /// No description provided for @usernameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your username to continue.'**
  String get usernameRequired;

  /// No description provided for @passwordRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your password to continue.'**
  String get passwordRequired;

  /// No description provided for @companyNotFound.
  ///
  /// In en, this message translates to:
  /// **'Company code not found.'**
  String get companyNotFound;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back, {name}'**
  String welcomeBack(String name);

  /// No description provided for @whoIsSigningIn.
  ///
  /// In en, this message translates to:
  /// **'Who is signing in?'**
  String get whoIsSigningIn;

  /// No description provided for @savedAccountsDescription.
  ///
  /// In en, this message translates to:
  /// **'These accounts have signed in on this device before. You’ll still need your password.'**
  String get savedAccountsDescription;

  /// No description provided for @differentUser.
  ///
  /// In en, this message translates to:
  /// **'Sign in as a different user'**
  String get differentUser;

  /// No description provided for @removeAccount.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get removeAccount;

  /// No description provided for @removeAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove this account from this device?'**
  String get removeAccountTitle;

  /// No description provided for @removeAccountMessage.
  ///
  /// In en, this message translates to:
  /// **'{name} will no longer appear on this device. You can sign in again later.'**
  String removeAccountMessage(String name);

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @help.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get help;

  /// No description provided for @signInHelp.
  ///
  /// In en, this message translates to:
  /// **'Trouble signing in'**
  String get signInHelp;

  /// No description provided for @helpDescription.
  ///
  /// In en, this message translates to:
  /// **'Contact your HR for your company code or username. Use Forgot password to request a reset link for your account.'**
  String get helpDescription;

  /// No description provided for @helpSupport.
  ///
  /// In en, this message translates to:
  /// **'Help & Support'**
  String get helpSupport;

  /// No description provided for @helpContact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get helpContact;

  /// No description provided for @helpFirstSignInQuestion.
  ///
  /// In en, this message translates to:
  /// **'I\'m signing in for the first time.'**
  String get helpFirstSignInQuestion;

  /// No description provided for @helpFirstSignInAnswer.
  ///
  /// In en, this message translates to:
  /// **'Open the activation link in the email from HR. The app fills in your company and username, then lets you choose a password. If the app asks for a code, enter the 6 digits sent to your email.'**
  String get helpFirstSignInAnswer;

  /// No description provided for @helpForgotPasswordQuestion.
  ///
  /// In en, this message translates to:
  /// **'I forgot my password.'**
  String get helpForgotPasswordQuestion;

  /// No description provided for @helpForgotPasswordAnswer.
  ///
  /// In en, this message translates to:
  /// **'Tap Forgot password on the sign-in screen and enter your username. The app sends a reset link to the email registered for your account. If that email is no longer available, contact HR Service.'**
  String get helpForgotPasswordAnswer;

  /// No description provided for @helpUsernameQuestion.
  ///
  /// In en, this message translates to:
  /// **'What do I enter as username?'**
  String get helpUsernameQuestion;

  /// No description provided for @helpUsernameAnswer.
  ///
  /// In en, this message translates to:
  /// **'Enter the username registered by HR. It may be your work email, employee ID, or another assigned name. If you are unsure, contact HR Service and mention your employee ID.'**
  String get helpUsernameAnswer;

  /// No description provided for @helpCompanyCodeQuestion.
  ///
  /// In en, this message translates to:
  /// **'Where do I find the company code?'**
  String get helpCompanyCodeQuestion;

  /// No description provided for @helpCompanyCodeAnswer.
  ///
  /// In en, this message translates to:
  /// **'The company code is in the letter or message HR sent when your account was created. You only enter it once on this phone; afterward, previously used companies appear as options.'**
  String get helpCompanyCodeAnswer;

  /// No description provided for @helpPasswordInsteadOfPinQuestion.
  ///
  /// In en, this message translates to:
  /// **'The app asked for my password instead of my PIN.'**
  String get helpPasswordInsteadOfPinQuestion;

  /// No description provided for @helpPasswordInsteadOfPinAnswer.
  ///
  /// In en, this message translates to:
  /// **'Your PIN or fingerprint unlocks the app while your session is active. After signing out, when the session expires, or after too many incorrect PIN attempts, sign in with your password.'**
  String get helpPasswordInsteadOfPinAnswer;

  /// No description provided for @helpTooManyAttemptsQuestion.
  ///
  /// In en, this message translates to:
  /// **'The app says too many attempts.'**
  String get helpTooManyAttemptsQuestion;

  /// No description provided for @helpTooManyAttemptsAnswer.
  ///
  /// In en, this message translates to:
  /// **'Too many incorrect attempts may temporarily pause sign-in. Wait briefly and try again, or use Forgot password to set a new password.'**
  String get helpTooManyAttemptsAnswer;

  /// No description provided for @helpMultipleCompaniesQuestion.
  ///
  /// In en, this message translates to:
  /// **'I work for two companies in the group.'**
  String get helpMultipleCompaniesQuestion;

  /// No description provided for @helpMultipleCompaniesAnswer.
  ///
  /// In en, this message translates to:
  /// **'Each company has its own account. Sign in to one, then use Add account to add the other. Afterward, you can switch accounts without signing out.'**
  String get helpMultipleCompaniesAnswer;

  /// No description provided for @helpEmailHr.
  ///
  /// In en, this message translates to:
  /// **'Email HR Service'**
  String get helpEmailHr;

  /// No description provided for @helpCallHr.
  ///
  /// In en, this message translates to:
  /// **'Call HR Service'**
  String get helpCallHr;

  /// No description provided for @helpHrAvailability.
  ///
  /// In en, this message translates to:
  /// **'Mon–Fri 08:00–17:00'**
  String get helpHrAvailability;

  /// No description provided for @companyContact.
  ///
  /// In en, this message translates to:
  /// **'Can’t sign in? Contact your company HR.'**
  String get companyContact;

  /// No description provided for @usePin.
  ///
  /// In en, this message translates to:
  /// **'Use a PIN'**
  String get usePin;

  /// No description provided for @pinDescription.
  ///
  /// In en, this message translates to:
  /// **'Six digits you type in'**
  String get pinDescription;

  /// No description provided for @useBiometric.
  ///
  /// In en, this message translates to:
  /// **'Use fingerprint or face'**
  String get useBiometric;

  /// No description provided for @biometricDescription.
  ///
  /// In en, this message translates to:
  /// **'Uses the fingerprints or face saved on this phone'**
  String get biometricDescription;

  /// No description provided for @skipVerification.
  ///
  /// In en, this message translates to:
  /// **'Skip — use my password each time'**
  String get skipVerification;

  /// No description provided for @usePassword.
  ///
  /// In en, this message translates to:
  /// **'Use password'**
  String get usePassword;

  /// No description provided for @forgotPin.
  ///
  /// In en, this message translates to:
  /// **'Forgot your PIN?'**
  String get forgotPin;

  /// No description provided for @forgotPinDescription.
  ///
  /// In en, this message translates to:
  /// **'Remove this PIN and sign in with your password.'**
  String get forgotPinDescription;

  /// No description provided for @pinAttemptsExceeded.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Sign in with your password.'**
  String get pinAttemptsExceeded;

  /// No description provided for @createPin.
  ///
  /// In en, this message translates to:
  /// **'Create your PIN'**
  String get createPin;

  /// No description provided for @confirmYourPin.
  ///
  /// In en, this message translates to:
  /// **'Confirm your PIN'**
  String get confirmYourPin;

  /// No description provided for @createPinReady.
  ///
  /// In en, this message translates to:
  /// **'Your account is ready.'**
  String get createPinReady;

  /// No description provided for @createPinDescription.
  ///
  /// In en, this message translates to:
  /// **'Pick 6 digits. You’ll use this to unlock the app on this phone.'**
  String get createPinDescription;

  /// No description provided for @confirmPinDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter the same 6 digits again.'**
  String get confirmPinDescription;

  /// No description provided for @pinMismatch.
  ///
  /// In en, this message translates to:
  /// **'PINs don’t match. Try again.'**
  String get pinMismatch;

  /// No description provided for @noBiometricSensor.
  ///
  /// In en, this message translates to:
  /// **'This phone can’t use fingerprint or face. Use a PIN to unlock the app.'**
  String get noBiometricSensor;

  /// No description provided for @checkEmail.
  ///
  /// In en, this message translates to:
  /// **'Check your email'**
  String get checkEmail;

  /// No description provided for @verificationType.
  ///
  /// In en, this message translates to:
  /// **'Verification type'**
  String get verificationType;

  /// No description provided for @accounts.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get accounts;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @switchAccount.
  ///
  /// In en, this message translates to:
  /// **'Switch account'**
  String get switchAccount;

  /// No description provided for @addAccount.
  ///
  /// In en, this message translates to:
  /// **'Add account'**
  String get addAccount;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPassword;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPassword;

  /// No description provided for @passwordMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match.'**
  String get passwordMismatch;

  /// No description provided for @invalidResetLink.
  ///
  /// In en, this message translates to:
  /// **'This reset link is invalid or has expired.'**
  String get invalidResetLink;
}

class _AuthLocalizationsDelegate
    extends LocalizationsDelegate<AuthLocalizations> {
  const _AuthLocalizationsDelegate();

  @override
  Future<AuthLocalizations> load(Locale locale) {
    return SynchronousFuture<AuthLocalizations>(
      lookupAuthLocalizations(locale),
    );
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'id'].contains(locale.languageCode);

  @override
  bool shouldReload(_AuthLocalizationsDelegate old) => false;
}

AuthLocalizations lookupAuthLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AuthLocalizationsEn();
    case 'id':
      return AuthLocalizationsId();
  }

  throw FlutterError(
    'AuthLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
