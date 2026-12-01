import 'package:flutter/material.dart';

import '../core/localization/locale_controller.dart';
import '../core/localization/language_selector.dart';
import '../l10n/generated/app_localizations.dart';

import '../services/auth_service.dart';
import 'admin_shell_screen.dart';
import 'main_navigation.dart';

class PortalGate extends StatelessWidget {
  const PortalGate({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: AuthService.authState,
      builder: (context, loggedIn, child) {
        return ValueListenableBuilder<Map<String, dynamic>?>(
          valueListenable: AuthService.profileState,
          builder: (context, profile, child) {
            if (!loggedIn) return WelcomePortalScreen();

            if (profile == null) {
              return SessionVerificationScreen();
            }

            switch (profile['role']) {
              case 'driver':
                return MainNavigation();
              case 'admin':
                return AdminShellScreen();
              default:
                return SessionVerificationScreen(
                  invalidRole: true,
                );
            }
          },
        );
      },
    );
  }
}

class WelcomePortalScreen extends StatelessWidget {
  const WelcomePortalScreen({super.key});

  void _openLogin(BuildContext context, String role) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PortalLoginScreen(role: role),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Theme.of(context).scaffoldBackgroundColor,
              Theme.of(context).colorScheme.surfaceContainerHighest,
              Theme.of(context).scaffoldBackgroundColor,
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 620),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: const [LanguageSelector()],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      height: 82,
                      width: 82,
                      decoration: BoxDecoration(
                        color: Theme.of(context)
                            .colorScheme
                            .primary
                            .withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: Theme.of(context)
                              .colorScheme
                              .primary
                              .withValues(alpha: 0.35),
                        ),
                      ),
                      child: Icon(
                        Icons.explore_outlined,
                        size: 46,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    SizedBox(height: 22),
                    Text(
                      'PHAROS',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface,
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 5,
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Safer journeys. Smarter roads.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        fontSize: 16,
                      ),
                    ),
                    SizedBox(height: 42),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        l10n.chooseContinue,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    SizedBox(height: 16),
                    _PortalChoiceCard(
                      icon: Icons.directions_car_outlined,
                      title: l10n.continueAsUser,
                      description: l10n.userPortalDescription,
                      buttonLabel: l10n.userLogin,
                      onTap: () => _openLogin(context, 'driver'),
                    ),
                    SizedBox(height: 14),
                    _PortalChoiceCard(
                      icon: Icons.admin_panel_settings_outlined,
                      title: l10n.administratorPortal,
                      description: l10n.adminPortalDescription,
                      buttonLabel: l10n.adminLogin,
                      onTap: () => _openLogin(context, 'admin'),
                      admin: true,
                    ),
                    SizedBox(height: 26),
                    Text(
                      'PHAROS  ?  ROAD SAFETY PLATFORM',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        fontSize: 10,
                        letterSpacing: 1.6,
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
}

