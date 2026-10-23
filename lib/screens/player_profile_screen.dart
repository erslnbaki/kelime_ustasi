import 'package:flutter/material.dart';
import '../models/avatar.dart';
import '../models/league.dart';
import '../widgets/framed_avatar.dart';
import '../services/supabase_service.dart';

void showPlayerProfile(BuildContext context, String userId) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _PlayerProfileSheet(userId: userId),
  );
}

class _PlayerProfileSheet extends StatefulWidget {
  final String userId;

  const _PlayerProfileSheet({required this.userId});

  @override
  State<_PlayerProfileSheet> createState() => _PlayerProfileSheetState();
}

class _PlayerProfileSheetState extends State<_PlayerProfileSheet> {
  final _supabase = SupabaseService();
  Map<String, dynamic>? _profile;
  Map<String, dynamic>? _friendship; // null=yok, {status, direction, id}
  bool _isLoading = true;
  bool _hasError = false;
  bool _actionLoading = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final results = await Future.wait([
        _supabase.getProfileById(widget.userId),
        _supabase.getFriendshipStatus(widget.userId),
      ]);
      if (mounted) {
        setState(() {
          _profile = results[0];
          _friendship = results[1];
          _isLoading = false;
          _hasError = _profile == null;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _hasError = true;
        });
      }
    }
  }

  Future<void> _sendRequest() async {
    setState(() => _actionLoading = true);
    final success = await _supabase.sendFriendRequest(widget.userId);
    if (mounted) {
      setState(() => _actionLoading = false);
      if (success) {
        setState(() => _friendship = {'status': 'pending', 'direction': 'sent'});
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Arkadaslik istegi gonderildi!')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Istek gonderilemedi')),
        );
      }
    }
  }

  Future<void> _acceptRequest() async {
    if (_friendship?['id'] == null) return;
    setState(() => _actionLoading = true);
    final success = await _supabase.acceptFriendRequest(_friendship!['id']);
    if (mounted) {
      setState(() => _actionLoading = false);
      if (success) {
        setState(() => _friendship = {'status': 'accepted', 'direction': 'received', 'id': _friendship!['id']});
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Arkadaslik kabul edildi!'), backgroundColor: Colors.green),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade400,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(48),
              child: CircularProgressIndicator(),
            )
          else if (_hasError)
            const Padding(
              padding: EdgeInsets.all(48),
              child: Text(
                'Profil yuklenemedi',
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
            )
          else
            _buildProfileContent(),
          SizedBox(height: MediaQuery.of(context).padding.bottom + 16),
        ],
      ),
    );
  }

  Widget _buildProfileContent() {
    final profile = _profile!;
    final avatarId = profile['avatar_id'] ?? 'sevimli_kitap_kurdu';
    final displayName = profile['display_name'] ?? 'Oyuncu';
    final level = profile['level'] as int? ?? 1;
    final leagueValue = profile['current_league'] as int? ?? 1;
    final weeklyScore = profile['weekly_score'] as int? ?? 0;
    final totalGames = profile['total_games'] as int? ?? 0;
    final totalWins = profile['total_wins'] as int? ?? 0;
    final winRate = totalGames > 0 ? (totalWins / totalGames * 100) : 0.0;

    final avatar = Avatar.getById(avatarId);
    final league = LeagueTier.fromValue(leagueValue);

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
      child: Column(
        children: [
          // Avatar
          if (avatar != null)
            FramedAvatar(
              avatar: avatar,
              size: 80,
              showAnimation: false,
            ),
          const SizedBox(height: 12),

          // Isim
          Text(
            displayName,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),

          // Seviye
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'Seviye $level',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
          const SizedBox(height: 8),

          // Lig bilgisi
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(league.icon, color: league.color, size: 20),
              const SizedBox(width: 6),
              Text(
                '${league.name} Ligi',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: league.color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          const Divider(),
          const SizedBox(height: 12),

          // Istatistikler
          Row(
            children: [
              _buildStatItem(
                icon: Icons.bolt,
                iconColor: Colors.amber,
                label: 'Haftalik XP',
                value: weeklyScore.toString(),
              ),
              _buildStatItem(
                icon: Icons.sports_esports,
                iconColor: Colors.blue,
                label: 'Toplam Oyun',
                value: totalGames.toString(),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildStatItem(
                icon: Icons.emoji_events,
                iconColor: Colors.green,
                label: 'Kazanilan',
                value: totalWins.toString(),
              ),
              _buildStatItem(
                icon: Icons.percent,
                iconColor: Colors.purple,
                label: 'Kazanma Orani',
                value: '${winRate.toStringAsFixed(1)}%',
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Arkadas istegi butonu
          _buildFriendButton(),
        ],
      ),
    );
  }

  Widget _buildFriendButton() {
    // Kendi profilimse gosterme
    if (widget.userId == _supabase.userId) return const SizedBox.shrink();

    if (_actionLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }

    final status = _friendship?['status'];
    final direction = _friendship?['direction'];

    // Zaten arkadas
    if (status == 'accepted') {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: Colors.green.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle, color: Colors.green, size: 20),
            SizedBox(width: 8),
            Text('Arkadassiniz', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
          ],
        ),
      );
    }

    // Bekleme: ben gonderdim
    if (status == 'pending' && direction == 'sent') {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: Colors.orange.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.hourglass_top, color: Colors.orange, size: 20),
            SizedBox(width: 8),
            Text('Istek gonderildi', style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
          ],
        ),
      );
    }

    // Bekleme: bana gonderilmis — kabul et butonu
    if (status == 'pending' && direction == 'received') {
      return SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: _acceptRequest,
          icon: const Icon(Icons.check),
          label: const Text('Istegi Kabul Et'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      );
    }

    // Arkadaslik yok — istek gonder
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: _sendRequest,
        icon: const Icon(Icons.person_add),
        label: const Text('Arkadas Ekle'),
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        margin: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: iconColor.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, color: iconColor, size: 24),
            const SizedBox(height: 6),
            Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
