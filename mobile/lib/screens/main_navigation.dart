import 'package:flutter/material.dart';

import '../l10n/generated/app_localizations.dart';

import '../services/auth_service.dart';
import '../services/notification_api_service.dart';
import '../services/route_api_service.dart';
import '../theme/pharos_theme.dart';
import 'home_screen.dart';
import 'route_planner_screen.dart';
import 'live_map_screen.dart';
import 'safe_places_screen.dart';
import 'report_hazard_screen.dart';
import 'community_screen.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;

  
  @override
  void initState() {
    super.initState();
    RouteApiService.requestedTabIndex.addListener(_handleRequestedTab);
  }

  void _handleRequestedTab() {
    final requestedIndex = RouteApiService.requestedTabIndex.value;

    if (requestedIndex != null && mounted) {
      setState(() => _currentIndex = requestedIndex);
      RouteApiService.requestedTabIndex.value = null;
    }
  }

  @override
  void dispose() {
    RouteApiService.requestedTabIndex.removeListener(_handleRequestedTab);
    super.dispose();
  }final List<Widget> _driverScreens = const [
    HomeScreen(),
    RoutePlannerScreen(),
    LiveMapScreen(),
    SafePlacesScreen(),
    ReportHazardScreen(),
    CommunityScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _driverScreens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        height: 72,
        backgroundColor: Theme.of(context).colorScheme.surface,
        indicatorColor:
            Theme.of(context).colorScheme.secondary.withValues(alpha: 0.16),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.alt_route_rounded),
            label: 'Route',
          ),
          NavigationDestination(
            icon: Icon(Icons.map_outlined),
            selectedIcon: Icon(Icons.map_rounded),
            label: 'Map',
          ),
          NavigationDestination(
            icon: Icon(Icons.local_hospital_outlined),
            selectedIcon: Icon(Icons.local_hospital_rounded),
            label: 'Safe',
          ),
          NavigationDestination(
            icon: Icon(Icons.warning_amber_rounded),
            selectedIcon: Icon(Icons.warning_rounded),
            label: 'Report',
          ),
          NavigationDestination(
            icon: Icon(Icons.groups_outlined),
            selectedIcon: Icon(Icons.groups_rounded),
            label: 'Community',
          ),
        ],
      ),
    );
  }
}

class PharosAppBar extends StatefulWidget implements PreferredSizeWidget {
  const PharosAppBar({super.key});

  @override
  Size get preferredSize => Size.fromHeight(60);

  @override
  State<PharosAppBar> createState() => _PharosAppBarState();
}

