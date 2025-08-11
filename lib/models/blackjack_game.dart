import 'dart:math';

enum BlackjackGameState { betting, playing, dealerTurn, gameOver }

enum BlackjackResult {
  playerWin,
  dealerWin,
  push,
  playerBlackjack,
  playerBusted,
  dealerBusted,
}

class PlayingCard {
  final String suit;
  final String rank;
  final int value;
  final int softValue;
  bool isVisible;

  PlayingCard({
    required this.suit,
    required this.rank,
    required this.value,
    this.softValue = 0,
    this.isVisible = true,
  });

  String get id => '$rank$suit';
  bool get isAce => rank == 'A';

  @override
  String toString() => '$rank$suit';
}

class BlackjackGame {
  List<PlayingCard> _deck = [];
  List<PlayingCard> playerHand = [];
  List<PlayingCard> dealerHand = [];
  BlackjackGameState gameState = BlackjackGameState.betting;
  int sessionWinLoss = 0;

  BlackjackGame() {
    _initializeDeck();
    _shuffleDeck();
  }

  void _initializeDeck() {
    const suits = ['♠', '♥', '♦', '♣'];
    const ranks = ['A', '2', '3', '4', '5', '6', '7', '8', '9', '10', 'J', 'Q', 'K'];
    
    _deck.clear();
    
    // Create 6 decks for realistic casino play
    for (int deckNum = 0; deckNum < 6; deckNum++) {
      for (String suit in suits) {
        for (String rank in ranks) {
          int value;
          int softValue = 0;
          
          if (rank == 'A') {
            value = 1;
            softValue = 11;
          } else if (rank == 'J' || rank == 'Q' || rank == 'K') {
            value = 10;
          } else {
            value = int.parse(rank);
          }
          
          _deck.add(PlayingCard(
            suit: suit,
            rank: rank,
            value: value,
            softValue: softValue,
          ));
        }
      }
    }
  }

  void _shuffleDeck() {
    final random = Random();
    for (int i = _deck.length - 1; i > 0; i--) {
      int j = random.nextInt(i + 1);
      final temp = _deck[i];
      _deck[i] = _deck[j];
      _deck[j] = temp;
    }
  }

  void dealInitialCards() {
    playerHand.clear();
    dealerHand.clear();
    
    // Player gets 2 cards face up
    playerHand.add(_drawCard());
    playerHand.add(_drawCard());
    
    // Dealer gets 1 card face up, 1 face down
    dealerHand.add(_drawCard());
    final dealerHoleCard = _drawCard();
    dealerHoleCard.isVisible = false;
    dealerHand.add(dealerHoleCard);
  }

  PlayingCard _drawCard() {
    if (_deck.isEmpty) {
      _initializeDeck();
      _shuffleDeck();
    }
    return _deck.removeLast();
  }

  void hit() {
    if (gameState == BlackjackGameState.playing) {
      playerHand.add(_drawCard());
    }
  }

  void stand() {
    gameState = BlackjackGameState.dealerTurn;
    // Reveal dealer hole card
    if (dealerHand.length > 1) {
      dealerHand[1].isVisible = true;
    }
  }

  void dealerHit() {
    dealerHand.add(_drawCard());
  }

  int getPlayerTotal() {
    return _calculateHandTotal(playerHand);
  }

  int getDealerTotal() {
    return _calculateHandTotal(dealerHand.where((card) => card.isVisible).toList());
  }

  int getDealerTotalAll() {
    return _calculateHandTotal(dealerHand);
  }

  int _calculateHandTotal(List<PlayingCard> hand) {
    int total = 0;
    int aces = 0;
    
    for (PlayingCard card in hand) {
      if (card.isAce) {
        aces++;
        total += 11; // Start with soft ace
      } else {
        total += card.value;
      }
    }
    
    // Convert aces from soft to hard as needed
    while (total > 21 && aces > 0) {
      total -= 10; // Convert ace from 11 to 1
      aces--;
    }
    
    return total;
  }

  bool isPlayerBusted() => getPlayerTotal() > 21;
  bool isDealerBusted() => getDealerTotalAll() > 21;
  
  bool isPlayerBlackjack() => 
      playerHand.length == 2 && getPlayerTotal() == 21;
      
  bool isDealerBlackjack() => 
      dealerHand.length == 2 && getDealerTotalAll() == 21;

