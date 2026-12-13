import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:boarding_house_finder/core/theme/app_colors.dart';
import 'package:boarding_house_finder/core/theme/app_spacing.dart';
import 'package:boarding_house_finder/core/theme/app_typography.dart';
import 'package:boarding_house_finder/core/utils/validators.dart';
import 'package:boarding_house_finder/features/auth/view_models/auth_view_model.dart';
import 'package:boarding_house_finder/features/auth/views/sign_up_screen.dart';
import 'package:boarding_house_finder/shared/widgets/app_buttons.dart';
import 'package:boarding_house_finder/shared/widgets/app_text_field.dart';
import 'package:boarding_house_finder/shared/widgets/stay_finder_logo.dart';

/// Student Sign In screen backed by Firebase Authentication.
class SignInScreen extends StatefulWidget {
  const SignInScreen({
    super.key,
    this.onSignedIn,
    this.onContinueGuest,
  });

  final VoidCallback? onSignedIn;
  final VoidCallback? onContinueGuest;

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthViewModel>();
    final ok = await auth.signIn(
      email: _emailController.text,
      password: _passwordController.text,
    );
    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Welcome back to StayFinder!')),
      );
      if (widget.onSignedIn != null) {
        widget.onSignedIn!();
      } else {
        Navigator.of(context).maybePop(true);
      }
    }
  }

  Future<void> _showForgotPasswordDialog() async {
    final resetEmailController = TextEditingController(
      text: _emailController.text.trim(),
    );
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Reset Password', style: AppTypography.subheading),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Enter your registered student email and we will send you a password reset link.',
              style: AppTypography.caption,
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: 'Student Email',
              hintText: 'you@school.edu.ph',
              controller: resetEmailController,
              keyboardType: TextInputType.emailAddress,
            ),
          ],
        ),
        actions: [
          AppTextButton(
            label: 'Cancel',
            onPressed: () => Navigator.of(context).pop(false),
          ),
          PrimaryButton(
            label: 'Send Link',
            expand: false,
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      final email = resetEmailController.text.trim();
      if (AppValidators.email(email) != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please enter a valid email address.')),
        );
      } else {
        final ok = await context.read<AuthViewModel>().sendPasswordReset(email);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              ok
                  ? 'Password reset email sent to $email.'
                  : (context.read<AuthViewModel>().errorMessage ??
                        'Unable to send reset email.'),
            ),
          ),
        );
      }
    }
    resetEmailController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const StayFinderLogo(size: 32),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: AppColors.surfaceWhite,
                  borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                  border: Border.all(color: AppColors.border),
                  boxShadow: AppSpacing.cardShadow,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('Welcome Back', style: AppTypography.heading),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Sign in to sync your saved boarding houses and student preferences.',
                        style: AppTypography.caption,
                      ),
                      if (auth.errorMessage != null) ...[
                        const SizedBox(height: AppSpacing.md),
                        _ErrorBanner(message: auth.errorMessage!),
                      ],
                      const SizedBox(height: AppSpacing.lg),
                      AppTextField(
                        label: 'Email Address',
                        hintText: 'student@university.edu.ph',
                        controller: _emailController,
                        validator: AppValidators.email,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        prefixIcon: Icons.email_outlined,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppTextField(
                        label: 'Password',
                        hintText: 'Enter your password',
                        controller: _passwordController,
                        validator: AppValidators.password,
                        obscureText: true,
                        textInputAction: TextInputAction.done,
                        prefixIcon: Icons.lock_outline_rounded,
                        onFieldSubmitted: (_) => _submit(),
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: AppTextButton(
                          label: 'Forgot password?',
                          onPressed: auth.isLoading
                              ? null
                              : _showForgotPasswordDialog,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      PrimaryButton(
                        label: 'Sign In',
                        isLoading: auth.isLoading,
                        onPressed: _submit,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'New student here?',
                            style: AppTypography.caption,
                          ),
                          AppTextButton(
                            label: 'Create Account',
                            onPressed: () {
                              auth.clearError();
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => SignUpScreen(
                                    onSignedUp: widget.onSignedIn,
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                      if (widget.onContinueGuest != null) ...[
                        const Divider(height: AppSpacing.lg),
                        AppTextButton(
                          label: 'Browse Boarding Houses First',
                          onPressed: widget.onContinueGuest,
                        ),
                      ],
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

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.errorSoft,
        borderRadius: BorderRadius.circular(AppSpacing.buttonRadius),
        border: Border.all(color: AppColors.error),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            size: AppSpacing.iconMd,
            color: AppColors.error,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: AppTypography.caption.copyWith(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }
}
