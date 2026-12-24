import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/auth_cubit.dart';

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
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: BlocConsumer<AuthCubit, AuthState>(
              listener: (context, state) {
                if (state.status == AuthStatus.failure) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content: Text(state.error ?? 'Authentication error')),
                  );
                }
              },
              builder: (context, state) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Icon(Icons.bolt_rounded,
                        size: 72, color: Theme.of(context).colorScheme.primary),
                    const SizedBox(height: 12),
                    Text('TechShop',
                        textAlign: TextAlign.center,
                        style: Theme.of(context)
                            .textTheme
                            .headlineMedium
                            ?.copyWith(fontWeight: FontWeight.w900)),
                    const SizedBox(height: 32),
                    Text(register ? 'Создать аккаунт' : 'С возвращением',
                        style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 16),
                    TextField(
                        controller: email,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                            labelText: 'Email',
                            prefixIcon: Icon(Icons.email_outlined))),
                    const SizedBox(height: 12),
                    TextField(
                        controller: password,
                        obscureText: obscure,
                        decoration: InputDecoration(
                            labelText: 'Пароль',
                            prefixIcon: const Icon(Icons.lock_outline),
                            suffixIcon: IconButton(
                                icon: Icon(obscure
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined),
                                onPressed: () =>
                                    setState(() => obscure = !obscure)))),
                    if (register) ...[
                      const SizedBox(height: 12),
                      TextField(
                        controller: passwordConfirmation,
                        obscureText: obscure,
                        decoration: const InputDecoration(
                          labelText: 'Повторите пароль',
                          prefixIcon: Icon(Icons.lock_reset_outlined),
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: state.status == AuthStatus.loading
                          ? null
                          : () => _submit(context),
                      child: state.status == AuthStatus.loading
                          ? const CircularProgressIndicator()
                          : Text(register ? 'Зарегистрироваться' : 'Войти'),
                    ),
                    if (!register)
                      TextButton(
                          onPressed: () => _resetPassword(context),
                          child: const Text('Забыли пароль?')),
                    TextButton(
                        onPressed: () => setState(() => register = !register),
                        child: Text(register
                            ? 'Уже есть аккаунт? Войти'
                            : 'Создать аккаунт')),
                    if (widget.onGuest != null)
                      OutlinedButton.icon(
                          onPressed: widget.onGuest,
                          icon: const Icon(Icons.explore_outlined),
                          label: const Text('Продолжить как гость')),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  void _submit(BuildContext context) {
    if (email.text.trim().isEmpty || password.text.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Введите email и пароль минимум из 6 символов')));
      return;
    }
    if (register && password.text != passwordConfirmation.text) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Пароли не совпадают')));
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
    if (!email.text.contains('@')) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Сначала укажите email')));
      return;
    }
    await context.read<AuthCubit>().resetPassword(email.text.trim());
    if (context.mounted)
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Письмо для восстановления отправлено')));
  }
}
