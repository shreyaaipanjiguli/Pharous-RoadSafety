import 'package:flutter/material.dart';

import '../services/admin_api_service.dart';
import '../services/auth_service.dart';

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  final TextEditingController _searchController = TextEditingController();

  List<Map<String, dynamic>> _users = [];
  bool _loading = true;
  String? _error;
  String _roleFilter = 'all';
  String _statusFilter = 'all';

  Color get _background => Theme.of(context).scaffoldBackgroundColor;
  Color get _surface => Theme.of(context).colorScheme.surface;
  Color get _cyan => Theme.of(context).colorScheme.primary;
  Color get _muted => Theme.of(context).colorScheme.onSurfaceVariant;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadUsers() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final users = await AdminApiService.getUsers(
        search: _searchController.text,
        role: _roleFilter == 'all' ? null : _roleFilter,
        isBlocked: _statusFilter == 'all' ? null : _statusFilter == 'blocked',
      );

      if (!mounted) return;
      setState(() {
        _users = users;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _loading = false;
      });
    }
  }

  Future<void> _toggleBlock(Map<String, dynamic> user) async {
    final userId = int.tryParse('${user['id']}');
    if (userId == null) {
      _showMessage('Invalid user ID.');
      return;
    }

    final currentAdminId = int.tryParse('${AuthService.cachedProfile?['id']}');
    if (currentAdminId == userId && user['is_blocked'] != true) {
      _showMessage('You cannot block your own admin account.');
      return;
    }

    final currentlyBlocked = user['is_blocked'] == true;
    final action = currentlyBlocked ? 'unblock' : 'block';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _surface,
        title: Text(
          '${currentlyBlocked ? 'Unblock' : 'Block'} this user?',
          style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
        ),
        content: Text(
          'Are you sure you want to $action ${user['name'] ?? 'this account'}?',
          style: TextStyle(color: _muted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: currentlyBlocked ? _cyan : Color(0xFFE46F78),
            ),
            child: Text(currentlyBlocked ? 'Unblock' : 'Block'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await AdminApiService.setUserBlockStatus(
        userId: userId,
        isBlocked: !currentlyBlocked,
      );
      if (!mounted) return;
      _showMessage('User ${currentlyBlocked ? 'unblocked' : 'blocked'}.');
      await _loadUsers();
    } catch (e) {
      if (!mounted) return;
      _showMessage(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> _showCreateAdminDialog() async {
    final created = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const _CreateAdminDialog(),
    );

    if (created == true && mounted) {
      _showMessage('Administrator created successfully.');
      await _loadUsers();
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  String _formatDate(dynamic value) {
    if (value == null) return 'Date unavailable';
    final date = DateTime.tryParse(value.toString())?.toLocal();
    if (date == null) return 'Date unavailable';
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  Widget _filterChip(
    String label,
    String value,
    String selected,
    ValueChanged<String> onSelected,
  ) {
    final active = selected == value;
    return ChoiceChip(
      label: Text(label),
      selected: active,
      onSelected: (_) {
        onSelected(value);
        _loadUsers();
      },
      selectedColor: _cyan.withValues(alpha: 0.2),
      backgroundColor: _surface,
      labelStyle: TextStyle(
        color: active ? _cyan : _muted,
        fontWeight: FontWeight.w600,
      ),
      side: BorderSide(
        color: active ? _cyan : Theme.of(context).colorScheme.outlineVariant,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        foregroundColor: Theme.of(context).colorScheme.onSurface,
        title: Text(
          'User Management',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Create administrator',
            onPressed: _showCreateAdminDialog,
            icon: Icon(Icons.person_add_alt_1),
          ),
          IconButton(
            tooltip: 'Refresh users',
            onPressed: _loadUsers,
            icon: Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Log out',
            onPressed: () async => AuthService.logout(),
            icon: Icon(Icons.logout),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: TextField(
              controller: _searchController,
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
              decoration: InputDecoration(
                hintText: 'Search name or email',
                hintStyle: TextStyle(color: _muted),
                prefixIcon: Icon(Icons.search, color: _cyan),
                suffixIcon: IconButton(
                  onPressed: () {
                    _searchController.clear();
                    _loadUsers();
                  },
                  icon: Icon(Icons.close, color: _muted),
                ),
                filled: true,
                fillColor: _surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
              onSubmitted: (_) => _loadUsers(),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                _filterChip('All roles', 'all', _roleFilter, (v) {
                  setState(() => _roleFilter = v);
                }),
                SizedBox(width: 8),
                _filterChip('Drivers', 'driver', _roleFilter, (v) {
                  setState(() => _roleFilter = v);
                }),
                SizedBox(width: 8),
                _filterChip('Admins', 'admin', _roleFilter, (v) {
                  setState(() => _roleFilter = v);
                }),
              ],
            ),
          ),
          SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                _filterChip('All accounts', 'all', _statusFilter, (v) {
                  setState(() => _statusFilter = v);
                }),
                SizedBox(width: 8),
                _filterChip('Active', 'active', _statusFilter, (v) {
                  setState(() => _statusFilter = v);
                }),
                SizedBox(width: 8),
                _filterChip('Blocked', 'blocked', _statusFilter, (v) {
                  setState(() => _statusFilter = v);
                }),
              ],
            ),
          ),
          SizedBox(height: 8),
          Expanded(
            child: _loading
                ? Center(
                    child: CircularProgressIndicator(color: _cyan),
                  )
                : _error != null
                    ? _StateMessage(
                        icon: Icons.cloud_off,
                        message: _error!,
                        action: _loadUsers,
                      )
                    : _users.isEmpty
                        ? const _StateMessage(
                            icon: Icons.people_outline,
                            message: 'No users found.',
                          )
                        : RefreshIndicator(
                            onRefresh: _loadUsers,
                            color: _cyan,
                            child: ListView.builder(
                              padding: EdgeInsets.fromLTRB(
                                16,
                                8,
                                16,
                                20,
                              ),
                              itemCount: _users.length,
                              itemBuilder: (context, index) {
                                final user = _users[index];
                                return _UserCard(
                                  user: user,
                                  date: _formatDate(user['created_at']),
                                  onAction: () => _toggleBlock(user),
                                );
                              },
                            ),
                          ),
          ),
        ],
      ),
    );
  }
}

class _UserCard extends StatelessWidget {
  const _UserCard({
    required this.user,
    required this.date,
    required this.onAction,
  });

  final Map<String, dynamic> user;
  final String date;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final blocked = user['is_blocked'] == true;
    final role = (user['role'] ?? 'driver').toString();
    final trustScore = user['trust_score'];

    return Card(
      color: Theme.of(context).colorScheme.surface,
      margin: EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: Color(0xFF35D5D0).withValues(alpha: 0.15),
                  child: Text(
                    (user['name'] ?? 'U').toString().isNotEmpty
                        ? (user['name'] ?? 'U')
                            .toString()
                            .substring(0, 1)
                            .toUpperCase()
                        : 'U',
                    style: TextStyle(
                      color: Color(0xFF35D5D0),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user['name']?.toString() ?? 'Unnamed user',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        user['email']?.toString() ?? 'No email',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                _Tag(
                  text: role.toUpperCase(),
                  color:
                      role == 'admin' ? Color(0xFF9B8CFF) : Color(0xFF35D5D0),
                ),
              ],
            ),
            SizedBox(height: 14),
            Wrap(
              spacing: 14,
              runSpacing: 8,
              children: [
                _Detail(
                  icon: Icons.calendar_today_outlined,
                  text: date,
                ),
                _Detail(
                  icon: Icons.language,
                  text:
                      user['preferred_language']?.toString() ?? 'Language n/a',
                ),
                _Detail(
                  icon: Icons.verified_outlined,
                  text: 'Trust: ${trustScore ?? 'N/A'}',
                ),
              ],
            ),
            SizedBox(height: 14),
            Row(
              children: [
                _Tag(
                  text: blocked ? 'BLOCKED' : 'ACTIVE',
                  color: blocked ? Color(0xFFE46F78) : Color(0xFF63D6A3),
                ),
                Spacer(),
                OutlinedButton.icon(
                  onPressed: onAction,
                  icon: Icon(
                    blocked ? Icons.lock_open : Icons.block,
                    size: 16,
                  ),
                  label: Text(blocked ? 'Unblock' : 'Block'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor:
                        blocked ? Color(0xFF63D6A3) : Color(0xFFE46F78),
                    side: BorderSide(
                      color: blocked ? Color(0xFF63D6A3) : Color(0xFFE46F78),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CreateAdminDialog extends StatefulWidget {
  const _CreateAdminDialog();

  @override
  State<_CreateAdminDialog> createState() => _CreateAdminDialogState();
}

class _CreateAdminDialogState extends State<_CreateAdminDialog> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  String _language = 'en';
  String? _error;
  bool _submitting = false;

  Color get _surface => Theme.of(context).colorScheme.surface;
  Color get _cyan => Theme.of(context).colorScheme.primary;
  Color get _muted => Theme.of(context).colorScheme.onSurfaceVariant;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _createAdmin() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (name.isEmpty || !email.contains('@') || password.length < 8) {
      setState(() {
        _error =
            'Enter a name, valid email and password of at least 8 characters.';
      });
      return;
    }

    if (password != _confirmController.text) {
      setState(() => _error = 'Passwords do not match.');
      return;
    }

    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      await AdminApiService.createAdmin(
        name: name,
        email: email,
        password: password,
        preferredLanguage: _language,
      );

      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: _surface,
      title: Text(
        'Create administrator',
        style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
              decoration: InputDecoration(
                labelText: 'Full name',
                labelStyle: TextStyle(color: _muted),
              ),
            ),
            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
              decoration: InputDecoration(
                labelText: 'Email address',
                labelStyle: TextStyle(color: _muted),
              ),
            ),
            TextField(
              controller: _passwordController,
              obscureText: true,
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
              decoration: InputDecoration(
                labelText: 'Password (minimum 8 characters)',
                labelStyle: TextStyle(color: _muted),
              ),
            ),
            TextField(
              controller: _confirmController,
              obscureText: true,
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
              decoration: InputDecoration(
                labelText: 'Confirm password',
                labelStyle: TextStyle(color: _muted),
              ),
            ),
            SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _language,
              dropdownColor: _surface,
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
              decoration: InputDecoration(
                labelText: 'Preferred language',
                labelStyle: TextStyle(color: _muted),
              ),
              items: const [
                DropdownMenuItem(value: 'en', child: Text('English')),
                DropdownMenuItem(value: 'hi', child: Text('Hindi')),
                DropdownMenuItem(value: 'kn', child: Text('Kannada')),
              ],
              onChanged: _submitting
                  ? null
                  : (value) {
                      if (value != null) {
                        setState(() => _language = value);
                      }
                    },
            ),
            if (_error != null) ...[
              SizedBox(height: 12),
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed:
              _submitting ? null : () => Navigator.of(context).pop(false),
          child: Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: _cyan),
          onPressed: _submitting ? null : _createAdmin,
          child: _submitting
              ? SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                )
              : Text('Create admin'),
        ),
      ],
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: Theme.of(context).colorScheme.primary),
        SizedBox(width: 5),
        Text(
          text,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}

class _StateMessage extends StatelessWidget {
  const _StateMessage({
    required this.icon,
    required this.message,
    this.action,
  });

  final IconData icon;
  final String message;
  final VoidCallback? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon,
                size: 42,
                color: Theme.of(context).colorScheme.onSurfaceVariant),
            SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
            if (action != null) ...[
              SizedBox(height: 12),
              OutlinedButton(
                onPressed: action,
                child: Text('Retry'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
