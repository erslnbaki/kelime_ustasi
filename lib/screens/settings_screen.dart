import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../services/sound_service.dart';
import '../services/supabase_service.dart';
import 'privacy_policy_screen.dart';
import 'terms_of_use_screen.dart';
import 'auth_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ayarlar'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: Consumer<UserProvider>(
        builder: (context, userProvider, child) {
          return ListView(
            children: [
              // VIP Durumu
              if (userProvider.user.isVip)
                Container(
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.purple.shade300, Colors.purple.shade600],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.star, color: Colors.white, size: 48),
                      const SizedBox(height: 8),
                      const Text(
                        'VIP ÜYE',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (userProvider.user.vipExpiryDate != null)
                        Text(
                          'Bitiş: ${_formatDate(userProvider.user.vipExpiryDate!)}',
                          style: const TextStyle(color: Colors.white70),
                        ),
                    ],
                  ),
                ),

              // Hesap
              _buildSection(
                context,
                'HESAP',
                [
                  if (userProvider.isGoogleUser) ...[
                    ListTile(
                      leading: const Icon(Icons.check_circle, color: Colors.green),
                      title: const Text('Google Hesabi Bagli'),
                      subtitle: Text(userProvider.userEmail ?? ''),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      child: OutlinedButton.icon(
                        onPressed: () => _showSignOutDialog(context, userProvider),
                        icon: const Icon(Icons.logout, color: Colors.red),
                        label: const Text(
                          'Hesaptan Cikis Yap',
                          style: TextStyle(color: Colors.red),
                        ),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 48),
                          side: const BorderSide(color: Colors.red),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ] else ...[
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.orange.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.orange.shade200),
                      ),
                      child: Column(
                        children: [
                          Icon(Icons.warning_amber_rounded, color: Colors.orange.shade700, size: 32),
                          const SizedBox(height: 8),
                          Text(
                            'Hesabin yedeklenmedi!',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.orange.shade900,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Uygulamayi silersen tum ilerlemenizi kaybedersin. Google ile giris yaparak verilerini yedekle.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.orange.shade800,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          final success = await userProvider.signInWithGoogle();
                          if (context.mounted) {
                            final errorDetail = SupabaseService().lastError;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(success
                                    ? 'Google hesabi basariyla baglandi!'
                                    : 'Giris basarisiz oldu.\n${errorDetail ?? ''}'),
                                backgroundColor: success ? Colors.green : Colors.red,
                                duration: Duration(seconds: success ? 3 : 6),
                              ),
                            );
                          }
                        },
                        icon: const Icon(Icons.login),
                        label: const Text('Google ile Giris Yap'),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 48),
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),

              // Bildirimler
              _buildSection(
                context,
                'BİLDİRİMLER',
                [
                  SwitchListTile(
                    title: const Text('Bildirimler'),
                    subtitle: const Text('Günün kelimesi ve hediye kutusu hatırlatmaları'),
                    secondary: Icon(
                      userProvider.notificationsEnabled
                          ? Icons.notifications_active
                          : Icons.notifications_off,
                    ),
                    value: userProvider.notificationsEnabled,
                    onChanged: (value) {
                      userProvider.toggleNotifications(value);
                    },
                  ),
                ],
              ),

              // Oyun Ayarları
              _buildSection(
                context,
                'OYUN AYARLARI',
                [
                  SwitchListTile(
                    title: const Text('Ses Efektleri'),
                    subtitle: const Text('Tuş ve oyun sesleri'),
                    secondary: Icon(
                      userProvider.soundEnabled
                          ? Icons.volume_up
                          : Icons.volume_off,
                    ),
                    value: userProvider.soundEnabled,
                    onChanged: (value) {
                      userProvider.toggleSound(value);
                      SoundService().updateSettings(
                        sound: value,
                        music: userProvider.musicEnabled,
                      );
                    },
                  ),
                  SwitchListTile(
                    title: const Text('Müzik'),
                    subtitle: const Text('Arka plan müziği'),
                    secondary: Icon(
                      userProvider.musicEnabled
                          ? Icons.music_note
                          : Icons.music_off,
                    ),
                    value: userProvider.musicEnabled,
                    onChanged: (value) {
                      userProvider.toggleMusic(value);
                      SoundService().updateSettings(
                        sound: userProvider.soundEnabled,
                        music: value,
                      );
                    },
                  ),
                ],
              ),

              // Hakkında
              _buildSection(
                context,
                'HAKKINDA',
                [
                  ListTile(
                    leading: const Icon(Icons.info_outline),
                    title: const Text('Uygulama Versiyonu'),
                    trailing: const Text('1.0.0'),
                  ),
                  ListTile(
                    leading: const Icon(Icons.privacy_tip_outlined),
                    title: const Text('Gizlilik Politikası'),
                    trailing: const Icon(Icons.arrow_forward_ios),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const PrivacyPolicyScreen(),
                        ),
                      );
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.description_outlined),
                    title: const Text('Kullanım Koşulları'),
                    trailing: const Icon(Icons.arrow_forward_ios),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const TermsOfUseScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSection(
      BuildContext context, String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
          child: Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ),
        ...children,
        const Divider(),
      ],
    );
  }

  void _showSignOutDialog(BuildContext context, UserProvider userProvider) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hesaptan Cikis Yap'),
        content: const Text(
          'Google hesabindan cikis yapilacak. Giris ekranina yonlendirileceksiniz.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('IPTAL'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await userProvider.signOutGoogle();
              if (context.mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const AuthScreen()),
                  (route) => false,
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('CIKIS YAP'),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

}
