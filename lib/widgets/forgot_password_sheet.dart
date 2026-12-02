import 'package:flutter/material.dart';
import '../core/api_client.dart';
import '../services/auth_repository.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import 'auth_text_field.dart';

/// Two-step modal bottom sheet for requesting a password reset token
/// (`POST /api/v1/auth/forgot-password`) and confirming the new password
/// (`POST /api/v1/auth/reset-password`).
class ForgotPasswordSheet extends StatefulWidget {
  final AuthRepository authRepository;
  final String initialEmail;

  const ForgotPasswordSheet({
    super.key,
    required this.authRepository,
    this.initialEmail = '',
  });

  /// Opens the Forgot Password flow and returns a confirmation message
  /// if the password was successfully reset.
  static Future<String?> show(
    BuildContext context, {
    required AuthRepository authRepository,
    String initialEmail = '',
  }) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => ForgotPasswordSheet(
        authRepository: authRepository,
        initialEmail: initialEmail,
      ),
    );
  }

  @override
  State<ForgotPasswordSheet> createState() => _ForgotPasswordSheetState();
}

class _ForgotPasswordSheetState extends State<ForgotPasswordSheet> {
  late final TextEditingController _emailController;
  final TextEditingController _tokenController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  int _step = 0; // 0 = Request Token, 1 = Enter Token & New Password
  bool _isSubmitting = false;
  bool _obscureNewPassword = true;
  bool _obscureConfirmPassword = true;
  String? _errorMessage;
  String? _infoMessage;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.initialEmail);
  }

  @override
  void dispose() {
    _emailController.dispose();
    _tokenController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  String _extractApiError(ApiException e) {
    final body = e.errorBody;
    if (body is Map<String, dynamic> && body['error'] is Map<String, dynamic>) {
      final err = body['error'] as Map<String, dynamic>;
      final details = err['details'];
      if (details is List && details.isNotEmpty) {
        final first = details.first;
        if (first is Map && first['message'] != null) {
          return first['message'].toString();
        }
      }
      if (err['message'] != null) {
        return err['message'].toString();
      }
    }
    return e.message;
  }

  Future<void> _handleRequestToken() async {
    final email = _emailController.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      setState(() {
        _errorMessage = 'Please enter a valid email address';
      });
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      final serverMessage =
          await widget.authRepository.requestPasswordReset(email: email);
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _step = 1;
        _infoMessage = serverMessage;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _errorMessage = _extractApiError(e);
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _errorMessage = 'Network error: $e';
      });
    }
  }

  Future<void> _handleResetPassword() async {
    final token = _tokenController.text.trim();
    final newPassword = _newPasswordController.text;
    final confirmPassword = _confirmPasswordController.text;

    if (token.isEmpty) {
      setState(() {
        _errorMessage = 'Please enter the reset token';
      });
      return;
    }
    if (newPassword.length < 10) {
      setState(() {
        _errorMessage = 'New password must be at least 10 characters';
      });
      return;
    }
    if (newPassword != confirmPassword) {
      setState(() {
        _errorMessage = 'Passwords do not match';
      });
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      final successMessage = await widget.authRepository.confirmPasswordReset(
        token: token,
        newPassword: newPassword,
      );
      if (!mounted) return;
      Navigator.of(context).pop(successMessage);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _errorMessage = _extractApiError(e);
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _errorMessage = 'Network error: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final systemBottom = MediaQuery.viewPaddingOf(context).bottom > 0
        ? MediaQuery.viewPaddingOf(context).bottom
        : MediaQuery.paddingOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.of(context).surface01,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          border: Border(
            top: BorderSide(color: AppColors.of(context).ghostBorder, width: 1),
          ),
        ),
        padding: EdgeInsets.fromLTRB(
          20,
          14,
          20,
          (bottomInset > 0 ? 16 : systemBottom + 24),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.of(context).surface03,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _step == 0 ? 'FORGOT PASSWORD' : 'RESET PASSWORD',
                        style: AppTypography.labelSm(
                          color: AppColors.limeText(context),
                          fontWeight: FontWeight.w700,
                        ).copyWith(letterSpacing: 1.0),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _step == 0
                            ? 'Request Reset Token'
                            : 'Create New Password',
                        style: AppTypography.headlineSm(
                          color: AppColors.of(context).textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed:
                        _isSubmitting ? null : () => Navigator.of(context).pop(),
                    icon: Icon(
                      Icons.close_rounded,
                      color: AppColors.of(context).textMuted,
                    ),
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.of(context).surface02,
                      minimumSize: const Size(34, 34),
                      padding: const EdgeInsets.all(6),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                _step == 0
                    ? 'Enter your registered email address. We will generate a single-use reset token valid for 30 minutes.'
                    : 'Paste the single-use reset token and choose a strong password (minimum 10 characters).',
                style: AppTypography.bodySm(color: AppColors.of(context).textMuted)
                    .copyWith(height: 1.4),
              ),
              const SizedBox(height: 18),
              if (_infoMessage != null && _step == 1) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.limeText(context).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.limeText(context).withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.mark_email_read_outlined,
                        color: AppColors.limeText(context),
                        size: 18,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _infoMessage!,
                          style: AppTypography.caption(
                            color: AppColors.of(context).textPrimary,
                          ).copyWith(fontSize: 12, height: 1.35),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
              if (_errorMessage != null) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.of(context).dangerCoral.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.of(context).dangerCoral.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.error_outline_rounded,
                        color: AppColors.of(context).dangerCoral,
                        size: 18,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: AppTypography.caption(
                            color: AppColors.of(context).dangerCoral,
                          ).copyWith(fontSize: 12, height: 1.35),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
              if (_step == 0) ...[
                AuthTextField(
                  label: 'EMAIL ADDRESS',
                  hintText: 'name@example.com',
                  controller: _emailController,
                  prefixIcon: Icons.alternate_email_rounded,
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 22),
                _buildPrimaryButton(
                  label: 'Send Reset Token',
                  onTap: _handleRequestToken,
                ),
                const SizedBox(height: 14),
                Center(
                  child: GestureDetector(
                    onTap: _isSubmitting
                        ? null
                        : () {
                            setState(() {
                              _step = 1;
                              _errorMessage = null;
                            });
                          },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 4,
                        horizontal: 8,
                      ),
                      child: Text(
                        'Already have a reset token? Enter it',
                        style: AppTypography.caption(
                          color: AppColors.limeText(context),
                        ).copyWith(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ] else ...[
                AuthTextField(
                  label: 'RESET TOKEN',
                  hintText: 'Paste single-use token',
                  controller: _tokenController,
                  prefixIcon: Icons.vpn_key_outlined,
                ),
                const SizedBox(height: 16),
                AuthTextField(
                  label: 'NEW PASSWORD',
                  hintText: 'Enter new password',
                  controller: _newPasswordController,
                  prefixIcon: Icons.lock_outline_rounded,
                  obscureText: _obscureNewPassword,
                  helperText: 'Minimum 10 characters required',
                  helperIcon: Icons.info_outline_rounded,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureNewPassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: AppColors.of(context).textMuted,
                      size: 20,
                    ),
                    onPressed: () {
                      setState(
                        () => _obscureNewPassword = !_obscureNewPassword,
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
                AuthTextField(
                  label: 'CONFIRM NEW PASSWORD',
                  hintText: 'Re-enter new password',
                  controller: _confirmPasswordController,
                  prefixIcon: Icons.lock_reset_rounded,
                  obscureText: _obscureConfirmPassword,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureConfirmPassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: AppColors.of(context).textMuted,
                      size: 20,
                    ),
                    onPressed: () {
                      setState(
                        () =>
                            _obscureConfirmPassword = !_obscureConfirmPassword,
                      );
                    },
                  ),
                ),
                const SizedBox(height: 22),
                _buildPrimaryButton(
                  label: 'Reset Password',
                  onTap: _handleResetPassword,
                ),
                const SizedBox(height: 14),
                Center(
                  child: GestureDetector(
                    onTap: _isSubmitting
                        ? null
                        : () {
                            setState(() {
                              _step = 0;
                              _errorMessage = null;
                            });
                          },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 4,
                        horizontal: 8,
                      ),
                      child: Text(
                        '← Request a new token',
                        style: AppTypography.caption(
                          color: AppColors.of(context).textMuted,
                        ).copyWith(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPrimaryButton({
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: _isSubmitting ? null : onTap,
      child: Container(
        width: double.infinity,
        height: 52,
        decoration: BoxDecoration(
          color: AppColors.limeText(context),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppColors.limeText(context).withValues(alpha: 0.3),
              blurRadius: 18,
              spreadRadius: 1,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_isSubmitting)
              const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.black,
                ),
              )
            else ...[
              Text(
                label,
                style: AppTypography.headlineSm(
                  color: Colors.black,
                  fontWeight: FontWeight.w800,
                ).copyWith(fontSize: 16),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.arrow_forward_rounded,
                color: Colors.black,
                size: 20,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
