Anna Clinton Lee
CSCI 458 Final Project: Escape the Graveyard
Game Description:
    A 2D top-down survival game where players must collect wandering spirits while avoiding zombies
        and ghosts in a spooky cemetery, all before time runs out!

    An action-adventure game set in an old haunted cemetery. Players control a character who must 
        navigate through the graveyard, collecting 10 wandering spirits per level to help release
        them to the after-life, all while avoiding dangerous enemies. 

    The game features: 
        - A scary cemetery environment with detailed graphics.
        - Challenging enemy AI with patrolling zombies and stationary ghosts.
        - Time-based gameplay creating urgency and tension.
        - Health system with visual heart indicators.
        - Creepy sound effects and background music.

Core Features:
    Player Movement: 
        4-directional player movement is used with arrow keys and WASD. 

    Collision Detection: 
        Hitbox-based Collision with walls, building, and trees is blocked (player cannot run through 
        them). Collision with enemy ghosts and zombies results in -1 health, but do not prevent the 
        player from continuing through them. Collisions with the wandering spirits work in a similar 
        manner, but, after colliding with a spirit, it disappears and updates the status section at 
        the top left of the screen. 

    Win Condition: 
        Collect all 10 'wandering spirits' per level to proceed to the next without running
        out of time or hearts.

    Enemy AI: 
        Zombies:
            - Patrol via custom-defined paths.
            - 4-directional walking animations.
            - Deals 1 damage per second of contact with the player.
        Ghosts: 
            - Stationary enemies with an 'idle' jump-scare animation.
            - Deals 1 damage per .5 seconds of contact.
            - Guard key paths to spirit locations.

    Health System and Damage: 
        The player starts of with full health (3 hearts) and can only take damage from 
        running into zombies or ghosts. Each runin with an enemy results in -1 damage as well 
        as a cool off period to prevent consecutive damage. Once the player reaches 0 hearts, 
        the game over page is displayed with the option to retry. 

    Collectibles: 
        Collectible items (wandering spirits) are scattered around the map and are collected
        by simply running through them. There is a tracker at the top left that updates in
        real time with how many the player has collected. 

    Timer: 
        Each level is given a timer of 2 minutes (120 seconds) which is located below the 
        Collectible status bar. The time turns red when only 30 seconds remain and once time is
        out you see a game over statement with the option to retry.

    Sound Effects:
        The background music is implemented as soon as the user interacts with the keyboard. It plays
        on a loop thorughout the whole game. A ghostly moaning sound plays every time the player 
        collides with a wall, building, or tree. A swooshing sound plays every time the player collects
        a spirit. Every time the player runs into one of the enemies, the players breathing gets fast.
        When a level is completed successfully, a celebratory "yippee!" plays as the "go to next level"
        page appears.

    Visual Features:
        Depth sorting: Multi-layered Tiled map with background and foreground elements.
        Animated Sprites: sprite animations for player and enemies in all directions.
        HUD Display: Visual heart icons for health, spirit collection counter, and countdown timer with
            color changing alert.
        Menu System: Opening menu with game instructions.
        Victory and Game Over Screens: End game screen with option to retry and move onto the next level 
            with end-game statistics. 

Assets Sources:
    Cemetery and Collectibles: Old Town Cemetery Starter Tileset
        https://hypnobius.itch.io/old-town-cemetery

    Character: Momoka Free Character Asset
        https://butterymilk.itch.io/momoka

    Enemies:
        Ghosts: Pixel Cute Ghost
            https://creasta.itch.io/pixel-cute-ghost

        Zombies: Post-apocalypse Pixel Art - Asset Pack
            https://thelazystone.itch.io/post-apocalypse-pixel-art-asset-pack
    Audio: 
        Background Music: Crying_moaning_ambience_3.wav
        Enemy Collision: Breathing_fast.wav
        Collectible PickUp: Swoosh_3.wav
        Wall Collision: Ghost_moan_2.wav
            (All 4 from the following pack) 
            https://yourpalrob.itch.io/must-have-horror-sound-effects
            
        Level Win: yipee-45360.mp3
            https://pixabay.com/sound-effects/yipee-45360/
    