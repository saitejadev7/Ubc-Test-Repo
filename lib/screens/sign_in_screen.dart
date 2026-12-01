import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../core/theme/app_colors.dart';
import '../widgets/primitives.dart';

class SignInScreen extends StatefulWidget {
  final VoidCallback onBack;
  final ValueChanged<String> onSignIn;
  final bool isDark;

  const SignInScreen({
    super.key,
    required this.onBack,
    required this.onSignIn,
    this.isDark = true,
  });

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  bool _isSignUp = false;
  bool _showPassword = false;
  String _error = '';
  String _notice = '';

  final _nameController = TextEditingController();
  final _identityController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _identityController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    final identity = _identityController.text.trim();
    final password = _passwordController.text;
    final fullName = _nameController.text.trim();

    if (identity.isEmpty || password.isEmpty) {
      setState(() {
        _error = 'Please enter your email or phone and password.';
        _notice = '';
      });
      return;
    }
    if (password.length < 6) {
      setState(() {
        _error = 'Password must be at least 6 characters.';
        _notice = '';
      });
      return;
    }
    if (_isSignUp && fullName.isEmpty) {
      setState(() {
        _error = 'Please enter your full name.';
        _notice = '';
      });
      return;
    }

    setState(() {
      _error = '';
    });

    final fallback = identity.contains('@') ? identity.split('@')[0] : identity;
    final name = fullName.isNotEmpty
        ? fullName
        : fallback.isNotEmpty
            ? fallback[0].toUpperCase() + fallback.substring(1)
            : 'User';

