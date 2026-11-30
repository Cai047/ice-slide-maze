# Ice Slide Maze

An eight-maze Godot puzzle. Pick a direction and the penguin slides until a wall stops it. Finish a maze by coming to rest on the fish.

Open `project.godot` in Godot 4.7 and press F5 to play.

- Arrow keys or WASD to slide
- R to restart the current maze, even during a slide
- Enter after catching the fish to continue

## Run the checks

From this folder, run the Godot executable with:

```sh
godot --headless --import  # Import the bundled fonts on a fresh checkout.
godot --headless --fixed-fps 60 --script res://tests/test_maze.gd
```

The suite follows a known solution to each maze and checks every stopping cell. It also exercises restart during motion, a second direction during a slide, and two animation speeds. The second maze intentionally routes the penguin across the fish on its first slide.

To check that the tests catch an early win, a temporary copy was changed to stop immediately on contact with the fish. Eight assertions failed, including the expected result of the first slide in maze two. The initial three-maze build passed all 44 checks.
