import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../localization/l10n/auth_localizations.dart';
import '../../../../shared/widgets/pre_home_error_dialog.dart';
import '../../../../shared/widgets/pre_home_scaffold.dart';
import '../../../help/presentation/pages/sign_in_help_page.dart';
import '../../domain/login_branding.dart';
import '../../domain/login_notice.dart';
import '../../domain/saved_account.dart';
import '../cubits/login_cubit.dart';

final class LoginPage extends StatefulWidget {
  const LoginPage({
    super.key,
    required this.auth,
    required this.loadBranding,
    required this.loadNotice,
    required this.dismissNotice,
    required this.onAuthenticated,
    required this.onMfaRequired,
    required this.onForgotPassword,
    required this.onChangeCompany,
    required this.onLanguageChanged,
    this.account,
    this.onDifferentUser,
    this.isAddingAccount = false,
  });
  final AuthProvider auth;
  final Future<LoginBranding> Function() loadBranding;
  final Future<LoginNotice?> Function() loadNotice;
  final Future<void> Function(LoginNotice) dismissNotice;
  final Future<void> Function(BuildContext, AuthStatus) onAuthenticated;
  final Future<void> Function(BuildContext, AuthMfaRequired) onMfaRequired;
  final Future<void> Function(BuildContext) onForgotPassword;
  final Future<void> Function(BuildContext) onChangeCompany;
  final Future<void> Function(BuildContext, String) onLanguageChanged;
  final SavedAccount? account;
  final Future<void> Function(BuildContext)? onDifferentUser;
  final bool isAddingAccount;
  @override
  State<LoginPage> createState() => _LoginPageState();
}

