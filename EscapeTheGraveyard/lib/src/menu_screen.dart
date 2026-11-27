import 'dart:async';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'package:game/src/game.dart';

/// The opening menu screen
/// Shows title, instructions, and play button
class MenuScreen extends PositionComponent with HasGameReference<MyGame> {
  MenuScreen();

  // Fixed viewport dimensions - must match camera resolution in game.dart
  static const double viewportWidth = 800;
  static const double viewportHeight = 600;

  bool _isVisible = true; // Controls whether menu is shown

  /// Initializes the menu when added to the game
  @override
  FutureOr<void> onLoad() async {
    // Set menu size to match game screen
    size = Vector2(game.size.x, game.size.y);
    priority = 1000; // Render on top of everything

    await _buildMenu();

    return super.onLoad();
  }

  /// Builds all the menu UI components
  Future<void> _buildMenu() async {
    final displayWidth = game.size.x;
    final displayHeight = game.size.y;

    // Dark semi-transparent background
    final background = RectangleComponent(
      size: Vector2(displayWidth, displayHeight),
      paint: Paint()..color = const Color.fromARGB(255, 37, 37, 37).withOpacity(0.9),
      priority: 1,
      position: Vector2.zero(),
    );
    add(background);

    // Game title
    final titleText = TextComponent(
      text: 'ESCAPE THE GRAVEYARD',
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Colors.red,
          fontSize: 56,
          fontWeight: FontWeight.bold,
          shadows: [
            Shadow(
              offset: Offset(4, 4),
              blurRadius: 8,
              color: Colors.black,
            ),
          ],
        ),
      ),
      anchor: Anchor.center,
      position: Vector2(displayWidth / 2, displayHeight / 4 - 54),
      priority: 2,
    );
    add(titleText);

    // Instructions box background
    final instructionsBox = RectangleComponent(
      size: Vector2(600, 280),
      paint: Paint()..color = const Color.fromARGB(255, 51, 51, 51),
      position: Vector2(displayWidth / 2 - 300, displayHeight / 2 - 180),
      priority: 1,
    );
    add(instructionsBox);

    // Instructions title
    final instructionsTitle = TextComponent(
      text: 'HOW TO PLAY',
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Colors.white,
          fontSize: 28,
          fontWeight: FontWeight.bold,
        ),
      ),
      anchor: Anchor.center,
      position: Vector2(displayWidth / 2, displayHeight / 2 - 140),
      priority: 2,
    );
    add(instructionsTitle);

    // Instructions text
    final instructionsText = TextComponent(
      text: '''
    USE THE ARROW KEYS OR WASD TO COLLECT THE WANDERING 

      SOULS TO ESCAPE THE GRAVEYARD. AVOID THE GHOSTS AND
    
         ZOMBIES THAT ROAM THE AREA. PRESS SPACE TO START!
      ''',
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Colors.white,
          fontSize: 18,
          height: 1.5,
        ),
      ),
      position: Vector2(displayWidth / 2 - 280, displayHeight / 2 - 100),
      priority: 2,
    );
    add(instructionsText);

    // Play button background
    final playButtonBg = RectangleComponent(
      size: Vector2(300, 70),
      paint: Paint()..color = const Color.fromARGB(255, 44, 83, 45),
      position: Vector2(displayWidth / 2 - 150, displayHeight * 0.75 -35),
      priority: 1,
    );
    add(playButtonBg);

    // Play button border for emphasis
    final playButtonBorder = RectangleComponent(
      size: Vector2(310, 80),
      paint: Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
      position: Vector2(displayWidth / 2 - 155, displayHeight * 0.75 - 40),
      priority: 1,
    );
    add(playButtonBorder);

    // Play button text
    final playButtonText = TextComponent(
      text: 'PRESS SPACE TO START',
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Colors.white,
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
      ),
      anchor: Anchor.center,
      position: Vector2(displayWidth / 2, displayHeight * 0.75),
      priority: 2,
    );
    add(playButtonText);
  }

  // Hides menu and starts the game
  void startGame() {
    if (!_isVisible) return;
    
    _isVisible = false;
    removeFromParent(); // Remove menu from game
    
    print('Starting game!');
  }

  // Check if menu is currently visible
  bool get isVisible => _isVisible;
}