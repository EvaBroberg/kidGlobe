import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/audio/tts_service.dart';
import '../../core/logging/app_logger.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/animal.dart';
import '../../data/models/continent.dart';
import '../../data/repositories/content_repository.dart';
import '../animal/animal_card.dart';
import '../animal/animal_info_panel.dart';
import 'continent_map_painter.dart';

class ContinentScreen extends ConsumerStatefulWidget {
  final String continentId;

  const ContinentScreen({super.key, required this.continentId});

  @override
  ConsumerState<ContinentScreen> createState() => _ContinentScreenState();
}

class _ContinentScreenState extends ConsumerState<ContinentScreen>
    with SingleTickerProviderStateMixin {
  static const String _tag = 'Continent';

  Animal? _selectedAnimal;
  String? _currentSpokenText;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  late TtsService _tts;

  @override
  void initState() {
    super.initState();
    AppLogger.info(_tag, 'Opened continent: ${widget.continentId}');
    _tts = ref.read(ttsServiceProvider);

    _fadeController = AnimationController(
      vsync: this,
      duration: AppTheme.mediumAnimation,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );
    _fadeController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _tts.stop();
    super.dispose();
  }

  void _onAnimalTapped(Animal animal) {
    AppLogger.info(_tag, 'Animal tapped: ${animal.name}');

    setState(() {
      _selectedAnimal = animal;
      _currentSpokenText = animal.voiceLabel;
    });

    final tts = ref.read(ttsServiceProvider);
    final lines = [animal.voiceLabel, ...animal.facts];
    tts.speakSequence(lines).then((_) {
      if (mounted) {
        setState(() => _currentSpokenText = null);
      }
    });
  }

  void _closeInfoPanel() {
    ref.read(ttsServiceProvider).stop();
    setState(() {
      _selectedAnimal = null;
      _currentSpokenText = null;
    });
  }

  void _goBack() {
    AppLogger.info(_tag, 'Navigating back to globe');
    ref.read(ttsServiceProvider).stop();
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final continentAsync = ref.watch(continentProvider(widget.continentId));
    final animalsAsync = ref.watch(animalsForContinentProvider(widget.continentId));

    return Scaffold(
      backgroundColor: AppTheme.spaceBlack,
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: continentAsync.when(
          loading: () => const Center(
            child: CircularProgressIndicator(color: AppTheme.skyBlue),
          ),
          error: (e, _) => Center(
            child: Text('Error: $e', style: const TextStyle(color: Colors.white)),
          ),
          data: (continent) {
            if (continent == null) {
              return const Center(
                child: Text('Continent not found',
                    style: TextStyle(color: Colors.white)),
              );
            }
            return animalsAsync.when(
              loading: () => const Center(
                child: CircularProgressIndicator(color: AppTheme.skyBlue),
              ),
              error: (e, _) => Center(
                child: Text('Error: $e',
                    style: const TextStyle(color: Colors.white)),
              ),
              data: (animals) => _buildContent(continent, animals),
            );
          },
        ),
      ),
    );
  }

  Widget _buildContent(Continent continent, List<Animal> animals) {
    final color = AppTheme.continentColor(continent.id);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            color.withValues(alpha: 0.15),
            AppTheme.spaceBlack,
          ],
        ),
      ),
      child: SafeArea(
        child: Stack(
          children: [
            // Background continent map
            Positioned.fill(
              child: CustomPaint(
                painter: ContinentMapPainter(continent: continent),
              ),
            ),

            // Animals positioned on map
            ..._buildAnimalCards(animals, color),

            // Title
            Positioned(
              top: 8,
              left: 0,
              right: 0,
              child: Center(
                child: Text(
                  continent.name,
                  style: TextStyle(
                    color: color,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    shadows: [
                      Shadow(
                        color: Colors.black.withValues(alpha: 0.5),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Back button
            Positioned(
              top: 4,
              left: 8,
              child: GestureDetector(
                onTap: _goBack,
                child: Container(
                  width: AppTheme.backButtonSize,
                  height: AppTheme.backButtonSize,
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.4),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.3),
                      width: 2,
                    ),
                  ),
                  child: const Icon(
                    Icons.arrow_back_rounded,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
              ),
            ),

            // Animal info panel
            if (_selectedAnimal != null)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: AnimalInfoPanel(
                  animal: _selectedAnimal!,
                  continentColor: color,
                  currentSpokenText: _currentSpokenText,
                  onClose: _closeInfoPanel,
                ),
              ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildAnimalCards(List<Animal> animals, Color color) {
    return animals.map((animal) {
      return Positioned(
        left: 0,
        top: 0,
        right: 0,
        bottom: 0,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final x = animal.mapX * constraints.maxWidth -
                AppTheme.animalCardSize / 2;
            final y = animal.mapY * constraints.maxHeight -
                AppTheme.animalCardSize / 2;

            // Clamp to screen bounds
            final clampedX = x.clamp(8.0, constraints.maxWidth - AppTheme.animalCardSize - 8);
            final clampedY = y.clamp(60.0, constraints.maxHeight - AppTheme.animalCardSize - 40);

            return Stack(
              children: [
                Positioned(
                  left: clampedX,
                  top: clampedY,
                  child: AnimalCard(
                    animal: animal,
                    continentColor: color,
                    onTap: () => _onAnimalTapped(animal),
                  ),
                ),
              ],
            );
          },
        ),
      );
    }).toList();
  }
}
