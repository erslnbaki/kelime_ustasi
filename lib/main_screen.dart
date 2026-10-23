import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/user_provider.dart';
import 'screens/home_tab.dart';
import 'screens/league_tab.dart';
import 'screens/leaderboard_screen.dart';
import 'screens/shop_screen.dart';
import 'screens/profile_tab.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  bool _hasCheckedName = false;

  final List<Widget> _screens = const [
    HomeTab(),
    LeaderboardScreen(),
    LeagueTab(),
    ShopScreen(),
    ProfileTab(),
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_hasCheckedName) {
      _hasCheckedName = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _checkDisplayName();
      });
    }
  }

  void _checkDisplayName() {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    // Sadece Google kullanicilari icin isim dialogu goster
    // Misafirler auth ekraninda otomatik isim aliyor
    if (userProvider.isGoogleUser && !userProvider.hasDisplayName) {
      _showNameDialog();
    }
  }

  void _showNameDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return AlertDialog(
          title: const Text(
            'Hos Geldin!',
            style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Siralamada gorunecek bir kullanici adi sec:',
                style: TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: controller,
                maxLength: 16,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  hintText: 'Kullanici adin',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () async {
                final name = controller.text.trim();
                if (name.isEmpty || name.length < 2) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('En az 2 karakter girmelisin.'),
                    ),
                  );
                  return;
                }
                final userProvider =
                    Provider.of<UserProvider>(context, listen: false);
                await userProvider.updateDisplayName(name);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('KAYDET'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(
                  icon: Icons.home,
                  label: 'Ana Sayfa',
                  index: 0,
                ),
                _buildNavItem(
                  icon: Icons.leaderboard,
                  label: 'Sıralama',
                  index: 1,
                ),
                _buildNavItem(
                  icon: Icons.emoji_events,
                  label: 'Lig',
                  index: 2,
                ),
                _buildNavItem(
                  icon: Icons.shopping_bag,
                  label: 'Mağaza',
                  index: 3,
                ),
                _buildNavItem(
                  icon: Icons.person,
                  label: 'Profil',
                  index: 4,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required int index,
  }) {
    final isActive = _currentIndex == index;
    final theme = Theme.of(context);
    final color = isActive
        ? theme.colorScheme.primary
        : theme.colorScheme.onSurface.withValues(alpha: 0.5);

    return GestureDetector(
      onTap: () {
        setState(() {
          _currentIndex = index;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          color: isActive
              ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: color,
              size: isActive ? 28 : 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: isActive ? 12 : 10,
                fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
              ),
            ),
            if (isActive)
              Container(
                margin: const EdgeInsets.only(top: 4),
                width: 20,
                height: 3,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
