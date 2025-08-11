import 'package:flutter/material.dart';

class BettingChips extends StatefulWidget {
  final List<ChipValue> availableChips;
  final int selectedValue;
  final Function(int) onChipSelected;

  const BettingChips({
    super.key,
    required this.availableChips,
    required this.selectedValue,
    required this.onChipSelected,
  });

  @override
  State<BettingChips> createState() => _BettingChipsState();
}

class _BettingChipsState extends State<BettingChips>
    with TickerProviderStateMixin {
  late List<AnimationController> _controllers;
  late List<Animation<double>> _scaleAnimations;
  late List<Animation<double>> _glowAnimations;

  @override
  void initState() {
    super.initState();
    _controllers = widget.availableChips.map((_) => AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )).toList();
    
    _scaleAnimations = _controllers.map((controller) => 
      Tween<double>(begin: 1.0, end: 1.1).animate(
        CurvedAnimation(parent: controller, curve: Curves.easeInOut)
      )
    ).toList();
    
    _glowAnimations = _controllers.map((controller) => 
      Tween<double>(begin: 0.5, end: 1.0).animate(
        CurvedAnimation(parent: controller, curve: Curves.easeInOut)
      )
    ).toList();
  }

  @override
  void didUpdateWidget(BettingChips oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    // Start animation for selected chip
    for (int i = 0; i < widget.availableChips.length; i++) {
      if (widget.availableChips[i].value == widget.selectedValue) {
        _controllers[i].repeat(reverse: true);
      } else {
        _controllers[i].stop();
        _controllers[i].reset();
      }
    }
  }

  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: widget.availableChips.asMap().entries.map((entry) {
          final index = entry.key;
          final chip = entry.value;
          final isSelected = chip.value == widget.selectedValue;
          
          return AnimatedBuilder(
            animation: _controllers[index],
            builder: (context, child) {
              return Transform.scale(
                scale: isSelected ? _scaleAnimations[index].value : 1.0,
                child: GestureDetector(
                  onTap: () => widget.onChipSelected(chip.value),
                  child: Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: _getChipGradient(chip.color),
                      border: Border.all(
                        color: isSelected 
                            ? Colors.white.withValues(alpha: _glowAnimations[index].value)
                            : Colors.white.withValues(alpha: 0.3),
                        width: isSelected ? 3 : 1,
                      ),
                      boxShadow: [
                        if (isSelected) BoxShadow(
                          color: chip.color.withValues(alpha: _glowAnimations[index].value * 0.6),
                          blurRadius: 15,
                          spreadRadius: 2,
                        ),
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Stack(
                      children: [
                        // Outer ring
                        Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.8),
                              width: 2,
                            ),
                          ),
                          margin: const EdgeInsets.all(4),
                        ),
                        
                        // Inner details
                        Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '${chip.value}',
                                style: TextStyle(
                                  color: _getTextColor(chip.color),
                                  fontSize: chip.value >= 100 ? 14 : 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              if (chip.value >= 10) ...[
                                const SizedBox(height: 2),
                                Container(
                                  width: 20,
                                  height: 1,
                                  color: _getTextColor(chip.color).withValues(alpha: 0.7),
                                ),
                              ],
                            ],
                          ),
                        ),
                        
                        // Casino pattern
                        if (isSelected) Center(
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: _getTextColor(chip.color).withValues(alpha: 0.3),
                                width: 1,
                              ),
                            ),
                            child: Icon(
                              Icons.casino,
                              size: 12,
                              color: _getTextColor(chip.color).withValues(alpha: 0.5),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        }).toList(),
      ),
    );
  }

  LinearGradient _getChipGradient(Color baseColor) {
    // Create realistic chip gradients with highlights and shadows
    final lighter = _lightenColor(baseColor, 0.2);
    final darker = _darkenColor(baseColor, 0.2);
    
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        lighter,
        baseColor,
        darker,
      ],
      stops: const [0.0, 0.5, 1.0],
    );
  }

  Color _lightenColor(Color color, double amount) {
    final hsl = HSLColor.fromColor(color);
    return hsl.withLightness((hsl.lightness + amount).clamp(0.0, 1.0)).toColor();
  }

  Color _darkenColor(Color color, double amount) {
    final hsl = HSLColor.fromColor(color);
    return hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0)).toColor();
  }

  Color _getTextColor(Color backgroundColor) {
    // Calculate contrast for text readability
    final luminance = backgroundColor.computeLuminance();
    return luminance > 0.5 ? Colors.black : Colors.white;
  }
}

class ChipValue {
  final int value;
  final Color color;

  ChipValue({required this.value, required this.color});
}