  BlackjackResult getGameResult() {
    final playerTotal = getPlayerTotal();
    final dealerTotal = getDealerTotalAll();
    
    if (isPlayerBusted()) return BlackjackResult.playerBusted;
    if (isDealerBusted()) return BlackjackResult.dealerBusted;
    
    if (isPlayerBlackjack() && !isDealerBlackjack()) {
      return BlackjackResult.playerBlackjack;
    }
    
    if (playerTotal == dealerTotal) return BlackjackResult.push;
    if (playerTotal > dealerTotal) return BlackjackResult.playerWin;
    
    return BlackjackResult.dealerWin;
  }

  Map<String, int> calculateSideBetPayouts(Map<String, int> bets) {
    Map<String, int> payouts = {};
    
    // Perfect Pairs side bet
    if (bets['perfectPairs']! > 0) {
      payouts['perfectPairs'] = _calculatePerfectPairsPayout(bets['perfectPairs']!);
    }
    
    // 21+3 side bet
    if (bets['twentyOnePlusThree']! > 0) {
      payouts['twentyOnePlusThree'] = _calculate21Plus3Payout(bets['twentyOnePlusThree']!);
    }
    
    return payouts;
  }

  int _calculatePerfectPairsPayout(int betAmount) {
    if (playerHand.length < 2) return 0;
    
    final card1 = playerHand[0];
    final card2 = playerHand[1];
    
    if (card1.rank != card2.rank) return 0;
    
    // Perfect pair (same rank and suit)
    if (card1.suit == card2.suit) {
      return betAmount * 26; // 25:1 + original bet
    }
    
    // Colored pair (same rank and color)
    final card1Color = (card1.suit == '♥' || card1.suit == '♦') ? 'red' : 'black';
    final card2Color = (card2.suit == '♥' || card2.suit == '♦') ? 'red' : 'black';
    
    if (card1Color == card2Color) {
      return betAmount * 13; // 12:1 + original bet
    }
    
    // Mixed pair (same rank, different color)
    return betAmount * 7; // 6:1 + original bet
  }

  int _calculate21Plus3Payout(int betAmount) {
    if (playerHand.length < 2 || dealerHand.isEmpty) return 0;
    
    final playerCard1 = playerHand[0];
    final playerCard2 = playerHand[1];
    final dealerUpCard = dealerHand[0];
    
    // Check for straight flush
    if (_isStraightFlush([playerCard1, playerCard2, dealerUpCard])) {
      return betAmount * 41; // 40:1 + original bet
    }
    
    // Check for three of a kind
    if (_isThreeOfAKind([playerCard1, playerCard2, dealerUpCard])) {
      return betAmount * 31; // 30:1 + original bet
    }
    
    // Check for straight
    if (_isStraight([playerCard1, playerCard2, dealerUpCard])) {
      return betAmount * 11; // 10:1 + original bet
    }
    
    // Check for flush
    if (_isFlush([playerCard1, playerCard2, dealerUpCard])) {
      return betAmount * 6; // 5:1 + original bet
    }
    
    return 0;
  }

  bool _isStraightFlush(List<PlayingCard> cards) {
    return _isFlush(cards) && _isStraight(cards);
  }

  bool _isThreeOfAKind(List<PlayingCard> cards) {
    return cards[0].rank == cards[1].rank && cards[1].rank == cards[2].rank;
  }

  bool _isStraight(List<PlayingCard> cards) {
    final ranks = cards.map((card) => _getRankValue(card.rank)).toList()..sort();
    
    // Check for regular straight
    if (ranks[2] - ranks[1] == 1 && ranks[1] - ranks[0] == 1) return true;
    
    // Check for ace-low straight (A-2-3, A-K-Q, etc.)
    if (ranks.contains(1)) { // Ace present
      final acesHigh = ranks.map((rank) => rank == 1 ? 14 : rank).toList()..sort();
      if (acesHigh[2] - acesHigh[1] == 1 && acesHigh[1] - acesHigh[0] == 1) return true;
    }
    
    return false;
  }

  bool _isFlush(List<PlayingCard> cards) {
    return cards[0].suit == cards[1].suit && cards[1].suit == cards[2].suit;
  }

  int _getRankValue(String rank) {
    switch (rank) {
      case 'A': return 1;
      case 'J': return 11;
      case 'Q': return 12;
      case 'K': return 13;
      default: return int.parse(rank);
    }
  }

  void revealDealerHoleCard() {
    if (dealerHand.length > 1) {
      dealerHand[1].isVisible = true;
    }
  }

  bool canSplit() {
    return playerHand.length == 2 && 
           playerHand[0].rank == playerHand[1].rank;
  }

  bool shouldOfferInsurance() {
    return dealerHand.isNotEmpty && 
           dealerHand[0].rank == 'A' && 
           gameState == BlackjackGameState.playing;
  }
}