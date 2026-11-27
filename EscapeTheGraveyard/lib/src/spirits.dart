import 'dart:async';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:game/src/game.dart';
import 'package:game/src/player.dart';
// Spirit states
enum SpiritState {
  idle,
  collected,
}
// Spirit component #collect to win
class Spirit extends SpriteAnimationGroupComponent 
    with HasGameReference<MyGame>, CollisionCallbacks {
  
  Spirit({
    required super.position,
    super.size,
  });

  bool isCollected = false; // To prevent multiple collections of the same spirit

  @override
  FutureOr<void> onLoad() async { // Load the spirit sprite and animations
    size = Vector2.all(48);
    add(CircleHitbox(radius: 16));
    
    _loadAnimations();
    
    return super.onLoad();
  }

  void _loadAnimations() {
    // Create a floating/glowing animation for the spirit
    final idleAnimation = SpriteAnimation.fromFrameData(
      game.images.fromCache('WillOWispAnimation.png'), 
      SpriteAnimationData.sequenced(
        amount: 2,
        stepTime: 0.1,
        textureSize: Vector2(48,48),
        loop: true,
      ),
    );

    animations = { // Map SpiritState to its animation
      SpiritState.idle: idleAnimation,
    };

    current = SpiritState.idle;
  }

  @override  // Update method to handle any per-frame logic
  void update(double dt) {
    super.update(dt);
  }

  @override // Handle collision with the player for collection
  void onCollision(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollision(intersectionPoints, other);
    
    if (other is Player && !isCollected) {
      collect(other);
    }
  }
  // Handle the collection of the spirit
  void collect(Player player) {
    isCollected = true;
    player.collectSpirit();
    
    // Play collection animation/effect
    removeFromParent();
  }
}