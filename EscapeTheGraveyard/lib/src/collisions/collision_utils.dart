import 'package:game/src/collisions/collision_block.dart';
import 'package:game/src/player.dart';
// Check for collision between player and a collision block
bool checkCollision(Player player, CollisionBlock block) {
  // Get player's hitbox position and size
  final hitbox = player.hitbox;
  final playerX = player.position.x + hitbox.offsetX;
  final playerY = player.position.y + hitbox.offsetY;
  final playerWidth = hitbox.width;
  final playerHeight = hitbox.height;
  // Get block's position and size
  final blockX = block.x;
  final blockY = block.y;
  final blockWidth = block.width;
  final blockHeight = block.height;
  // AABB collision detection
  return (playerY < blockY + blockHeight && playerY + playerHeight > blockY && playerX < blockX + blockWidth && playerX + playerWidth > blockX);
}