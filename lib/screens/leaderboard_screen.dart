import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/league.dart';
import '../providers/user_provider.dart';
import '../models/avatar.dart';
import '../services/supabase_service.dart';
import 'player_profile_screen.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  final SupabaseService _supabase = SupabaseService();
  List<Map<String, dynamic>> _leaderboard = [];
  int _userRank = -1;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadLeaderboard();
  }

  Future<void> _loadLeaderboard() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      final league = userProvider.user.currentLeague;

      final results = await Future.wait([
        _supabase.getLeaderboard(league),
        _supabase.getUserRank(),
      ]);

      if (mounted) {
        setState(() {
          _leaderboard = results[0] as List<Map<String, dynamic>>;
          _userRank = results[1] as int;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Sıralama yüklenemedi';
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Liderlik Tablosu'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: RefreshIndicator(
        onRefresh: _loadLeaderboard,
        child: Column(
          children: [
            // Haftalık sıfırlama bilgisi
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              color: Colors.amber.shade100,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.info_outline, color: Colors.amber.shade800, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    'Sıralama her Pazartesi sıfırlanır',
                    style: TextStyle(
                      color: Colors.amber.shade900,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),

            // Kullanıcının lig ve sıralama kartı
            Consumer<UserProvider>(
              builder: (context, userProvider, child) {
                final league = LeagueTier.fromValue(userProvider.user.currentLeague);
                return Container(
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        league.color.withValues(alpha: 0.8),
                        league.color.withValues(alpha: 0.5),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: league.color.withValues(alpha: 0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      // Lig ikonu
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(league.icon, color: Colors.white, size: 32),
                      ),
                      const SizedBox(width: 16),
                      // Lig adı ve sıra
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${league.name} Ligi',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _userRank > 0 ? 'Sıralaman: #$_userRank' : 'Sıralama hesaplanıyor...',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.9),
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Haftalık skor
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'Haftalık XP',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.8),
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(Icons.bolt, color: Colors.amber, size: 20),
                              const SizedBox(width: 2),
                              Text(
                                userProvider.user.weeklyScore.toString(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),

            // Yükselme / düşme bilgisi
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  _buildPromoInfo(
                    icon: Icons.arrow_upward,
                    color: Colors.green,
                    text: 'İlk 3 yükselir',
                  ),
                  const SizedBox(width: 16),
                  _buildPromoInfo(
                    icon: Icons.arrow_downward,
                    color: Colors.red,
                    text: 'Son 3 düşer',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),

            // Liderlik listesi
            Expanded(
              child: Consumer<UserProvider>(
                builder: (context, userProvider, child) {
                  return _buildLeaderboardList(userProvider);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPromoInfo({
    required IconData icon,
    required Color color,
    required String text,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 16),
            const SizedBox(width: 4),
            Text(
              text,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLeaderboardList(UserProvider userProvider) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.cloud_off, size: 48, color: Colors.grey),
            const SizedBox(height: 12),
            Text(_error!, style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _loadLeaderboard,
              child: const Text('Tekrar Dene'),
            ),
          ],
        ),
      );
    }

    if (_leaderboard.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.emoji_events_outlined, size: 48, color: Colors.grey),
            SizedBox(height: 12),
            Text(
              'Henüz sıralama yok',
              style: TextStyle(color: Colors.grey, fontSize: 16),
            ),
            SizedBox(height: 4),
            Text(
              'Oyun oynayarak sıralamaya gir!',
              style: TextStyle(color: Colors.grey, fontSize: 13),
            ),
          ],
        ),
      );
    }

    final currentUserId = _supabase.userId;

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: _leaderboard.length,
      itemBuilder: (context, index) {
        final player = _leaderboard[index];
        final rank = index + 1;
        final isCurrentUser = player['id'] == currentUserId;

        // Kendi satirimiz icin lokal bilgileri kullan (Supabase gecikmesini bypass et)
        final avatarId = isCurrentUser
            ? (userProvider.user.currentAvatar ?? 'sevimli_kitap_kurdu')
            : (player['avatar_id'] ?? 'sevimli_kitap_kurdu');
        final displayName = isCurrentUser
            ? (userProvider.user.displayName ?? 'Oyuncu')
            : (player['display_name'] ?? 'Oyuncu');

        return _buildLeaderboardItem(
          context,
          rank: rank,
          name: displayName,
          score: player['weekly_score'] ?? 0,
          avatarId: avatarId,
          level: player['level'] ?? 1,
          isCurrentUser: isCurrentUser,
          playerId: isCurrentUser ? null : player['id'],
        );
      },
    );
  }

  Widget _buildLeaderboardItem(
    BuildContext context, {
    required int rank,
    required String name,
    required int score,
    required String avatarId,
    required int level,
    required bool isCurrentUser,
    String? playerId,
  }) {
    Color? rankColor;
    if (rank == 1) rankColor = Colors.amber;
    if (rank == 2) rankColor = Colors.grey.shade400;
    if (rank == 3) rankColor = Colors.brown.shade300;

    // Yükselme/düşme bölgesi renkleri
    Color? bgColor;
    if (rank <= 3) {
      bgColor = Colors.green.withValues(alpha: 0.05);
    } else if (_leaderboard.length > 3 && rank > _leaderboard.length - 3) {
      bgColor = Colors.red.withValues(alpha: 0.05);
    }

    return GestureDetector(
      onTap: playerId != null ? () => showPlayerProfile(context, playerId) : null,
      child: Card(
      margin: const EdgeInsets.only(bottom: 6),
      elevation: isCurrentUser ? 4 : (rank <= 3 ? 2 : 1),
      color: isCurrentUser
          ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.1)
          : bgColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: isCurrentUser
            ? BorderSide(color: Theme.of(context).colorScheme.primary, width: 2)
            : BorderSide.none,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            // Sıra numarası
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: rankColor ?? Colors.grey.shade200,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  rank.toString(),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: rank <= 3 ? Colors.white : Colors.black87,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),

            // Avatar
            SizedBox(
              width: rank <= 3 ? 40 : 36,
              height: rank <= 3 ? 40 : 36,
              child: ClipOval(
                child: Transform.scale(
                  scale: 1.08,
                  child: Builder(
                    builder: (_) {
                      final avatar = Avatar.getById(avatarId);
                      final path = avatar?.assetPath ?? 'assets/avatars/Sevimli Kitap Kurdu.png';
                      return Image.asset(
                        path,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: Colors.grey.shade300,
                          child: const Icon(Icons.person, size: 24),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),

            // İsim ve seviye
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isCurrentUser ? '$name (Sen)' : name,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: isCurrentUser
                          ? Theme.of(context).colorScheme.primary
                          : null,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    'Seviye $level',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),

            // Skor
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.bolt, color: Colors.amber, size: 18),
                const SizedBox(width: 2),
                Text(
                  score.toString(),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            // Yükselme/düşme ikonu
            if (rank <= 3) ...[
              const SizedBox(width: 8),
              const Icon(Icons.arrow_upward, color: Colors.green, size: 16),
            ] else if (_leaderboard.length > 3 && rank > _leaderboard.length - 3) ...[
              const SizedBox(width: 8),
              const Icon(Icons.arrow_downward, color: Colors.red, size: 16),
            ],
          ],
        ),
      ),
    ),
    );
  }
}
