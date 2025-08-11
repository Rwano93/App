import 'package:flutter/foundation.dart';
import 'package:vegasverse/services/storage_service.dart';

class UserModel extends ChangeNotifier {
  final StorageService _storage = StorageService();
  
  String _username = '';
  String _email = '';
  bool _isGuest = false;
  bool _isFirstLaunch = true;
  int _level = 1;
  int _xp = 0;
  int _avatar = 0;
  List<String> _badges = [];
  
  // Getters
  String get username => _username;
  String get email => _email;
  bool get isGuest => _isGuest;
  bool get isFirstLaunch => _isFirstLaunch;
  int get level => _level;
  int get xp => _xp;
  int get avatar => _avatar;
  List<String> get badges => _badges;
  bool get isLoggedIn => _username.isNotEmpty;
  
  Future<void> loadUser() async {
    _isFirstLaunch = await _storage.getBool('isFirstLaunch') ?? true;
    _username = await _storage.getString('username') ?? '';
    _email = await _storage.getString('email') ?? '';
    _isGuest = await _storage.getBool('isGuest') ?? false;
    _level = await _storage.getInt('level') ?? 1;
    _xp = await _storage.getInt('xp') ?? 0;
    _avatar = await _storage.getInt('avatar') ?? 0;
    _badges = await _storage.getStringList('badges') ?? [];
    notifyListeners();
  }
  
  Future<void> createGuestAccount() async {
    _username = 'Player${DateTime.now().millisecondsSinceEpoch % 10000}';
    _isGuest = true;
    _isFirstLaunch = false;
    _level = 1;
    _xp = 0;
    _avatar = 0;
    _badges = [];
    
    await _saveUserData();
    notifyListeners();
  }
  
  Future<void> loginUser(String email, String username) async {
    _email = email;
    _username = username;
    _isGuest = false;
    _isFirstLaunch = false;
    
    await _saveUserData();
    notifyListeners();
  }
  
  Future<void> signupUser(String email, String username) async {
    _email = email;
    _username = username;
    _isGuest = false;
    _isFirstLaunch = false;
    _level = 1;
    _xp = 0;
    _avatar = 0;
    _badges = [];
    
    await _saveUserData();
    notifyListeners();
  }
  
  Future<void> updateAvatar(int avatarIndex) async {
    _avatar = avatarIndex;
    await _storage.setInt('avatar', _avatar);
    notifyListeners();
  }
  
  Future<void> addXP(int amount) async {
    _xp += amount;
    int newLevel = (_xp / 1000).floor() + 1;
    
    if (newLevel > _level) {
      _level = newLevel;
      _badges.add('Level $_level');
      // Award level up rewards via TransactionManager
    }
    
    await _saveUserData();
    notifyListeners();
  }
  
  Future<void> addBadge(String badge) async {
    if (!_badges.contains(badge)) {
      _badges.add(badge);
      await _storage.setStringList('badges', _badges);
      notifyListeners();
    }
  }
  
  Future<void> logout() async {
    _username = '';
    _email = '';
    _isGuest = false;
    _level = 1;
    _xp = 0;
    _avatar = 0;
    _badges = [];
    
    await _storage.clear();
    notifyListeners();
  }
  
  Future<void> _saveUserData() async {
    await _storage.setBool('isFirstLaunch', false);
    await _storage.setString('username', _username);
    await _storage.setString('email', _email);
    await _storage.setBool('isGuest', _isGuest);
    await _storage.setInt('level', _level);
    await _storage.setInt('xp', _xp);
    await _storage.setInt('avatar', _avatar);
    await _storage.setStringList('badges', _badges);
  }
}