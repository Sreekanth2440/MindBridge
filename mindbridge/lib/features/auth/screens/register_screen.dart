import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mindbridge/core/theme/app_colors.dart';
import 'package:mindbridge/core/utils/form_validators.dart';
import 'package:mindbridge/core/widgets/mindbridge_button.dart';
import 'package:mindbridge/core/widgets/mindbridge_text_field.dart';
import 'package:mindbridge/features/auth/models/auth_user.dart';
import 'package:mindbridge/features/auth/screens/login_screen.dart';
import 'package:mindbridge/features/auth/services/mock_auth_service.dart';
import 'package:mindbridge/features/auth/widgets/auth_header.dart';
import 'package:mindbridge/features/auth/widgets/auth_scaffold.dart';
import 'package:mindbridge/features/profile/screens/onboarding_screen.dart';

/// User registration screen with a soft lavender header band and white form surface.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _acceptedWellnessNote = false;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    FocusScope.of(context).unfocus();
    setState(() => _errorMessage = null);

    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (!_acceptedWellnessNote) {
      setState(() {
        _errorMessage =
            'Please acknowledge the wellness note before creating your account.';
      });
      return;
    }

    setState(() => _isLoading = true);
    try {
      final AuthUser user = await MockAuthService.instance.register(
        fullName: _nameController.text,
        email: _emailController.text,
        password: _passwordController.text,
      );

      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(
          builder: (_) => OnboardingScreen(user: user),
        ),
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

  void _goToLogin() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => const LoginScreen(),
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
        systemNavigationBarColor: AppColors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.white,
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Distinct soft lavender top header band
              Container(
                color: AppColors.lavenderLight.withValues(alpha: 0.75),
                child: SafeArea(
                  bottom: false,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 440),
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          horizontalPadding,
                          8,
                          horizontalPadding,
                          24,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                IconButton(
                                  tooltip: 'Back',
                                  padding: EdgeInsets.zero,
                                  alignment: Alignment.centerLeft,
                                  icon: const Icon(
                                    Icons.arrow_back_ios_new_rounded,
                                    size: 20,
                                    color: AppColors.deepNavy,
                                  ),
                                  onPressed: () =>
                                      Navigator.of(context).maybePop(),
                                ),
                                Flexible(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 11,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.white,
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: const Text(
                                      'Step 1 • Account',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.deepPurple,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            const AuthHeader(
                              eyebrow: 'GET STARTED',
                              eyebrowColor: AppColors.deepPurple,
                              title: 'Create your account',
                              subtitle:
                                  'Join MindBridge to reflect safely and build healthier emotional habits.',
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // Crisp white form surface with warm cream inputs
              SafeArea(
                top: false,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        horizontalPadding,
                        24,
                        horizontalPadding,
                        28,
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (_errorMessage != null) ...[
                              AuthErrorBanner(message: _errorMessage!),
                              const SizedBox(height: 16),
                            ],

                            MindBridgeTextField(
                              controller: _nameController,
                              label: 'Full name',
                              hintText: 'Alex Rivera',
                              prefixIcon: Icons.person_outline_rounded,
                              keyboardType: TextInputType.name,
                              autofillHints: const [AutofillHints.name],
                              fillColor: AppColors.warmCream,
                              focusBorderColor: AppColors.deepPurple,
                              validator: FormValidators.validateFullName,
                            ),
                            const SizedBox(height: 16),

                            MindBridgeTextField(
                              controller: _emailController,
                              label: 'Email address',
                              hintText: 'you@example.com',
                              prefixIcon: Icons.email_outlined,
                              keyboardType: TextInputType.emailAddress,
                              autofillHints: const [AutofillHints.email],
                              fillColor: AppColors.warmCream,
                              focusBorderColor: AppColors.deepPurple,
                              validator: FormValidators.validateEmail,
                            ),
                            const SizedBox(height: 16),

                            MindBridgeTextField(
                              controller: _passwordController,
                              label: 'Password',
                              hintText: 'At least 8 characters',
                              prefixIcon: Icons.lock_outline_rounded,
                              obscureText: _obscurePassword,
                              autofillHints: const [AutofillHints.newPassword],
                              fillColor: AppColors.warmCream,
                              focusBorderColor: AppColors.deepPurple,
                              validator: FormValidators.validateRegisterPassword,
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
                            const SizedBox(height: 16),

                            MindBridgeTextField(
                              controller: _confirmPasswordController,
                              label: 'Confirm password',
                              hintText: 'Re-enter your password',
                              prefixIcon: Icons.lock_reset_rounded,
                              obscureText: _obscureConfirmPassword,
                              textInputAction: TextInputAction.done,
                              fillColor: AppColors.warmCream,
                              focusBorderColor: AppColors.deepPurple,
                              validator: (String? value) =>
                                  FormValidators.validateConfirmPassword(
                                value,
                                _passwordController.text,
                              ),
                              onFieldSubmitted: (_) => _handleRegister(),
                              suffixIcon: IconButton(
                                tooltip: _obscureConfirmPassword
                                    ? 'Show password'
                                    : 'Hide password',
                                icon: Icon(
                                  _obscureConfirmPassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  size: 20,
                                  color: AppColors.textMuted,
                                ),
                                onPressed: () {
                                  setState(
                                    () => _obscureConfirmPassword =
                                        !_obscureConfirmPassword,
                                  );
                                },
                              ),
                            ),

                            const SizedBox(height: 14),
                            InkWell(
                              onTap: _isLoading
                                  ? null
                                  : () => setState(
                                        () => _acceptedWellnessNote =
                                            !_acceptedWellnessNote,
                                      ),
                              borderRadius: BorderRadius.circular(12),
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 4),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Checkbox(
                                      value: _acceptedWellnessNote,
                                      activeColor: AppColors.deepPurple,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(5),
                                      ),
                                      onChanged: _isLoading
                                          ? null
                                          : (bool? value) {
                                              setState(
                                                () => _acceptedWellnessNote =
                                                    value ?? false,
                                              );
                                            },
                                    ),
                                    const Expanded(
                                      child: Padding(
                                        padding: EdgeInsets.only(top: 10),
                                        child: Text(
                                          'I understand MindBridge supports everyday '
                                          'emotional wellness and does not replace '
                                          'professional care or emergency services.',
                                          style: TextStyle(
                                            fontSize: 12.5,
                                            color: AppColors.textSecondary,
                                            height: 1.4,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            const SizedBox(height: 18),
                            MindBridgeButton(
                              label: 'Create Account',
                              primaryColor: AppColors.deepPurple,
                              isLoading: _isLoading,
                              onPressed: _handleRegister,
                            ),
                            const SizedBox(height: 20),

                            AuthSwitchPrompt(
                              prompt: 'Already have an account?',
                              actionLabel: 'Log In',
                              onPressed: _isLoading ? null : _goToLogin,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
