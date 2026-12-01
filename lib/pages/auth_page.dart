import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../app_theme.dart';
import '../providers/auth_provider.dart';

enum _AuthMode { login, signup, forgot }

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  _AuthMode _mode = _AuthMode.login;
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  bool _loading = false;
  bool _obscure = true;
  String? _message;
  bool _messageIsError = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _message = null;
    });

    final auth = context.read<AuthProvider>();

    if (_mode == _AuthMode.login) {
        final err = await auth.signIn(
          email: _emailCtrl.text.trim(),
          password: _passwordCtrl.text,
        );
        if (err != null) {
          setState(() {
            _message = err;
            _messageIsError = true;
          });
        }
        // Navigation handled by GoRouter redirect on auth state change
      } else if (_mode == _AuthMode.signup) {
      final err = await auth.signUp(
        email: _emailCtrl.text.trim(),
        password: _passwordCtrl.text,
        fullName: _nameCtrl.text.trim(),
      );
      if (err != null) {
        setState(() {
          _message = err;
          _messageIsError = true;
        });
      } else {
        setState(() {
          _message =
              'Check your email to confirm your account, then sign in.';
          _messageIsError = false;
          _mode = _AuthMode.login;
        });
      }
    } else {
      final err = await auth.resetPassword(_emailCtrl.text.trim());
      if (err != null) {
        setState(() {
          _message = err;
          _messageIsError = true;
        });
      } else {
        setState(() {
          _message = 'Password reset email sent. Check your inbox.';
          _messageIsError = false;
        });
      }
    }

    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final bgC = bg(context);
    final fgC = fg(context);
    final bdrC = borderColor(context);

    return Scaffold(
      backgroundColor: bgC,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 24, vertical: 48),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Back to landing
                    GestureDetector(
                      onTap: () => context.go('/'),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.arrow_back,
                              size: 16, color: fgC),
                          const SizedBox(width: 8),
                          Text(
                            'BACK',
                            style: AppTextStyles.label(color: fgC),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 48),
                    // Logo
                    Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          color: fgC,
                          child: Icon(Icons.psychology,
                              color: bgC, size: 20),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'FREELANCE FINDER AI',
                          style: AppTextStyles.label(color: fgC),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    Text(
                      _mode == _AuthMode.login
                          ? 'WELCOME BACK'
                          : _mode == _AuthMode.signup
                              ? 'CREATE ACCOUNT'
                              : 'RESET PASSWORD',
                      style: AppTextStyles.h2(color: fgC),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _mode == _AuthMode.login
                          ? 'Sign in to your account to continue.'
                          : _mode == _AuthMode.signup
                              ? 'Start finding the perfect freelancer today.'
                              : 'Enter your email to receive a reset link.',
                      style: AppTextStyles.body(color: mutedColor(context)),
                    ),
                    const SizedBox(height: 32),

                    // Message banner
                    if (_message != null)
                      Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: _messageIsError
                              ? AppColors.error.withValues(alpha: 0.1)
                              : AppColors.success.withValues(alpha: 0.1),
                          border: Border.all(
                            color: _messageIsError
                                ? AppColors.error
                                : AppColors.success,
                            width: 2,
                          ),
                        ),
                        padding: const EdgeInsets.all(12),
                        margin: const EdgeInsets.only(bottom: 24),
                        child: Text(
                          _message!,
                          style: AppTextStyles.body(
                            color: _messageIsError
                                ? AppColors.error
                                : AppColors.success,
                          ).copyWith(fontSize: 13),
                        ),
                      ),

                    // Form
                    Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          if (_mode == _AuthMode.signup) ...[
                            _buildField(
                              controller: _nameCtrl,
                              label: 'FULL NAME',
                              hint: 'John Doe',
                              fgC: fgC,
                              bdrC: bdrC,
                            ),
                            const SizedBox(height: 16),
                          ],
                          _buildField(
                            controller: _emailCtrl,
                            label: 'EMAIL',
                            hint: 'you@example.com',
                            keyboardType: TextInputType.emailAddress,
                            fgC: fgC,
                            bdrC: bdrC,
                            validator: (v) {
                              if (v == null || v.isEmpty) {
                                return 'Email is required';
                              }
                              if (!v.contains('@')) { return 'Enter a valid email'; }
                              return null;
                            },
                          ),
                          if (_mode != _AuthMode.forgot) ...[
                            const SizedBox(height: 16),
                            _buildPasswordField(fgC: fgC, bdrC: bdrC),
                          ],
                          const SizedBox(height: 24),

                          // Submit button
                          SizedBox(
                            width: double.infinity,
                            child: _loading
                                ? Container(
                                    height: 54,
                                    color: fgC,
                                    child: Center(
                                      child: SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          color: bgC,
                                          strokeWidth: 2,
                                        ),
                                      ),
                                    ),
                                  )
                                : GestureDetector(
                                    onTap: _submit,
                                    child: MouseRegion(
                                      cursor: SystemMouseCursors.click,
                                      child: Container(
                                        height: 54,
                                        color: fgC,
                                        child: Center(
                                          child: Text(
                                            _mode == _AuthMode.login
                                                ? 'SIGN IN'
                                                : _mode == _AuthMode.signup
                                                    ? 'CREATE ACCOUNT'
                                                    : 'SEND RESET LINK',
                                            style: AppTextStyles.label(
                                                    color: bgC)
                                                .copyWith(letterSpacing: 2),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                          ),
                        ],
                      ),
                    ),

                        const SizedBox(height: 24),

                            // ── OR divider ──────────────────────────────
                            if (_mode != _AuthMode.forgot) ...[
                              Row(children: [
                                Expanded(child: Divider(color: bdrC, thickness: 1)),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 12),
                                  child: Text('OR', style: AppTextStyles.label(color: mutedColor(context))),
                                ),
                                Expanded(child: Divider(color: bdrC, thickness: 1)),
                              ]),
                              const SizedBox(height: 16),
                              // Google sign-in button
                              SizedBox(
                                width: double.infinity,
                                child: _loading
                                    ? const SizedBox.shrink()
                                    : GestureDetector(
                                        onTap: () async {
                                          setState(() { _loading = true; _message = null; });
                                          final err = await context.read<AuthProvider>().signInWithGoogle();
                                          if (mounted) setState(() { _loading = false; if (err != null) { _message = err; _messageIsError = true; } });
                                        },
                                        child: MouseRegion(
                                          cursor: SystemMouseCursors.click,
                                          child: Container(
                                            height: 54,
                                            decoration: BoxDecoration(
                                              color: bgC,
                                              border: Border.all(color: bdrC, width: 2),
                                            ),
                                            child: Row(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                // Google G icon using coloured text
                                                Text(
                                                  'G',
                                                  style: AppTextStyles.body(color: const Color(0xFF4285F4)).copyWith(
                                                    fontSize: 18,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                                const SizedBox(width: 10),
                                                Text(
                                                  'CONTINUE WITH GOOGLE',
                                                  style: AppTextStyles.label(color: fgC).copyWith(letterSpacing: 1.5),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                              ),
                              const SizedBox(height: 8),
                            ],

                          // Mode switcher
                    if (_mode == _AuthMode.login) ...[
                      Row(
                        children: [
                          Text(
                            "Don't have an account? ",
                            style: AppTextStyles.small(
                                color: mutedColor(context)),
                          ),
                          GestureDetector(
                            onTap: () => setState(() {
                              _mode = _AuthMode.signup;
                              _message = null;
                            }),
                            child: Text(
                              'Sign up',
                              style: AppTextStyles.small(color: AppColors.accent)
                                  .copyWith(
                                      decoration: TextDecoration.underline),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      GestureDetector(
                        onTap: () => setState(() {
                          _mode = _AuthMode.forgot;
                          _message = null;
                        }),
                        child: Text(
                          'Forgot password?',
                          style: AppTextStyles.small(
                                  color: mutedColor(context))
                              .copyWith(
                                  decoration: TextDecoration.underline),
                        ),
                      ),
                    ] else
                      GestureDetector(
                        onTap: () => setState(() {
                          _mode = _AuthMode.login;
                          _message = null;
                        }),
                        child: Text(
                          'Back to sign in',
                          style: AppTextStyles.small(
                                  color: mutedColor(context))
                              .copyWith(
                                  decoration: TextDecoration.underline),
                        ),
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

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required Color fgC,
    required Color bdrC,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.label(color: fgC)),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: AppTextStyles.body(color: mutedColor(context))
                .copyWith(fontSize: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.zero,
              borderSide: BorderSide(color: bdrC, width: 2),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.zero,
              borderSide: BorderSide(color: bdrC, width: 2),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.zero,
              borderSide: BorderSide(color: fgC, width: 2),
            ),
          ),
          style: AppTextStyles.body(color: fgC).copyWith(fontSize: 14),
          validator: validator ??
              (v) {
                if (v == null || v.isEmpty) return '$label is required';
                return null;
              },
        ),
      ],
    );
  }

  Widget _buildPasswordField(
      {required Color fgC, required Color bdrC}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('PASSWORD', style: AppTextStyles.label(color: fgC)),
        const SizedBox(height: 8),
        TextFormField(
          controller: _passwordCtrl,
          obscureText: _obscure,
          decoration: InputDecoration(
            hintText: '••••••••',
            hintStyle: AppTextStyles.body(color: mutedColor(context))
                .copyWith(fontSize: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.zero,
              borderSide: BorderSide(color: bdrC, width: 2),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.zero,
              borderSide: BorderSide(color: bdrC, width: 2),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.zero,
              borderSide: BorderSide(color: fgC, width: 2),
            ),
            suffixIcon: GestureDetector(
              onTap: () => setState(() => _obscure = !_obscure),
              child: Icon(
                _obscure ? Icons.visibility_off : Icons.visibility,
                color: mutedColor(context),
                size: 18,
              ),
            ),
          ),
          style: AppTextStyles.body(color: fgC).copyWith(fontSize: 14),
          validator: (v) {
            if (v == null || v.isEmpty) return 'Password is required';
            if (_mode == _AuthMode.signup && v.length < 6) {
              return 'Password must be at least 6 characters';
            }
            return null;
          },
        ),
      ],
    );
  }
}
