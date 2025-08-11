import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:provider/provider.dart';
import 'package:vegasverse/models/user_model.dart';
import 'package:vegasverse/models/transaction_manager.dart';
import 'package:vegasverse/screens/profile_screen.dart';
import 'package:vegasverse/screens/game_selection_screen.dart';
import 'package:vegasverse/widgets/game_card.dart';
import 'package:vegasverse/widgets/animated_balance.dart';

class MainHub extends StatefulWidget {
  const MainHub({super.key});

  @override
  State<MainHub> createState() => _MainHubState();
}

class _MainHubState extends State<MainHub> with TickerProviderStateMixin {
  late AnimationController _pulseController;
  final PageController _pageController = PageController(viewportFraction: 0.85);
  int _currentPage = 0;

  final List<GameInfo> _games = [
    GameInfo(
      name: 'Blackjack',
      subtitle: '3D Table • Side Bets • Live Dealer',
      imageUrl: 'https://pixabay.com/get/gba91a9f5ed12fe76998a5cb8c400f41634ee03034fd0541d89c39d8b5789ff5f404d74d1501d3bcb1f96421824805647c311a6d6fac77df089bbc874c79a86c8_1280.jpg',
      gradient: const [Color(0xFFFF006E), Color(0xFFFF4081)],
      minBet: 10,
    ),
    GameInfo(
      name: 'Roulette',
      subtitle: 'European • 3D Wheel • Live Spin',
      imageUrl: 'https://pixabay.com/get/g3db3864bf99cd3d6442081e444f05c2363fcf4c9bce0ab801643174329346f1d419ffa862af1f6c754bfebd20af77e1b2b53d8dbf5e26fbab063cfe2fa398426_1280.jpg',
      gradient: const [Color(0xFFFF073A), Color(0xFFFF4081)],
      minBet: 5,
    ),
    GameInfo(
      name: 'Baccarat',
      subtitle: 'Punto Banco • 3D Cards • Auto Deal',
      imageUrl: 'https://pixabay.com/get/g78683338ed3c0988e7bf5d391f0fd692ac08a91353f67541ab987947cf9b3e66799dff17da6e5a2e11a307dfdc3a71ffc8febe055ccb0ae4e64a775db94dfedb_1280.jpg',
      gradient: const [Color(0xFF00F5FF), Color(0xFF0080FF)],
      minBet: 25,
    ),
    GameInfo(
      name: 'Poker',
      subtitle: 'Texas Hold\'em • 6 Players • Tournament',
      imageUrl: 'https://pixabay.com/get/g33408d56d53e23cc70695bef18f9c3a71fb576b9dae11f16bdc000e4dbb46552d459601fa1b2e186e1831f79451fc83c4b9334604a33756ac9c7336814ce086c_1280.jpg',
      gradient: const [Color(0xFFFFD700), Color(0xFFFFA000)],
      minBet: 50,
    ),
    GameInfo(
      name: 'Coming Soon',
      subtitle: 'More Games • Updates • Features',
      imageUrl: '',
      gradient: const [Color(0xFF666666), Color(0xFF999999)],
      minBet: 0,
      isComingSoon: true,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            _buildAppBar(),
            SliverToBoxAdapter(
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  _buildWelcomeSection(),
                  const SizedBox(height: 30),
                  _buildGameCarousel(),
                  const SizedBox(height: 30),
                  _buildQuickActions(),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      floating: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      elevation: 0,
      toolbarHeight: 80,
      flexibleSpace: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            ShaderMask(
              shaderCallback: (bounds) => const LinearGradient(
                colors: [Color(0xFFFF006E), Color(0xFF00F5FF)],
              ).createShader(bounds),
              child: const Icon(
                Icons.casino,
                size: 32,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'BET & PLAY',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                foreground: Paint()
                  ..shader = const LinearGradient(
                    colors: [Color(0xFFFF006E), Color(0xFF00F5FF)],
                  ).createShader(const Rect.fromLTWH(0.0, 0.0, 200.0, 70.0)),
              ),
            ),
            const Spacer(),
            _buildBalanceChips(),
            const SizedBox(width: 12),
            _buildProfileButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildBalanceChips() {
    return Consumer<TransactionManager>(
      builder: (context, transactionManager, child) {
        return Row(
          children: [
            AnimatedBalance(
              value: transactionManager.credits,
              icon: Icons.monetization_on,
              color: const Color(0xFFFFD700),
              suffix: '',
            ),
            const SizedBox(width: 12),
            AnimatedBalance(
              value: transactionManager.gems,
              icon: Icons.diamond,
              color: const Color(0xFF00F5FF),
              suffix: '',
            ),
          ],
        );
      },
    );
  }

  Widget _buildProfileButton() {
    return Consumer<UserModel>(
      builder: (context, userModel, child) {
        return GestureDetector(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (context) => const ProfileScreen()),
            );
          },
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [Color(0xFFFF006E), Color(0xFF00F5FF)],
              ),
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: Center(
              child: Text(
                userModel.username.isNotEmpty 
                    ? userModel.username[0].toUpperCase()
                    : '?',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildWelcomeSection() {
    return Consumer<UserModel>(
      builder: (context, userModel, child) {
        return AnimationConfiguration.synchronized(
          child: FadeInAnimation(
            child: SlideAnimation(
              verticalOffset: 30,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome back,',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                      ),
                    ),
                    Text(
                      userModel.username,
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFFFD700), Color(0xFFFFA000)],
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'Level ${userModel.level}',
                            style: const TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '${userModel.xp} XP',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: const Color(0xFF00F5FF),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildGameCarousel() {
    return SizedBox(
      height: 280,
      child: PageView.builder(
        controller: _pageController,
        onPageChanged: (index) {
          setState(() => _currentPage = index);
        },
        itemCount: _games.length,
        itemBuilder: (context, index) {
          return AnimationConfiguration.staggeredList(
            position: index,
            duration: const Duration(milliseconds: 600),
            child: SlideAnimation(
              horizontalOffset: 100,
              child: FadeInAnimation(
                child: GameCard(
                  game: _games[index],
                  isActive: index == _currentPage,
                  onTap: () => _handleGameTap(_games[index]),
                  onRulesTap: () => _showGameRules(_games[index]),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildQuickActions() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Quick Actions',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 16),
          AnimationLimiter(
            child: GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 2.5,
              children: AnimationConfiguration.toStaggeredList(
                duration: const Duration(milliseconds: 400),
                childAnimationBuilder: (widget) => SlideAnimation(
                  verticalOffset: 50,
                  child: FadeInAnimation(child: widget),
                ),
                children: [
                  _buildQuickActionCard(
                    title: 'Quick Match',
                    subtitle: 'Find a table',
                    icon: Icons.flash_on,
                    colors: const [Color(0xFFFF006E), Color(0xFFFF4081)],
                    onTap: () => _handleQuickMatch(),
                  ),
                  _buildQuickActionCard(
                    title: 'Daily Bonus',
                    subtitle: 'Claim rewards',
                    icon: Icons.card_giftcard,
                    colors: const [Color(0xFFFFD700), Color(0xFFFFA000)],
                    onTap: () => _handleDailyBonus(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required List<Color> colors,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: colors),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(icon, color: Colors.white, size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.8),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 16),
            ],
          ),
        ),
      ),
    );
  }

  void _handleGameTap(GameInfo game) {
    if (game.isComingSoon) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('This game is coming soon! Stay tuned.'),
          backgroundColor: Color(0xFFFF006E),
        ),
      );
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => GameSelectionScreen(game: game),
      ),
    );
  }

  void _showGameRules(GameInfo game) {
    // Show rules modal
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(top: 10),
              decoration: BoxDecoration(
                color: Colors.grey.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                '${game.name} Rules',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  _getGameRules(game.name),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    height: 1.6,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _handleQuickMatch() {
    // Quick match logic - find available table
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Finding available tables...'),
        backgroundColor: Color(0xFF00F5FF),
      ),
    );
  }

  void _handleDailyBonus() {
    // Daily bonus logic
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Daily bonus claimed! +200 Credits'),
        backgroundColor: Color(0xFFFFD700),
      ),
    );
  }

  String _getGameRules(String gameName) {
    switch (gameName) {
      case 'Blackjack':
        return '''
Blackjack Rules:

OBJECTIVE: Get as close to 21 as possible without going over, while beating the dealer's hand.

CARD VALUES:
• Aces = 1 or 11 (whichever is better)
• Face cards = 10
• Number cards = Face value

GAMEPLAY:
1. Place your bet on the main hand
2. Optional: Place side bets (Perfect Pairs, 21+3)
3. Receive 2 cards face up
4. Dealer gets 1 card up, 1 card down
5. Choose your action: Hit, Stand, Double, or Split

SIDE BETS:
• Perfect Pairs: Your first 2 cards are a pair
• 21+3: Your 2 cards + dealer's up card make a poker hand
• Bet Behind: Bet on another player's hand

PAYOUTS:
• Blackjack (21 with 2 cards): 3:2
• Regular win: 1:1
• Insurance: 2:1
• Side bets: Varies by combination
        ''';
      case 'Roulette':
        return '''
Roulette Rules:

OBJECTIVE: Predict where the ball will land on the spinning wheel.

WHEEL: European style with numbers 0-36 (single zero).

BET TYPES:
• Straight up: Single number (35:1)
• Split: Two adjacent numbers (17:1)
• Street: Three numbers in a row (11:1)
• Corner: Four numbers (8:1)
• Red/Black: Color bet (1:1)
• Odd/Even: Parity bet (1:1)
• High/Low: 1-18 or 19-36 (1:1)

GAMEPLAY:
1. Place chips on desired betting areas
2. Dealer spins the wheel and drops the ball
3. Ball settles in a numbered pocket
4. Winning bets are paid according to odds
5. Losing bets are collected
        ''';
      case 'Baccarat':
        return '''
Baccarat Rules:

OBJECTIVE: Bet on which hand will be closest to 9 - Player, Banker, or Tie.

CARD VALUES:
• Aces = 1
• 2-9 = Face value
• 10, J, Q, K = 0

SCORING: Only the rightmost digit counts (e.g., 15 = 5).

GAMEPLAY:
1. Place bet on Player, Banker, or Tie
2. Two cards dealt to Player and Banker
3. Third card rules applied automatically
4. Hand closest to 9 wins

PAYOUTS:
• Player win: 1:1
• Banker win: 1:1 (5% commission)
• Tie: 8:1

THIRD CARD RULES:
Automatic based on traditional Punto Banco rules.
        ''';
      case 'Poker':
        return '''
Texas Hold'em Poker Rules:

OBJECTIVE: Make the best 5-card hand using your 2 hole cards and 5 community cards.

HAND RANKINGS (High to Low):
1. Royal Flush
2. Straight Flush
3. Four of a Kind
4. Full House
5. Flush
6. Straight
7. Three of a Kind
8. Two Pair
9. One Pair
10. High Card

GAMEPLAY:
1. Each player gets 2 hole cards
2. Pre-flop betting round
3. Flop: 3 community cards revealed
4. Second betting round
5. Turn: 4th community card
6. Third betting round
7. River: 5th community card
8. Final betting round
9. Showdown

BETTING OPTIONS:
• Fold, Check, Bet, Call, Raise, All-in
        ''';
      default:
        return 'Game rules will be available soon!';
    }
  }
}

class GameInfo {
  final String name;
  final String subtitle;
  final String imageUrl;
  final List<Color> gradient;
  final int minBet;
  final bool isComingSoon;

  GameInfo({
    required this.name,
    required this.subtitle,
    required this.imageUrl,
    required this.gradient,
    required this.minBet,
    this.isComingSoon = false,
  });
}