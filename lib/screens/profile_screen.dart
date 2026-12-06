import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../theme/hotel_theme.dart';
import '../widgets/hotel_ui.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    required this.onNotifications,
    required this.themeMode,
    required this.onThemeModeChanged,
    this.user,
    this.canInviteManagers = false,
    super.key,
  });

  final VoidCallback onNotifications;
  final ThemeMode themeMode;
  final Future<void> Function(ThemeMode) onThemeModeChanged;
  final User? user;
  final bool canInviteManagers;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isGrantingSuperAdmin = false;

  @override
  Widget build(BuildContext context) {
    final colors = HotelThemeColors.of(context);
    final displayName = _displayNameFor(widget.user);
    final initials = displayName
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      children: [
        const ScreenHeading(
          title: 'Manager profile',
          subtitle: 'Your account and preferences',
        ),
        const SizedBox(height: 18),
        if (widget.canInviteManagers) ...[
          Text(
            'TEAM',
            style: TextStyle(
              color: colors.secondaryText,
              fontSize: 10,
              letterSpacing: 1.4,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          _ProfileAction(
            icon: Icons.person_add_alt_1_rounded,
            title: 'Invite manager',
            subtitle: 'Send a secure sign-in invitation by email',
            color: colors.accent,
            onTap: _inviteManager,
          ),
          _ProfileAction(
            icon: _isGrantingSuperAdmin
                ? Icons.hourglass_top_rounded
                : Icons.admin_panel_settings_outlined,
            title: 'Grant Super Admin Access',
            subtitle: _isGrantingSuperAdmin
                ? 'Updating and verifying the existing account'
                : 'Grant access to the configured existing user',
            color: colors.accent,
            onTap: _isGrantingSuperAdmin ? null : _grantSuperAdminAccess,
          ),
          const SizedBox(height: 12),
        ],
        HotelCard(
          child: Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: colors.accent.withValues(alpha: .18),
                child: Text(
                  initials,
                  style: TextStyle(
                    color: colors.accent,
                    fontWeight: FontWeight.w800,
                    fontSize: 17,
                  ),
                ),
              ),
              SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayName,
                      style: TextStyle(
                        color: colors.heading,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      widget.user?.email ?? 'Signed-in account',
                      style: TextStyle(
                        color: colors.secondaryText,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.edit_outlined, color: colors.secondaryText, size: 18),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'PREFERENCES',
          style: TextStyle(
            color: colors.secondaryText,
            fontSize: 10,
            letterSpacing: 1.4,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        _ProfileAction(
          icon: Icons.notifications_none_rounded,
          title: 'Notifications',
          subtitle: 'Recent hotel activity',
          color: colors.warning,
          onTap: widget.onNotifications,
        ),
        _ProfileAction(
          icon: Icons.tune_rounded,
          title: 'Settings',
          subtitle: 'App preferences and support',
          color: colors.info,
          onTap: () => _showInfo(
            context,
            'Settings',
            'Your hotel manager preferences are up to date.',
          ),
        ),
        _ProfileAction(
          icon: Icons.help_outline_rounded,
          title: 'Help and support',
          subtitle: 'Get assistance with your property',
          color: colors.accent,
          onTap: () => _showInfo(
            context,
            'Help and support',
            'Contact your property administrator for assistance.',
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'APPEARANCE',
          style: TextStyle(
            color: colors.secondaryText,
            fontSize: 10,
            letterSpacing: 1.4,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        HotelCard(
          padding: const EdgeInsets.all(8),
          child: Column(
            children: [
              _ThemeOption(
                title: 'Light Mode',
                subtitle: 'Use the light appearance',
                icon: Icons.light_mode_outlined,
                selected: widget.themeMode == ThemeMode.light,
                onTap: () => _changeTheme(ThemeMode.light),
              ),
              _ThemeOption(
                title: 'Dark Mode',
                subtitle: 'Use the dark appearance',
                icon: Icons.dark_mode_outlined,
                selected: widget.themeMode == ThemeMode.dark,
                onTap: () => _changeTheme(ThemeMode.dark),
              ),
              _ThemeOption(
                title: 'System Default',
                subtitle: 'Follow this device setting',
                icon: Icons.settings_brightness_outlined,
                selected: widget.themeMode == ThemeMode.system,
                onTap: () => _changeTheme(ThemeMode.system),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Center(
          child: Text(
            'THE GRAND CREST  ·  MANAGER APP',
            style: TextStyle(
              color: colors.secondaryText,
              fontSize: 9,
              letterSpacing: 1.2,
            ),
          ),
        ),
      ],
    );
  }

  String _displayNameFor(User? user) {
    if (user == null) return 'Manager';

    final metadata = user.userMetadata ?? const <String, dynamic>{};
    for (final key in ['full_name', 'name', 'display_name']) {
      final value = metadata[key];
      if (value is String && value.trim().isNotEmpty) {
        return value.trim();
      }
    }

    final email = user.email;
    if (email == null || email.isEmpty) return 'Manager';
    final localPart = email.split('@').first;
    final words = localPart
        .replaceAll(RegExp(r'[._+-]+'), ' ')
        .trim()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty);
    final name = words
        .map(
          (word) =>
              '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}',
        )
        .join(' ');
    return name.isEmpty ? 'Manager' : name;
  }

  Future<void> _grantSuperAdminAccess() async {
    if (_isGrantingSuperAdmin) return;

    setState(() => _isGrantingSuperAdmin = true);
    try {
      final response = await Supabase.instance.client.functions.invoke(
        'grant-super-admin',
      );
      if (!mounted) return;

      final verified =
          response.status == 200 && _isVerifiedGrantResponse(response.data);
      await _showGrantResult(
        verifiedSuccess: verified,
        response: 'HTTP ${response.status}\n${response.data}',
      );
    } on FunctionException catch (error) {
      if (!mounted) return;
      final message = switch (error.status) {
        401 => 'Your session is missing or expired. Sign in again.',
        403 => 'Only an existing Super Admin can perform this action.',
        _ => 'The grant request failed with HTTP ${error.status}.',
      };
      final body = error.details ?? error.reasonPhrase ?? error.toString();
      await _showGrantResult(
        verifiedSuccess: false,
        response: '$message\nResponse: $body',
      );
    } on Exception catch (error) {
      if (!mounted) return;
      await _showGrantResult(
        verifiedSuccess: false,
        response: 'Could not call the grant function.\n$error',
      );
    } finally {
      if (mounted) {
        setState(() => _isGrantingSuperAdmin = false);
      }
    }
  }

  bool _isVerifiedGrantResponse(Object? data) {
    if (data is! Map) return false;
    return data['message'] == 'Super Admin role granted successfully.' &&
        data['userId'] == '4975aab8-476a-4ff5-ae04-8120676b4879' &&
        data['role'] == 'super_admin';
  }

  Future<void> _showGrantResult({
    required bool verifiedSuccess,
    required String response,
  }) {
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          verifiedSuccess
              ? 'Super Admin access granted'
              : 'Could not grant Super Admin access',
        ),
        content: SingleChildScrollView(child: SelectableText(response)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _inviteManager() async {
    final formKey = GlobalKey<FormState>();
    final emailController = TextEditingController();
    try {
      final email = await showDialog<String>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Invite manager'),
          content: Form(
            key: formKey,
            child: TextFormField(
              controller: emailController,
              autofocus: true,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(labelText: 'Manager email'),
              validator: (value) {
                final address = value?.trim() ?? '';
                if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(address)) {
                  return 'Enter a valid email address.';
                }
                return null;
              },
              onFieldSubmitted: (_) {
                if (formKey.currentState?.validate() ?? false) {
                  Navigator.of(dialogContext).pop(emailController.text.trim());
                }
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (formKey.currentState?.validate() ?? false) {
                  Navigator.of(dialogContext).pop(emailController.text.trim());
                }
              },
              child: const Text('Send invitation'),
            ),
          ],
        ),
      );

      if (email == null || !mounted) return;
      await Supabase.instance.client.functions.invoke(
        'invite-manager',
        body: {'managerEmail': email},
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Invitation sent to $email.')));
    } on Exception catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not send invitation: $error')),
      );
    } finally {
      emailController.dispose();
    }
  }

  Future<void> _changeTheme(ThemeMode mode) async {
    try {
      await widget.onThemeModeChanged(mode);
    } on Exception {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not save your appearance preference.'),
        ),
      );
    }
  }

  void _showInfo(BuildContext context, String title, String message) {
    final colors = HotelThemeColors.of(context);
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: colors.surface,
        title: Text(title, style: TextStyle(color: colors.heading)),
        content: Text(message, style: TextStyle(color: colors.secondaryText)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Done', style: TextStyle(color: colors.accent)),
          ),
        ],
      ),
    );
  }
}

class _ProfileAction extends StatelessWidget {
  const _ProfileAction({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = HotelThemeColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: HotelCard(
        onTap: onTap,
        child: Row(
          children: [
            AccentIcon(icon: icon, color: color, size: 38),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: colors.heading,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: TextStyle(color: colors.secondaryText, fontSize: 11),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: colors.secondaryText),
          ],
        ),
      ),
    );
  }
}

class _ThemeOption extends StatelessWidget {
  const _ThemeOption({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = HotelThemeColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Material(
        color: selected
            ? colors.accent.withValues(alpha: .1)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: selected ? colors.accent : Colors.transparent,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  color: selected ? colors.accent : colors.secondaryText,
                  size: 21,
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          color: colors.heading,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        style: TextStyle(
                          color: colors.secondaryText,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  selected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: selected ? colors.accent : colors.secondaryText,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
