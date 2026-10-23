import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'providers/game_provider.dart';
import 'providers/user_provider.dart';
import 'providers/theme_provider.dart';
import 'services/supabase_service.dart';
import 'services/revenue_cat_service.dart';
import 'services/notification_service.dart';
import 'services/ad_service.dart';
import 'services/play_games_service.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'main_screen.dart';
import 'screens/auth_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Supabase başlatma
  await Supabase.initialize(
    url: 'https://yyjllyuizbbrhulwnpay.supabase.co',
    anonKey: 'sb_publishable_j0aRtzadzQOhfmKBSv9M5w_pCW9Linr',
  );

  // Otomatik anonim giris YAPILMIYOR — AuthScreen'de kullanici secer

  // RevenueCat başlatma
  await RevenueCatService().initialize();

  // Timezone ve bildirim servisi başlatma
  tz.initializeTimeZones();
  await NotificationService().initialize();

  // AdMob başlatma
  await AdService().initialize();

  // Google Play Games Services başlatma
  await PlayGamesService().initialize();

  // Kullanici zaten giris yapmis mi kontrol et
  final isAuthenticated = SupabaseService().isAuthenticated;

  runApp(KelimeUstasiApp(isAuthenticated: isAuthenticated));
}

class KelimeUstasiApp extends StatelessWidget {
  final bool isAuthenticated;

  const KelimeUstasiApp({super.key, required this.isAuthenticated});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => GameProvider()),
        ChangeNotifierProxyProvider<UserProvider, AppThemeProvider>(
          create: (_) => AppThemeProvider(),
          update: (_, userProvider, themeProvider) {
            // Kullanıcının tema değişikliğini dinle ve uygula
            final userTheme = userProvider.user.currentTheme;
            if (userTheme != null && themeProvider != null) {
              themeProvider.syncWithUserTheme(userTheme);
            }
            return themeProvider ?? AppThemeProvider();
          },
        ),
      ],
      child: Consumer<AppThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            title: 'Kelime Ustası',
            debugShowCheckedModeBanner: false,
            theme: themeProvider.getThemeData(),
            home: isAuthenticated ? const MainScreen() : const AuthScreen(),
          );
        },
      ),
    );
  }
}
