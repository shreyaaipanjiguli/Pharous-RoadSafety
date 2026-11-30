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

  static const Color _background = Color(0xFF071321);
  static const Color _surface = Color(0xFF102235);
  static const Color _cyan = Color(0xFF35D5D0);
  static const Color _muted = Color(0xFF9BB0C3);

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
          style: const TextStyle(color: Colors.white),
        ),
        content: Text(
          'Are you sure you want to $action ${user['name'] ?? 'this account'}?',
          style: const TextStyle(color: _muted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor:
                  currentlyBlocked ? _cyan : const Color(0xFFE46F78),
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
        color: active ? _cyan : Colors.white12,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        foregroundColor: Colors.white,
        title: const Text(
          'User Management',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Create administrator',
            onPressed: _showCreateAdminDialog,
            icon: const Icon(Icons.person_add_alt_1),
          ),
          IconButton(
            tooltip: 'Refresh users',
            onPressed: _loadUsers,
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Log out',
            onPressed: () async => AuthService.logout(),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: TextField(
              controller: _searchController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Search name or email',
                hintStyle: const TextStyle(color: _muted),
                prefixIcon: const Icon(Icons.search, color: _cyan),
                suffixIcon: IconButton(
                  onPressed: () {
                    _searchController.clear();
                    _loadUsers();
                  },
                  icon: const Icon(Icons.close, color: _muted),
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
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                _filterChip('All roles', 'all', _roleFilter, (v) {
                  setState(() => _roleFilter = v);
                }),
                const SizedBox(width: 8),
                _filterChip('Drivers', 'driver', _roleFilter, (v) {
                  setState(() => _roleFilter = v);
                }),
                const SizedBox(width: 8),
                _filterChip('Admins', 'admin', _roleFilter, (v) {
                  setState(() => _roleFilter = v);
                }),
              ],
            ),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                _filterChip('All accounts', 'all', _statusFilter, (v) {
                  setState(() => _statusFilter = v);
                }),
                const SizedBox(width: 8),
                _filterChip('Active', 'active', _statusFilter, (v) {
                  setState(() => _statusFilter = v);
                }),
                const SizedBox(width: 8),
                _filterChip('Blocked', 'blocked', _statusFilter, (v) {
                  setState(() => _statusFilter = v);
                }),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _loading
                ? const Center(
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
                              padding: const EdgeInsets.fromLTRB(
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
      color: const Color(0xFF102235),
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Colors.white10),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor:
                      const Color(0xFF35D5D0).withValues(alpha: 0.15),
                  child: Text(
                    (user['name'] ?? 'U').toString().isNotEmpty
                        ? (user['name'] ?? 'U')
                            .toString()
                            .substring(0, 1)
                            .toUpperCase()
                        : 'U',
                    style: const TextStyle(
                      color: Color(0xFF35D5D0),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user['name']?.toString() ?? 'Unnamed user',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        user['email']?.toString() ?? 'No email',
                        style: const TextStyle(
                          color: Color(0xFF9BB0C3),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                _Tag(
                  text: role.toUpperCase(),
                  color: role == 'admin'
                      ? const Color(0xFF9B8CFF)
                      : const Color(0xFF35D5D0),
                ),
              ],
            ),
            const SizedBox(height: 14),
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
            const SizedBox(height: 14),
            Row(
              children: [
                _Tag(
                  text: blocked ? 'BLOCKED' : 'ACTIVE',
                  color: blocked
                      ? const Color(0xFFE46F78)
                      : const Color(0xFF63D6A3),
                ),
                const Spacer(),
                OutlinedButton.icon(
                  onPressed: onAction,
                  icon: Icon(
                    blocked ? Icons.lock_open : Icons.block,
                    size: 16,
                  ),
                  label: Text(blocked ? 'Unblock' : 'Block'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: blocked
                        ? const Color(0xFF63D6A3)
                        : const Color(0xFFE46F78),
                    side: BorderSide(
                      color: blocked
                          ? const Color(0xFF63D6A3)
                          : const Color(0xFFE46F78),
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
  const _CreateAdminDialog({super.key});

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

  static const Color _surface = Color(0xFF102235);
  static const Color _cyan = Color(0xFF35D5D0);
  static const Color _muted = Color(0xFF9BB0C3);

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
      title: const Text(
        'Create administrator',
        style: TextStyle(color: Colors.white),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'Full name',
                labelStyle: TextStyle(color: _muted),
              ),
            ),
            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'Email address',
                labelStyle: TextStyle(color: _muted),
              ),
            ),
            TextField(
              controller: _passwordController,
              obscureText: true,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'Password (minimum 8 characters)',
                labelStyle: TextStyle(color: _muted),
              ),
            ),
            TextField(
              controller: _confirmController,
              obscureText: true,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'Confirm password',
                labelStyle: TextStyle(color: _muted),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _language,
              dropdownColor: _surface,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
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
              const SizedBox(height: 12),
              Text(
                _error!,
                style: const TextStyle(color: Color(0xFFE46F78)),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed:
              _submitting ? null : () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: _cyan),
          onPressed: _submitting ? null : _createAdmin,
          child: _submitting
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text('Create admin'),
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
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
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
        Icon(icon, size: 13, color: const Color(0xFF35D5D0)),
        const SizedBox(width: 5),
        Text(
          text,
          style: const TextStyle(
            color: Color(0xFF9BB0C3),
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
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 42, color: const Color(0xFF9BB0C3)),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF9BB0C3)),
            ),
            if (action != null) ...[
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: action,
                child: const Text('Retry'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
