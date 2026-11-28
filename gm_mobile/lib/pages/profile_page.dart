import 'package:flutter/material.dart';
import 'package:flutter_application_1/services/auth_service.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late Future<Map<String, dynamic>?> _userFuture;
  bool? _pushEnabled;
  bool _pushLoading = false;
  String? _pushMessage;

  @override
  void initState() {
    super.initState();
    _userFuture = AuthService.getUser();
    _loadPushStatus();
  }

  Future<void> _loadPushStatus() async {
    final enabled = await AuthService.isPushNotificationsEnabled();
    if (mounted) setState(() => _pushEnabled = enabled);
  }

  Future<void> _enablePush() async {
    setState(() {
      _pushLoading = true;
      _pushMessage = null;
    });
    final enabled = await AuthService.enablePushNotifications();
    if (!mounted) return;
    setState(() {
      _pushEnabled = enabled;
      _pushLoading = false;
      _pushMessage = enabled
          ? 'Notificaciones push activadas en este dispositivo.'
          : 'No se pudieron activar. Revisa los permisos de Android.';
    });
  }

  Future<void> _logout(BuildContext context) async {
    await AuthService.logout();
    if (context.mounted) {
      Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF070B14),
      appBar: AppBar(
        title: const Text('Perfil'),
        backgroundColor: const Color(0xFF070B14),
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<Map<String, dynamic>?>(
        future: _userFuture,
        builder: (context, snapshot) {
          final user = snapshot.data ?? const <String, dynamic>{};
          final name =
              (user['full_name'] ?? user['username'] ?? 'Usuario').toString();
          final email = (user['email'] ?? '').toString();
          final credits = user['credit_balance'];
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            children: [
              const Text('Tu cuenta y estado de notificaciones',
                  style: TextStyle(color: Color(0xFF94A3B8), fontSize: 13)),
              const SizedBox(height: 14),
              _profileCard(name: name, email: email, credits: credits),
              const SizedBox(height: 14),
              _pushCard(),
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: () => _logout(context),
                icon: const Icon(Icons.logout, color: Color(0xFFFB7185)),
                label: const Text('Cerrar sesión',
                    style: TextStyle(color: Color(0xFFFB7185))),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _profileCard(
      {required String name, required String email, Object? credits}) {
    final initial = name.trim().isNotEmpty ? name.trim()[0].toUpperCase() : 'U';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF263449)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: const Color(0x33D97745),
                child: Text(initial,
                    style: const TextStyle(
                        color: Color(0xFFD97745),
                        fontSize: 24,
                        fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(email.isEmpty ? 'Sin correo' : email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: Color(0xFF94A3B8), fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
                color: const Color(0xFF0F172A),
                borderRadius: BorderRadius.circular(12)),
            child: Row(
              children: [
                const Icon(Icons.toll_outlined,
                    color: Color(0xFFD97745), size: 18),
                const SizedBox(width: 8),
                const Expanded(
                    child: Text('Saldo disponible',
                        style:
                            TextStyle(color: Color(0xFF94A3B8), fontSize: 12))),
                Text('${credits ?? 0} créditos',
                    style: const TextStyle(
                        color: Color(0xFFD97745),
                        fontWeight: FontWeight.bold,
                        fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _pushCard() {
    final statusLabel = _pushEnabled == true
        ? 'Activo'
        : _pushEnabled == false
            ? 'Inactivo'
            : 'Consultando';
    final statusColor = _pushEnabled == true
        ? const Color(0xFF34D399)
        : const Color(0xFFFBBF24);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: const Color(0xFF111827),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF263449))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.notifications_active_outlined,
                  color: Color(0xFFD97745), size: 19),
              const SizedBox(width: 9),
              const Expanded(
                  child: Text('Notificaciones push',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold))),
              Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(999)),
                  child: Text(statusLabel,
                      style: TextStyle(
                          color: statusColor,
                          fontSize: 11,
                          fontWeight: FontWeight.bold))),
            ],
          ),
          if (_pushMessage != null) ...[
            const SizedBox(height: 10),
            Text(_pushMessage!,
                style: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 12)),
          ],
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed:
                  _pushLoading || _pushEnabled == null ? null : _enablePush,
              icon: _pushLoading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Color(0xFFD97745)))
                  : const Icon(Icons.sync, size: 17),
              label: Text(_pushEnabled == true
                  ? 'Sincronizar dispositivo'
                  : 'Activar notificaciones'),
              style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFD97745),
                  side: const BorderSide(color: Color(0x66D97745))),
            ),
          ),
        ],
      ),
    );
  }
}
