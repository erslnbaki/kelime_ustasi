import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/supabase_service.dart';
import '../widgets/framed_avatar.dart';
import '../models/avatar.dart';
import 'player_profile_screen.dart' show showPlayerProfile;
import 'chat_screen.dart';

class FriendsScreen extends StatefulWidget {
  const FriendsScreen({super.key});

  @override
  State<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends State<FriendsScreen> with SingleTickerProviderStateMixin {
  final _supabase = SupabaseService();
  late TabController _tabController;

  String? _myFriendCode;
  List<Map<String, dynamic>> _friends = [];
  List<Map<String, dynamic>> _pendingRequests = [];
  bool _isLoading = true;
  final _codeController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    final results = await Future.wait([
      _supabase.getFriendCode(),
      _supabase.getFriends(),
      _supabase.getPendingRequests(),
    ]);

    if (mounted) {
      setState(() {
        _myFriendCode = results[0] as String?;
        _friends = results[1] as List<Map<String, dynamic>>;
        _pendingRequests = results[2] as List<Map<String, dynamic>>;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Arkadaslar'),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: 'Arkadaslarim (${_friends.length})'),
            Tab(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Istekler'),
                  if (_pendingRequests.isNotEmpty) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${_pendingRequests.length}',
                        style: const TextStyle(color: Colors.white, fontSize: 11),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Arkadas kodu ve ekleme bolumu
                _buildFriendCodeSection(theme),
                const Divider(height: 1),
                // Tab icerik
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildFriendsList(),
                      _buildPendingList(),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildFriendCodeSection(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Benim kodum
          Row(
            children: [
              Text(
                'Kodun: ',
                style: TextStyle(
                  fontSize: 14,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
              Text(
                _myFriendCode ?? '...',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 3,
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.copy, size: 20),
                onPressed: _myFriendCode != null
                    ? () {
                        Clipboard.setData(ClipboardData(text: _myFriendCode!));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Kod kopyalandi!')),
                        );
                      }
                    : null,
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Arkadas ekle
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _codeController,
                  textCapitalization: TextCapitalization.characters,
                  maxLength: 6,
                  decoration: InputDecoration(
                    hintText: 'Arkadas kodu gir',
                    counterText: '',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: _addFriend,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                ),
                child: const Text('Ekle'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFriendsList() {
    if (_friends.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.people_outline, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('Henuz arkadas eklemedin', style: TextStyle(color: Colors.grey, fontSize: 16)),
            SizedBox(height: 8),
            Text('Kodunu paylas veya arkadas kodu gir!', style: TextStyle(color: Colors.grey, fontSize: 13)),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView.builder(
        itemCount: _friends.length,
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemBuilder: (context, index) {
          final friend = _friends[index];
          final avatar = Avatar.getById(friend['avatar_id'] ?? 'sevimli_kitap_kurdu');

          return ListTile(
            leading: avatar != null
                ? FramedAvatar(avatar: avatar, size: 44)
                : const CircleAvatar(child: Icon(Icons.person)),
            title: Text(
              friend['display_name'] ?? 'Oyuncu',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text('Seviye ${friend['level'] ?? 1} • Haftalik: ${friend['weekly_score'] ?? 0}'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: Icon(Icons.chat_bubble_outline, color: Theme.of(context).colorScheme.primary),
                  onPressed: () {
                    if (friend['id'] != null) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ChatScreen(
                            friendId: friend['id'],
                            friendName: friend['display_name'] ?? 'Oyuncu',
                          ),
                        ),
                      );
                    }
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.person_remove, color: Colors.red),
                  onPressed: () => _removeFriend(friend),
                ),
              ],
            ),
            onTap: () {
              if (friend['id'] != null) {
                showPlayerProfile(context, friend['id']);
              }
            },
          );
        },
      ),
    );
  }

  Widget _buildPendingList() {
    if (_pendingRequests.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.mail_outline, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('Bekleyen istek yok', style: TextStyle(color: Colors.grey, fontSize: 16)),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView.builder(
        itemCount: _pendingRequests.length,
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemBuilder: (context, index) {
          final request = _pendingRequests[index];
          final profile = request['profiles'] as Map<String, dynamic>?;
          final avatar = Avatar.getById(profile?['avatar_id'] ?? 'sevimli_kitap_kurdu');

          return ListTile(
            leading: avatar != null
                ? FramedAvatar(avatar: avatar, size: 44)
                : const CircleAvatar(child: Icon(Icons.person)),
            title: Text(
              profile?['display_name'] ?? 'Oyuncu',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text('Seviye ${profile?['level'] ?? 1}'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.check_circle, color: Colors.green, size: 28),
                  onPressed: () => _acceptRequest(request['id']),
                ),
                IconButton(
                  icon: const Icon(Icons.cancel, color: Colors.red, size: 28),
                  onPressed: () => _rejectRequest(request['id']),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _addFriend() async {
    final code = _codeController.text.trim().toUpperCase();
    if (code.isEmpty || code.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gecerli bir kod girin')),
      );
      return;
    }

    if (code == _myFriendCode) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kendi kodunuzu giremezsiniz')),
      );
      return;
    }

    final user = await _supabase.findUserByFriendCode(code);
    if (user == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Kullanici bulunamadi')),
        );
      }
      return;
    }

    final success = await _supabase.sendFriendRequest(user['id']);
    if (mounted) {
      if (success) {
        _codeController.clear();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${user['display_name']} adli kullaniciya istek gonderildi!')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Istek gonderilemedi (zaten arkadassiniz veya istek var)')),
        );
      }
    }
  }

  Future<void> _acceptRequest(String friendshipId) async {
    final success = await _supabase.acceptFriendRequest(friendshipId);
    if (success) {
      await _loadData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Arkadaslik kabul edildi!'), backgroundColor: Colors.green),
        );
      }
    }
  }

  Future<void> _rejectRequest(String friendshipId) async {
    final success = await _supabase.removeFriendship(friendshipId);
    if (success) {
      await _loadData();
    }
  }

  Future<void> _removeFriend(Map<String, dynamic> friend) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Arkadasi Kaldir'),
        content: Text('${friend['display_name']} arkadasliktan kaldirilsin mi?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Iptal')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Kaldir', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final success = await _supabase.removeFriendship(friend['friendship_id']);
      if (success) {
        await _loadData();
      }
    }
  }
}
