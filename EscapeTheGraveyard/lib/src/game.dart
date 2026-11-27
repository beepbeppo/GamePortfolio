import 'dart:async';
import 'package:flame/camera.dart';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flame/sprite.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:game/src/level.dart';
import 'package:game/src/player.dart';
import 'package:game/src/game_hud.dart';
import 'package:game/src/audio_manager.dart';  
import 'package:game/src/menu_screen.dart';

class MyGame extends FlameGame with HasCollisionDetection, KeyboardEvents {
  MyGame();

  //game components
  late SpriteSheet cemetery1Sheet;
  Level? level; //current level
  CameraComponent? cam; //camera that follows player
  Player? player; //player character
  GameHUD? hud; //heads-up display for score, health, etc.
  MenuScreen? menuScreen; //main menu screen

  //game state
  int currentLevelNumber = 1;
  bool levelComplete = false; //true when player collects all spirits
  bool gameOver = false; //true when player runs out of health or time
  bool isLoading = false; //prevents multiple level loads simultaneously
  bool gameStarted = false; //true when game has started from menu
  
  // Camera bounds
  double? mapWidth;
  double? mapHeight;
  
  //initialize game!
  @override
  FutureOr<void> onLoad() async {
    await images.loadAllImages(); //preload all game sprites
    
    // Initialize audio
    await AudioManager.initialize();
    menuScreen = MenuScreen();
    add(menuScreen!);
    
    return super.onLoad();
  }

  //handles keyboard input and routes to appropriate place
  @override
  KeyEventResult onKeyEvent(
    KeyEvent event,
    Set<LogicalKeyboardKey> keysPressed,
  ) {
    //spacebar to start game from menu
    if (menuScreen != null && menuScreen!.isVisible) {
      if (keysPressed.contains(LogicalKeyboardKey.space)) {
        _startGame();
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    }

    AudioManager.playBackgroundMusic(); //starts music on first keypress
    
    //spacebar to advance level or retry on game over
    if (keysPressed.contains(LogicalKeyboardKey.space)) {
      if (levelComplete) {
        loadNextLevel();
        return KeyEventResult.handled;
      } else if (gameOver) {
        retryLevel();
        return KeyEventResult.handled;
      }
    }

    //route other keys to player for movement
    if (player != null && !paused) {
      player!.handleKeyInput(keysPressed);
    }
    return KeyEventResult.ignored;
  }

  Future<void> _startGame() async {
    if (gameStarted) return;
    gameStarted = true;
    
    // Remove menu
    if (menuScreen != null) {
      menuScreen!.startGame();
      menuScreen = null;
    }
    // Load the first level
    await _loadLevel("level$currentLevelNumber");
    
    // Start background music
    AudioManager.playBackgroundMusic();
  }

  //loads level from Tiled map file, sets up camera, world, and HUD
  Future<void> _loadLevel(String levelName) async {
    player = Player(); //creates new player instance
    level = Level(levelName: levelName, player: player!); //creates level instance
    
    // Add level first to get map size
    await add(level!);
    
    // Wait for level to load
    await Future.delayed(const Duration(milliseconds: 50));
    
    // Get the map dimensions and store them
    mapWidth = (level!.map.tileMap.map.width * level!.map.tileMap.map.tileWidth).toDouble();
    mapHeight = (level!.map.tileMap.map.height * level!.map.tileMap.map.tileHeight).toDouble();
    
    // Create camera with fixed resolution matching map size - this shows the entire map!
    cam = CameraComponent.withFixedResolution(
      world: level!,
      width: mapWidth!,
      height: mapHeight!,
    );

    // Center camera on the map
    cam!.viewfinder.anchor = Anchor.center;
    cam!.viewfinder.position = Vector2(mapWidth! / 2, mapHeight! / 2);
    
    // Add camera to game
    await add(cam!);
    
    // Wait to add HUD until components are mounted
    await Future.delayed(const Duration(milliseconds: 100));
    
    hud = GameHUD(); //add HUD
    cam!.viewport.add(hud!);
  }

  void updatePlayerHealth(int health) { //updates HUD with new health value for player
    hud?.updateHealth(health);
  }

  void updateSpiritsCollected(int collected) { //updates HUD with new spirits collected count
    hud?.updateScore(collected);
  }
  
  //game loop - checks for level completion or game over conditions
  @override
  void update(double dt) {
    super.update(dt);
    // Don't update game logic if menu is showing
    if (menuScreen != null && menuScreen!.isVisible) return;
    
    if (isLoading) return; //skip checks while loading
    
    //win condition: all spirits collected
    if (hud != null && hud!.hasWon() && !levelComplete && !gameOver) {
      levelComplete = true;
      
      // Play level complete sound
      AudioManager.playLevelComplete();
      //pause for rendering
      Future.delayed(const Duration(milliseconds: 100), () {
        if (!paused) pauseEngine();
      });
    }
    
    //lose condition: time up
    if (hud != null && hud!.isTimeUp() && !gameOver && !levelComplete) {
      gameOver = true;
      hud!.showGameOver(reason: 'TIME UP!');
      Future.delayed(const Duration(milliseconds: 100), () {
        if (!paused) pauseEngine();
      });
    }
  }

  void loadNextLevel() { //loads the next level after level win
    if (isLoading) return;
    isLoading = true;
    
    final nextLevel = currentLevelNumber + 1;
    _cleanupAndReload(nextLevel, isRetry: false);
  }

  void retryLevel() { //retries the current level after game over
    if (isLoading) return;
    isLoading = true;
    
    _cleanupAndReload(currentLevelNumber, isRetry: true);
  }
  
  //cleans up current level and reloads specified level
  void _cleanupAndReload(int levelNumber, {required bool isRetry}) async {
    if (paused) {
      resumeEngine();
    }
    
    final camToRemove = cam;
    final levelToRemove = level;
    final hudToRemove = hud;
    
    //clear references to current components
    cam = null;
    level = null;
    player = null;
    hud = null;
    
    // Clean up HUD first (it's in the viewport)
    if (hudToRemove != null && camToRemove?.viewport != null) {
      hudToRemove.removeFromParent();
    }
    
    //clean up level and all children
    if (levelToRemove != null) {
      final childrenList = levelToRemove.children.toList();
      for (final child in childrenList) {
        child.removeFromParent();
      }
      if (children.contains(levelToRemove)) {
        remove(levelToRemove);
      }
    }
    
    //remove camera
    if (camToRemove != null && children.contains(camToRemove)) {
      remove(camToRemove);
    }
    
    //wait for cleanup to finish
    await Future.delayed(const Duration(milliseconds: 150));
    
    //reset game state
    currentLevelNumber = levelNumber;
    levelComplete = false;
    gameOver = false;
    mapWidth = null;
    mapHeight = null;
    
    try { //attempt to load the specified level
      await _loadLevel("level$currentLevelNumber");
    } catch (e) {
      if (!isRetry) { //if loading next level fails, restart from level 1
        currentLevelNumber = 1;
        await _loadLevel("level1");
      }
    }
    isLoading = false;
  }
  
  //handles player death event
  void onPlayerDeath() {
    if (gameOver) return;
    gameOver = true;
    //show game over message
    hud?.showGameOver(reason: 'OUT OF HEALTH!');
    //pause after short delay
    Future.delayed(const Duration(milliseconds: 500), () {
      if (!paused) {
        pauseEngine();
      }
    });
  }

  @override //clean up audio resources on game removal
  void onRemove() {
    AudioManager.dispose();
    super.onRemove();
  }
}