class _PortalChoiceCard extends StatelessWidget {
  const _PortalChoiceCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.buttonLabel,
    required this.onTap,
    this.admin = false,
  });

  final IconData icon;
  final String title;
  final String description;
  final String buttonLabel;
  final VoidCallback onTap;
  final bool admin;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: admin
              ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.30)
              : Theme.of(context).colorScheme.outlineVariant,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary, size: 30),
          SizedBox(height: 13),
          Text(
            title,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 7),
          Text(
            description,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              height: 1.45,
            ),
          ),
          SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Theme.of(context).scaffoldBackgroundColor,
                padding: EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(11),
                ),
              ),
              child: Text(
                buttonLabel,
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class PortalLoginScreen extends StatefulWidget {
  const PortalLoginScreen({super.key, required this.role});

  final String role;

  @override
  State<PortalLoginScreen> createState() => _PortalLoginScreenState();
}

class _PortalLoginScreenState extends State<PortalLoginScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _registering = false;
  bool _loading = false;
  bool _obscurePassword = true;
  String _language = 'en';
  String? _error;

  bool get _isAdmin => widget.role == 'admin';

  @override
  void initState() {
    super.initState();
    _language = LocaleController.currentLocale.languageCode;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (_registering && name.isEmpty) {
      setState(() => _error = 'Please enter your name.');
      return;
    }
    if (email.isEmpty || !email.contains('@')) {
      setState(() => _error = 'Please enter a valid email address.');
      return;
    }
    if (password.length < 8 || password.length > 72) {
      setState(() => _error = 'Password must contain 8 to 72 characters.');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      if (_registering) {
        await AuthService.register(
          name: name,
          email: email,
          password: password,
          preferredLanguage: _language,
        );

        if (!mounted) return;
        setState(() {
          _registering = false;
          _passwordController.clear();
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Account created. Please log in.'),
          ),
        );
      } else {
        await AuthService.login(
          email: email,
          password: password,
          expectedRole: widget.role,
        );

        if (!mounted) return;
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  InputDecoration _decoration(String label) {
    final colors = Theme.of(context).colorScheme;
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: colors.surfaceContainerHighest.withValues(alpha: 0.45),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: colors.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: colors.primary, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final title = _isAdmin ? l10n.administratorLogin : l10n.userLogin;

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 430),
            child: Card(
              color: Theme.of(context).colorScheme.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(
                    color: Theme.of(context).colorScheme.outlineVariant),
              ),
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Icon(
                      _isAdmin
                          ? Icons.admin_panel_settings_outlined
                          : Icons.person_outline,
                      color: Theme.of(context).colorScheme.primary,
                      size: 42,
                    ),
                    SizedBox(height: 12),
                    Text(
                      _registering ? 'Create your account' : title,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 24),
                    if (_registering) ...[
                      TextField(
                        controller: _nameController,
                        textCapitalization: TextCapitalization.words,
                        style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurface),
                        decoration: _decoration('Full name'),
                      ),
                      SizedBox(height: 14),
                    ],
                    TextField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      autocorrect: false,
                      style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface),
                      decoration: _decoration('Email address'),
                    ),
                    SizedBox(height: 14),
                    TextField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface),
                      decoration: _decoration('Password').copyWith(
                        suffixIcon: IconButton(
                          onPressed: () => setState(
                            () => _obscurePassword = !_obscurePassword,
                          ),
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                    if (_registering) ...[
                      SizedBox(height: 14),
                      DropdownButtonFormField<String>(
                        initialValue: _language,
                        dropdownColor: Theme.of(context).colorScheme.surface,
                        style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurface),
                        decoration: _decoration('Preferred language'),
                        items: const [
                          DropdownMenuItem(value: 'en', child: Text('English')),
                          DropdownMenuItem(value: 'hi', child: Text('Hindi')),
                          DropdownMenuItem(value: 'kn', child: Text('Kannada')),
                        ],
                        onChanged: (value) async {
                          if (value == null) return;
                          setState(() => _language = value);
                          await LocaleController.setLanguageCode(value);
                        },
                      ),
                    ],
                    if (_error != null) ...[
                      SizedBox(height: 14),
                      Text(
                        _error!,
                        style: TextStyle(color: Colors.redAccent),
                      ),
                    ],
                    SizedBox(height: 20),
                    SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        onPressed: _loading ? null : _submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              Theme.of(context).colorScheme.primary,
                          foregroundColor:
                              Theme.of(context).scaffoldBackgroundColor,
                        ),
                        child: _loading
                            ? SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color:
                                      Theme.of(context).scaffoldBackgroundColor,
                                ),
                              )
                            : Text(
                                _registering ? 'Create account' : 'Sign in',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                    if (!_isAdmin) ...[
                      SizedBox(height: 12),
                      TextButton(
                        onPressed: _loading
                            ? null
                            : () => setState(() {
                                  _registering = !_registering;
                                  _error = null;
                                }),
                        child: Text(
                          _registering
                              ? 'Already registered? Sign in'
                              : 'New to Pharos? Create an account',
                          style: TextStyle(
                              color: Theme.of(context).colorScheme.primary),
                        ),
                      ),
                    ],
                    if (_isAdmin)
                      Padding(
                        padding: EdgeInsets.only(top: 12),
                        child: Text(
                          'Administrator access is granted by the server. '
                          'User registration cannot create an admin account.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                            fontSize: 11,
                            height: 1.4,
                          ),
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
}

class SessionVerificationScreen extends StatefulWidget {
  const SessionVerificationScreen({super.key, this.invalidRole = false});

  final bool invalidRole;

  @override
  State<SessionVerificationScreen> createState() =>
      _SessionVerificationScreenState();
}

class _SessionVerificationScreenState extends State<SessionVerificationScreen> {
  bool _checking = false;
  String? _message;

  Future<void> _retry() async {
    setState(() {
      _checking = true;
      _message = null;
    });

    try {
      final profile = await AuthService.getProfile(refresh: true);
      if (profile['role'] != 'driver' && profile['role'] != 'admin') {
        throw Exception('The account role could not be verified.');
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _message = e.toString().replaceFirst('Exception: ', '');
        });
      }
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(28),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.verified_user_outlined,
                  size: 52,
                  color: Theme.of(context).colorScheme.primary,
                ),
                SizedBox(height: 18),
                Text(
                  widget.invalidRole
                      ? 'Account role not recognized'
                      : 'Verifying your session',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  'Pharos needs to verify your account with the backend '
                  'before opening a portal.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      height: 1.5),
                ),
                if (_message != null) ...[
                  SizedBox(height: 14),
                  Text(
                    _message!,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.orangeAccent),
                  ),
                ],
                SizedBox(height: 22),
                if (!widget.invalidRole)
                  ElevatedButton.icon(
                    onPressed: _checking ? null : _retry,
                    icon: _checking
                        ? SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Icon(Icons.refresh),
                    label: Text('Retry verification'),
                  ),
                TextButton(
                  onPressed: _checking
                      ? null
                      : () async {
                          await AuthService.logout();
                        },
                  child: Text(
                    'Log out',
                    style:
                        TextStyle(color: Theme.of(context).colorScheme.primary),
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
