import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_sign_in/google_sign_in.dart';

class SupabaseService {
  static final SupabaseService _instance = SupabaseService._internal();
  factory SupabaseService() => _instance;
  SupabaseService._internal();

  // Google Cloud Console > OAuth 2.0 > Web client ID
  // Supabase Dashboard > Auth > Google provider'a da bu girilecek
  static const String _webClientId = '314237273861-g5kquub85eggrdju4dqan62j3vgjfu7j.apps.googleusercontent.com';

  SupabaseClient get _client => Supabase.instance.client;

  bool get isAuthenticated => _client.auth.currentUser != null;
  String? get userId => _client.auth.currentUser?.id;

  // Kullanici Google ile mi giris yapmis?
  bool get isGoogleUser {
    final user = _client.auth.currentUser;
    if (user == null) return false;
    return user.appMetadata['provider'] == 'google' ||
        (user.identities?.any((i) => i.provider == 'google') ?? false);
  }

  // Google ile kullanicinin e-posta adresi
  String? get userEmail => _client.auth.currentUser?.email;

  // Anonim giriş yap
  Future<void> signInAnonymously() async {
    if (isAuthenticated) return;

    try {
      await _client.auth.signInAnonymously();
    } catch (e) {
      print('Anonim giriş hatası: $e');
    }
  }

  // Google ile giriş yap
  String? lastError;

