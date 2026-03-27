import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/animal.dart';

class AnimalCard extends StatefulWidget {
  final Animal animal;
  final Color continentColor;
  final VoidCallback onTap;

  const AnimalCard({
    super.key,
    required this.animal,
    required this.continentColor,
    required this.onTap,
  });

  @override
  State<AnimalCard> createState() => _AnimalCardState();
}

class _AnimalCardState extends State<AnimalCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _bounceController;
  late Animation<double> _bounceAnimation;

  @override
  void initState() {
    super.initState();
    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _bounceAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.15), weight: 40),
      TweenSequenceItem(tween: Tween(begin: 1.15, end: 0.95), weight: 30),
      TweenSequenceItem(tween: Tween(begin: 0.95, end: 1.0), weight: 30),
    ]).animate(CurvedAnimation(
      parent: _bounceController,
      curve: Curves.easeOut,
    ));
  }

  void _handleTap() {
    _bounceController.forward(from: 0);
    widget.onTap();
  }

  @override
  void dispose() {
    _bounceController.dispose();
    super.dispose();
  }

  // Map animal names to emoji for placeholder visuals
  String get _animalEmoji {
    final emojiMap = {
      'lion': '\u{1F981}',
      'african elephant': '\u{1F418}',
      'giraffe': '\u{1F992}',
      'zebra': '\u{1F993}',
      'emperor penguin': '\u{1F427}',
      'leopard seal': '\u{1F9AD}',
      'orca': '\u{1F433}',
      'snow petrel': '\u{1F426}',
      'tiger': '\u{1F405}',
      'giant panda': '\u{1F43C}',
      'orangutan': '\u{1F9A7}',
      'asian elephant': '\u{1F418}',
      'red fox': '\u{1F98A}',
      'brown bear': '\u{1F43B}',
      'hedgehog': '\u{1F994}',
      'eurasian lynx': '\u{1F408}',
      'bison': '\u{1F9AC}',
      'raccoon': '\u{1F99D}',
      'moose': '\u{1F98C}',
      'bald eagle': '\u{1F985}',
      'llama': '\u{1F999}',
      'jaguar': '\u{1F406}',
      'capybara': '\u{1F401}',
      'toucan': '\u{1F99C}',
      'kangaroo': '\u{1F998}',
      'koala': '\u{1F428}',
      'wombat': '\u{1F43B}',
      'platypus': '\u{1F9A6}',
    };
    return emojiMap[widget.animal.name.toLowerCase()] ?? '\u{1F43E}';
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _bounceAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _bounceAnimation.value,
          child: child,
        );
      },
      child: GestureDetector(
        onTap: _handleTap,
        child: Container(
          width: AppTheme.animalCardSize,
          height: AppTheme.animalCardSize + 24,
          decoration: BoxDecoration(
            color: widget.continentColor.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: widget.continentColor.withValues(alpha: 0.5),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: widget.continentColor.withValues(alpha: 0.3),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _animalEmoji,
                style: const TextStyle(fontSize: 40),
              ),
              const SizedBox(height: 4),
              Text(
                widget.animal.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
