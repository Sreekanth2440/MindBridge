import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mindbridge/core/theme/app_colors.dart';
import 'package:mindbridge/core/utils/form_validators.dart';
import 'package:mindbridge/core/widgets/mindbridge_button.dart';
import 'package:mindbridge/core/widgets/mindbridge_text_field.dart';
import 'package:mindbridge/features/auth/models/auth_user.dart';
import 'package:mindbridge/features/auth/screens/register_screen.dart';
import 'package:mindbridge/features/auth/services/mock_auth_service.dart';
import 'package:mindbridge/features/auth/widgets/auth_header.dart';
import 'package:mindbridge/features/auth/widgets/auth_scaffold.dart';
import 'package:mindbridge/features/navigation/main_shell_screen.dart';
import 'package:mindbridge/features/profile/models/user_profile.dart';
import 'package:mindbridge/features/profile/screens/onboarding_screen.dart';
import 'package:mindbridge/features/profile/services/mock_profile_service.dart';

/// User login screen styled on a warm cream editorial canvas with deep navy contrast.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _fillDemoCredentials() {
    setState(() {
      _emailController.text = MockAuthService.demoEmail;
      _passwordController.text = MockAuthService.demoPassword;
      _errorMessage = null;
    });
  }

  void _showForgotPasswordNotice() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text(
            'Password reset will connect to the Django backend later.',
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.deepNavy,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      );
  }

  Future<void> _handleLogin() async {
    FocusScope.of(context).unfocus();
    setState(() => _errorMessage = null);

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);
    try {
      final AuthUser user = await MockAuthService.instance.login(
        email: _emailController.text,
        password: _passwordController.text,
      );
      final UserProfile profile =
          await MockProfileService.instance.getProfile(user);

      if (!mounted) return;
      final Widget destination = profile.onboardingCompleted
          ? MainShellScreen(user: user, initialProfile: profile)
          : OnboardingScreen(user: user, initialProfile: profile);

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => destination),
        (Route<dynamic> route) => false,
      );
    } on AuthException catch (error) {
      if (!mounted) return;
      setState(() => _errorMessage = error.message);
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _goToRegister() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => const RegisterScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double horizontalPadding =
        MediaQuery.sizeOf(context).width < 360 ? 20 : 26;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: AppColors.warmCream,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.warmCream,
        appBar: AppBar(
          backgroundColor: AppColors.warmCream,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            tooltip: 'Back',
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              size: 20,
              color: AppColors.deepNavy,
            ),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 14),
              child: TextButton(
                onPressed: _isLoading ? null : _fillDemoCredentials,
                style: TextButton.styleFrom(
                  backgroundColor: AppColors.tealLight,
                  foregroundColor: AppColors.teal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                child: const Text(
                  'Use demo account',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                horizontalPadding,
                10,
                horizontalPadding,
                28,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const AuthHeader(
                        eyebrow: 'SIGN IN',
                        title: 'Welcome back',
                        subtitle:
                            'Continue your daily reflections and mood check-ins.',
                      ),
                      const SizedBox(height: 30),

                      if (_errorMessage != null) ...[
                        AuthErrorBanner(message: _errorMessage!),
                        const SizedBox(height: 16),
                      ],

                      MindBridgeTextField(
                        controller: _emailController,
                        label: 'Email address',
                        hintText: 'you@example.com',
                        prefixIcon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.email],
                        fillColor: AppColors.white,
                        focusBorderColor: AppColors.deepNavy,
                        validator: FormValidators.validateEmail,
                      ),
                      const SizedBox(height: 18),

                      MindBridgeTextField(
                        controller: _passwordController,
                        label: 'Password',
                        hintText: 'Enter your password',
                        prefixIcon: Icons.lock_outline_rounded,
                        obscureText: _obscurePassword,
                        textInputAction: TextInputAction.done,
                        autofillHints: const [AutofillHints.password],
                        fillColor: AppColors.white,
                        focusBorderColor: AppColors.deepNavy,
                        validator: FormValidators.validateLoginPassword,
                        onFieldSubmitted: (_) => _handleLogin(),
                        suffixIcon: IconButton(
                          tooltip: _obscurePassword
                              ? 'Show password'
                              : 'Hide password',
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            size: 20,
                            color: AppColors.textMuted,
                          ),
                          onPressed: () {
                            setState(
                              () => _obscurePassword = !_obscurePassword,
                            );
                          },
                        ),
                      ),

                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed:
                              _isLoading ? null : _showForgotPasswordNotice,
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.deepPurple,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: const Text(
                            'Forgot password?',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),
                      MindBridgeButton(
                        label: 'Log In',
                        primaryColor: AppColors.deepNavy,
                        isLoading: _isLoading,
                        onPressed: _handleLogin,
                      ),
                      const SizedBox(height: 24),

                      AuthSwitchPrompt(
                        prompt: 'New to MindBridge?',
                        actionLabel: 'Create account',
                        onPressed: _isLoading ? null : _goToRegister,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
