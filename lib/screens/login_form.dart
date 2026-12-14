import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../common.dart';

class LoginForm extends StatefulWidget {
  const LoginForm({super.key});

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  bool _register = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;

    setState(() {
      _busy = true;
      _error = null;
    });

    final email = _email.text.trim();
    final password = _password.text;
    final auth = FirebaseAuth.instance;

    try {
      if (_register) {
        await auth.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );
      } else {
        await auth.signInWithEmailAndPassword(email: email, password: password);
      }
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = switch (error.code) {
          'email-already-in-use' => 'Энэ имэйлээр бүртгэл үүссэн байна.',
          'invalid-email' => 'Имэйл хаягаа шалгана уу.',
          'weak-password' => 'Илүү урт нууц үг оруулна уу.',
          'invalid-credential' ||
          'wrong-password' ||
          'user-not-found' => 'Имэйл эсвэл нууц үгээ шалгана уу.',
          'network-request-failed' => 'Интернэт холболтоо шалгана уу.',
          'operation-not-allowed' =>
            'Firebase дээр Email/Password идэвхжүүлнэ үү.',
          _ => 'Үйлдэл амжилтгүй боллоо (${error.code}).',
        };
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resetPassword() async {
    final email = _email.text.trim();
    if (!email.contains('@')) {
      notify(context, 'Эхлээд имэйл хаягаа оруулна уу.');
      return;
    }
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      if (mounted) notify(context, 'Нууц үг сэргээх холбоосыг $email руу илгээлээ.');
    } on FirebaseAuthException {
      if (mounted) notify(context, 'Илгээж чадсангүй. Имэйлээ шалгана уу.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(
                _register ? 'Шинэ бүртгэл' : 'KinoGo-д нэвтрэх',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Имэйл'),
                validator: (value) => (value ?? '').trim().contains('@')
                    ? null
                    : 'Имэйл хаягаа оруулна уу.',
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _password,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Нууц үг'),
                validator: (value) => (value ?? '').length >= 6
                    ? null
                    : 'Дор хаяж 6 тэмдэгт оруулна уу.',
                onFieldSubmitted: (_) => _submit(),
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    _error!,
                    style: const TextStyle(color: Colors.redAccent),
                  ),
                ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: _busy ? null : _submit,
                child: Text(
                  _busy
                      ? 'Түр хүлээнэ үү…'
                      : _register
                      ? 'Бүртгүүлэх'
                      : 'Нэвтрэх',
                ),
              ),
              TextButton(
                onPressed: _busy
                    ? null
                    : () => setState(() {
                        _register = !_register;
                        _error = null;
                      }),
                child: Text(
                  _register ? 'Нэвтрэх хэсэг рүү буцах' : 'Шинэ бүртгэл үүсгэх',
                ),
              ),
              if (!_register)
                TextButton(
                  onPressed: _busy ? null : _resetPassword,
                  child: const Text('Нууц үгээ мартсан уу?'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
