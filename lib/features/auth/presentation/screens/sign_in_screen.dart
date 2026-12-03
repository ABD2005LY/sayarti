import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sayarti/core/demo/demo_ids.dart';
import 'package:sayarti/core/format/app_format.dart';
import 'package:sayarti/core/l10n/l10n.dart';
import 'package:sayarti/core/result/failure.dart';
import 'package:sayarti/core/validation/field_error.dart';
import 'package:sayarti/core/widgets/failure_text.dart';
import 'package:sayarti/core/widgets/state_views.dart';
import 'package:sayarti/features/auth/data/demo_accounts.dart';
import 'package:sayarti/features/auth/domain/entities/app_user.dart';
import 'package:sayarti/features/auth/domain/usecases/validate_credentials.dart';
import 'package:sayarti/features/auth/presentation/providers/session_controller.dart';

/// Which request is running, so only its button shows a spinner.
enum _Action { submit, google, reset }

/// Sign in or create an account (AUTH-01 to AUTH-03).
///
/// One screen with two modes keeps the email and password the user already
/// typed when they switch. After a successful sign-in the router redirects
/// by itself, so this screen never navigates.
class SignInScreen extends ConsumerStatefulWidget {
  /// Creates the screen.
  const new({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  static const _validate = ValidateCredentials();

  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  bool _signUp = false;
  bool _obscure = true;
  _Action? _busy;
  FieldError? _nameError;
  FieldError? _emailError;
  FieldError? _passwordError;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  SessionController get _session => ref.read(sessionProvider.notifier);

  void _toggleMode() => setState(() {
    _signUp = !_signUp;
    _nameError = _emailError = _passwordError = null;
  });

  void _useDemo(DemoAccount account) => setState(() {
    _signUp = false;
    _email.text = account.user.email;
    _password.text = DemoIds.password;
    _nameError = _emailError = _passwordError = null;
  });

  Future<void> _submit() async {
    // Invalid input is rejected before any request is sent (AUTH-01).
    final nameError = _signUp ? _validate.name(_name.text) : null;
    final emailError = _validate.email(_email.text);
    final passwordError = _validate.password(_password.text);
    setState(() {
      _nameError = nameError;
      _emailError = emailError;
      _passwordError = passwordError;
    });
    if (nameError != null || emailError != null || passwordError != null) {
      return;
    }
    await _run(
      _Action.submit,
      () => _signUp
          ? _session.signUp(_name.text, _email.text, _password.text)
          : _session.signIn(_email.text, _password.text),
    );
  }

  Future<void> _resetPassword() async {
    final emailError = _validate.email(_email.text);
    setState(() => _emailError = emailError);
    if (emailError != null) return;
    final email = _email.text.trim();
    final sent = await _run(
      _Action.reset,
      () => _session.sendPasswordReset(email),
    );
    if (sent && mounted) {
      showMessage(context, context.l10n.authResetSent(email));
    }
  }

  /// Runs [request] with a spinner on [action]'s button; returns whether it
  /// succeeded and shows the failure otherwise.
  Future<bool> _run(_Action action, Future<Failure?> Function() request) async {
    setState(() => _busy = action);
    final failure = await request();
    if (!mounted) return failure == null;
    setState(() => _busy = null);
    if (failure != null) {
      showMessage(context, failure.message(context.l10n, context.fmt));
    }
    return failure == null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = context.fmt;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final busy = _busy != null;

    return Scaffold(
      body: SafeArea(
        child: AutofillGroup(
          child: ListView(
            padding: const EdgeInsetsDirectional.fromSTEB(24, 32, 24, 24),
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: scheme.primary,
                    child: Icon(Icons.speed, color: scheme.onPrimary),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    l10n.appName,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              Text(
                _signUp ? l10n.authJoin : l10n.authWelcome,
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 24),
              if (_signUp) ...[
                TextField(
                  controller: _name,
                  enabled: !busy,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.name],
                  onChanged: (_) {
                    if (_nameError != null) setState(() => _nameError = null);
                  },
                  decoration: InputDecoration(
                    labelText: l10n.authName,
                    prefixIcon: const Icon(Icons.person_outline),
                    errorText: _nameError?.message(l10n, fmt),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              TextField(
                controller: _email,
                enabled: !busy,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autocorrect: false,
                autofillHints: const [AutofillHints.email],
                onChanged: (_) {
                  if (_emailError != null) setState(() => _emailError = null);
                },
                decoration: InputDecoration(
                  labelText: l10n.authEmail,
                  prefixIcon: const Icon(Icons.mail_outline),
                  errorText: _emailError?.message(l10n, fmt),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _password,
                enabled: !busy,
                obscureText: _obscure,
                textInputAction: TextInputAction.done,
                autocorrect: false,
                enableSuggestions: false,
                autofillHints: [
                  if (_signUp)
                    AutofillHints.newPassword
                  else
                    AutofillHints.password,
                ],
                onChanged: (_) {
                  if (_passwordError != null) {
                    setState(() => _passwordError = null);
                  }
                },
                onSubmitted: (_) => _submit(),
                decoration: InputDecoration(
                  labelText: l10n.authPassword,
                  prefixIcon: const Icon(Icons.lock_outline),
                  errorText: _passwordError?.message(l10n, fmt),
                  suffixIcon: IconButton(
                    tooltip: _obscure
                        ? l10n.authShowPassword
                        : l10n.authHidePassword,
                    icon: Icon(
                      _obscure
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),
              ),
              if (!_signUp)
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton(
                    style: TextButton.styleFrom(
                      minimumSize: const Size(48, 48),
                    ),
                    onPressed: busy ? null : _resetPassword,
                    child: _busy == _Action.reset
                        ? const _Spinner()
                        : Text(l10n.authForgot),
                  ),
                )
              else
                const SizedBox(height: 16),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: busy ? null : _submit,
                child: _busy == _Action.submit
                    ? const _Spinner()
                    : Text(_signUp ? l10n.authSignUp : l10n.authSignIn),
              ),
              const SizedBox(height: 8),
              Center(
                child: TextButton(
                  style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                  onPressed: busy ? null : _toggleMode,
                  child: Text(
                    _signUp ? l10n.authHaveAccount : l10n.authNoAccount,
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Expanded(child: Divider()),
                  Padding(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: 12,
                    ),
                    child: Text(
                      l10n.authOr,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const Expanded(child: Divider()),
                ],
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: busy
                    ? null
                    : () => _run(_Action.google, _session.signInWithGoogle),
                icon: _busy == _Action.google
                    ? const _Spinner()
                    : const Icon(Icons.g_mobiledata, size: 32),
                label: Text(l10n.authGoogle),
              ),
              const SizedBox(height: 32),
              _DemoAccountsCard(onUse: busy ? null : _useDemo),
            ],
          ),
        ),
      ),
    );
  }
}

/// The demo accounts, so an examiner can sign in without typing.
class _DemoAccountsCard extends StatelessWidget {
  const new({required this.onUse});

  /// Fills the form with an account; null while a request is running.
  final ValueChanged<DemoAccount>? onUse;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 4),
              child: Row(
                children: [
                  Icon(Icons.info_outline, size: 18, color: scheme.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.authDemoTitle,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            for (final account in demoAccounts())
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: scheme.primaryContainer,
                  foregroundColor: scheme.onPrimaryContainer,
                  child: Icon(
                    account.user.role == UserRole.workshop
                        ? Icons.build
                        : Icons.directions_car,
                    size: 20,
                  ),
                ),
                title: Text(account.user.name),
                subtitle: Text(
                  account.user.role == UserRole.workshop
                      ? l10n.profileRoleWorkshop
                      : l10n.profileRoleOwner,
                ),
                trailing: TextButton(
                  style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                  onPressed: onUse == null ? null : () => onUse!(account),
                  child: Text(l10n.authUse),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A small spinner that fits inside a button.
class _Spinner extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => const SizedBox.square(
    dimension: 20,
    child: CircularProgressIndicator(strokeWidth: 2.5),
  );
}
