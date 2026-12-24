import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/auth_cubit.dart';
import '../l10n/app_localizations.dart';

class AuthScreen extends StatefulWidget {
  final VoidCallback? onGuest;
  const AuthScreen({super.key, this.onGuest});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final email = TextEditingController();
  final password = TextEditingController();
  final passwordConfirmation = TextEditingController();
  bool register = false;
  bool obscure = true;

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    passwordConfirmation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: BlocConsumer<AuthCubit, AuthState>(
                listener: (context, state) {
                  if (state.status == AuthStatus.failure) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(state.error ?? l10n.error)),
                    );
                  }
                },
                builder: (context, state) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: colors.primary,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Icon(Icons.bolt_rounded,
                            size: 31, color: colors.onPrimary),
                      ),
                    ),
                    const SizedBox(height: 22),
                    Text(
                      register ? l10n.register : 'TechShop',
                      style: Theme.of(context)
                          .textTheme
                          .headlineMedium
                          ?.copyWith(fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      register ? l10n.register : l10n.signIn,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 26),
                    TextField(
                      controller: email,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: password,
                      obscureText: obscure,
                      textInputAction: register
                          ? TextInputAction.next
                          : TextInputAction.done,
                      decoration: InputDecoration(
                        labelText: l10n.password,
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          tooltip: obscure
                              ? l10n.showPassword
                              : l10n.hidePassword,
                          icon: Icon(obscure
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined),
                          onPressed: () => setState(() => obscure = !obscure),
                        ),
                      ),
                    ),
                    if (register) ...[
                      const SizedBox(height: 12),
                      TextField(
                        controller: passwordConfirmation,
                        obscureText: obscure,
                        textInputAction: TextInputAction.done,
                        decoration: InputDecoration(
                          labelText: l10n.repeatPassword,
                          prefixIcon: const Icon(Icons.lock_reset_outlined),
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    SizedBox(
                      height: 52,
                      child: FilledButton(
                        onPressed: state.status == AuthStatus.loading
                            ? null
                            : () => _submit(context),
                        child: state.status == AuthStatus.loading
                            ? const SizedBox.square(
                                dimension: 22,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : Text(register ? l10n.register : l10n.signIn),
                      ),
                    ),
                    if (!register)
                      TextButton(
                        onPressed: () => _resetPassword(context),
                        child: Text(l10n.forgotPassword),
                      ),
                    TextButton(
                      onPressed: () => setState(() => register = !register),
                      child: Text(register ? l10n.signIn : l10n.register),
                    ),
                    if (widget.onGuest != null)
                      OutlinedButton.icon(
                        onPressed: widget.onGuest,
                        icon: const Icon(Icons.explore_outlined),
                        label: Text(l10n.continueGuest),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _submit(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (email.text.trim().isEmpty || password.text.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.invalidCredentials)),
      );
      return;
    }
    if (register && password.text != passwordConfirmation.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.passwordsDoNotMatch)),
      );
      return;
    }
    final cubit = context.read<AuthCubit>();
    if (register) {
      cubit.register(email.text.trim(), password.text);
    } else {
      cubit.signIn(email.text.trim(), password.text);
    }
  }

  Future<void> _resetPassword(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    if (!email.text.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.enterEmailFirst)),
      );
      return;
    }
    await context.read<AuthCubit>().resetPassword(email.text.trim());
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.resetSent)),
    );
  }
}
