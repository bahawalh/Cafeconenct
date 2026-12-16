import 'package:flutter/material.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'main_shell.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _isSignUp = false;
  bool _hidePass = true;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _goHome() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const MainShell()),
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return; // shows red errors
    final state = AppState.instance;
    if (_isSignUp) {
      if (_emailCtrl.text.trim().toLowerCase() == AppState.adminEmail) {
        showMsg(context, 'This email is reserved for the administrator.');
        return;
      }
      if (state.customerAccountExists(_emailCtrl.text)) {
        showMsg(context, 'An account with this email already exists. Please log in.');
        return;
      }
      state.signUp(_nameCtrl.text, _emailCtrl.text, _passCtrl.text);
      _goHome();
    } else {
      final error = state.login(_emailCtrl.text, _passCtrl.text);
      if (error != null) {
        showMsg(context, error);
      } else {
        _goHome();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 30),
                const Center(child: Text('☕', style: TextStyle(fontSize: 64))),
                const SizedBox(height: 16),
                Text(
                  _isSignUp ? 'Create customer account' : 'Welcome back!',
                  style: const TextStyle(
                      fontSize: 30, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                Text(
                  _isSignUp
                      ? 'Create your customer account and start ordering.'
                      : 'Sign in as a customer or administrator.',
                  style: const TextStyle(color: Colors.black54),
                ),
                const SizedBox(height : 24),
                if (_isSignUp) ...[
                  TextFormField(
                    controller: _nameCtrl,
                    decoration: inputDecoration('Full name', Icons.person),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Please enter your name'
                        : null,
                  ),
                  const SizedBox(height: 16),
                ],
                TextFormField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: inputDecoration('Email', Icons.email),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Please enter your email';
                    }
                    if (!v.contains('@') || !v.contains('.')) {
                      return 'Enter a valid email';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _passCtrl,
                  obscureText: _hidePass,
                  decoration: inputDecoration(
                    'Password',
                    Icons.lock,
                    suffix: IconButton(
                      icon: Icon(_hidePass
                          ? Icons.visibility_off
                          : Icons.visibility),
                      onPressed: () => setState(() => _hidePass = !_hidePass),
                    ),
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Please enter a password';
                    if (v.length < 6) return 'At least 6 characters';
                    return null;
                  },
                ),
                if (!_isSignUp)
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => showMsg(
                          context, 'Password reset is not available in the demo.'),
                      child: const Text('Forgot password?',
                          style: TextStyle(color: AppColors.coffee)),
                    ),
                  ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _submit,
                  child: Text(_isSignUp ? 'Sign Up' : 'Login'),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(_isSignUp
                        ? 'Already have an account?'
                        : "Don't have an account?"),
                    TextButton(
                      onPressed: () => setState(() => _isSignUp = !_isSignUp),
                      child: Text(_isSignUp ? 'Login' : 'Sign up',
                          style: const TextStyle(
                              color: AppColors.coffee,
                              fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
                Center(
                  child: TextButton(
                    onPressed: () {
                      AppState.instance.loginAsGuest();
                      _goHome();
                    },
                    child: const Text('Continue as guest',
                        style: TextStyle(color: AppColors.caramel)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
