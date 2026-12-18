import 'package:flutter/material.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'favorites_screen.dart';
import 'login_screen.dart';
import 'orders_screen.dart';
import 'rewards_screen.dart';
import 'admin_menu_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _push(BuildContext context, Widget page) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => page));

  Future<void> _editName(BuildContext context) async {
    final newName = await showDialog<String>(
      context: context,
      builder: (_) => _EditNameDialog(initialName: AppState.instance.userName),
    );
    if (newName != null && newName.trim().isNotEmpty) {
      AppState.instance.updateName(newName);
    }
  }

  Future<void> _logout(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Logout')),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      AppState.instance.logout();
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (r) => false,
      );
    }
  }

  void _info(BuildContext context, String title, String body) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('OK'))
        ],
      ),
    );
  }

  Widget _tile(IconData icon, String title, VoidCallback onTap,
      {Widget? trailing}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: AppCard(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        child: ListTile(
          onTap: onTap,
          leading: Icon(icon, color: AppColors.coffee),
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
          trailing: trailing ?? const Icon(Icons.chevron_right),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final name = state.userName.isEmpty ? 'Guest' : state.userName;
        return Scaffold(
          appBar: AppBar(title: const Text('Profile')),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              Center(
                child: CircleAvatar(
                  radius: 44,
                  backgroundColor: AppColors.caramel,
                  child: Text(name[0].toUpperCase(),
                      style: const TextStyle(
                          fontSize: 36,
                          color: Colors.white,
                          fontWeight: FontWeight.w800)),
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: Text(name,
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.w800)),
              ),
              if (state.userEmail.isNotEmpty)
                Center(
                  child: Text(state.userEmail,
                      style: const TextStyle(color: Colors.black54)),
                ),
              const SizedBox(height: 8),
              Center(child: Chip(avatar: Icon(state.isAdmin ? Icons.admin_panel_settings : Icons.shopping_bag_outlined, size: 16), label: Text(state.isAdmin ? 'Administrator' : 'Customer'))),
              const SizedBox(height: 12),
              if (state.isAdmin) _tile(Icons.inventory_2_outlined, 'Manage menu', () => _push(context, const AdminMenuScreen())),
              const SizedBox(height: 8),
              _tile(Icons.edit, 'Edit profile', () => _editName(context)),
              _tile(Icons.receipt_long, 'My orders',
                  () => _push(context, const OrdersScreen())),
              if (!state.isAdmin) _tile(Icons.favorite, 'My favorite drinks',
                  () => _push(context, const FavoritesScreen())),
              if (!state.isAdmin) _tile(Icons.card_giftcard, 'My rewards (${state.points} pts)',
                  () => _push(context, const RewardsScreen())),
              _tile(
                  Icons.location_on,
                  'Saved addresses',
                  () => _info(context, 'Saved addresses',
                      '🏠 Home\n🎓 University\n\nYou can pick these at checkout.')),
              _tile(
                Icons.notifications,
                'Notifications',
                () => state.setNotifications(!state.notificationsOn),
                trailing: Switch(
                  value: state.notificationsOn,
                  activeThumbColor: AppColors.coffee,
                  onChanged: state.setNotifications,
                ),
              ),
              _tile(Icons.settings, 'Settings',
                  () => showMsg(context, 'Settings coming soon')),
              _tile(
                  Icons.help_outline,
                  'Help & support',
                  () => _info(context, 'Help & support',
                      'Email: support@cafeconnect.app\nWe reply within 24 hours.')),
              _tile(
                  Icons.info_outline,
                  'About CaféConnect',
                  () => _info(context, 'About CaféConnect',
                      'CaféConnect v1.0\nA Flutter semester project.\nYour coffee. Your moment.')),
              _tile(Icons.logout, 'Logout', () => _logout(context)),
            ],
          ),
        );
      },
    );
  }
}

/// "Edit profile" dialog. Owns its controller so it is disposed only after the
/// dialog's widgets are gone (disposing right after showDialog returns crashes).
class _EditNameDialog extends StatefulWidget {
  final String initialName;
  const _EditNameDialog({required this.initialName});

  @override
  State<_EditNameDialog> createState() => _EditNameDialogState();
}

class _EditNameDialogState extends State<_EditNameDialog> {
  late final TextEditingController _ctrl =
      TextEditingController(text: widget.initialName);

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit profile'),
      content: TextField(
        controller: _ctrl,
        decoration: const InputDecoration(labelText: 'Full name'),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel')),
        TextButton(
            onPressed: () => Navigator.pop(context, _ctrl.text),
            child: const Text('Save')),
      ],
    );
  }
}
