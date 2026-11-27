import 'dart:async';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:game/src/game.dart';
import 'package:game/src/player.dart';
import 'package:game/src/collisions/collision_block.dart';
// Enemy Types
enum EnemyType {
  zombie,
  ghost,
}
//animation states for zombies
enum ZombieState {
  walkDown,
  walkUp,
  walkLeft,
  walkRight,
}
//animation state for ghosts
enum GhostState {
  idle,
}
// Zombie enemy that patrols between points and damages the player on contact
class Zombie extends SpriteAnimationGroupComponent<ZombieState> 
    with HasGameReference<MyGame>, CollisionCallbacks {
  
  Zombie({
    required super.position,
    required this.patrolPoints, //list of patrol points
  });
//patrol properties
  final List<Vector2> patrolPoints;
  int _currentPointIndex = 0;
  double moveSpeed = 50.0;
  bool movingForward = true;
  Vector2 velocity = Vector2.zero();
  // Damage properties
  int damageAmount = 1;
  double damageCooldown = 0;
  final double damaageCooldownTime = 1.0;

  List<CollisionBlock> collisionBlocks = [];
//initialize zombie
  @override
  FutureOr<void> onLoad() async {
    size = Vector2.all(32);
    add(RectangleHitbox());
    _loadZombieAnimation();
    
    // Start at the first patrol point
    if (patrolPoints.isNotEmpty) {
      position = patrolPoints[0].clone();
      _currentPointIndex = 0;
    }
    
    return super.onLoad();
  }
//walking animations and properties
  void _loadZombieAnimation(){
    final walkUpAnimation = SpriteAnimation.fromFrameData( //walking up animation
      game.images.fromCache('zombieup.png'), 
      SpriteAnimationData.sequenced(
        amount: 4,
        stepTime: 0.1,
        textureSize: Vector2(32,32),
        loop: true,
      ),
    );

    final walkDownAnimation = SpriteAnimation.fromFrameData( //walking down animation
      game.images.fromCache('zombiedown.png'), 
      SpriteAnimationData.sequenced(
        amount: 4,
        stepTime: 0.1,
        textureSize: Vector2(32,32),
        loop: true,
      ),
    );

    final walkLeftAnimation = SpriteAnimation.fromFrameData( //walking left animation
      game.images.fromCache('zombieleft.png'), 
      SpriteAnimationData.sequenced(
        amount: 4,
        stepTime: 0.1,
        textureSize: Vector2(32,32),
        loop: true,
      ),
    );

    final walkRightAnimation = SpriteAnimation.fromFrameData( //walking right animation
      game.images.fromCache('zombieright.png'), 
      SpriteAnimationData.sequenced(
        amount: 4,
        stepTime: 0.1,
        textureSize: Vector2(32,32),
        loop: true,
      ),
    );
    //map animations to states
    animations = {
      ZombieState.walkUp: walkUpAnimation,
      ZombieState.walkDown: walkDownAnimation,
      ZombieState.walkLeft: walkLeftAnimation,
      ZombieState.walkRight: walkRightAnimation,
    };
    current = ZombieState.walkDown;  //zombie starts walking down
  }

  @override
  void update(double dt) {
    super.update(dt);
    // Update damage cooldown
    if (damageCooldown > 0) {
      damageCooldown -= dt;
    }
    // Patrol behavior
    if (patrolPoints.isNotEmpty && patrolPoints.length >= 2) {
      _patrolBehavior(dt);
      _updateZombieAnimation();
    }
  }

  void _patrolBehavior(double dt) {
    // Get target point
    final targetPoint = patrolPoints[_currentPointIndex];
    final direction = (targetPoint - position).normalized();

    // Move toward target
    velocity = direction * moveSpeed;
    position += velocity * dt;

    // Check if reached target (within 10 pixels)
    final distance = position.distanceTo(targetPoint);
    if (distance < 10) {
      _moveToNextPoint();
    }
  }

  void _updateZombieAnimation() {
    // Only update animation if zombie is actually movin
    if (velocity.x.abs() > velocity.y.abs()) {
      if (velocity.x > 0) {
        current = ZombieState.walkRight;
      } else {
        current = ZombieState.walkLeft;
      }
    } else {
      if (velocity.y > 0) {
        current = ZombieState.walkDown;
      } else {
        current = ZombieState.walkUp;
      }
    }
  }
  // Move to the next patrol point, reversing direction if at the ends
  void _moveToNextPoint() {
    if (patrolPoints.length < 2) return;

    if (movingForward) {
      _currentPointIndex++;
      if (_currentPointIndex >= patrolPoints.length) {
        // Reached end, go backward
        _currentPointIndex = patrolPoints.length - 2;
        if (_currentPointIndex < 0) _currentPointIndex = 0;
        movingForward = false;
      }
    } else {
      _currentPointIndex--;
      if (_currentPointIndex < 0) {
        // Reached start, go forward
        _currentPointIndex = 1;
        if (_currentPointIndex >= patrolPoints.length) {
          _currentPointIndex = patrolPoints.length - 1;
        }
        movingForward = true;
      }
    }
  }

  @override
  void onCollision(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollision(intersectionPoints, other);
    // Damage player on collision
    if (other is Player) {
      _damagePlayer(other);
    }
  }
  // Damage player method with cooldown
  void _damagePlayer(Player player) {
    if (damageCooldown <= 0) {
      player.takeDamage(damageAmount);
      damageCooldown = damaageCooldownTime;
    }
  }
}
// Ghost enemy that floats and damages the player on contact
class Ghost extends SpriteAnimationComponent with HasGameReference<MyGame>, CollisionCallbacks {
  // Initialize ghost
  Ghost({
    required super.position,
  });

  int damageAmount = 1;
  double damageCooldown = 0;
  final double damaageCooldownTime = 0.5;
  // Load ghost animation
  @override
  FutureOr<void> onLoad() async {
    size = Vector2.all(48);
    add(RectangleHitbox());
    // Idle floating animation
    animation = SpriteAnimation.fromFrameData(
      game.images.fromCache('ghost.png'),
      SpriteAnimationData.sequenced(
        amount: 25, 
        stepTime: .15, 
        textureSize: Vector2(60,60),
        loop: true,
        amountPerRow: 5,
        ),
    );

    return super.onLoad();
  }
  // Update method to handle damage cooldown
  @override
  void update(double dt) {
    super.update(dt);
    
    if (damageCooldown > 0) {
      damageCooldown -= dt;
    }
  }
  // Handle collision with player
  @override
  void onCollision(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollision(intersectionPoints, other);
    
    if (other is Player) {
      _damagePlayer(other);
    }
  }
  // Damage player method with cooldown
  void _damagePlayer(Player player) {
    if (damageCooldown <= 0) {
      player.takeDamage(damageAmount);
      damageCooldown = damaageCooldownTime;
    }
  }
}