class _PharosAppBarState extends State<PharosAppBar> {
  void _showAuthDialog() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => const _AuthDialog(),
    );
  }

  void _showProfileDialog() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Theme.of(context).colorScheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            'Pharos Profile',
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
          ),
          content: Text(
            'You are logged in to your Pharos account.',
            style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(
                'Cancel',
                style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
              ),
              onPressed: () async {
                try {
                  await AuthService.logout();

                  if (!mounted || !dialogContext.mounted) return;

                  Navigator.pop(dialogContext);

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('You have been logged out.'),
                    ),
                  );
                } catch (e) {
                  if (!dialogContext.mounted) return;

                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    SnackBar(content: Text('Logout failed: $e')),
                  );
                }
              },
              child: Text(
                'Logout',
                style:
                    TextStyle(color: Theme.of(context).colorScheme.onSurface),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showNotificationsModal() {
    final l10n = AppLocalizations.of(context);
    if (!AuthService.isLoggedIn) {
      showModalBottomSheet<void>(
        context: context,
        backgroundColor: Theme.of(context).colorScheme.surface,
        builder: (sheetContext) => Padding(
          padding: EdgeInsets.all(24),
          child: ValueListenableBuilder<bool>(
            valueListenable: AuthService.authState,
            builder: (context, loggedIn, child) {
              if (loggedIn) {
                return SizedBox(
                  height: 120,
                  child: Center(
                    child: Text(
                      'Please reopen notifications.',
                      style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface),
                    ),
                  ),
                );
              }

              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.notifications_off_outlined,
                    size: 48,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Login to access your notifications.',
                    style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface),
                  ),
                  SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pop(sheetContext);
                      _showAuthDialog();
                    },
                    child: Text('Login Now'),
                  ),
                ],
              );
            },
          ),
        ),
      );
      return;
    }

    Future<Map<String, dynamic>> notificationsFuture =
        NotificationApiService.getNotifications();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            Future<void> refreshNotifications() async {
              setModalState(() {
                notificationsFuture = NotificationApiService.getNotifications();
              });
            }

            return SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, 16, 20, 20),
                child: SizedBox(
                  height: MediaQuery.of(context).size.height * 0.65,
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              l10n.notifications,
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.onSurface,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: Icon(
                              Icons.refresh,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            onPressed: refreshNotifications,
                          ),
                          IconButton(
                            icon: Icon(
                              Icons.close,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            ),
                            onPressed: () => Navigator.pop(sheetContext),
                          ),
                        ],
                      ),
                      Divider(
                          color: Theme.of(context).colorScheme.outlineVariant),
                      Expanded(
                        child: FutureBuilder<Map<String, dynamic>>(
                          future: notificationsFuture,
                          builder: (context, snapshot) {
                            if (snapshot.connectionState ==
                                ConnectionState.waiting) {
                              return Center(
                                child: CircularProgressIndicator(
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                              );
                            }

                            if (snapshot.hasError) {
                              return Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.error_outline,
                                      color: Colors.redAccent,
                                      size: 40,
                                    ),
                                    SizedBox(height: 12),
                                    Text(
                                      l10n.notificationLoadError,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onSurfaceVariant,
                                      ),
                                    ),
                                    SizedBox(height: 12),
                                    TextButton(
                                      onPressed: refreshNotifications,
                                      child: Text('Retry'),
                                    ),
                                  ],
                                ),
                              );
                            }

                            final data = snapshot.data!;
                            final items =
                                data['notifications'] as List<dynamic>? ?? [];
                            final unreadCount =
                                data['unread_count'] as int? ?? 0;

                            return Column(
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      '$unreadCount unread',
                                      style: TextStyle(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .primary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Spacer(),
                                    if (unreadCount > 0)
                                      TextButton(
                                        onPressed: () async {
                                          try {
                                            await NotificationApiService
                                                .markAllAsRead();
                                            await refreshNotifications();
                                          } catch (e) {
                                            if (!sheetContext.mounted) return;
                                            ScaffoldMessenger.of(sheetContext)
                                                .showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  l10n.notificationUpdateError,
                                                ),
                                              ),
                                            );
                                          }
                                        },
                                        child: Text('Mark all as read'),
                                      ),
                                  ],
                                ),
                                SizedBox(height: 8),
                                Expanded(
                                  child: items.isEmpty
                                      ? Center(
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                Icons.notifications_none,
                                                size: 52,
                                                color: Theme.of(context)
                                                    .colorScheme
                                                    .onSurfaceVariant,
                                              ),
                                              SizedBox(height: 12),
                                              Text(
                                                l10n.notificationEmpty,
                                                style: TextStyle(
                                                  color: Theme.of(context)
                                                      .colorScheme
                                                      .onSurface,
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              SizedBox(height: 6),
                                              Text(
                                                l10n.notificationSafetyAlerts,
                                                style: TextStyle(
                                                  color: Theme.of(context)
                                                      .colorScheme
                                                      .onSurfaceVariant,
                                                ),
                                              ),
                                            ],
                                          ),
                                        )
                                      : ListView.separated(
                                          itemCount: items.length,
                                          separatorBuilder: (context, index) =>
                                              Divider(
                                            color: Theme.of(context)
                                                .colorScheme
                                                .outlineVariant,
                                            height: 1,
                                          ),
                                          itemBuilder: (context, index) {
                                            final item =
                                                Map<String, dynamic>.from(
                                              items[index] as Map,
                                            );
                                            final isRead =
                                                item['is_read'] == true;
                                            final id = item['id'] as int;
                                            final createdAt = DateTime.tryParse(
                                              item['created_at']?.toString() ??
                                                  '',
                                            )?.toLocal();

                                            return ListTile(
                                              contentPadding:
                                                  EdgeInsets.symmetric(
                                                horizontal: 4,
                                                vertical: 6,
                                              ),
                                              leading: Icon(
                                                item['type'] == 'hazard'
                                                    ? Icons
                                                        .warning_amber_rounded
                                                    : item['type'] ==
                                                            'risk_escalation'
                                                        ? Icons.trending_up
                                                        : Icons.notifications,
                                                color: isRead
                                                    ? Theme.of(context)
                                                        .colorScheme
                                                        .onSurfaceVariant
                                                    : Theme.of(context)
                                                        .colorScheme
                                                        .primary,
                                              ),
                                              title: Text(
                                                item['title']?.toString() ?? '',
                                                style: TextStyle(
                                                  color: Theme.of(context)
                                                      .colorScheme
                                                      .onSurface,
                                                  fontWeight: isRead
                                                      ? FontWeight.normal
                                                      : FontWeight.bold,
                                                ),
                                              ),
                                              subtitle: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  SizedBox(height: 4),
                                                  Text(
                                                    item['body']?.toString() ??
                                                        '',
                                                    style: TextStyle(
                                                      color: Theme.of(context)
                                                          .colorScheme
                                                          .onSurfaceVariant,
                                                    ),
                                                  ),
                                                  if (createdAt != null) ...[
                                                    SizedBox(height: 5),
                                                    Text(
                                                      createdAt
                                                          .toString()
                                                          .substring(0, 16),
                                                      style: TextStyle(
                                                        color: Theme.of(context)
                                                            .colorScheme
                                                            .onSurfaceVariant,
                                                        fontSize: 11,
                                                      ),
                                                    ),
                                                  ],
                                                ],
                                              ),
                                              trailing: isRead
                                                  ? Icon(
                                                      Icons.done,
                                                      color: Theme.of(context)
                                                          .colorScheme
                                                          .onSurfaceVariant,
                                                    )
                                                  : IconButton(
                                                      tooltip: 'Mark as read',
                                                      icon: Icon(
                                                        Icons
                                                            .mark_email_read_outlined,
                                                        color: Theme.of(context)
                                                            .colorScheme
                                                            .primary,
                                                      ),
                                                      onPressed: () async {
                                                        try {
                                                          await NotificationApiService
                                                              .markAsRead(id);
                                                          await refreshNotifications();
                                                        } catch (e) {
                                                          if (!sheetContext
                                                              .mounted) {
                                                            return;
                                                          }
                                                          ScaffoldMessenger.of(
                                                            sheetContext,
                                                          ).showSnackBar(
                                                            SnackBar(
                                                              content: Text(
                                                                l10n.notificationUpdateError,
                                                              ),
                                                            ),
                                                          );
                                                        }
                                                      },
                                                    ),
                                            );
                                          },
                                        ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return AppBar(
      backgroundColor: theme.scaffoldBackgroundColor,
      foregroundColor: colors.onSurface,
      elevation: 0,
      title: Row(
        children: [
          Container(
            padding: EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: colors.secondary.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(Icons.shield, color: colors.secondary, size: 20),
          ),
          SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context).appName,
                style: TextStyle(
                  color: colors.onSurface,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Safer Roads, Brighter Tomorrows.',
                style: TextStyle(color: colors.onSurfaceVariant, fontSize: 10),
              ),
            ],
          ),
        ],
      ),
      actions: [
        IconButton(
          tooltip: isDark ? 'Switch to light mode' : 'Switch to dark mode',
          onPressed: PharosTheme.toggleMode,
          icon: Icon(
            isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            color: colors.onSurfaceVariant,
          ),
        ),
        IconButton(
          tooltip: 'Notifications',
          icon: Icon(Icons.notifications_outlined, color: colors.onSurface),
          onPressed: _showNotificationsModal,
        ),
        Padding(
          padding: EdgeInsets.only(right: 12),
          child: ValueListenableBuilder<bool>(
            valueListenable: AuthService.authState,
            builder: (context, loggedIn, child) {
              return GestureDetector(
                onTap: loggedIn ? _showProfileDialog : _showAuthDialog,
                child: CircleAvatar(
                  radius: 16,
                  backgroundColor: colors.secondary.withValues(alpha: 0.16),
                  child: Icon(
                    loggedIn ? Icons.person : Icons.person_outline,
                    color: colors.secondary,
                    size: 20,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _AuthDialog extends StatefulWidget {
  const _AuthDialog();

  @override
  State<_AuthDialog> createState() => _AuthDialogState();
}

class _AuthDialogState extends State<_AuthDialog> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isRegistering = false;
  bool _isLoading = false;
  bool _obscurePassword = true;

  String _preferredLanguage = 'en';
  String? _errorMessage;
  String? _successMessage;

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

    if (_isRegistering && name.isEmpty) {
      setState(() => _errorMessage = 'Please enter your name.');
      return;
    }

    if (email.isEmpty || !email.contains('@')) {
      setState(() => _errorMessage = 'Please enter a valid email address.');
      return;
    }

    if (password.length < 8) {
      setState(
          () => _errorMessage = 'Password must contain at least 8 characters.');
      return;
    }

    if (password.length > 72) {
      setState(() => _errorMessage = 'Password is too long.');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _successMessage = null;
    });

    try {
      if (_isRegistering) {
        await AuthService.register(
          name: name,
          email: email,
          password: password,
          preferredLanguage: _preferredLanguage,
        );

        if (!mounted) return;

        setState(() {
          _isRegistering = false;
          _passwordController.clear();
          _successMessage =
              'Registration successful! Please log in with your account.';
        });
      } else {
        await AuthService.login(
          email: email,
          password: password,
        );

        if (!mounted) return;

        Navigator.of(context).pop();
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle:
          TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
      filled: true,
      fillColor: Theme.of(context).scaffoldBackgroundColor,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide.none,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      title: Row(
        children: [
          Icon(Icons.lock_outline,
              color: Theme.of(context).colorScheme.primary),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              _isRegistering ? 'Create Account' : 'Sign In to Pharos',
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: 380,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _isRegistering
                    ? 'Create your Pharos account.'
                    : 'Sign in to access your Pharos account.',
                style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 13),
              ),
              SizedBox(height: 16),
              if (_isRegistering) ...[
                TextField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  decoration: _inputDecoration('Full Name'),
                ),
                SizedBox(height: 12),
              ],
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: _inputDecoration('Email Address'),
              ),
              SizedBox(height: 12),
              TextField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                decoration: _inputDecoration('Password').copyWith(
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                  ),
                ),
              ),
              if (_isRegistering) ...[
                SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _preferredLanguage,
                  dropdownColor: Theme.of(context).colorScheme.surface,
                  decoration: _inputDecoration('Preferred Language'),
                  style:
                      TextStyle(color: Theme.of(context).colorScheme.onSurface),
                  items: const [
                    DropdownMenuItem(
                      value: 'en',
                      child: Text('English'),
                    ),
                    DropdownMenuItem(
                      value: 'hi',
                      child: Text('Hindi'),
                    ),
                    DropdownMenuItem(
                      value: 'kn',
                      child: Text('Kannada'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _preferredLanguage = value);
                    }
                  },
                ),
              ],
              if (_errorMessage != null) ...[
                SizedBox(height: 12),
                Text(
                  _errorMessage!,
                  style: TextStyle(
                    color: Colors.redAccent,
                    fontSize: 12,
                  ),
                ),
              ],
              if (_successMessage != null) ...[
                SizedBox(height: 12),
                Text(
                  _successMessage!,
                  style: TextStyle(
                    color: Colors.greenAccent,
                    fontSize: 12,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isLoading
              ? null
              : () {
                  setState(() {
                    _isRegistering = !_isRegistering;
                    _errorMessage = null;
                    _successMessage = null;
                    _passwordController.clear();
                  });
                },
          child: Text(
            _isRegistering ? 'Already have an account? Login' : 'Register',
            style: TextStyle(color: Theme.of(context).colorScheme.primary),
          ),
        ),
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.pop(context),
          child: Text(
            'Cancel',
            style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant),
          ),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.primary,
          ),
          onPressed: _isLoading ? null : _submit,
          child: _isLoading
              ? SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                )
              : Text(
                  _isRegistering ? 'Register' : 'Login',
                  style:
                      TextStyle(color: Theme.of(context).colorScheme.onSurface),
                ),
        ),
      ],
    );
  }
}


