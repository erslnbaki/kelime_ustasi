import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/league.dart';
import '../providers/user_provider.dart';
import '../services/supabase_service.dart';

class LeagueTab extends StatefulWidget {
  const LeagueTab({super.key});

  @override
  State<LeagueTab> createState() => _LeagueTabState();
}

class _LeagueTabState extends State<LeagueTab> {
  final SupabaseService _supabase = SupabaseService();
  int _userRank = -1;
  int _leaguePlayerCount = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadLeagueData();
  }

  Future<void> _loadLeagueData() async {
    setState(() => _isLoading = true);

    try {
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      final league = userProvider.user.currentLeague;

      final results = await Future.wait([
        _supabase.getUserRank(),
        _supabase.getLeaguePlayerCount(league),
      ]);

      if (mounted) {
        setState(() {
          _userRank = results[0];
          _leaguePlayerCount = results[1];
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColor = theme.colorScheme.onSurface;
    final secondaryTextColor = textColor.withValues(alpha: 0.6);
    final cardBg = textColor.withValues(alpha: 0.05);
    final borderColor = textColor.withValues(alpha: 0.1);

    return Scaffold(
      body: Consumer<UserProvider>(
        builder: (context, userProvider, child) {
          final league = LeagueTier.fromValue(userProvider.user.currentLeague);
          final user = userProvider.user;

          return RefreshIndicator(
            onRefresh: _loadLeagueData,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      const SizedBox(height: 24),

                      // Lig ikonu
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: league.color.withValues(alpha: 0.15),
                          border: Border.all(color: league.color, width: 3),
                          boxShadow: [
                            BoxShadow(
                              color: league.color.withValues(alpha: 0.4),
                              blurRadius: 20,
                              spreadRadius: 4,
                            ),
                          ],
                        ),
                        child: Icon(league.icon, size: 54, color: league.color),
                      ),
                      const SizedBox(height: 16),

                      // Lig adi
                      Text(
                        '${league.name} Ligi',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: league.color,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Siralama ve XP kartlari
                      Row(
                        children: [
                          Expanded(
                            child: _buildInfoCard(
                              context: context,
                              icon: Icons.bolt,
                              iconColor: Colors.amber,
                              value: '${user.weeklyScore}',
                              label: 'Haftalik XP',
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildInfoCard(
                              context: context,
                              icon: Icons.tag,
                              iconColor: league.color,
                              value: _isLoading
                                  ? '...'
                                  : (_userRank > 0 ? '#$_userRank' : '-'),
                              label: 'Siralamaniz',
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildInfoCard(
                              context: context,
                              icon: Icons.people,
                              iconColor: secondaryTextColor,
                              value: _isLoading ? '...' : '$_leaguePlayerCount',
                              label: 'Oyuncu',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Lig yol haritasi
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: borderColor),
                        ),
                        child: Column(
                          children: [
                            Text(
                              'Lig Yol Haritasi',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: secondaryTextColor,
                              ),
                            ),
                            const SizedBox(height: 16),
                            ...LeagueTier.values.map((tier) {
                              final isCurrent = tier.value == league.value;
                              final isPast = tier.value < league.value;
                              final isFuture = tier.value > league.value;

                              return Padding(
                                padding: const EdgeInsets.symmetric(vertical: 4),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isCurrent
                                        ? tier.color.withValues(alpha: 0.2)
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(12),
                                    border: isCurrent
                                        ? Border.all(color: tier.color, width: 2)
                                        : null,
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 36,
                                        height: 36,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: isCurrent
                                              ? tier.color
                                              : isPast
                                                  ? tier.color.withValues(alpha: 0.3)
                                                  : textColor.withValues(alpha: 0.1),
                                        ),
                                        child: Icon(
                                          tier.icon,
                                          size: 20,
                                          color: isFuture
                                              ? textColor.withValues(alpha: 0.3)
                                              : Colors.white,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          '${tier.name} Ligi',
                                          style: TextStyle(
                                            fontFamily: 'Poppins',
                                            fontSize: 15,
                                            fontWeight: isCurrent
                                                ? FontWeight.bold
                                                : FontWeight.normal,
                                            color: isCurrent
                                                ? tier.color
                                                : isPast
                                                    ? textColor.withValues(alpha: 0.5)
                                                    : textColor.withValues(alpha: 0.3),
                                          ),
                                        ),
                                      ),
                                      if (isCurrent)
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: tier.color,
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: const Text(
                                            'SEN',
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      if (isPast)
                                        Icon(
                                          Icons.check_circle,
                                          color: tier.color.withValues(alpha: 0.5),
                                          size: 20,
                                        ),
                                    ],
                                  ),
                                ),
                              );
                            }),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Yukselme / dusme kurallari
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                color: Colors.green.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.green.withValues(alpha: 0.3),
                                ),
                              ),
                              child: const Column(
                                children: [
                                  Icon(Icons.arrow_upward, color: Colors.green, size: 24),
                                  SizedBox(height: 4),
                                  Text(
                                    'Ilk 3 yukselir',
                                    style: TextStyle(
                                      color: Colors.green,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                color: Colors.red.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.red.withValues(alpha: 0.3),
                                ),
                              ),
                              child: const Column(
                                children: [
                                  Icon(Icons.arrow_downward, color: Colors.red, size: 24),
                                  SizedBox(height: 4),
                                  Text(
                                    'Son 3 duser',
                                    style: TextStyle(
                                      color: Colors.red,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Bilgi notu
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.amber.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.amber.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.info_outline, color: Colors.amber.shade300, size: 20),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Siralama her Pazartesi sifirlanir. Oyun oynayarak XP kazan ve liginde yuksel!',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: secondaryTextColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoCard({
    required BuildContext context,
    required IconData icon,
    required Color iconColor,
    required String value,
    required String label,
  }) {
    final theme = Theme.of(context);
    final textColor = theme.colorScheme.onSurface;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        color: textColor.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: textColor.withValues(alpha: 0.1)),
      ),
      child: Column(
        children: [
          Icon(icon, color: iconColor, size: 24),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: textColor.withValues(alpha: 0.5),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
