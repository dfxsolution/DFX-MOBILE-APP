import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../theme/jros_colors.dart';
import '../dashboard/main_navigation.dart';

// ============================================================================
// 4. AUTH SCREEN
// ============================================================================
class AuthScreen extends ConsumerStatefulWidget {
  final bool initialIsLogin;
  const AuthScreen({super.key, required this.initialIsLogin});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  late bool isLogin;
  String selectedCountryCode = '+91';

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isTermsAgreed = false;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  // Store list comes from GET /tenants/public — the signup payload requires a
  // real tenant_id, so this dropdown can no longer be a hardcoded name list.
  List<TenantOption> _tenants = const [];
  TenantOption? _selectedTenant;
  bool _tenantsLoading = true;
  String? _tenantsError;

  @override
  void initState() {
    super.initState();
    isLogin = widget.initialIsLogin;
    _loadTenants();
  }

  Future<void> _loadTenants() async {
    setState(() {
      _tenantsLoading = true;
      _tenantsError = null;
    });
    try {
      final tenants = await ref.read(authProvider.notifier).loadTenants();
      if (!mounted) return;
      setState(() {
        _tenants = tenants;
        _selectedTenant = tenants.isNotEmpty ? tenants.first : null;
        _tenantsLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _tenantsLoading = false;
        _tenantsError = 'Could not load stores. Tap to retry.';
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  double _calculatePasswordStrength(String password) {
    if (password.isEmpty) return 0.0;
    double score = 0.0;
    if (password.length >= 8) score += 0.2;
    if (RegExp(r'[A-Z]').hasMatch(password)) score += 0.2;
    if (RegExp(r'[a-z]').hasMatch(password)) score += 0.2;
    if (RegExp(r'[0-9]').hasMatch(password)) score += 0.2;
    if (RegExp(r'[!@#\$&*~]').hasMatch(password)) score += 0.2;
    return score;
  }

  Color _getStrengthColor(double score) {
    if (score <= 0.4) return JROSColors.danger;
    if (score <= 0.8) return JROSColors.warning;
    return JROSColors.success;
  }

  String _getStrengthText(double score) {
    if (score == 0.0) return '';
    if (score <= 0.4) return 'Weak password';
    if (score <= 0.8) return 'Medium strength';
    return 'Strong password';
  }

  bool _isValidEmail(String email) {
    // Standard address check. Deliberately provider-agnostic: the backend
    // accepts any valid address, so restricting to one domain here would
    // reject sign-ups the server would have allowed.
    final rawEmail = email.trim().toLowerCase();
    final emailRegex = RegExp(
      r'^[a-z0-9.!#$%&'
      r"'"
      r'*+/=?^_`{|}~-]+@[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?(?:\.[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?)+$',
    );
    return emailRegex.hasMatch(rawEmail);
  }

  void _handleContinue() async {
    final phone = _phoneController.text.trim();
    final pwd = _passwordController.text;

    if (phone.length != 10) {
      _showError('enter a valid number');
      return;
    }

    if (isLogin) {
      if (pwd.isEmpty) {
        _showError('Please enter your password.');
        return;
      }
      // The backend's `username` accepts an email or a phone number; this form
      // collects the phone.
      final ok = await ref
          .read(authProvider.notifier)
          .login(username: phone, password: pwd);
      _afterAuth(ok);
      return;
    }

    final userName = _nameController.text.trim();
    if (userName.length < 3) {
      _showError('Full Name must be at least 3 characters long.');
      return;
    }

    final email = _emailController.text.trim();
    if (email.isNotEmpty && !_isValidEmail(email)) {
      _showError('enter a valid email address');
      return;
    }

    if (pwd.length < 8) {
      _showError('Password must be at least 8 characters long.');
      return;
    }
    if (!RegExp(r'[A-Z]').hasMatch(pwd)) {
      _showError('Password must contain at least one uppercase letter.');
      return;
    }
    if (!RegExp(r'[a-z]').hasMatch(pwd)) {
      _showError('Password must contain at least one lowercase letter.');
      return;
    }
    if (!RegExp(r'[0-9]').hasMatch(pwd)) {
      _showError('Password must contain at least one number.');
      return;
    }
    if (!RegExp(r'[!@#\$&*~]').hasMatch(pwd)) {
      _showError('Password must contain at least one special character.');
      return;
    }

    if (pwd != _confirmPasswordController.text) {
      _showError('Passwords do not match.');
      return;
    }

    if (!_isTermsAgreed) {
      _showError('Please agree to the Terms of Service and Privacy Policy.');
      return;
    }

    final tenant = _selectedTenant;
    if (tenant == null) {
      _showError('Please select your jewellery store.');
      return;
    }

    final ok = await ref.read(authProvider.notifier).signupAndLogin(
          name: userName,
          password: pwd,
          tenantId: tenant.id,
          tenantName: tenant.name,
          email: email.isEmpty ? null : email,
          phone: phone,
        );
    _afterAuth(ok);
  }

  /// Routes into the app on success, or surfaces the server's message on
  /// failure (duplicate phone/email, wrong password, unreachable host, ...).
  void _afterAuth(bool ok) {
    if (!mounted) return;

    if (!ok) {
      final message = ref.read(authProvider).errorMessage;
      if (message != null) _showError(message);
      ref.read(authProvider.notifier).clearError();
      return;
    }

    final user = ref.read(authProvider).user;
    if (user == null) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => MainCustomerNavigation(user: user),
      ),
      (route) => false,
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.white)),
        backgroundColor: JROSColors.danger,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pwdStrength = _calculatePasswordStrength(_passwordController.text);
    final isLoading = ref.watch(authProvider).isSubmitting;

    return Scaffold(
      backgroundColor: JROSColors.paper,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Material(
                color: JROSColors.cream,
                shape: const CircleBorder(side: BorderSide(color: JROSColors.line)),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => Navigator.pop(context),
                  child: const SizedBox(
                    width: 36,
                    height: 36,
                    child: Icon(Icons.arrow_back,
                        color: JROSColors.ink, size: 18),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                isLogin ? 'Welcome back' : 'Create Account',
                style: const TextStyle(
                  color: JROSColors.ink,
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const Text(
                'DFX Solution',
                style: TextStyle(
                  color: JROSColors.ink,
                  fontSize: 38,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Times New Roman',
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'Save Gold. Secure Future.',
                style: TextStyle(
                  color: JROSColors.inkSoft,
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 20),
              if (!isLogin) ...[
                _buildLabel('Select Jewellery Provider'),
                _buildTenantDropdown(),
                const SizedBox(height: 12),
                _buildLabel('Full Name'),
                _buildTextFieldContainer(
                  child: TextField(
                    controller: _nameController,
                    style: const TextStyle(color: JROSColors.ink, fontSize: 15),
                    decoration: const InputDecoration(
                      hintText: 'e.g. Ramesh Kumar',
                      hintStyle: TextStyle(color: Colors.grey, fontSize: 14),
                      border: InputBorder.none,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                _buildLabel('Mobile Number'),
                _buildMobileInputRow(),
                const SizedBox(height: 12),
                _buildLabel('Email Address (Optional)'),
                _buildTextFieldContainer(
                  child: TextField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    style: const TextStyle(color: JROSColors.ink, fontSize: 15),
                    decoration: const InputDecoration(
                      hintText: 'you@gmail.com',
                      hintStyle: TextStyle(color: Colors.grey, fontSize: 14),
                      border: InputBorder.none,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                _buildLabel('Password'),
                _buildTextFieldContainer(
                  child: TextField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    onChanged: (_) => setState(() {}),
                    style: const TextStyle(color: JROSColors.ink, fontSize: 15),
                    decoration: InputDecoration(
                      hintText: '••••••••',
                      hintStyle:
                          const TextStyle(color: Colors.grey, fontSize: 14),
                      border: InputBorder.none,
                      suffixIcon: IconButton(
                        tooltip: 'Toggle password visibility',
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_off
                              : Icons.visibility,
                          color: JROSColors.inkSoft,
                          size: 20,
                        ),
                        onPressed: () {
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        },
                      ),
                    ),
                  ),
                ),
                if (_passwordController.text.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: LinearProgressIndicator(
                          value: pwdStrength,
                          backgroundColor: JROSColors.line,
                          color: _getStrengthColor(pwdStrength),
                          minHeight: 4,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        _getStrengthText(pwdStrength),
                        style: TextStyle(
                          color: _getStrengthColor(pwdStrength),
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      )
                    ],
                  ),
                ],
                const SizedBox(height: 12),
                _buildLabel('Confirm Password'),
                _buildTextFieldContainer(
                  child: TextField(
                    controller: _confirmPasswordController,
                    obscureText: _obscureConfirmPassword,
                    onChanged: (_) => setState(() {}),
                    style: const TextStyle(color: JROSColors.ink, fontSize: 15),
                    decoration: InputDecoration(
                      hintText: '••••••••',
                      hintStyle:
                          const TextStyle(color: Colors.grey, fontSize: 14),
                      border: InputBorder.none,
                      suffixIcon: IconButton(
                        tooltip: 'Toggle password visibility',
                        icon: Icon(
                          _obscureConfirmPassword
                              ? Icons.visibility_off
                              : Icons.visibility,
                          color: JROSColors.inkSoft,
                          size: 20,
                        ),
                        onPressed: () {
                          setState(() {
                            _obscureConfirmPassword = !_obscureConfirmPassword;
                          });
                        },
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(
                      height: 24,
                      width: 24,
                      child: Checkbox(
                        value: _isTermsAgreed,
                        activeColor: JROSColors.gold,
                        checkColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4)),
                        onChanged: (val) {
                          setState(() {
                            _isTermsAgreed = val ?? false;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'I agree to the Terms of Service and Privacy Policy',
                        style:
                            TextStyle(color: JROSColors.inkSoft, fontSize: 12),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
              ] else ...[
                _buildLabel('Mobile Number'),
                _buildMobileInputRow(),
                const SizedBox(height: 12),
                _buildLabel('Password'),
                _buildTextFieldContainer(
                  child: TextField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    style: const TextStyle(color: JROSColors.ink, fontSize: 15),
                    decoration: InputDecoration(
                      hintText: '••••••••',
                      hintStyle:
                          const TextStyle(color: Colors.grey, fontSize: 14),
                      border: InputBorder.none,
                      suffixIcon: IconButton(
                        tooltip: 'Toggle password visibility',
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_off
                              : Icons.visibility,
                          color: JROSColors.inkSoft,
                          size: 20,
                        ),
                        onPressed: () {
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        },
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: JROSColors.gold,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: isLoading ? null : _handleContinue,
                  child: isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2),
                        )
                      : Text(
                          isLogin ? 'Continue' : 'Create Account',
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(child: Container(height: 1, color: JROSColors.line)),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12.0),
                    child: Text(
                      'or continue with',
                      style: TextStyle(color: JROSColors.inkSoft, fontSize: 12),
                    ),
                  ),
                  Expanded(child: Container(height: 1, color: JROSColors.line)),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _buildSocialCard(
                      child: const Text('G',
                          style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.redAccent)),
                      onTap: () {},
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildSocialCard(
                      child: const Icon(Icons.apple,
                          size: 26, color: JROSColors.ink),
                      onTap: () {},
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildSocialCard(
                      child: const Icon(Icons.mail_outline,
                          size: 22, color: JROSColors.ink),
                      onTap: () {},
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(child: Container(height: 1, color: JROSColors.line)),
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () {
                        setState(() {
                          isLogin = !isLogin;
                        });
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12.0, vertical: 6.0),
                        child: Text(
                          isLogin
                              ? 'Create an Account instead'
                              : 'Already have an account? Log In',
                          style: const TextStyle(
                            color: JROSColors.gold,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(child: Container(height: 1, color: JROSColors.line)),
                ],
              ),
              const SizedBox(height: 24),
              const Center(
                child: Text(
                  'App developed by DFX solution',
                  style: TextStyle(
                    color: JROSColors.inkSoft,
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4.0, left: 2.0),
      child: Text(
        text,
        style: const TextStyle(
            color: JROSColors.ink, fontSize: 12, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildTextFieldContainer({required Widget child}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      decoration: BoxDecoration(
        color: JROSColors.paper,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: JROSColors.line, width: 1.5),
      ),
      child: child,
    );
  }

  /// Store picker backed by GET /tenants/public, with inline loading and a
  /// tappable retry so a cold backend doesn't dead-end the signup form.
  Widget _buildTenantDropdown() {
    if (_tenantsLoading) {
      return _buildTextFieldContainer(
        child: const SizedBox(
          height: 48,
          child: Row(
            children: [
              SizedBox(
                height: 16,
                width: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: JROSColors.gold,
                ),
              ),
              SizedBox(width: 12),
              Text(
                'Loading stores…',
                style: TextStyle(color: JROSColors.inkSoft, fontSize: 14),
              ),
            ],
          ),
        ),
      );
    }

    if (_tenantsError != null) {
      return Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: _loadTenants,
          child: _buildTextFieldContainer(
            child: SizedBox(
              height: 48,
              child: Row(
                children: [
                  const Icon(Icons.refresh, size: 18, color: JROSColors.danger),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _tenantsError!,
                      style: const TextStyle(
                          color: JROSColors.danger, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return _buildTextFieldContainer(
      child: DropdownButtonHideUnderline(
        child: DropdownButton<TenantOption>(
          isExpanded: true,
          value: _selectedTenant,
          hint: const Text(
            'No stores available',
            style: TextStyle(color: Colors.grey, fontSize: 14),
          ),
          style: const TextStyle(color: JROSColors.ink, fontSize: 15),
          icon: const Icon(Icons.arrow_drop_down, color: JROSColors.inkSoft),
          items: _tenants.map((tenant) {
            return DropdownMenuItem<TenantOption>(
              value: tenant,
              child: Text(tenant.name, overflow: TextOverflow.ellipsis),
            );
          }).toList(),
          onChanged: (TenantOption? newValue) {
            if (newValue != null) {
              setState(() => _selectedTenant = newValue);
            }
          },
        ),
      ),
    );
  }

  Widget _buildMobileInputRow() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      decoration: BoxDecoration(
        color: JROSColors.paper,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: JROSColors.line, width: 1.5),
      ),
      child: Row(
        children: [
          DropdownButton<String>(
            value: selectedCountryCode,
            underline: const SizedBox(),
            icon: const Icon(Icons.arrow_drop_down, color: JROSColors.inkSoft),
            style: const TextStyle(
              color: JROSColors.ink,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
            onChanged: (String? newValue) {
              if (newValue != null) {
                setState(() {
                  selectedCountryCode = newValue;
                });
              }
            },
            items: <String>['+91', '+1', '+44', '+971']
                .map<DropdownMenuItem<String>>((String value) {
              return DropdownMenuItem<String>(
                value: value,
                child: Text(value),
              );
            }).toList(),
          ),
          const VerticalDivider(
              width: 16, thickness: 1, color: JROSColors.line),
          Expanded(
            child: TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              maxLength: 10,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: const TextStyle(
                color: JROSColors.ink,
                fontSize: 16,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.0,
              ),
              decoration: const InputDecoration(
                hintText: 'Mobile number',
                hintStyle: TextStyle(color: Colors.grey),
                border: InputBorder.none,
                counterText: "",
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSocialCard(
      {required Widget child, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: JROSColors.paper,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: JROSColors.line),
        ),
        child: Center(child: child),
      ),
    );
  }
}
