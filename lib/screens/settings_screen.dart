import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';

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

              // Hesap Bilgileri
              _buildSection(
                context,
                'HESAP BİLGİLERİ',
                [
                  ListTile(
                    leading:
                        const Icon(Icons.monetization_on, color: Colors.amber),
                    title: const Text('Altın'),
                    trailing: Text(
                      userProvider.user.gold.toString(),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Icons.diamond, color: Colors.cyan),
                    title: const Text('Elmas'),
                    trailing: Text(
                      userProvider.user.diamond.toString(),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  ListTile(
                    leading: Icon(Icons.emoji_events,
                        color: Theme.of(context).colorScheme.primary),
                    title: const Text('Lig'),
                    trailing: Text(
                      'Lig ${userProvider.user.currentLeague}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),

              // Mağaza
              _buildSection(
                context,
                'MAĞAZA',
                [
                  ListTile(
                    leading:
                        const Icon(Icons.shopping_cart, color: Colors.green),
                    title: const Text('Altın Satın Al'),
                    trailing: const Icon(Icons.arrow_forward_ios),
                    onTap: () =>
                        _showPurchaseDialog(context, userProvider, false),
                  ),
                  ListTile(
                    leading: const Icon(Icons.diamond, color: Colors.cyan),
                    title: const Text('Elmas Satın Al'),
                    trailing: const Icon(Icons.arrow_forward_ios),
                    onTap: () =>
                        _showPurchaseDialog(context, userProvider, true),
                  ),
                  ListTile(
                    leading: const Icon(Icons.star, color: Colors.purple),
                    title: const Text('VIP Üyelik'),
                    trailing: const Icon(Icons.arrow_forward_ios),
                    onTap: () => _showVipDialog(context, userProvider),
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
                    secondary: const Icon(Icons.volume_up),
                    value: true,
                    onChanged: (value) {
                      // TODO: Ses ayarı kaydet
                    },
                  ),
                  SwitchListTile(
                    title: const Text('Müzik'),
                    secondary: const Icon(Icons.music_note),
                    value: false,
                    onChanged: (value) {
                      // TODO: Müzik ayarı kaydet
                    },
                  ),
                  SwitchListTile(
                    title: const Text('Bildirimler'),
                    secondary: const Icon(Icons.notifications),
                    value: true,
                    onChanged: (value) {
                      // TODO: Bildirim ayarı kaydet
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
                      // TODO: Gizlilik politikası
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.description_outlined),
                    title: const Text('Kullanım Koşulları'),
                    trailing: const Icon(Icons.arrow_forward_ios),
                    onTap: () {
                      // TODO: Kullanım koşulları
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

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  void _showPurchaseDialog(
      BuildContext context, UserProvider provider, bool isDiamond) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isDiamond ? 'Elmas Satın Al' : 'Altın Satın Al'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Bu özellik henüz aktif değil.'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                // Demo için para ekle
                if (isDiamond) {
                  provider.addDiamond(100);
                } else {
                  provider.addGold(1000);
                }
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      isDiamond ? '100 elmas eklendi!' : '1000 altın eklendi!',
                    ),
                  ),
                );
              },
              child: const Text('Demo: Ücretsiz Ekle'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('KAPAT'),
          ),
        ],
      ),
    );
  }

  void _showVipDialog(BuildContext context, UserProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('VIP Üyelik'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'VIP Üyelik Avantajları:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text('• Reklamsız oyun deneyimi'),
            const Text('• Günlük 200 bonus altın'),
            const Text('• Aylık 50 elmas'),
            const Text('• Özel avatarlar ve çerçeveler'),
            const SizedBox(height: 16),
            const Text(
              'Aylık: 29.99 TL',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.purple,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('İPTAL'),
          ),
          ElevatedButton(
            onPressed: () {
              provider.activateVip(1);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('VIP üyelik aktif edildi!'),
                  backgroundColor: Colors.purple,
                ),
              );
            },
            child: const Text('SATIN AL (Demo)'),
          ),
        ],
      ),
    );
  }
}
