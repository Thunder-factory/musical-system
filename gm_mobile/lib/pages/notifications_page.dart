import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_application_1/config/app_config.dart';
import 'package:flutter_application_1/services/auth_service.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  List<Map<String, dynamic>> _cachedItems = [];
  bool _loading = true;
  bool _markingAll = false;

  @override
  void initState() {
    super.initState();
    _refreshNotifications();
  }

  Future<List<Map<String, dynamic>>> _load() async {
    final response = await AuthService.authenticatedRequest(
      'GET',
      Uri.parse('${AppConfig.baseUrl}/api/notifications/'),
    );
    if (response.statusCode != 200) return [];
    final decoded = jsonDecode(response.body);
    final values = decoded is List
        ? decoded
        : decoded is Map<String, dynamic>
            ? decoded['results']
            : null;
    if (values is! List) return [];
    final items = values
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
    return items;
  }

  Future<void> _refreshNotifications() async {
    final items = await _load();
    if (!mounted) return;
    setState(() {
      _cachedItems = items;
      _loading = false;
    });
  }

  Future<void> _markAsRead(Object? rawId) async {
    final id = int.tryParse('$rawId');
    if (id == null) return;
    final response = await AuthService.authenticatedRequest(
      'PATCH',
      Uri.parse('${AppConfig.baseUrl}/api/notifications/$id/read/'),
    );
    if (!mounted || response.statusCode < 200 || response.statusCode >= 300) {
      return;
    }
    setState(() {
      for (final item in _cachedItems) {
        if ('$rawId' == '${item['id']}') item['is_read'] = true;
      }
    });
  }

  Future<void> _markAllAsRead() async {
    if (_markingAll) return;
    setState(() => _markingAll = true);
    final response = await AuthService.authenticatedRequest(
      'POST',
      Uri.parse('${AppConfig.baseUrl}/api/notifications/read-all/'),
    );
    if (!mounted) return;
    if (response.statusCode >= 200 && response.statusCode < 300) {
      setState(() {
        _markingAll = false;
        for (final item in _cachedItems) {
          item['is_read'] = true;
        }
      });
    } else {
      setState(() => _markingAll = false);
    }
  }

  IconData _iconFor(String? type) => switch (type) {
        'song_ready' || 'song_failed' => Icons.music_note_rounded,
        'karaoke_ready' || 'karaoke_failed' => Icons.mic_external_on_rounded,
        'stem_ready' || 'stem_failed' => Icons.graphic_eq_rounded,
        'humming_ready' || 'humming_failed' => Icons.multitrack_audio_rounded,
        'translation_ready' || 'translation_failed' => Icons.translate_rounded,
        'faceswap_ready' || 'faceswap_failed' => Icons.face_retouching_natural,
        'mix_ready' || 'mix_failed' => Icons.tune_rounded,
        'credit_grant' || 'credit_low' => Icons.toll_rounded,
        _ => Icons.info_outline_rounded,
      };

  Color _colorFor(String? type) => switch (type) {
        final value when value?.endsWith('_failed') == true =>
          const Color(0xFFFB7185),
        'credit_grant' => const Color(0xFF34D399),
        'credit_low' => const Color(0xFFFBBF24),
        _ => const Color(0xFFD97745),
      };

  String _formatRelativeDate(Object? rawDate) {
    final date = DateTime.tryParse('$rawDate')?.toLocal();
    if (date == null) return '';
    final difference = DateTime.now().difference(date);
    if (difference.isNegative || difference.inMinutes < 1) return 'Ahora';
    if (difference.inMinutes < 60) return 'Hace ${difference.inMinutes} min';
    if (difference.inHours < 24) return 'Hace ${difference.inHours} h';
    if (difference.inDays == 1) return 'Ayer';
    if (difference.inDays < 7) return 'Hace ${difference.inDays} días';
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF070B14),
      appBar: AppBar(
        title: const Text('Notificaciones'),
        backgroundColor: const Color(0xFF070B14),
        foregroundColor: Colors.white,
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFFD97745)))
          : _cachedItems.isEmpty
              ? const Center(
                  child: Text('No tienes notificaciones.',
                      style: TextStyle(color: Color(0xFF94A3B8))))
              : RefreshIndicator(
                  color: const Color(0xFFD97745),
                  backgroundColor: const Color(0xFF0F172A),
                  onRefresh: _refreshNotifications,
                  child: Builder(
                    builder: (context) {
                      final unread = _cachedItems
                          .where((item) => item['is_read'] != true)
                          .length;
                      return ListView(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                        children: [
                          _buildReadToolbar(unread),
                          ..._cachedItems.map(_notificationTile),
                        ],
                      );
                    },
                  ),
                ),
    );
  }

  Widget _buildReadToolbar(int unread) {
    if (unread == 0) {
      return const Padding(
        padding: EdgeInsets.only(bottom: 4),
        child: Text('Todo leído',
            style: TextStyle(
                color: Color(0xFF94A3B8),
                fontSize: 12,
                fontWeight: FontWeight.w600)),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Text('$unread sin leer',
              style: const TextStyle(
                  color: Color(0xFF94A3B8),
                  fontSize: 12,
                  fontWeight: FontWeight.w600)),
          const Spacer(),
          TextButton.icon(
            onPressed: _markingAll ? null : _markAllAsRead,
            icon: _markingAll
                ? const SizedBox(
                    width: 15,
                    height: 15,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Color(0xFFD97745)))
                : const Icon(Icons.done_all_rounded, size: 17),
            label: const Text('Marcar como leídas'),
            style:
                TextButton.styleFrom(foregroundColor: const Color(0xFFD97745)),
          ),
        ],
      ),
    );
  }

  Widget _notificationTile(Map<String, dynamic> item) {
    final type = item['type']?.toString();
    final unread = item['is_read'] != true;
    final color = _colorFor(type);
    final date = _formatRelativeDate(item['created_at']);
    final message = '${item['message'] ?? item['body'] ?? ''}';
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: unread ? () => _markAsRead(item['id']) : null,
        tileColor: unread ? const Color(0xFF172033) : const Color(0xFF111827),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
              color: unread
                  ? color.withValues(alpha: 0.35)
                  : const Color(0xFF1E293B)),
        ),
        dense: true,
        visualDensity: const VisualDensity(horizontal: -2, vertical: -2),
        minVerticalPadding: 3,
        contentPadding: const EdgeInsets.symmetric(horizontal: 11, vertical: 3),
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.14),
          child: Icon(_iconFor(type), color: color, size: 20),
        ),
        title: Text(
          '${item['title'] ?? 'MusicAI'}',
          style: TextStyle(
              color: Colors.white,
              fontWeight: unread ? FontWeight.w700 : FontWeight.w600),
        ),
        trailing: unread
            ? Badge(
                label: const Text('Nueva'),
                backgroundColor: color,
                textColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                textStyle:
                    const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
              )
            : null,
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  message,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style:
                      const TextStyle(color: Color(0xFFCBD5E1), height: 1.25),
                ),
              ),
              if (date.isNotEmpty) ...[
                const SizedBox(width: 8),
                Text(date,
                    style: const TextStyle(
                        color: Color(0xFF64748B), fontSize: 11)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
