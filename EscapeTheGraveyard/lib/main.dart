import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:game/src/game.dart';

//sets up flutter app and initializes flame game
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Force fullscreen mode (hides status bar and navigation on mobile)
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Container(
          // Make container fill entire screen
          width: double.infinity,
          height: double.infinity,
          color: Colors.black, // Background color
          child: GameWidget(
            game: MyGame(), //runs the main game
          ),
        ),
      ),
    ),
  );
}