final class _LoginPageState extends State<LoginPage> {
  final _form = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _password = TextEditingController();
  late final LoginCubit _cubit;
  late final Future<LoginBranding> _branding;
  late final Future<LoginNotice?> _notice;
  LoginNotice? _dismissedNotice;
  bool _obscurePassword = true;
  bool _secondaryBusy = false;
  @override
  void initState() {
    super.initState();
    _username.text = widget.account?.username ?? '';
    _cubit = LoginCubit(widget.auth);
    _branding = widget.loadBranding();
    _notice = widget.loadNotice();
  }

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    _cubit.close();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_secondaryBusy || !_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    AppLoading.show(status: AppLocalizations.of(context).loading);
    try {
      await _cubit.submit(_username.text, _password.text);
    } finally {
      await AppLoading.dismiss();
    }
  }

  Future<void> _runSecondary(Future<void> Function() operation) async {
    if (_secondaryBusy || _cubit.state.busy) return;
    setState(() => _secondaryBusy = true);
    try {
      await operation();
    } catch (_) {
      if (mounted) {
        await showPreHomeErrorDialog(
          context,
          message: AppLocalizations.of(context).operationFailed,
        );
      }
    } finally {
      if (mounted) setState(() => _secondaryBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) => BlocConsumer<LoginCubit, LoginState>(
    bloc: _cubit,
    listenWhen: (previous, current) => previous.phase != current.phase,
    listener: (context, state) async {
      if (state.failure case final failure? when failure is! CancelledFailure) {
        final strings = AuthLocalizations.of(context);
        final shared = AppLocalizations.of(context);
        await showPreHomeErrorDialog(
          context,
          message: switch (failure.code) {
            'INVALID_CREDENTIALS' => strings.invalidCredentials,
            'DEVICE_NOT_SAME' => strings.deviceNotSame,
            _ => failure.localizedMessage(shared),
          },
        );
        return;
      }
      try {
        switch (state.outcome) {
          case AuthSessionReady(:final nextStatus):
            _password.clear();
            _username.clear();
            await widget.onAuthenticated(context, nextStatus);
          case final AuthMfaRequired challenge:
            _password.clear();
            await widget.onMfaRequired(context, challenge);
            _cubit.handoffComplete();
          case null:
        }
      } catch (_) {
        _cubit.handoffFailed();
      }
    },
    builder: (context, state) {
      final strings = AuthLocalizations.of(context);
      final busy = state.busy || _secondaryBusy;
      return PopScope(
        canPop: !busy,
        child: PreHomeScaffold(
          busy: busy,
          onLanguageChanged: (language) =>
              _runSecondary(() => widget.onLanguageChanged(context, language)),
          child: FutureBuilder<LoginBranding>(
            future: _branding,
            builder: (context, snapshot) => Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _LoginNoticeView(
                    notice: _notice,
                    dismissed: _dismissedNotice,
                    onDismiss: (notice) async {
                      await widget.dismissNotice(notice);
                      if (mounted) setState(() => _dismissedNotice = notice);
                    },
                  ),
                  if (widget.account case final account?) ...[
                    AppText(
                      strings.welcomeBack(_accountName(account)),
                      variant: AppTextVariant.headingSmall,
                    ),
                    const SizedBox(height: AppSpacing.xl),
                  ],
                  AppValueField(
                    label: strings.companyLabel,
                    value: snapshot.data?.companyName ?? '',
                    enabled: !busy,
                    trailing: AppButton.ghost(
                      label: strings.change,
                      compact: true,
                      onPressed: busy
                          ? null
                          : () => _runSecondary(
                              () => widget.onChangeCompany(context),
                            ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  if (widget.account == null) ...[
                    AppTextFormField(
                      controller: _username,
                      label: strings.username,
                      hint: strings.usernameHint,
                      enabled: !busy,
                      textInputAction: TextInputAction.next,
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? strings.usernameRequired
                          : null,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                  ],
                  AppTextFormField(
                    controller: _password,
                    label: strings.password,
                    hint: strings.passwordHint,
                    labelTrailing: AppButton.ghost(
                      label: strings.forgotPassword,
                      compact: true,
                      onPressed: busy
                          ? null
                          : () => _runSecondary(
                              () => widget.onForgotPassword(context),
                            ),
                    ),
                    enabled: !busy,
                    obscureText: _obscurePassword,
                    textInputAction: TextInputAction.done,
                    suffixIcon: AppPasswordVisibilityButton(
                      obscured: _obscurePassword,
                      showLabel: strings.showPassword,
                      hideLabel: strings.hidePassword,
                      onPressed: busy
                          ? null
                          : () => setState(
                              () => _obscurePassword = !_obscurePassword,
                            ),
                    ),
                    validator: (value) => value == null || value.isEmpty
                        ? strings.passwordRequired
                        : null,
                    onFieldSubmitted: (_) => _submit(),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppButton.primary(
                    label: strings.signIn,
                    onPressed: busy ? null : _submit,
                    expand: true,
                  ),
                  if (widget.onDifferentUser != null) ...[
                    const SizedBox(height: AppSpacing.lg),
                    AppButton.ghost(
                      label: widget.isAddingAccount
                          ? strings.cancel
                          : strings.differentUser,
                      onPressed: busy
                          ? null
                          : () => _runSecondary(
                              () => widget.onDifferentUser!(context),
                            ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    children: [
                      Expanded(child: AppText(strings.companyContact)),
                      AppButton.ghost(
                        label: strings.help,
                        icon: Icons.help_outline,
                        compact: true,
                        onPressed: busy
                            ? null
                            : () => Navigator.of(context).push<void>(
                                MaterialPageRoute(
                                  builder: (_) => const SignInHelpPage(),
                                ),
                              ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );

  String _accountName(SavedAccount account) {
    final displayName = account.displayName.trim();
    return displayName.isEmpty ? account.username : displayName;
  }
}

final class _LoginNoticeView extends StatelessWidget {
  const _LoginNoticeView({
    required this.notice,
    required this.dismissed,
    required this.onDismiss,
  });

  final Future<LoginNotice?> notice;
  final LoginNotice? dismissed;
  final Future<void> Function(LoginNotice) onDismiss;

  @override
  Widget build(BuildContext context) => FutureBuilder<LoginNotice?>(
    future: notice,
    builder: (context, snapshot) {
      final value = snapshot.data;
      if (value == null || identical(value, dismissed)) {
        return const SizedBox.shrink();
      }
      final semanticColors = context.semanticColors;
      return Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.md),
        child: AppWarningBanner(
          title: value.subject,
          onDismiss: () => onDismiss(value),
          child: Html(
            data: value.content,
            style: {
              'body': Style(
                color: semanticColors.onWarningContainer,
                margin: Margins.zero,
              ),
            },
            onLinkTap: (url, _, _) async {
              final uri = url == null ? null : Uri.tryParse(url);
              if (uri != null &&
                  (uri.scheme == 'http' || uri.scheme == 'https')) {
                await launchUrl(uri);
              }
            },
          ),
        ),
      );
    },
  );
}
