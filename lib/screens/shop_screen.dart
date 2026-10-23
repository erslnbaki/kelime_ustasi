import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/avatar.dart';
import '../models/game_theme.dart';
import '../providers/user_provider.dart';
import '../widgets/currency_display.dart';
import '../services/ad_service.dart';
import '../services/revenue_cat_service.dart';

class ShopScreen extends StatefulWidget {
  final int initialTab;
  const ShopScreen({super.key, this.initialTab = 0});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 4,
      vsync: this,
      initialIndex: widget.initialTab,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mağaza'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16.0),
            child: CurrencyDisplay(),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          isScrollable: true,
          tabs: const [
            Tab(icon: Icon(Icons.face), text: 'Avatar'),
            Tab(icon: Icon(Icons.palette), text: 'Tema'),
            Tab(icon: Icon(Icons.monetization_on), text: 'Altın'),
            Tab(icon: Icon(Icons.diamond), text: 'Elmas'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildAvatarTab(),
          _buildThemeTab(),
          _buildGoldTab(),
          _buildGemTab(),
        ],
      ),
    );
  }

  // Avatar Tab - Kategorilere ayrilmis
  Widget _buildAvatarTab() {
    return Consumer<UserProvider>(
      builder: (context, userProvider, child) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Seviye gostergesi
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.1)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.star, color: Colors.amber, size: 24),
                    const SizedBox(width: 8),
                    Text(
                      'Seviye ${userProvider.user.level}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    SizedBox(
                      width: 120,
                      child: LinearProgressIndicator(
                        value: userProvider.user.xpForCurrentLevel /
                            userProvider.user.xpRequiredForNextLevel,
                        backgroundColor: Colors.grey.shade700,
                        valueColor: const AlwaysStoppedAnimation(Colors.amber),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${userProvider.user.xpForCurrentLevel}/${userProvider.user.xpRequiredForNextLevel}',
                      style: TextStyle(fontSize: 11, color: Colors.grey.shade400),
                    ),
                  ],
                ),
              ),
              _buildAvatarCategory(
                context, userProvider,
                'Ucretsiz', Colors.grey, AvatarRarity.free,
              ),
              _buildAvatarCategory(
                context, userProvider,
                'Yaygin', const Color(0xFF4CAF50), AvatarRarity.common,
              ),
              _buildAvatarCategory(
                context, userProvider,
                'Nadir', const Color(0xFF9C27B0), AvatarRarity.rare,
              ),
              _buildAvatarCategory(
                context, userProvider,
                'Efsanevi', const Color(0xFFFFD700), AvatarRarity.legendary,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAvatarCategory(
    BuildContext context,
    UserProvider userProvider,
    String title,
    Color color,
    AvatarRarity rarity,
  ) {
    final avatars = Avatar.getByRarity(rarity);
    if (avatars.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
        ),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            childAspectRatio: 0.7,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
          ),
          itemCount: avatars.length,
          itemBuilder: (context, index) {
            final avatar = avatars[index];
            final isOwned = userProvider.ownsAvatar(avatar.id);
            final isSelected = userProvider.user.currentAvatar == avatar.id;
            final meetsLevel = userProvider.meetsLevelRequirement(avatar);

            return _buildNewAvatarCard(
              context, avatar, isOwned, isSelected, meetsLevel, userProvider,
            );
          },
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildNewAvatarCard(
    BuildContext context,
    Avatar avatar,
    bool isOwned,
    bool isSelected,
    bool meetsLevel,
    UserProvider userProvider,
  ) {
    final isLocked = !avatar.isFree && !meetsLevel && !isOwned;

    return GestureDetector(
      onTap: () {
        if (isSelected) return;
        if (isOwned) {
          userProvider.selectAvatar(avatar.id);
        } else if (!isLocked) {
          _showAvatarPurchaseDialog(context, avatar, userProvider);
        }
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: isSelected
              ? Border.all(color: avatar.rarityColor, width: 3)
              : Border.all(color: Colors.grey.withValues(alpha: 0.3)),
          color: isLocked
              ? Colors.grey.withValues(alpha: 0.1)
              : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.05),
        ),
        child: Stack(
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(),
                // Avatar resmi
                SizedBox(
                  width: 70,
                  height: 70,
                  child: ClipOval(
                    child: Transform.scale(
                      scale: 1.08,
                      child: ColorFiltered(
                        colorFilter: isLocked
                            ? const ColorFilter.mode(Colors.grey, BlendMode.saturation)
                            : const ColorFilter.mode(Colors.transparent, BlendMode.dst),
                        child: Image.asset(
                          avatar.assetPath,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Icon(Icons.person, size: 40),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                // Isim
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    avatar.name,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: isLocked ? Colors.grey : null,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(height: 4),
                // Fiyat / durum
                if (isSelected)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.green,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text(
                      'SECILI',
                      style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                    ),
                  )
                else if (isOwned)
                  const Icon(Icons.check_circle, color: Colors.green, size: 20)
                else if (isLocked)
                  Text(
                    'Svye ${avatar.requiredLevel}',
                    style: const TextStyle(fontSize: 10, color: Colors.grey),
                  )
                else if (avatar.isFree)
                  const Text(
                    'UCRETSIZ',
                    style: TextStyle(fontSize: 10, color: Colors.green, fontWeight: FontWeight.bold),
                  )
                else
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        avatar.currencyType == CurrencyType.gold
                            ? Icons.monetization_on
                            : Icons.diamond,
                        size: 14,
                        color: avatar.currencyType == CurrencyType.gold
                            ? Colors.amber
                            : Colors.blue,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        '${avatar.price}',
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                const Spacer(),
              ],
            ),
            // Kilit ikonu
            if (isLocked)
              Positioned(
                top: 4,
                right: 4,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.5),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.lock, size: 14, color: Colors.white),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _showAvatarPurchaseDialog(
    BuildContext context,
    Avatar avatar,
    UserProvider userProvider,
  ) {
    if (avatar.isFree) {
      userProvider.purchaseAvatar(avatar);
      userProvider.selectAvatar(avatar.id);
      return;
    }

    final canAfford = userProvider.canBuyAvatar(avatar);
    final currencyName = avatar.currencyType == CurrencyType.gold ? 'altin' : 'elmas';

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(avatar.name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 100,
              height: 100,
              child: ClipOval(
                child: Transform.scale(
                  scale: 1.08,
                  child: Image.asset(
                    avatar.assetPath,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              '${avatar.name} avatarini ${avatar.price} $currencyName karsiliginda almak istiyor musun?',
              textAlign: TextAlign.center,
            ),
            if (!canAfford) ...[
              const SizedBox(height: 12),
              Text(
                'Yeterli $currencyName yok!',
                style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('IPTAL'),
          ),
          if (canAfford)
            ElevatedButton(
              onPressed: () async {
                final success = await userProvider.purchaseAvatar(avatar);
                if (ctx.mounted) {
                  Navigator.pop(ctx);
                  if (success) {
                    _showPurchaseSuccessDialog(context, avatar, userProvider);
                  }
                }
              },
              child: const Text('SATIN AL'),
            ),
        ],
      ),
    );
  }

  void _showPurchaseSuccessDialog(
    BuildContext context,
    Avatar avatar,
    UserProvider userProvider,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tebrikler!'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 80,
              height: 80,
              child: ClipOval(
                child: Transform.scale(
                  scale: 1.08,
                  child: Image.asset(
                    avatar.assetPath,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text('${avatar.name} satin alindi!'),
            const SizedBox(height: 8),
            const Text('Hemen kullanmak ister misin?'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('SONRA'),
          ),
          ElevatedButton(
            onPressed: () {
              userProvider.selectAvatar(avatar.id);
              Navigator.pop(ctx);
            },
            child: const Text('KULLAN'),
          ),
        ],
      ),
    );
  }

  // Tema Tab - Tüm temaları göster
  Widget _buildThemeTab() {
    final themes = GameTheme.getAllThemes();

    return Consumer<UserProvider>(
      builder: (context, userProvider, child) {
        return GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.85,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
          ),
          itemCount: themes.length,
          itemBuilder: (context, index) {
            final theme = themes[index];
            final isOwned = userProvider.ownsTheme(theme.id);
            final isSelected = userProvider.user.currentTheme == theme.id;

            return _buildThemeCard(
              context,
              theme,
              isOwned,
              isSelected,
              userProvider,
            );
          },
        );
      },
    );
  }

  // Altın Tab - Altın paketleri ve reklam
  Widget _buildGoldTab() {
    return Consumer<UserProvider>(
      builder: (context, userProvider, child) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Reklam izle bölümü — VIP kullanıcılara gösterilmez
              if (!userProvider.user.isVip)
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.amber.shade400, Colors.orange.shade600],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const Icon(Icons.video_library,
                          size: 48, color: Colors.white),
                      const SizedBox(height: 12),
                      const Text(
                        'Reklam İzle',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '+25 Altın Kazan',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white.withValues(alpha: 0.9),
                        ),
                      ),
                      const SizedBox(height: 8),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => _watchAdForGold(context, userProvider),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.orange.shade700,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 32,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'İZLE VE KAZAN',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              if (!userProvider.user.isVip)
              const SizedBox(height: 24),

              // Altın paketleri başlık
              const Text(
                'Elmas ile Altın Al',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              // Altın paketleri
              _buildGoldPackage(
                context,
                userProvider,
                gems: 10,
                gold: 150,
                label: 'Kucuk Kese',
              ),
              const SizedBox(height: 12),
              _buildGoldPackage(
                context,
                userProvider,
                gems: 20,
                gold: 400,
                label: 'Orta Kese',
              ),
              const SizedBox(height: 12),
              _buildGoldPackage(
                context,
                userProvider,
                gems: 40,
                gold: 1000,
                label: 'Buyuk Kese',
                popular: true,
              ),
              const SizedBox(height: 12),
              _buildGoldPackage(
                context,
                userProvider,
                gems: 80,
                gold: 2500,
                label: 'Hazine Sandigi',
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildGoldPackage(
    BuildContext context,
    UserProvider userProvider, {
    required int gems,
    required int gold,
    required String label,
    int bonus = 0,
    bool popular = false,
  }) {
    final totalGold = gold + bonus;
    final canAfford = userProvider.user.diamond >= gems;

    return Card(
      elevation: popular ? 8 : 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: popular
            ? BorderSide(color: Colors.amber, width: 2)
            : BorderSide.none,
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: canAfford
            ? () => _purchaseGoldWithGems(context, userProvider, gems, totalGold)
            : null,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.amber.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.monetization_on,
                    size: 32, color: Colors.amber),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$totalGold Altın',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.amber.shade700,
                      ),
                    ),
                    if (bonus > 0)
                      Text(
                        '+$bonus Bonus',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.green.shade700,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                  ],
                ),
              ),
              Column(
                children: [
                  Row(
                    children: [
                      const Icon(Icons.diamond, size: 20, color: Colors.blue),
                      const SizedBox(width: 4),
                      Text(
                        '$gems',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  if (!canAfford)
                    Text(
                      'Yetersiz',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.red.shade700,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Elmas Tab - Gerçek parayla satın alma
  Widget _buildGemTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Elmas Paketleri',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Gerçek parayla satın alın',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 16),

          // Elmas paketleri
          _buildGemPackage(
            context,
            gems: 50,
            price: '₺34,99',
            label: 'Bir Avuc Elmas',
            productId: 'gems-50',
          ),
          const SizedBox(height: 12),
          _buildGemPackage(
            context,
            gems: 120,
            price: '₺69,99',
            label: 'Elmas Kesesi',
            productId: 'gems-120',
            bonus: 24,
          ),
          const SizedBox(height: 12),
          _buildGemPackage(
            context,
            gems: 300,
            price: '₺149,99',
            label: 'Elmas Sandigi',
            productId: 'gems-300',
            bonus: 150,
            popular: true,
          ),
          const SizedBox(height: 12),
          _buildGemPackage(
            context,
            gems: 800,
            price: '₺299,99',
            label: 'Elmas Hazinesi',
            productId: 'gems-800',
            bonus: 300,
          ),
        ],
      ),
    );
  }

  Widget _buildGemPackage(
    BuildContext context, {
    required int gems,
    required String price,
    required String label,
    required String productId,
    int bonus = 0,
    bool popular = false,
  }) {
    final totalGems = gems + bonus;

    return Card(
      elevation: popular ? 8 : 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: popular
            ? BorderSide(color: Colors.blue, width: 2)
            : BorderSide.none,
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _purchaseGemPackage(context, productId, totalGems),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child:
                    const Icon(Icons.diamond, size: 32, color: Colors.blue),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$totalGems Elmas',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue.shade700,
                      ),
                    ),
                    if (bonus > 0)
                      Text(
                        '+$bonus Bonus',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.green.shade700,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                  ],
                ),
              ),
              Text(
                price,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _watchAdForGold(BuildContext context, UserProvider userProvider) async {
    final adService = AdService();
    if (!adService.isRewardedAdReady) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Reklam yükleniyor, lütfen bekleyin...')),
        );
      }
      return;
    }

    await adService.showRewardedAd(
      onRewarded: () async {
        final success = await userProvider.watchAd();
        if (success && context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Tebrikler! +25 altın kazandınız!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      },
    );
  }

  void _purchaseGoldWithGems(
    BuildContext context,
    UserProvider userProvider,
    int gems,
    int gold,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Altın Satın Al'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.monetization_on, size: 64, color: Colors.amber),
            const SizedBox(height: 16),
            Text(
              '$gems elmas karşılığında $gold altın satın almak istiyor musunuz?',
              textAlign: TextAlign.center,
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
              userProvider.spendDiamond(gems);
              userProvider.addGold(gold);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('$gold altın satın alındı!'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text('SATIN AL'),
          ),
        ],
      ),
    );
  }

  void _purchaseGemPackage(BuildContext context, String productId, int totalGems) async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);

    // Yükleniyor göstergesi
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    final result = await userProvider.purchaseGems(productId);

    if (context.mounted) {
      Navigator.pop(context); // Loading dialog kapat
    }

    if (result != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Tebrikler! +$result elmas hesabınıza eklendi!'),
          backgroundColor: Colors.green,
        ),
      );
    } else if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Satın alma işlemi tamamlanamadı.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _buildThemeCard(
    BuildContext context,
    GameTheme theme,
    bool isOwned,
    bool isSelected,
    UserProvider userProvider,
  ) {
    return Card(
      elevation: isSelected ? 8 : 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: isSelected
            ? BorderSide(
                color: Theme.of(context).colorScheme.primary,
                width: 3,
              )
            : BorderSide.none,
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _handleThemeTap(context, theme, isOwned, userProvider),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // Tema ikonu
              Text(
                theme.icon,
                style: const TextStyle(fontSize: 36),
              ),

              // Tema adı
              Text(
                theme.name,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),

              // Renk önizlemesi
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      color: theme.colors.primaryColor,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      color: theme.colors.backgroundColor,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      color: theme.colors.secondaryColor,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                  ),
                ],
              ),

              // Durum butonu
              if (isSelected)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.green,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'SEÇİLİ',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 10,
                    ),
                  ),
                )
              else if (isOwned)
                ElevatedButton(
                  onPressed: () => userProvider.selectTheme(theme.id),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    minimumSize: Size.zero,
                  ),
                  child: const Text('SEÇ', style: TextStyle(fontSize: 11)),
                )
              else if (theme.isFree)
                ElevatedButton(
                  onPressed: () => _purchaseTheme(context, theme, userProvider),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    minimumSize: Size.zero,
                  ),
                  child: const Text('ÜCRETSİZ', style: TextStyle(fontSize: 10)),
                )
              else
                ElevatedButton(
                  onPressed: () => _purchaseTheme(context, theme, userProvider),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    minimumSize: Size.zero,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        theme.goldCost > 0
                            ? Icons.monetization_on
                            : Icons.diamond,
                        size: 12,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        theme.goldCost > 0
                            ? '${theme.goldCost}'
                            : '${theme.gemCost}',
                        style: const TextStyle(fontSize: 10),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _handleThemeTap(
    BuildContext context,
    GameTheme theme,
    bool isOwned,
    UserProvider userProvider,
  ) {
    if (isOwned) {
      userProvider.selectTheme(theme.id);
    } else {
      _purchaseTheme(context, theme, userProvider);
    }
  }

  void _purchaseTheme(
    BuildContext context,
    GameTheme theme,
    UserProvider userProvider,
  ) {
    // Ücretsizse direkt al
    if (theme.isFree) {
      userProvider.purchaseTheme(theme);
      return;
    }

    // Yeterli para var mı kontrol et
    final canAffordGold =
        theme.goldCost > 0 && userProvider.user.gold >= theme.goldCost;
    final canAffordGem =
        theme.gemCost > 0 && userProvider.user.diamond >= theme.gemCost;

    if (!canAffordGold && !canAffordGem) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            theme.goldCost > 0
                ? 'Yetersiz altın! ${theme.goldCost} altın gerekli.'
                : 'Yetersiz elmas! ${theme.gemCost} elmas gerekli.',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Satın alma onayı
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(theme.name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              theme.icon,
              style: const TextStyle(fontSize: 64),
            ),
            const SizedBox(height: 16),
            Text(
              theme.goldCost > 0
                  ? '${theme.goldCost} altın karşılığında bu temayı satın almak istiyor musunuz?'
                  : '${theme.gemCost} elmas karşılığında bu temayı satın almak istiyor musunuz?',
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('İPTAL'),
          ),
          ElevatedButton(
            onPressed: () async {
              final success = await userProvider.purchaseTheme(theme);
              if (context.mounted) {
                Navigator.pop(context);
                if (success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${theme.name} teması satın alındı!'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              }
            },
            child: const Text('SATIN AL'),
          ),
        ],
      ),
    );
  }
}