  Future<bool> signInWithGoogle() async {
    lastError = null;
    try {
      final GoogleSignIn googleSignIn = GoogleSignIn(
        serverClientId: _webClientId,
      );

      final googleUser = await googleSignIn.signIn();
      if (googleUser == null) {
        lastError = 'Kullanıcı girişi iptal etti';
        return false;
      }

      final googleAuth = await googleUser.authentication;
      final idToken = googleAuth.idToken;
      final accessToken = googleAuth.accessToken;

      if (idToken == null) {
        lastError = 'Google idToken alınamadı';
        return false;
      }

      // Mevcut anonim oturumu kapat
      // Boylece signInWithIdToken eski Google hesabina dogrudan giris yapar
      // (anonim hesaba baglamaya calismaz)
      if (_client.auth.currentUser != null) {
        await _client.auth.signOut();
      }

      await _client.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: idToken,
        accessToken: accessToken,
      );

      return true;
    } catch (e) {
      lastError = e.toString();
      print('Google giriş hatası: $e');
      return false;
    }
  }

  // Hesaptan tamamen cikis yap (giris ekranina donmek icin)
  Future<void> signOut() async {
    try {
      final GoogleSignIn googleSignIn = GoogleSignIn();
      await googleSignIn.signOut();
      await _client.auth.signOut();
    } catch (e) {
      print('Çıkış hatası: $e');
    }
  }

  // Tum kullanici verisini Supabase'e kaydet
  Future<void> saveUserData(Map<String, dynamic> userData) async {
    if (!isAuthenticated) return;

    try {
      await _client.from('profiles').upsert({
        'id': userId!,
        'user_data': userData,
        'updated_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      print('Kullanıcı verisi kaydetme hatası: $e');
    }
  }

  // Supabase'den kullanici verisini yukle
  Future<Map<String, dynamic>?> loadUserData() async {
    if (!isAuthenticated) return null;

    try {
      final data = await _client
          .from('profiles')
          .select('user_data')
          .eq('id', userId!)
          .single();

      if (data['user_data'] != null) {
        return Map<String, dynamic>.from(data['user_data']);
      }
      return null;
    } catch (e) {
      print('Kullanıcı verisi yükleme hatası: $e');
      return null;
    }
  }

  // Profil senkronize et (upsert: yoksa oluşturur, varsa günceller)
  Future<void> syncProfile({
    required String avatarId,
    required int level,
    String? displayName,
    int? currentLeague,
  }) async {
    if (!isAuthenticated) return;

    try {
      final data = <String, dynamic>{
        'id': userId!,
        'avatar_id': avatarId,
        'level': level,
        'current_league': currentLeague ?? 1,
        'updated_at': DateTime.now().toIso8601String(),
      };
      if (displayName != null && displayName.isNotEmpty) {
        data['display_name'] = displayName;
      }
      await _client.from('profiles').upsert(data);
    } catch (e) {
      print('Profil senkronizasyon hatası: $e');
    }
  }

  // İsim güncelle
  Future<void> updateDisplayName(String name) async {
    if (!isAuthenticated) return;

    try {
      await _client.from('profiles').update({
        'display_name': name,
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', userId!);
    } catch (e) {
      print('İsim güncelleme hatası: $e');
    }
  }

  // Haftalık skora XP ekle
  Future<void> addWeeklyScore(int xp) async {
    if (!isAuthenticated) return;

    try {
      await _client.rpc('add_weekly_score', params: {
        'user_id': userId,
        'score_to_add': xp,
      });
    } catch (e) {
      try {
        final current = await _client
            .from('profiles')
            .select('weekly_score')
            .eq('id', userId!)
            .single();
        final newScore = (current['weekly_score'] as int? ?? 0) + xp;
        await _client.from('profiles').update({
          'weekly_score': newScore,
          'updated_at': DateTime.now().toIso8601String(),
        }).eq('id', userId!);
      } catch (e2) {
        print('Weekly score güncelleme hatası: $e2');
      }
    }
  }

  // Oyun istatistiklerini güncelle
  Future<void> updateGameStats({required bool won}) async {
    if (!isAuthenticated) return;

    try {
      final current = await _client
          .from('profiles')
          .select('total_games, total_wins')
          .eq('id', userId!)
          .single();

      final totalGames = (current['total_games'] as int? ?? 0) + 1;
      final totalWins = (current['total_wins'] as int? ?? 0) + (won ? 1 : 0);

      await _client.from('profiles').update({
        'total_games': totalGames,
        'total_wins': totalWins,
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', userId!);
    } catch (e) {
      print('İstatistik güncelleme hatası: $e');
    }
  }

  // Lig bazlı sıralama getir (top 50)
  Future<List<Map<String, dynamic>>> getLeaderboard(int league) async {
    try {
      final data = await _client
          .from('profiles')
          .select('id, display_name, avatar_id, level, weekly_score')
          .eq('current_league', league)
          .order('weekly_score', ascending: false)
          .limit(50);

      return List<Map<String, dynamic>>.from(data);
    } catch (e) {
      print('Leaderboard getirme hatası: $e');
      return [];
    }
  }

  // Kullanıcının kendi sırasını getir
  Future<int> getUserRank() async {
    if (!isAuthenticated) return -1;

    try {
      final profile = await _client
          .from('profiles')
          .select('current_league, weekly_score')
          .eq('id', userId!)
          .single();

      final league = profile['current_league'] as int;
      final userScore = profile['weekly_score'] as int;

      final result = await _client
          .from('profiles')
          .select()
          .eq('current_league', league)
          .gt('weekly_score', userScore)
          .count(CountOption.exact);

      return (result.count ?? 0) + 1;
    } catch (e) {
      print('Sıralama getirme hatası: $e');
      return -1;
    }
  }

  // Kullanıcının profil bilgisini getir
  Future<Map<String, dynamic>?> getUserProfile() async {
    if (!isAuthenticated) return null;

    try {
      final data = await _client
          .from('profiles')
          .select()
          .eq('id', userId!)
          .single();

      return data;
    } catch (e) {
      print('Profil getirme hatası: $e');
      return null;
    }
  }

  // Belirli bir kullanicinin profil bilgisini getir (siralamada profil goruntuleme icin)
  Future<Map<String, dynamic>?> getProfileById(String userId) async {
    try {
      final data = await _client
          .from('profiles')
          .select('id, display_name, avatar_id, level, current_league, weekly_score, total_games, total_wins')
          .eq('id', userId)
          .single();
      return data;
    } catch (e) {
      print('Profil getirme hatasi: $e');
      return null;
    }
  }

  // Ligdeki toplam oyuncu sayısı
  Future<int> getLeaguePlayerCount(int league) async {
    try {
      final result = await _client
          .from('profiles')
          .select()
          .eq('current_league', league)
          .count(CountOption.exact);

      return result.count ?? 0;
    } catch (e) {
      print('Oyuncu sayısı hatası: $e');
      return 0;
    }
  }

  // ========== ARKADAS SISTEMI ==========

  // Kullanicinin arkadas kodunu getir veya olustur
  Future<String?> getFriendCode() async {
    if (!isAuthenticated) return null;

    try {
      final data = await _client
          .from('profiles')
          .select('friend_code')
          .eq('id', userId!)
          .single();

      if (data['friend_code'] != null) {
        return data['friend_code'] as String;
      }

      // Kod yoksa olustur
      final code = await _client.rpc('generate_friend_code');
      await _client.from('profiles').update({
        'friend_code': code,
      }).eq('id', userId!);

      return code as String;
    } catch (e) {
      print('Arkadas kodu hatasi: $e');
      return null;
    }
  }

  // Arkadas kodu ile kullanici bul
  Future<Map<String, dynamic>?> findUserByFriendCode(String code) async {
    try {
      final data = await _client
          .from('profiles')
          .select('id, display_name, avatar_id, level')
          .eq('friend_code', code.toUpperCase())
          .maybeSingle();
      return data;
    } catch (e) {
      print('Kullanici arama hatasi: $e');
      return null;
    }
  }

  // Arkadaslik istegi gonder
  Future<bool> sendFriendRequest(String friendId) async {
    if (!isAuthenticated) return false;
    if (friendId == userId) return false;

    try {
      await _client.from('friendships').insert({
        'user_id': userId,
        'friend_id': friendId,
        'status': 'pending',
      });
      return true;
    } catch (e) {
      print('Arkadaslik istegi hatasi: $e');
      return false;
    }
  }

  // Arkadaslik istegini kabul et
  Future<bool> acceptFriendRequest(String friendshipId) async {
    if (!isAuthenticated) return false;

    try {
      await _client.from('friendships').update({
        'status': 'accepted',
      }).eq('id', friendshipId);
      return true;
    } catch (e) {
      print('Kabul hatasi: $e');
      return false;
    }
  }

  // Arkadasligi sil / istegi reddet
  Future<bool> removeFriendship(String friendshipId) async {
    if (!isAuthenticated) return false;

    try {
      await _client.from('friendships').delete().eq('id', friendshipId);
      return true;
    } catch (e) {
      print('Silme hatasi: $e');
      return false;
    }
  }

  // Bekleyen arkadaslik isteklerini getir (bana gelenler)
  Future<List<Map<String, dynamic>>> getPendingRequests() async {
    if (!isAuthenticated) return [];

    try {
      final data = await _client
          .from('friendships')
          .select('id, user_id, created_at, profiles!friendships_user_id_fkey(display_name, avatar_id, level)')
          .eq('friend_id', userId!)
          .eq('status', 'pending')
          .order('created_at', ascending: false);

      return List<Map<String, dynamic>>.from(data);
    } catch (e) {
      print('Bekleyen istekler hatasi: $e');
      return [];
    }
  }

  // Arkadaslarimi getir (kabul edilmis)
  Future<List<Map<String, dynamic>>> getFriends() async {
    if (!isAuthenticated) return [];

    try {
      // Ben gonderdim, kabul edildi
      final sent = await _client
          .from('friendships')
          .select('id, friend_id, profiles!friendships_friend_id_fkey(id, display_name, avatar_id, level, weekly_score)')
          .eq('user_id', userId!)
          .eq('status', 'accepted');

      // Bana gonderildi, kabul ettim
      final received = await _client
          .from('friendships')
          .select('id, user_id, profiles!friendships_user_id_fkey(id, display_name, avatar_id, level, weekly_score)')
          .eq('friend_id', userId!)
          .eq('status', 'accepted');

      final friends = <Map<String, dynamic>>[];

      for (final f in sent) {
        final profile = f['profiles'] as Map<String, dynamic>?;
        if (profile != null) {
          friends.add({
            'friendship_id': f['id'],
            ...profile,
          });
        }
      }

      for (final f in received) {
        final profile = f['profiles'] as Map<String, dynamic>?;
        if (profile != null) {
          friends.add({
            'friendship_id': f['id'],
            ...profile,
          });
        }
      }

      // Haftalik skora gore sirala
      friends.sort((a, b) => (b['weekly_score'] as int? ?? 0).compareTo(a['weekly_score'] as int? ?? 0));

      return friends;
    } catch (e) {
      print('Arkadaslar hatasi: $e');
      return [];
    }
  }

  // Iki kullanici arasindaki arkadaslik durumunu kontrol et
  // Donusu: null (yok), 'pending', 'accepted'
  Future<Map<String, dynamic>?> getFriendshipStatus(String otherUserId) async {
    if (!isAuthenticated) return null;

    try {
      // Ben gonderdim mi?
      final sent = await _client
          .from('friendships')
          .select('id, status')
          .eq('user_id', userId!)
          .eq('friend_id', otherUserId)
          .maybeSingle();

      if (sent != null) {
        return {'id': sent['id'], 'status': sent['status'], 'direction': 'sent'};
      }

      // Bana gonderilmis mi?
      final received = await _client
          .from('friendships')
          .select('id, status')
          .eq('user_id', otherUserId)
          .eq('friend_id', userId!)
          .maybeSingle();

      if (received != null) {
        return {'id': received['id'], 'status': received['status'], 'direction': 'received'};
      }

      return null;
    } catch (e) {
      print('Arkadaslik durumu hatasi: $e');
      return null;
    }
  }

  // ========== SOHBET SISTEMI ==========

  // Mesaj gonder
  Future<bool> sendMessage(String receiverId, String content) async {
    if (!isAuthenticated) return false;

    try {
      await _client.from('messages').insert({
        'sender_id': userId,
        'receiver_id': receiverId,
        'content': content,
      });
      return true;
    } catch (e) {
      print('Mesaj gonderme hatasi: $e');
      return false;
    }
  }

  // Iki kullanici arasindaki mesajlari getir (sayfalama destekli)
  Future<List<Map<String, dynamic>>> getMessages(String otherUserId, {int limit = 50, int offset = 0}) async {
    if (!isAuthenticated) return [];

    try {
      final data = await _client
          .from('messages')
          .select()
          .or('and(sender_id.eq.$userId,receiver_id.eq.$otherUserId),and(sender_id.eq.$otherUserId,receiver_id.eq.$userId)')
          .order('created_at', ascending: false)
          .range(offset, offset + limit - 1);

      return List<Map<String, dynamic>>.from(data);
    } catch (e) {
      print('Mesajlar hatasi: $e');
      return [];
    }
  }

  // Mesajlari okundu olarak isaretle
  Future<void> markMessagesAsRead(String senderId) async {
    if (!isAuthenticated) return;

    try {
      await _client
          .from('messages')
          .update({'is_read': true})
          .eq('sender_id', senderId)
          .eq('receiver_id', userId!)
          .eq('is_read', false);
    } catch (e) {
      print('Okundu isaretleme hatasi: $e');
    }
  }

  // Okunmamis mesaj sayisi (tum arkadaslardan)
  Future<int> getUnreadMessageCount() async {
    if (!isAuthenticated) return 0;

    try {
      final result = await _client
          .from('messages')
          .select()
          .eq('receiver_id', userId!)
          .eq('is_read', false)
          .count(CountOption.exact);

      return result.count;
    } catch (e) {
      print('Okunmamis mesaj sayisi hatasi: $e');
      return 0;
    }
  }

  // Belirli bir arkadastan okunmamis mesaj sayisi
  Future<int> getUnreadCountFrom(String senderId) async {
    if (!isAuthenticated) return 0;

    try {
      final result = await _client
          .from('messages')
          .select()
          .eq('sender_id', senderId)
          .eq('receiver_id', userId!)
          .eq('is_read', false)
          .count(CountOption.exact);

      return result.count;
    } catch (e) {
      return 0;
    }
  }

  // Mesajlari gercek zamanli dinle (Supabase Realtime)
  Stream<List<Map<String, dynamic>>> listenToMessages(String otherUserId) {
    return _client
        .from('messages')
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: true);
  }
}
