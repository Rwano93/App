import 'package:flutter/material.dart';
import 'package:vegasverse/models/blackjack_game.dart';

class BlackjackTable extends StatefulWidget {
  final BlackjackGame game;
  final AnimationController dealController;
  final Function(String) onCardTap;

  const BlackjackTable({
    super.key,
    required this.game,
    required this.dealController,
    required this.onCardTap,
  });

  @override
  State<BlackjackTable> createState() => _BlackjackTableState();
}

class _BlackjackTableState extends State<BlackjackTable>
    with TickerProviderStateMixin {
  late AnimationController _cardFlipController;
  late Animation<double> _cardFlipAnimation;

  @override
  void initState() {
    super.initState();
    _cardFlipController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _cardFlipAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _cardFlipController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _cardFlipController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Dealer area
          Expanded(
            flex: 2,
            child: _buildDealerArea(),
          ),
          
          // Center info area
          Container(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: _buildCenterInfo(),
          ),
          
          // Player area
          Expanded(
            flex: 2,
            child: _buildPlayerArea(),
          ),
        ],
      ),
    );
  }

  Widget _buildDealerArea() {
    return Column(
      children: [
        Text(
          'Dealer',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.8),
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: _buildHandDisplay(
            widget.game.dealerHand,
            isDealerHand: true,
          ),
        ),
        const SizedBox(height: 10),
        _buildHandTotal(
          widget.game.gameState == BlackjackGameState.playing
              ? widget.game.getDealerTotal()
              : widget.game.getDealerTotalAll(),
          isDealer: true,
        ),
      ],
    );
  }

  Widget _buildPlayerArea() {
    return Column(
      children: [
        _buildHandTotal(widget.game.getPlayerTotal(), isDealer: false),
        const SizedBox(height: 10),
        Expanded(
          child: _buildHandDisplay(
            widget.game.playerHand,
            isDealerHand: false,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'You',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.8),
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildHandDisplay(List<PlayingCard> hand, {required bool isDealerHand}) {
    return Center(
      child: Wrap(
        spacing: -20, // Overlap cards slightly
        children: hand.asMap().entries.map((entry) {
          final index = entry.key;
          final card = entry.value;
          
          return Transform.translate(
            offset: Offset(index * 5.0, index * 2.0), // Slight stagger
            child: _buildCard(card, index),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildCard(PlayingCard card, int index) {
    return AnimatedBuilder(
      animation: widget.dealController,
      builder: (context, child) {
        final slideProgress = (widget.dealController.value - (index * 0.1))
            .clamp(0.0, 1.0);
        
        return Transform.translate(
          offset: Offset(
            0,
            (1 - slideProgress) * 100, // Slide in from top
          ),
          child: Transform.scale(
            scale: 0.7 + (slideProgress * 0.3), // Scale in
            child: GestureDetector(
              onTap: () => widget.onCardTap(card.id),
              child: Container(
                width: 80,
                height: 112,
                margin: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: card.isVisible
                    ? _buildCardFront(card)
                    : _buildCardBack(),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCardFront(PlayingCard card) {
    final isRed = card.suit == '♥' || card.suit == '♦';
    final color = isRed ? Colors.red : Colors.black;
    
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300, width: 1),
      ),
      child: Stack(
        children: [
          // Top left corner
          Positioned(
            top: 8,
            left: 8,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  card.rank,
                  style: TextStyle(
                    color: color,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  card.suit,
                  style: TextStyle(
                    color: color,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          
          // Center suit
          Center(
            child: Text(
              card.suit,
              style: TextStyle(
                color: color.withValues(alpha: 0.3),
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          
          // Bottom right corner (rotated)
          Positioned(
            bottom: 8,
            right: 8,
            child: Transform.rotate(
              angle: 3.14159, // 180 degrees
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    card.rank,
                    style: TextStyle(
                      color: color,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    card.suit,
                    style: TextStyle(
                      color: color,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCardBack() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        gradient: const LinearGradient(
          colors: [Color(0xFF1A0D1A), Color(0xFF4F3D74)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: const Color(0xFFFFD700), width: 2),
      ),
      child: const Center(
        child: Icon(
          Icons.casino,
          color: Color(0xFFFFD700),
          size: 24,
        ),
      ),
    );
  }

  Widget _buildHandTotal(int total, {required bool isDealer}) {
    Color totalColor;
    String displayText;
    
    if (total > 21) {
      totalColor = const Color(0xFFFF073A);
      displayText = 'BUST ($total)';
    } else if (total == 21) {
      totalColor = const Color(0xFFFFD700);
      displayText = total.toString();
    } else {
      totalColor = Colors.white;
      displayText = total.toString();
    }
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: totalColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: totalColor.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Text(
        displayText,
        style: TextStyle(
          color: totalColor,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildCenterInfo() {
    if (widget.game.gameState == BlackjackGameState.betting) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF00F5FF).withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: const Color(0xFF00F5FF).withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: const Text(
          'Place your bets and deal cards to start',
          style: TextStyle(
            color: Color(0xFF00F5FF),
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
          textAlign: TextAlign.center,
        ),
      );
    }
    
    if (widget.game.gameState == BlackjackGameState.gameOver) {
      final result = widget.game.getGameResult();
      String message;
      Color color;
      
      switch (result) {
        case BlackjackResult.playerBlackjack:
          message = 'BLACKJACK!';
          color = const Color(0xFFFFD700);
          break;
        case BlackjackResult.playerWin:
        case BlackjackResult.dealerBusted:
          message = 'YOU WIN!';
          color = const Color(0xFF00FF80);
          break;
        case BlackjackResult.push:
          message = 'PUSH';
          color = const Color(0xFF00F5FF);
          break;
        default:
          message = 'DEALER WINS';
          color = const Color(0xFFFF073A);
      }
      
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: color.withValues(alpha: 0.3),
            width: 2,
          ),
        ),
        child: Text(
          message,
          style: TextStyle(
            color: color,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
      );
    }
    
    return const SizedBox.shrink();
  }
}