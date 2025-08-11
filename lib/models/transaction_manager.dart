import 'package:flutter/foundation.dart';
import 'package:vegasverse/services/storage_service.dart';

class TransactionManager extends ChangeNotifier {
  final StorageService _storage = StorageService();
  
  int _credits = 1000; // Starting amount
  int _gems = 50;
  List<Transaction> _history = [];
  
  // Getters
  int get credits => _credits;
  int get gems => _gems;
  List<Transaction> get history => _history;
  
  Future<void> initialize() async {
    _credits = await _storage.getInt('credits') ?? 1000;
    _gems = await _storage.getInt('gems') ?? 50;
    // Load transaction history from storage
    notifyListeners();
  }
  
  Future<bool> deductCredits(int amount, String reason) async {
    if (_credits >= amount) {
      _credits -= amount;
      await _storage.setInt('credits', _credits);
      
      _history.add(Transaction(
        amount: -amount,
        currency: 'credits',
        reason: reason,
        timestamp: DateTime.now(),
      ));
      
      notifyListeners();
      return true;
    }
    return false;
  }
  
  Future<void> addCredits(int amount, String reason) async {
    _credits += amount;
    await _storage.setInt('credits', _credits);
    
    _history.add(Transaction(
      amount: amount,
      currency: 'credits',
      reason: reason,
      timestamp: DateTime.now(),
    ));
    
    notifyListeners();
  }
  
  Future<bool> deductGems(int amount, String reason) async {
    if (_gems >= amount) {
      _gems -= amount;
      await _storage.setInt('gems', _gems);
      
      _history.add(Transaction(
        amount: -amount,
        currency: 'gems',
        reason: reason,
        timestamp: DateTime.now(),
      ));
      
      notifyListeners();
      return true;
    }
    return false;
  }
  
  Future<void> addGems(int amount, String reason) async {
    _gems += amount;
    await _storage.setInt('gems', _gems);
    
    _history.add(Transaction(
      amount: amount,
      currency: 'gems',
      reason: reason,
      timestamp: DateTime.now(),
    ));
    
    notifyListeners();
  }
  
  // Blackjack specific payouts
  Future<void> processBlackjackWin(Map<String, int> winnings) async {
    int totalWin = 0;
    
    winnings.forEach((betType, amount) {
      totalWin += amount;
    });
    
    if (totalWin > 0) {
      await addCredits(totalWin, 'Blackjack Win');
    }
  }
  
  Future<void> processBlackjackLoss(Map<String, int> losses) async {
    int totalLoss = 0;
    
    losses.forEach((betType, amount) {
      totalLoss += amount;
    });
    
    if (totalLoss > 0) {
      await deductCredits(totalLoss, 'Blackjack Loss');
    }
  }
  
  // Daily rewards
  Future<void> claimDailyReward(int day) async {
    int creditReward = day * 100;
    int gemReward = day >= 7 ? 10 : 0;
    
    await addCredits(creditReward, 'Daily Reward Day $day');
    if (gemReward > 0) {
      await addGems(gemReward, 'Daily Reward Bonus');
    }
    
    await _storage.setString('lastDailyReward', DateTime.now().toIso8601String());
  }
  
  Future<bool> canClaimDailyReward() async {
    String? lastClaim = await _storage.getString('lastDailyReward');
    if (lastClaim == null) return true;
    
    DateTime lastClaimDate = DateTime.parse(lastClaim);
    DateTime now = DateTime.now();
    
    return now.difference(lastClaimDate).inDays >= 1;
  }
}

class Transaction {
  final int amount;
  final String currency;
  final String reason;
  final DateTime timestamp;
  
  Transaction({
    required this.amount,
    required this.currency,
    required this.reason,
    required this.timestamp,
  });
}