    widget.onSignIn(name);
  }

  @override
  Widget build(BuildContext context) {
    final colors = ThemeColors(widget.isDark);

    return SafeArea(
      child: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Back Button
            Align(
              alignment: Alignment.centerLeft,
              child: GestureDetector(
                onTap: widget.onBack,
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: colors.surface.withValues(alpha: 0.8),
                  ),
                  child: Center(
                    child: Icon(LucideIcons.chevronLeft, color: colors.foreground, size: 18),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),

            // Center Icon and Headings
            Center(child: TowerOrb(size: 60, isDark: widget.isDark)),
            const SizedBox(height: 10),
            Center(
              child: Text(
                _isSignUp ? 'Create Account' : 'Welcome Back',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.5,
                  color: colors.foreground,
                ),
              ),
            ),
            const SizedBox(height: 3),
            Center(
              child: Text(
                _isSignUp
                    ? 'Join Elly and unlock your intelligent hub.'
                    : 'Sign in to access your intelligent hub.',
                style: TextStyle(
                  fontSize: 12.5,
                  color: colors.mutedForeground,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Form Container
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: colors.card.withValues(alpha: widget.isDark ? 0.8 : 0.95),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: colors.border, width: 1),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: widget.isDark ? 0.2 : 0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_isSignUp) ...[
                    _buildFieldLabel('FULL NAME', colors),
                    const SizedBox(height: 5),
                    _buildInputField(
                      controller: _nameController,
                      hintText: 'Jane Doe',
                      icon: LucideIcons.user,
                      colors: colors,
                    ),
                    const SizedBox(height: 10),
                  ],

                  _buildFieldLabel('EMAIL OR PHONE', colors),
                  const SizedBox(height: 5),
                  _buildInputField(
                    controller: _identityController,
                    hintText: 'user@example.com',
                    icon: LucideIcons.mail,
                    colors: colors,
                  ),
                  const SizedBox(height: 10),

                  _buildFieldLabel('PASSWORD', colors),
                  const SizedBox(height: 5),
                  _buildInputField(
                    controller: _passwordController,
                    hintText: '••••••••',
                    icon: LucideIcons.lock,
                    obscureText: !_showPassword,
                    colors: colors,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _showPassword ? LucideIcons.eye : LucideIcons.eyeOff,
                        color: AppColors.primary,
                        size: 18,
                      ),
                      onPressed: () {
                        setState(() {
                          _showPassword = !_showPassword;
                        });
                      },
                    ),
                  ),

                  if (!_isSignUp) ...[
                    const SizedBox(height: 6),
                    Align(
                      alignment: Alignment.centerRight,
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _notice = 'Password reset link will be sent to your email.';
                            _error = '';
                          });
                        },
                        child: const Text(
                          'Forgot Password?',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                  ],

                  if (_error.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      _error,
                      style: TextStyle(fontSize: 11.5, color: colors.danger),
                    ),
                  ] else if (_notice.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      _notice,
                      style: const TextStyle(fontSize: 11.5, color: AppColors.primaryLight),
                    ),
                  ],

                  const SizedBox(height: 12),

                  // Sign In / Sign Up Button
                  GestureDetector(
                    onTap: _handleSubmit,
                    child: Container(
                      height: 44,
                      decoration: BoxDecoration(
                        gradient: AppColors.buttonAccentGradient,
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.accent.withValues(alpha: 0.35),
                            blurRadius: 18,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          _isSignUp ? 'Create Account' : 'Sign In',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Test Button for quick bypass
                  GestureDetector(
                    onTap: () => widget.onSignIn('Test User'),
                    child: Container(
                      height: 44,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.6),
                          width: 1.5,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          'Test',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: colors.foreground,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Divider
            Row(
              children: [
                Expanded(child: Container(height: 1, color: colors.border)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10.0),
                  child: Text(
                    'or continue with',
                    style: TextStyle(fontSize: 11, color: colors.mutedForeground),
                  ),
                ),
                Expanded(child: Container(height: 1, color: colors.border)),
              ],
            ),
            const SizedBox(height: 12),

            // Social Logins
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildSocialButton(
                  child: Icon(Icons.apple, color: colors.foreground, size: 20),
                  colors: colors,
                  onTap: () => _setNotice('Apple sign-in is coming soon.'),
                ),
                const SizedBox(width: 14),
                _buildSocialButton(
                  child: const Text(
                    'G',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.danger,
                    ),
                  ),
                  colors: colors,
                  onTap: () => _setNotice('Google sign-in is coming soon.'),
                ),
                const SizedBox(width: 14),
                _buildSocialButton(
                  child: const Icon(Icons.facebook, color: Color(0xFF1877F2), size: 20),
                  colors: colors,
                  onTap: () => _setNotice('Facebook sign-in is coming soon.'),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Switch Sign In / Up mode
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _isSignUp ? 'Already have an account? ' : "Don't have an account? ",
                  style: TextStyle(fontSize: 12, color: colors.mutedForeground),
                ),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _isSignUp = !_isSignUp;
                      _error = '';
                      _notice = '';
                    });
                  },
                  child: Text(
                    _isSignUp ? 'Sign In' : 'Create Account',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.accent,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  void _setNotice(String msg) {
    setState(() {
      _notice = msg;
      _error = '';
    });
  }

  Widget _buildFieldLabel(String label, ThemeColors colors) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.8,
        color: colors.mutedForeground,
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    required ThemeColors colors,
    bool obscureText = false,
    Widget? suffixIcon,
  }) {
    return Container(
      height: 42,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: colors.surface.withValues(alpha: widget.isDark ? 0.7 : 0.9),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: colors.border, width: 0.8),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: controller,
              obscureText: obscureText,
              style: TextStyle(color: colors.foreground, fontSize: 13.5),
              decoration: InputDecoration(
                hintText: hintText,
                hintStyle: TextStyle(
                  color: colors.mutedForeground.withValues(alpha: 0.6),
                  fontSize: 13.5,
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          ?suffixIcon,
        ],
      ),
    );
  }

  Widget _buildSocialButton({
    required Widget child,
    required VoidCallback onTap,
    required ThemeColors colors,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: colors.card,
          border: Border.all(color: colors.border, width: 1),
        ),
        child: Center(child: child),
      ),
    );
  }
}
