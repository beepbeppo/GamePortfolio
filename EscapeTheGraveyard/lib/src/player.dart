import 'dart:async';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/src/services/keyboard_key.g.dart';
import 'package:game/src/game.dart';
import 'package:game/src/collisions/collision_block.dart';
import 'package:game/src/collisions/collision_utils.dart';
import 'package:game/src/collisions/custom_hitbox.dart';
import 'package:game/src/audio_manager.dart';

enum PlayerState { //player sprite states
  idleUp("charup", 1),
  idleDown("chardown", 1),
  idleRight("charright", 1),
  idleLeft("charleft", 1),
  walkUp("charup", 4),
  walkDown("chardown", 4),
  walkRight("charright", 4),
  walkLeft("charleft", 4),
  ;

  final String assetName; //name of sprite file
  final int frameCount; //number of frames in animation
  const PlayerState(this.assetName, this.frameCount);
}

enum WalkDirection { //direction player is facing
  up,
  down,
  left,
  right,
}

class Player extends SpriteAnimationGroupComponent 
    with HasGameReference<MyGame>, CollisionCallbacks {
  
  Player({super.position});
  //position tracking
  late final Vector2 startingPosition; //initial spawn position
  late Vector2 mapSize; //size of current map
  //animations for different states
  late final SpriteAnimation idleUpAnimation;
  late final SpriteAnimation idleDownAnimation;
  late final SpriteAnimation idleRightAnimation;
  late final SpriteAnimation idleLeftAnimation;

  late final SpriteAnimation walkUpAnimation;
  late final SpriteAnimation walkDownAnimation;
  late final SpriteAnimation walkRightAnimation;
  late final SpriteAnimation walkLeftAnimation;
  // movement variables
  Vector2 velocity = Vector2.zero();
  Vector2 lastPosition = Vector2.zero();
  double moveSpeed = 100.0;

  double HorizontalMovement = 0.0;
  double VerticalMovement = 0.0;
  WalkDirection lastWalkDirection = WalkDirection.down;

  CustomHitbox hitbox = const CustomHitbox( //player hitbox dimensions
    offsetX: 8,
    offsetY: 20,
    width: 16,
    height: 12,
  );

  List<CollisionBlock> collisionBlocks = []; //collision blocks in current level

  // Health system
  int currentHealth = 3;
  int maxHealth = 3;
  bool isInvulnerable = false;
  double invulnerabilityTimer = 0;
  final double invulnerabilityDuration = 2.0;

  // Collectibles
  int spiritsCollected = 0;

  @override //initialize player
  FutureOr<void> onLoad() {
    startingPosition = position; //store initial position
    lastPosition.setFrom(position); //set last position to current

    _loadAllAnimation(); //load all player animations
    add(RectangleHitbox( //add hitbox for collision detection
      position: Vector2(hitbox.offsetX, hitbox.offsetY),
      size: Vector2(hitbox.width, hitbox.height),
    ));
    return super.onLoad();
  }
  //sets boundaries and keeps player within map limits
  void setMapSize(Vector2 size) {
    mapSize = size;
  }
  void clampToBounds() { //
    position.x = position.x.clamp(0.0, mapSize.x - size.x);
    position.y = position.y.clamp(0.0, mapSize.y - size.y);
  }
  //handles movement, collision detection and animation updates
  @override
  void update(double dt) {
    _updatePlayerMovement(dt);
    clampToBounds();
    _updatePlayerState();
    _updateInvulnerability(dt);

    super.update(dt);
  }
  //handles invulnerability timer and blinking effect (cooldown after taking damage)
  void _updateInvulnerability(double dt) {
    if (isInvulnerable) {
      invulnerabilityTimer -= dt;
      
      opacity = (invulnerabilityTimer * 10).floor() % 2 == 0 ? 0.5 : 1.0;
      
      if (invulnerabilityTimer <= 0) {
        isInvulnerable = false;
        opacity = 1.0;
      }
    }
  }
  //updates player position based on input and checks for collisions
  void _updatePlayerMovement(double dt) {
    lastPosition.setFrom(position);

    velocity.x = HorizontalMovement * moveSpeed;
    position.x += velocity.x * dt;
    _checkHorizontalCollisions();

    velocity.y = VerticalMovement * moveSpeed;
    position.y += velocity.y * dt;
    _checkVerticalCollisions();
  }
  //updates player animation state based on movement direction
  void _updatePlayerState() {
    PlayerState playerState = switch (lastWalkDirection) {
      WalkDirection.down => PlayerState.idleDown,
      WalkDirection.up => PlayerState.idleUp,
      WalkDirection.left => PlayerState.idleLeft,
      WalkDirection.right => PlayerState.idleRight,
    };
    //if moving switch to walking animation
    if (velocity.x > 0) {
      playerState = PlayerState.walkRight;
    }
    if (velocity.x < 0) {
      playerState = PlayerState.walkLeft;
    }
    if (velocity.y > 0) {
      playerState = PlayerState.walkDown;
    }
    if (velocity.y < 0) {
      playerState = PlayerState.walkUp;
    }
    current = playerState;
  }

  // Handle keyboard input from game
  void handleKeyInput(Set<LogicalKeyboardKey> keysPressed) {
    HorizontalMovement = 0;
    VerticalMovement = 0;
    // Check horizontal movement first,, priority to horizontal movement
    final isLeftKeyPressed = keysPressed.contains(LogicalKeyboardKey.arrowLeft) || 
                             keysPressed.contains(LogicalKeyboardKey.keyA);
    final isRightKeyPressed = keysPressed.contains(LogicalKeyboardKey.arrowRight) || 
                              keysPressed.contains(LogicalKeyboardKey.keyD);
    // Check Vertical movement only if no horizontal keys are pressed
    if (!isLeftKeyPressed && !isRightKeyPressed) {
      final isUpKeyPressed = keysPressed.contains(LogicalKeyboardKey.keyW) || 
                            keysPressed.contains(LogicalKeyboardKey.arrowUp);
      final isDownKeyPressed = keysPressed.contains(LogicalKeyboardKey.keyS) || 
                              keysPressed.contains(LogicalKeyboardKey.arrowDown);

      VerticalMovement += isUpKeyPressed ? -1 : 0;
      VerticalMovement += isDownKeyPressed ? 1 : 0;
      // Update last walk direction 
      if (VerticalMovement > 0) {
        lastWalkDirection = WalkDirection.down;
      } else if (VerticalMovement < 0) {
        lastWalkDirection = WalkDirection.up;
      }
    } else {
      HorizontalMovement += isLeftKeyPressed ? -1 : 0;
      HorizontalMovement += isRightKeyPressed ? 1 : 0;
      // Update last walk direction
      if (HorizontalMovement > 0) {
        lastWalkDirection = WalkDirection.right;
      } else if (HorizontalMovement < 0) {
        lastWalkDirection = WalkDirection.left;
      }
    }
  }
  //loads all player animations into a map
  void _loadAllAnimation() {
    size = Vector2(32, 32);
    idleUpAnimation = _spriteAnimation(PlayerState.idleUp);
    idleDownAnimation = _spriteAnimation(PlayerState.idleDown);
    idleRightAnimation = _spriteAnimation(PlayerState.idleRight);
    idleLeftAnimation = _spriteAnimation(PlayerState.idleLeft);

    walkUpAnimation = _spriteAnimation(PlayerState.walkUp);
    walkDownAnimation = _spriteAnimation(PlayerState.walkDown);
    walkRightAnimation = _spriteAnimation(PlayerState.walkRight);
    walkLeftAnimation = _spriteAnimation(PlayerState.walkLeft);
    //map states to animations
    animations = {
      PlayerState.idleUp: idleUpAnimation,
      PlayerState.idleDown: idleDownAnimation,
      PlayerState.idleRight: idleRightAnimation,
      PlayerState.idleLeft: idleLeftAnimation,
      PlayerState.walkUp: walkUpAnimation,
      PlayerState.walkDown: walkDownAnimation,
      PlayerState.walkRight: walkRightAnimation,
      PlayerState.walkLeft: walkLeftAnimation,
    };

    current = PlayerState.idleDown;
  }
  //creates animation from sprite sheet
  SpriteAnimation _spriteAnimation(PlayerState state) {
    return SpriteAnimation.fromFrameData(
      game.images.fromCache("${state.assetName}.png"),
      SpriteAnimationData.sequenced(
        amount: state.frameCount,
        stepTime: 0.1,
        textureSize: Vector2.all(16),
      ),
    );
  }
//checks collisions,, stops player + sound
  void _checkHorizontalCollisions() {
    for (final block in collisionBlocks) {
      if (checkCollision(this, block)) {
        AudioManager.playHitWall();
        if (velocity.x > 0) {
          velocity.x = 0;
          position.x = block.x - hitbox.offsetX - hitbox.width;
          break;
        }
        if (velocity.x < 0) {
          velocity.x = 0;
          position.x = block.x + block.width - hitbox.offsetX;
        }
      }
    }
  }
  void _checkVerticalCollisions() {
    for (final block in collisionBlocks) {
      if (checkCollision(this, block)) {
        AudioManager.playHitWall();
        if (velocity.y > 0) {
          velocity.y = 0;
          position.y = block.y - hitbox.height - hitbox.offsetY;
          break;
        }
        if (velocity.y < 0) {
          velocity.y = 0;
          position.y = block.y + block.height - hitbox.offsetY;
        }
      }
    }
  }
  //reduce health when taking damage and temporary invulnerability
  void takeDamage(int damage) {
    if (isInvulnerable) return;
    currentHealth -= damage;
    AudioManager.playHitEnemy(); 

    if (currentHealth <= 0) {
      die();
    } else {
      isInvulnerable = true;
      invulnerabilityTimer = invulnerabilityDuration;
    }

    game.updatePlayerHealth(currentHealth);
  }
  //gives health back to player
  void heal(int amount) {
    currentHealth = (currentHealth + amount).clamp(0, maxHealth);
    game.updatePlayerHealth(currentHealth);
  }
  //health = 0 triggers game over
  void die() {
    game.onPlayerDeath();
  }
  //resets player stats for new level
  void resetForNewLevel() {
    currentHealth = maxHealth;
    spiritsCollected = 0;
    isInvulnerable = false;
    invulnerabilityTimer = 0;
    opacity = 1.0;
  }
  //increments spirit count and updates game UI
  void collectSpirit() {
    spiritsCollected++;
    print('Spirits collected: $spiritsCollected');
    AudioManager.playCollectSpirit();

    game.updateSpiritsCollected(spiritsCollected);
  }
  //resets player stats to initial values
  void resetStats() {
    currentHealth = maxHealth;
    spiritsCollected = 0;
    isInvulnerable = false;
  }
}