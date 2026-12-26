import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../infrastructure/account/account_service.dart';
import '../../ui/widgets.dart';

/// E-mail and password sign-in. Returns the outcome, or `null` if closed.
Future<SignInResult?> showEmailSignIn(BuildContext context, AccountService account) => showDialog<SignInResult>(
  context: context,
  builder: (context) => _SignInDialog(account: account),
);

class _SignInDialog extends StatefulWidget {
  const _SignInDialog({required this.account});

  final AccountService account;

  @override
  State<_SignInDialog> createState() => _SignInDialogState();
}

class _SignInDialogState extends State<_SignInDialog> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _create = false;
  bool _busy = false;
  String? _emailError;
  String? _passwordError;
  String? _problem;

  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]{2,}$');

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = context.l10n;
    final email = _email.text.trim();
    setState(() {
      _problem = null;
      _emailError = _emailPattern.hasMatch(email) ? null : l10n.invalidEmail;
      _passwordError = _password.text.length >= (_create ? 10 : 1) ? null : l10n.passwordHint;
    });
    if (_emailError != null || _passwordError != null) return;
    setState(() => _busy = true);
    final result = await widget.account.signInWithEmail(email, _password.text, create: _create);
    if (!mounted) return;
    if (result == SignInResult.failed) {
      setState(() {
        _busy = false;
        _problem = l10n.signInFailed;
      });
      return;
    }
    Navigator.pop(context, result);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(_create ? l10n.signUpEmail : l10n.signInEmail),
      content: SizedBox(
        width: 380,
        child: AutofillGroup(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _email,
                autofocus: true,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                decoration: InputDecoration(labelText: l10n.email, errorText: _emailError),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _password,
                obscureText: true,
                autofillHints: [_create ? AutofillHints.newPassword : AutofillHints.password],
                onSubmitted: (_) => _submit(),
                decoration: InputDecoration(
                  labelText: l10n.password,
                  helperText: _create ? l10n.passwordHint : null,
                  errorText: _passwordError,
                ),
              ),
              if (_problem case final problem?) ...[
                const SizedBox(height: 12),
                Notice(problem, tone: NoticeTone.error),
              ],
              const SizedBox(height: 8),
              TextButton(
                onPressed: _busy ? null : () => setState(() => _create = !_create),
                child: Text(_create ? l10n.signInEmail : l10n.signUpEmail),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
        FilledButton(onPressed: _busy ? null : _submit, child: Text(_create ? l10n.signUpEmail : l10n.signInEmail)),
      ],
    );
  }
}
