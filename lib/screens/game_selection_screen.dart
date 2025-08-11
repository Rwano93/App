import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:provider/provider.dart';
import 'package:vegasverse/models/user_model.dart';
import 'package:vegasverse/models/transaction_manager.dart';
import 'package:vegasverse/screens/main_hub.dart';
import 'package:vegasverse/screens/blackjack_screen.dart';

class GameSelectionScreen extends StatefulWidget {
  final GameInfo game;

  const GameSelectionScreen({super.key, required this.game});

  @override
  State<GameSelectionScreen> createState() => _GameSelectionScreenState();
}

class _GameSelectionScreenState extends State<GameSelectionScreen> {
  final List<TableTier> _tableTiers = [
    TableTier(
      name: 'Beginner',
      subtitle: 'Perfect for newcomers',
      minBet: 5,
      maxBet: 50,
      requiredLevel: 1,
      requiredCredits: 50,
      color: const Color(0xFF00FF80),
      playerCount: '4/6',
    ),
    TableTier(
      name: 'Standard',
      subtitle: 'Balanced stakes',
      minBet: 25,
      maxBet: 250,
      requiredLevel: 3,
      requiredCredits: 250,
      color: const Color(0xFF00F5FF),
      playerCount: '3/6',
    ),
    TableTier(
      name: 'High Roller',
      subtitle: 'For experienced players',
      minBet: 100,
      maxBet: 1000,
      requiredLevel: 5,
      requiredCredits: 1000,
      color: const Color(0xFFFFD700),
      playerCount: '2/6',
    ),
    TableTier(
      name: 'VIP Elite',
      subtitle: 'Exclusive high-stakes',
      minBet: 500,
      maxBet: 5000,
      requiredLevel: 10,
      requiredCredits: 5000,
      color: const Color(0xFFFF006E),
      playerCount: '1/4',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: CustomScrollView(
        slivers: [
          _buildAppBar(),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: AnimationLimiter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: AnimationConfiguration.toStaggeredList(
                    duration: const Duration(milliseconds: 400),
                    childAnimationBuilder: (widget) => SlideAnimation(
                      verticalOffset: 50.0,
                      child: FadeInAnimation(child: widget),
                    ),
                    children: [
                      _buildGameInfo(),
                      const SizedBox(height: 30),
                      _buildTableTiers(),
                      const SizedBox(height: 30),
                      _buildQuickJoinButton(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 200,
      pinned: true,
      backgroundColor: Colors.transparent,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.white),
        onPressed: () => Navigator.pop(context),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              widget.game.imageUrl,
              fit: BoxFit.cover,
            ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    widget.game.gradient.first.withValues(alpha: 0.8),
                    widget.game.gradient.last,
                  ],
                ),
              ),
            ),
          ],
        ),
        title: Text(
          widget.game.name,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
    );
  }

  Widget _buildGameInfo() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: widget.game.gradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.game.name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            widget.game.subtitle,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.9),
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildInfoChip('Min Bet: ${widget.game.minBet}'),
              const SizedBox(width: 12),
              _buildInfoChip('3D Graphics'),
              const SizedBox(width: 12),
              _buildInfoChip('Live Action'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildTableTiers() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Choose Your Table',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 16),
        Consumer2<UserModel, TransactionManager>(
          builder: (context, userModel, transactionManager, child) {
            return Column(
              children: _tableTiers.map((tier) {
                final isUnlocked = userModel.level >= tier.requiredLevel &&
                    transactionManager.credits >= tier.requiredCredits;
                
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _buildTableTierCard(tier, isUnlocked),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildTableTierCard(TableTier tier, bool isUnlocked) {
    return GestureDetector(
      onTap: isUnlocked ? () => _joinTable(tier) : null,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isUnlocked 
              ? tier.color.withValues(alpha: 0.1) 
              : Colors.grey.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: isUnlocked 
                ? tier.color.withValues(alpha: 0.3) 
                : Colors.grey.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: isUnlocked ? tier.color : Colors.grey,
                shape: BoxShape.circle,
              ),
              child: Icon(
                _getTableIcon(tier.name),
                color: Colors.white,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        tier.name,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: isUnlocked 
                              ? tier.color 
                              : Colors.grey,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: isUnlocked 
                              ? tier.color.withValues(alpha: 0.2) 
                              : Colors.grey.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          tier.playerCount,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: isUnlocked ? tier.color : Colors.grey,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    tier.subtitle,
                    style: TextStyle(
                      fontSize: 14,
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        'Bet: ${tier.minBet} - ${tier.maxBet}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                        ),
                      ),
                      const Spacer(),
                      if (!isUnlocked) ...[
                        Icon(
                          Icons.lock,
                          color: Colors.grey,
                          size: 16,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Level ${tier.requiredLevel}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ] else ...[
                        Icon(
                          Icons.play_arrow,
                          color: tier.color,
                          size: 16,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Join',
                          style: TextStyle(
                            fontSize: 12,
                            color: tier.color,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickJoinButton() {
    return Consumer2<UserModel, TransactionManager>(
      builder: (context, userModel, transactionManager, child) {
        final availableTiers = _tableTiers
            .where((tier) => userModel.level >= tier.requiredLevel &&
                transactionManager.credits >= tier.requiredCredits)
            .toList();

        if (availableTiers.isEmpty) {
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.grey.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.lock,
                  color: Colors.grey,
                  size: 40,
                ),
                const SizedBox(height: 10),
                const Text(
                  'No available tables',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Earn more credits or level up to unlock tables',
                  style: TextStyle(
                    color: Colors.grey.withValues(alpha: 0.7),
                    fontSize: 14,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        }

        return SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton.icon(
            onPressed: () => _quickJoin(availableTiers.last),
            icon: const Icon(Icons.flash_on, color: Colors.white),
            label: const Text(
              'Quick Join Best Table',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF006E),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(25),
              ),
            ),
          ),
        );
      },
    );
  }

  IconData _getTableIcon(String tierName) {
    switch (tierName) {
      case 'Beginner':
        return Icons.school;
      case 'Standard':
        return Icons.casino;
      case 'High Roller':
        return Icons.star;
      case 'VIP Elite':
        return Icons.diamond;
      default:
        return Icons.table_restaurant;
    }
  }

  void _joinTable(TableTier tier) {
    // Navigate to the specific game screen
    switch (widget.game.name) {
      case 'Blackjack':
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => BlackjackScreen(tableTier: tier),
          ),
        );
        break;
      default:
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${widget.game.name} is coming soon!'),
            backgroundColor: const Color(0xFF00F5FF),
          ),
        );
    }
  }

  void _quickJoin(TableTier tier) {
    _joinTable(tier);
  }
}

class TableTier {
  final String name;
  final String subtitle;
  final int minBet;
  final int maxBet;
  final int requiredLevel;
  final int requiredCredits;
  final Color color;
  final String playerCount;

  TableTier({
    required this.name,
    required this.subtitle,
    required this.minBet,
    required this.maxBet,
    required this.requiredLevel,
    required this.requiredCredits,
    required this.color,
    required this.playerCount,
  });
}