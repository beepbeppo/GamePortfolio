import 'dart:async';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'package:game/src/game.dart';

class GameHUD extends PositionComponent with HasGameReference<MyGame> {
  GameHUD();
  
  // Fixed viewport dimensions - must match camera resolution in game.dart
  static const double viewportWidth = 800;
  static const double viewportHeight = 600;
  
  // HUD components
  late TextComponent scoreText;
  late TextComponent timerText;

  List<SpriteComponent> hearts = []; // Health display
  //  Game state tracking
  int currentHealth = 3;
  int maxHealth = 3;
  int spiritsCollected = 0;
  int totalSpirits = 10;
  double elapsedTime = 0;
  double timeLimit = 120; 
  // Flags to prevent multiple overlays
  bool victoryShown = false;
  bool gameOverShown = false;

  @override
  FutureOr<void> onLoad() async {
    // We'll set size dynamically when showing overlays
    
    // Health display
    await _createHearts();

    // Score display
    scoreText = TextComponent(
      text: 'Spirits: $spiritsCollected/$totalSpirits',
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Color.fromARGB(255, 157, 169, 145),
          fontSize: 24,
          fontWeight: FontWeight.bold,
          shadows: [
            Shadow(
              offset: Offset(2, 2),
              blurRadius: 3,
              color: Color.fromARGB(255, 0, 0, 0),
            ),
          ],
        ),
      ),
      position: Vector2(20, 50),
      priority: 100,
    );

    // Timer display
    timerText = TextComponent(
      text: _formatTime(timeLimit),
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Colors.white,
          fontSize: 24,
          fontWeight: FontWeight.bold,
          shadows: [
            Shadow(
              offset: Offset(2, 2),
              blurRadius: 3,
              color: Colors.black,
            ),
          ],
        ),
      ),
      position: Vector2(20, 80),
      priority: 100,
    );
    // Add components to HUD
    add(scoreText);
    add(timerText);

    return super.onLoad();
  }

  Future<void> _createHearts() async { // Load heart sprites and create heart components
    final fullHeartSprite = await game.loadSprite('Heart_Full.png');
    final emptyHeartSprite = await game.loadSprite('Heart_Empty.png');
    // Create heart components
    for (int i = 0; i < maxHealth; i++) {
      final heart = SpriteComponent(
        sprite: fullHeartSprite,
        size: Vector2(32, 32),
        position: Vector2(20 + (i * 40), 20),
        priority: 100,
      );
      hearts.add(heart);
      add(heart);
    }
    // Store sprites for later use
    _fullHeartSprite = fullHeartSprite;
    _emptyHeartSprite = emptyHeartSprite;
  }

  late Sprite _fullHeartSprite;
  late Sprite _emptyHeartSprite;

  @override
  void update(double dt) {
    super.update(dt);
    
    // Only update timer if game is not over and level not complete
    if (!game.gameOver && !game.levelComplete && elapsedTime < timeLimit) {
      elapsedTime += dt;
      
      // Clamp to timeLimit to prevent negative time
      if (elapsedTime >= timeLimit) {
        elapsedTime = timeLimit;
      }
      
      final remainingTime = timeLimit - elapsedTime;
      timerText.text = _formatTime(remainingTime);
      
      // Change color when time is running out
      if (remainingTime < 30 && remainingTime > 0) {
        timerText.textRenderer = TextPaint(
          style: const TextStyle(
            color: Colors.red,
            fontSize: 24,
            fontWeight: FontWeight.bold,
            shadows: [
              Shadow(
                offset: Offset(2, 2),
                blurRadius: 3,
                color: Colors.black,
              ),
            ],
          ),
        );
      }
    }
  }
  
  // Update health display based on current health
  void updateHealth(int health) {
    currentHealth = health;
    
    for (int i = 0; i < hearts.length; i++) {
      if (i < currentHealth) {
        hearts[i].sprite = _fullHeartSprite;
      } else {
        hearts[i].sprite = _emptyHeartSprite;
      }
    }
  }
  
  // Update score display based on spirits collected
  void updateScore(int collected) {
    spiritsCollected = collected;
    scoreText.text = 'Spirits: $spiritsCollected/$totalSpirits';
    
    // Check win condition
    if (spiritsCollected >= totalSpirits && !victoryShown) {
      _showVictory();
    }
  }

  String _formatTime(double seconds) {
    // Clamp to 0 to prevent negative time display
    final clampedSeconds = seconds.clamp(0.0, double.infinity);
    final minutes = (clampedSeconds / 60).floor();
    final secs = (clampedSeconds % 60).floor();
    return 'Time: ${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }
  
  // Show victory overlay
  void _showVictory() async {
    if (victoryShown) {
      return;
    }
    victoryShown = true;
    
    // Get viewport size from the camera
    final displayWidth = game.mapWidth ?? game.size.x;
    final displayHeight = game.mapHeight ?? game.size.y;
    
    // Create semi-transparent background
    final background = RectangleComponent(
      size: Vector2(displayWidth, displayHeight),
      paint: Paint()..color = Colors.black.withOpacity(0.7),
      priority: 199,
      position: Vector2.zero(),
    );

    await add(background);
    // Victory text
    final victoryText = TextComponent(
      text: 'LEVEL COMPLETE!',
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Colors.green,
          fontSize: 48,
          fontWeight: FontWeight.bold,
          shadows: [
            Shadow(
              offset: Offset(3, 3),
              blurRadius: 5,
              color: Colors.black,
            ),
          ],
        ),
      ),
      anchor: Anchor.center,
      position: Vector2(displayWidth / 2, displayHeight / 2),
      priority: 200,
    );
    await add(victoryText);
    // Stats text
    final statsText = TextComponent(
      text: 'Spirits Collected: $spiritsCollected/$totalSpirits\nTime Remaining: ${_formatTime(timeLimit - elapsedTime)}',
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Colors.white,
          fontSize: 24,
          fontWeight: FontWeight.bold,
          shadows: [
            Shadow(
              offset: Offset(2, 2),
              blurRadius: 3,
              color: Colors.black,
            ),
          ],
        ),
      ),
      anchor: Anchor.center,
      position: Vector2(displayWidth / 2, displayHeight / 2 + 60),
      priority: 200,
    );
    await add(statsText);
    // Continue prompt
    final continueText = TextComponent(
      text: 'Press SPACE to continue...',
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Colors.red,
          fontSize: 20,
          fontWeight: FontWeight.bold,
          shadows: [
            Shadow(
              offset: Offset(2, 2),
              blurRadius: 3,
              color: Colors.black,
            ),
          ],
        ),
      ),
      anchor: Anchor.center,
      position: Vector2(displayWidth / 2, displayHeight / 2 + 120),
      priority: 200,
    );
    await add(continueText);     
    // Wait a frame for mounting
    await Future.delayed(const Duration(milliseconds: 50));
  }
  
  // Show game over overlay
  void showGameOver({String reason = 'GAME OVER'}) async {
    if (gameOverShown) {
      return;
    }
    gameOverShown = true;

    // Get viewport size from the camera
    final displayWidth = game.mapWidth ?? game.size.x;
    final displayHeight = game.mapHeight ?? game.size.y;
    
    // Create semi-transparent background
    final background = RectangleComponent(
      size: Vector2(displayWidth, displayHeight),
      paint: Paint()..color = Colors.black.withOpacity(0.7),
      priority: 199,
      position: Vector2.zero(),
    );
    await add(background);
    // Game over text
    final gameOverText = TextComponent(
      text: reason,
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Colors.red,
          fontSize: 48,
          fontWeight: FontWeight.bold,
          shadows: [
            Shadow(
              offset: Offset(3, 3),
              blurRadius: 5,
              color: Colors.black,
            ),
          ],
        ),
      ),
      anchor: Anchor.center,
      position: Vector2(displayWidth / 2, displayHeight / 2),
      priority: 200,
    );
    await add(gameOverText);
    // Retry prompt
    final retryText = TextComponent(
      text: 'Press SPACE to Retry...',
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Colors.red,
          fontSize: 24,
          fontWeight: FontWeight.bold,
          shadows: [
            Shadow(
              offset: Offset(2, 2),
              blurRadius: 3,
              color: Colors.black,
            ),
          ],
        ),
      ),
      anchor: Anchor.center,
      position: Vector2(displayWidth / 2, displayHeight / 2 + 60),
      priority: 200,
    );
    await add(retryText);
    
    // Wait a frame for mounting
    await Future.delayed(const Duration(milliseconds: 50));
  }
  
  // Check if time is up
  bool isTimeUp() {
    return elapsedTime >= timeLimit;
  }
  
  // Check if player has won
  bool hasWon() {
    return spiritsCollected >= totalSpirits;
  }
  
  // Reset HUD state for a new game
  void reset() {
    elapsedTime = 0;
    spiritsCollected = 0;
    currentHealth = maxHealth;
    victoryShown = false;
    gameOverShown = false;

    updateHealth(currentHealth);
    updateScore(0);
    
    // Remove any existing overlay components
    final overlayComponents = children.where((child) => 
      child is RectangleComponent || 
      (child is TextComponent && child.priority >= 199)
    ).toList();
    
    for (final component in overlayComponents) {
      component.removeFromParent();
    }
  }
}