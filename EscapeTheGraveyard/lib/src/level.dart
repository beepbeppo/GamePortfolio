import 'dart:async';
import 'package:flame/components.dart';
import 'package:flame_tiled/flame_tiled.dart';
import 'package:game/src/collisions/collision_block.dart';
import 'package:game/src/game.dart';
import 'package:game/src/player.dart';
import 'package:game/src/enemy.dart';
import 'package:game/src/spirits.dart';

class Level extends World with HasGameReference<MyGame> {
  final String levelName; //tmx file
  final Player player; // reference to the player

  Level({required this.levelName, required this.player});

  late TiledComponent map; // Tiled map component
  List<CollisionBlock> collisionBlocks = []; // List of collision blocks
  final List<SpriteComponent> relativeTiles = []; // Tiles with depth sorting

  // loads level and spawns objects
  @override
  FutureOr<void> onLoad() async {
    map = await TiledComponent.load("$levelName.tmx", Vector2.all(16));
    // render map below other objects
    map.priority = -1000;
    await add(map);
    // Add collisions
    _addCollisions();
    await _spawnObjects();  
    //calculate map dimensions for player boundaries
    final mapWidth = map.tileMap.map.width * map.tileMap.map.tileWidth;
    final mapHeight = map.tileMap.map.height * map.tileMap.map.tileHeight;
    player.setMapSize(Vector2(mapWidth.toDouble(), mapHeight.toDouble()));

    return super.onLoad();
  }

  @override
  void update(double dt) {
    super.update(dt);

    // Update priorities for depth sorting
    player.priority = 1000 + (player.position.y + player.size.y).toInt();
    // Update priorities for enemies and spirits
    for (final child in children) {
      if (child is Zombie) {
        child.priority = 1000 + (child.position.y + child.size.y).toInt();
      }
      if (child is Ghost) {
        child.priority = 1000 + (child.position.y + child.size.y).toInt();
      }
      if (child is Spirit) {
        child.priority = 1000 + (child.position.y + child.size.y).toInt();
      }
    }
  }
  // Add collision blocks from Tiled map
  void _addCollisions() {
    final collisionsLayer = map.tileMap.getLayer<ObjectGroup>('Collisions');
    if (collisionsLayer != null) {
      
      for (final collisionObject in collisionsLayer.objects) {
        final block = CollisionBlock(
          position: Vector2(collisionObject.x, collisionObject.y),
          size: Vector2(collisionObject.width, collisionObject.height),
        );
        collisionBlocks.add(block);
        add(block);
      }
      // Pass collision blocks to player
      player.collisionBlocks = collisionBlocks;
    }
  }
// Spawn objects based on Tiled map spawn points
  Future<void> _spawnObjects() async {  
    final spawnPointsLayer = map.tileMap.getLayer<ObjectGroup>("Spawnpoints");

    if (spawnPointsLayer != null) {
      
      for (final spawnPoint in spawnPointsLayer.objects) {
        // Determine object type and spawn accordingly
        switch (spawnPoint.class_) {
          case "player":
            player.position = Vector2(spawnPoint.x, spawnPoint.y);
            player.priority = 1000 + (spawnPoint.y + 32).toInt();
            await add(player);  
            break;
          case "zombie":
            await _spawnEnemy(spawnPoint, EnemyType.zombie);
            break;
          case "ghost":
            await _spawnEnemy(spawnPoint, EnemyType.ghost);
            break;
          case "spirit":
            await _spawnSpirit(spawnPoint);
            break;
        } 
      }
    } 
  }
  // Spawn enemy based on type and Tiled object properties
  Future<void> _spawnEnemy(TiledObject enemyObject, EnemyType enemyType) async {
    if (enemyType == EnemyType.zombie) {
      List<Vector2> patrolPoints = [];
      Vector2 spawnPosition;
      
      if (enemyObject.polyline.isNotEmpty) {   
        spawnPosition = Vector2(enemyObject.x, enemyObject.y);
        
        for (final point in enemyObject.polyline) {
          patrolPoints.add(Vector2(
            enemyObject.x + point.x,
            enemyObject.y + point.y,
          ));
        }
      } else {
        spawnPosition = Vector2(enemyObject.x, enemyObject.y);
        
        final x = enemyObject.x;
        final y = enemyObject.y;
        patrolPoints = [
          Vector2(x, y),
          Vector2(x + 100, y),
          Vector2(x + 100, y + 100),
          Vector2(x, y + 100),
        ];
      }
      // Create and add the zombie enemy
      final zombie = Zombie(
        position: spawnPosition,
        patrolPoints: patrolPoints,
      );
      
      zombie.priority = 1000 + (spawnPosition.y + 32).toInt();
      zombie.collisionBlocks = collisionBlocks;
      
      await add(zombie);
      //create and add ghost enemy
    } else if (enemyType == EnemyType.ghost) {
      final ghost = Ghost(
        position: Vector2(enemyObject.x, enemyObject.y),
      );
      ghost.priority = 1000 + (enemyObject.y + 32).toInt();
      
      await add(ghost);
    }
  }
  // Spawn spirit at Tiled object position
  Future<void> _spawnSpirit(TiledObject spiritObject) async {
    final spirit = Spirit(
      position: Vector2(spiritObject.x, spiritObject.y),
    );

    spirit.priority = 1000 + (spiritObject.y + 32).toInt();

    print('Spawning spirit at position: (${spiritObject.x}, ${spiritObject.y})');
    await add(spirit);
  }

  void cleanup() {
    // Remove all enemies, spirits, and other game objects
    final childrenToRemove = children.toList();
    for (final child in childrenToRemove) {
      if (child is Zombie || child is Ghost || child is Spirit || child is Player) {
        child.removeFromParent();
      }
    }
    // Clear collision blocks
    collisionBlocks.clear();
    // Remove the map
    if (children.contains(map)) {
      map.removeFromParent();
    }
  }
}