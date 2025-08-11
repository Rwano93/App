import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:provider/provider.dart';
import 'package:vegasverse/models/transaction_manager.dart';
import 'package:vegasverse/models/user_model.dart';
import 'package:vegasverse/screens/game_selection_screen.dart';
import 'package:vegasverse/widgets/blackjack_table.dart';
import 'package:vegasverse/widgets/betting_chips.dart';
import 'package:vegasverse/models/blackjack_game.dart';

class BlackjackScreen extends StatefulWidget {
  final TableTier tableTier;

  const BlackjackScreen({super.key, required this.tableTier});

  @override
  State<BlackjackScreen> createState() => _BlackjackScreenState();
}

class _BlackjackScreenState extends State<BlackjackScreen> 
    with TickerProviderStateMixin {
  late BlackjackGame _game;
  late AnimationController _dealController;
  late AnimationController _chipController;
  
  bool _showSideBetsInfo = false;
  int _selectedChipValue = 10;
  Map<String, int> _currentBets = {
    'main': 0,
    'perfectPairs': 0,
    'twentyOnePlusThree': 0,
    'insurance': 0,
  };

  late final List<ChipValue> _availableChips;

  @override
  void initState() {
    super.initState();
    _game = BlackjackGame();
    _dealController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );
    _chipController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _availableChips = [
      ChipValue(value: 1, color: Colors.white),
      ChipValue(value: 5, color: const Color(0xFFFF073A)),
      ChipValue(value: 10, color: const Color(0xFF0080FF)),
      ChipValue(value: 25, color: const Color(0xFF00FF80)),
      ChipValue(value: 50, color: const Color(0xFFFFD700)),
      ChipValue(value: 100, color: Colors.black),
    ];
  }

  @override
  void dispose() {
    _dealController.dispose();
    _chipController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D5016), // Table green
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          '${widget.tableTier.name} Blackjack',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline, color: Colors.white),
            onPressed: () => setState(() => _showSideBetsInfo = !_showSideBetsInfo),
          ),
        ],
      ),
      body: Stack(
        children: [
          _buildTableBackground(),
          _buildGameTable(),
          _buildBettingInterface(),
          if (_showSideBetsInfo) _buildSideBetsOverlay(),
        ],
      ),
    );
  }

  Widget _buildTableBackground() {
    return Container(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.center,
          colors: [
            Color(0xFF0D5016), // Center - lighter green
            Color(0xFF083010), // Edge - darker green
          ],
        ),
      ),
      child: CustomPaint(
        painter: TablePatternPainter(),
        size: Size.infinite,
      ),
    );
  }

  Widget _buildGameTable() {
    return Positioned(
      top: 60,
      left: 0,
      right: 0,
      bottom: 200,
      child: AnimationLimiter(
        child: Column(
          children: AnimationConfiguration.toStaggeredList(
            duration: const Duration(milliseconds: 600),
            childAnimationBuilder: (widget) => FadeInAnimation(
              child: SlideAnimation(
                verticalOffset: 30,
                child: widget,
              ),
            ),
            children: [
              _buildBalanceHeader(),
              const SizedBox(height: 20),
              Expanded(
                child: BlackjackTable(
                  game: _game,
                  dealController: _dealController,
                  onCardTap: _handleCardTap,
                ),
              ),
              _buildGameActions(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBalanceHeader() {
    return Consumer<TransactionManager>(
      builder: (context, transactionManager, child) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 20),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: const Color(0xFFFFD700).withValues(alpha: 0.3),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildBalanceItem(
                'Credits',
                '${transactionManager.credits}',
                Icons.monetization_on,
                const Color(0xFFFFD700),
              ),
              Container(
                width: 1,
                height: 30,
                color: Colors.white.withValues(alpha: 0.2),
              ),
              _buildBalanceItem(
                'Total Bet',
                '${_getTotalBet()}',
                Icons.casino,
                const Color(0xFF00F5FF),
              ),
              Container(
                width: 1,
                height: 30,
                color: Colors.white.withValues(alpha: 0.2),
              ),
              _buildBalanceItem(
                'Win/Loss',
                '${_game.sessionWinLoss >= 0 ? '+' : ''}${_game.sessionWinLoss}',
                _game.sessionWinLoss >= 0 ? Icons.trending_up : Icons.trending_down,
                _game.sessionWinLoss >= 0 ? const Color(0xFF00FF80) : const Color(0xFFFF073A),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBalanceItem(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 16),
            const SizedBox(width: 4),
            Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.7),
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildGameActions() {
    if (_game.gameState == BlackjackGameState.betting) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Row(
          children: [
            Expanded(
              child: ElevatedButton(
                onPressed: _canDeal() ? _dealCards : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF006E),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
                child: const Text(
                  'Deal Cards',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(width: 12),
            ElevatedButton(
              onPressed: _clearBets,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey.withValues(alpha: 0.3),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
              child: const Text('Clear'),
            ),
          ],
        ),
      );
    } else if (_game.gameState == BlackjackGameState.playing) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Row(
          children: [
            Expanded(
              flex: 2,
              child: ElevatedButton(
                onPressed: _hit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00F5FF),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
                child: const Text('Hit', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 2,
              child: ElevatedButton(
                onPressed: _stand,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFFD700),
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
                child: const Text('Stand', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ElevatedButton(
                onPressed: _canDouble() ? _double : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _canDouble() 
                      ? const Color(0xFF00FF80) 
                      : Colors.grey.withValues(alpha: 0.3),
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
                child: const Text('2x', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      );
    } else if (_game.gameState == BlackjackGameState.gameOver) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: ElevatedButton(
          onPressed: _newGame,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFFF006E),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(25),
            ),
          ),
          child: const Text(
            'New Game',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildBettingInterface() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        height: 200,
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.8),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            _buildBettingAreas(),
            const SizedBox(height: 16),
            BettingChips(
              availableChips: _availableChips,
              selectedValue: _selectedChipValue,
              onChipSelected: (value) {
                setState(() => _selectedChipValue = value);
                HapticFeedback.lightImpact();
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBettingAreas() {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              flex: 3,
              child: _buildBettingSpot(
                'Main Hand',
                _currentBets['main']!,
                'main',
                true,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildBettingSpot(
                'Perfect Pairs',
                _currentBets['perfectPairs']!,
                'perfectPairs',
                false,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildBettingSpot(
                '21+3',
                _currentBets['twentyOnePlusThree']!,
                'twentyOnePlusThree',
                false,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBettingSpot(String name, int amount, String betType, bool isRequired) {
    return GestureDetector(
      onTap: _game.gameState == BlackjackGameState.betting 
          ? () => _placeBet(betType) 
          : null,
      child: Container(
        decoration: BoxDecoration(
          color: amount > 0 
              ? const Color(0xFFFFD700).withValues(alpha: 0.2) 
              : Colors.grey.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: amount > 0 
                ? const Color(0xFFFFD700) 
                : Colors.grey.withValues(alpha: 0.3),
            width: isRequired ? 2 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              name,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.9),
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              amount > 0 ? '$amount' : 'Tap to bet',
              style: TextStyle(
                color: amount > 0 ? const Color(0xFFFFD700) : Colors.grey,
                fontSize: amount > 0 ? 16 : 10,
                fontWeight: amount > 0 ? FontWeight.bold : FontWeight.normal,
              ),
              textAlign: TextAlign.center,
            ),
            if (isRequired && amount == 0) ...[
              const SizedBox(height: 4),
              Text(
                'Required',
                style: TextStyle(
                  color: const Color(0xFFFF073A).withValues(alpha: 0.8),
                  fontSize: 10,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSideBetsOverlay() {
    return Positioned.fill(
      child: Container(
        color: Colors.black.withValues(alpha: 0.8),
        child: Center(
          child: Container(
            margin: const EdgeInsets.all(20),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const Text(
                      'Side Bets Guide',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => setState(() => _showSideBetsInfo = false),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _buildSideBetInfo(
                  'Perfect Pairs',
                  'Your first 2 cards form a pair',
                  [
                    'Mixed Pair (different suits): 6:1',
                    'Colored Pair (same color): 12:1',
                    'Perfect Pair (identical cards): 25:1',
                  ],
                ),
                const SizedBox(height: 16),
                _buildSideBetInfo(
                  '21+3',
                  'Your 2 cards + dealer\'s up card make a poker hand',
                  [
                    'Flush: 5:1',
                    'Straight: 10:1',
                    'Three of a Kind: 30:1',
                    'Straight Flush: 40:1',
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSideBetInfo(String title, String description, List<String> payouts) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF00F5FF).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFF00F5FF).withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF00F5FF),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            description,
            style: TextStyle(
              fontSize: 14,
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.8),
            ),
          ),
          const SizedBox(height: 8),
          ...payouts.map((payout) => Padding(
            padding: const EdgeInsets.only(left: 16, bottom: 2),
            child: Text(
              '• $payout',
              style: TextStyle(
                fontSize: 13,
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
          )),
        ],
      ),
    );
  }

  void _placeBet(String betType) {
    final transactionManager = context.read<TransactionManager>();
    
    if (transactionManager.credits < _selectedChipValue) {
      _showSnackBar('Insufficient credits!', isError: true);
      return;
    }

    setState(() {
      _currentBets[betType] = _currentBets[betType]! + _selectedChipValue;
    });

    HapticFeedback.mediumImpact();
  }

  void _clearBets() {
    setState(() {
      _currentBets = {
        'main': 0,
        'perfectPairs': 0,
        'twentyOnePlusThree': 0,
        'insurance': 0,
      };
    });
    HapticFeedback.lightImpact();
  }

  bool _canDeal() {
    return _currentBets['main']! > 0;
  }

  void _dealCards() async {
    final transactionManager = context.read<TransactionManager>();
    final userModel = context.read<UserModel>();
    
    // Deduct bet amount
    final totalBet = _getTotalBet();
    if (!await transactionManager.deductCredits(totalBet, 'Blackjack Bet')) {
      _showSnackBar('Insufficient credits!', isError: true);
      return;
    }

    // Start dealing animation
    _dealController.forward();
    
    // Deal initial cards with delay
    await Future.delayed(const Duration(milliseconds: 500));
    _game.dealInitialCards();
    
    setState(() {
      _game.gameState = BlackjackGameState.playing;
    });

    // Add XP for playing
    userModel.addXP(10);
    
    HapticFeedback.mediumImpact();
  }

  void _hit() {
    _game.hit();
    setState(() {});
    
    if (_game.isPlayerBusted()) {
      _endGame();
    }
    
    HapticFeedback.lightImpact();
  }

  void _stand() {
    _game.stand();
    _dealerPlay();
    HapticFeedback.lightImpact();
  }

  bool _canDouble() {
    return _game.playerHand.length == 2 && 
           context.read<TransactionManager>().credits >= _currentBets['main']!;
  }

  void _double() async {
    final transactionManager = context.read<TransactionManager>();
    
    if (await transactionManager.deductCredits(_currentBets['main']!, 'Blackjack Double')) {
      setState(() {
        _currentBets['main'] = _currentBets['main']! * 2;
      });
      
      _game.hit();
      _dealerPlay();
      
      HapticFeedback.mediumImpact();
    }
  }

  void _dealerPlay() async {
    await Future.delayed(const Duration(milliseconds: 1000));
    
    while (_game.getDealerTotal() < 17) {
      _game.dealerHit();
      setState(() {});
      await Future.delayed(const Duration(milliseconds: 800));
    }
    
    _endGame();
  }

  void _endGame() {
    final transactionManager = context.read<TransactionManager>();
    final userModel = context.read<UserModel>();
    
    final result = _game.getGameResult();
    Map<String, int> winnings = {};
    
    // Calculate main hand payout
    switch (result) {
      case BlackjackResult.playerBlackjack:
        winnings['main'] = (_currentBets['main']! * 2.5).round();
        break;
      case BlackjackResult.playerWin:
        winnings['main'] = _currentBets['main']! * 2;
        break;
      case BlackjackResult.push:
        winnings['main'] = _currentBets['main']!;
        break;
      default:
        winnings['main'] = 0;
    }
    
    // Calculate side bet payouts
    winnings.addAll(_game.calculateSideBetPayouts(_currentBets));
    
    // Process winnings
    int totalWin = winnings.values.fold(0, (sum, amount) => sum + amount);
    if (totalWin > 0) {
      transactionManager.addCredits(totalWin, 'Blackjack Win');
      _game.sessionWinLoss += totalWin - _getTotalBet();
      userModel.addXP(totalWin ~/ 10); // XP based on winnings
    } else {
      _game.sessionWinLoss -= _getTotalBet();
    }
    
    setState(() {
      _game.gameState = BlackjackGameState.gameOver;
    });
    
    _showGameResult(result, totalWin);
  }

  void _newGame() {
    setState(() {
      _game = BlackjackGame();
      _clearBets();
      _dealController.reset();
    });
  }

  void _handleCardTap(String cardId) {
    // Handle card animations or effects
    HapticFeedback.lightImpact();
  }

  int _getTotalBet() {
    return _currentBets.values.fold(0, (sum, amount) => sum + amount);
  }

  void _showGameResult(BlackjackResult result, int winAmount) {
    String message;
    Color color;
    
    switch (result) {
      case BlackjackResult.playerBlackjack:
        message = 'BLACKJACK! +$winAmount';
        color = const Color(0xFFFFD700);
        break;
      case BlackjackResult.playerWin:
        message = 'YOU WIN! +$winAmount';
        color = const Color(0xFF00FF80);
        break;
      case BlackjackResult.push:
        message = 'PUSH - Bet Returned';
        color = const Color(0xFF00F5FF);
        break;
      case BlackjackResult.dealerWin:
        message = 'Dealer Wins';
        color = const Color(0xFFFF073A);
        break;
      case BlackjackResult.playerBusted:
        message = 'BUSTED!';
        color = const Color(0xFFFF073A);
        break;
      case BlackjackResult.dealerBusted:
        message = 'Dealer Busted! +$winAmount';
        color = const Color(0xFF00FF80);
        break;
    }
    
    _showSnackBar(message, isError: winAmount == 0);
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? const Color(0xFFFF073A) : const Color(0xFF00FF80),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }
}

// Custom painter for table pattern
class TablePatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.05)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    // Draw subtle grid pattern
    for (double i = 0; i < size.width; i += 50) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), paint);
    }
    for (double i = 0; i < size.height; i += 50) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

