# Ice Slide Maze

A ten-maze Godot puzzle. Pick a direction and the penguin slides until a wall stops it. Finish a maze by coming to rest on the fish.

## Play

Open `project.godot` in Godot 4.7 and press F5. Click **Start game** or press Enter on the title screen.

- Arrow keys or WASD to slide
- R to restart the current maze, even during a slide
- Enter after catching the fish to continue

The last fish opens the victory screen with your final-maze move count and the shortest route. Click **Play again** or press Enter to start from maze one.

## What changed after playtesting

The opening puzzles felt too easy when I played them. I dropped the first two and kept *The long way* as the opener. The last four mazes now take at least 15, 18, 21, and 38 slides. Their move targets appear after you finish, so you can try a detour and still win. [Maze layouts](scripts/levels.gd)

In the finale, *The last lock*, a closed blue gate can act as the wall you need to stop against. Landing on either gold diamond opens both gates, and landing on a diamond again closes them. Sliding across a diamond leaves the gates alone. [Sliding and gate rules](scripts/ice_board.gd)

## Run the checks

From the project folder, run the first command once to import the assets. The second runs the tests.

```sh
godot --headless --import
godot --headless --fixed-fps 60 --script res://tests/test_maze.gd
```

In the original three-maze game, the penguin slides over the fish on its first move in maze two. When a test copy stopped the penguin as soon as it touched the fish, eight checks failed, including the one for that first move. [Original test suite](https://github.com/Cai047/ice-slide-maze/blob/c2bd120f49b520ac771b1cee9868d2800d98e9e1/tests/test_maze.gd)

## AI assistance

I used Codex during development. For example, it helped me implement the gate switches in the final maze and write a test that presses R mid-slide to make sure the penguin stays at the start after a restart. I decided which early mazes to cut after playing them myself.
