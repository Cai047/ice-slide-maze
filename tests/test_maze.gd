extends SceneTree

const Board = preload("res://scripts/ice_board.gd")
const Levels = preload("res://scripts/levels.gd")
const Game = preload("res://scenes/main.tscn")
# Each entry lists the expected stops of one known solution in order.
const SOLUTIONS := [
	# The long way
	[Vector2i(1, 1), Vector2i(6, 1), Vector2i(6, 2), Vector2i(3, 2),
		Vector2i(3, 4), Vector2i(4, 4)],
	# Side channel
	[Vector2i(7, 5), Vector2i(1, 5), Vector2i(1, 1), Vector2i(4, 1),
		Vector2i(4, 3), Vector2i(5, 3), Vector2i(5, 2)],
	# Twin ridges
	[Vector2i(6, 4), Vector2i(6, 1), Vector2i(1, 1), Vector2i(1, 6),
		Vector2i(2, 6), Vector2i(2, 4), Vector2i(3, 4), Vector2i(3, 5)],
	# Double switchback
	[Vector2i(5, 1), Vector2i(4, 1), Vector2i(4, 5), Vector2i(6, 5),
		Vector2i(6, 3), Vector2i(1, 3), Vector2i(1, 6), Vector2i(3, 6)],
	# Split inlet
	[Vector2i(3, 7), Vector2i(3, 1), Vector2i(1, 1), Vector2i(1, 4),
		Vector2i(5, 4), Vector2i(5, 7), Vector2i(7, 7), Vector2i(7, 5),
		Vector2i(5, 5)],
	# One last pass
	[Vector2i(7, 7), Vector2i(4, 7), Vector2i(4, 4), Vector2i(1, 4),
		Vector2i(1, 7), Vector2i(2, 7), Vector2i(2, 2), Vector2i(3, 2),
		Vector2i(3, 5), Vector2i(7, 5)],
	# Fault line
	[Vector2i(5, 7), Vector2i(5, 6), Vector2i(6, 6), Vector2i(6, 4),
		Vector2i(8, 4), Vector2i(8, 1), Vector2i(1, 1), Vector2i(1, 4),
		Vector2i(4, 4), Vector2i(4, 5), Vector2i(2, 5), Vector2i(2, 8),
		Vector2i(1, 8), Vector2i(1, 6), Vector2i(3, 6)],
	# The spillway
	[Vector2i(10, 8), Vector2i(9, 8), Vector2i(9, 7), Vector2i(3, 7),
		Vector2i(3, 2), Vector2i(1, 2), Vector2i(1, 1), Vector2i(2, 1),
		Vector2i(2, 6), Vector2i(8, 6), Vector2i(8, 1), Vector2i(7, 1),
		Vector2i(7, 2), Vector2i(5, 2), Vector2i(5, 8), Vector2i(7, 8),
		Vector2i(7, 5), Vector2i(8, 5)],
	# The false shore
	[Vector2i(1, 7), Vector2i(1, 5), Vector2i(2, 5), Vector2i(2, 1),
		Vector2i(1, 1), Vector2i(1, 3), Vector2i(10, 3), Vector2i(10, 5),
		Vector2i(9, 5), Vector2i(9, 8), Vector2i(10, 8), Vector2i(10, 7),
		Vector2i(7, 7), Vector2i(7, 6), Vector2i(5, 6), Vector2i(5, 2),
		Vector2i(7, 2), Vector2i(7, 1), Vector2i(6, 1), Vector2i(6, 4),
		Vector2i(2, 4)],
	# The last lock
	[Vector2i(5, 1), Vector2i(1, 1), Vector2i(1, 4), Vector2i(3, 4),
		Vector2i(3, 5), Vector2i(2, 5), Vector2i(2, 6), Vector2i(1, 6),
		Vector2i(1, 9), Vector2i(2, 9), Vector2i(2, 8), Vector2i(6, 8),
		Vector2i(6, 6), Vector2i(11, 6), Vector2i(11, 5), Vector2i(9, 5),
		Vector2i(9, 9), Vector2i(8, 9), Vector2i(8, 6), Vector2i(8, 7),
		Vector2i(8, 6), Vector2i(5, 6), Vector2i(5, 9), Vector2i(4, 9),
		Vector2i(4, 7), Vector2i(6, 7), Vector2i(6, 8), Vector2i(1, 8),
		Vector2i(1, 6), Vector2i(2, 6), Vector2i(2, 1), Vector2i(5, 1),
		Vector2i(5, 3), Vector2i(7, 3), Vector2i(7, 4), Vector2i(6, 4),
		Vector2i(6, 2), Vector2i(1, 2)],
]

var checks := 0
var failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var before := failures
	_test_board_rules()
	_report("Board rules", before)
	var game = Game.instantiate()
	root.add_child(game)
	await process_frame
	before = failures
	_check(game.get_node("Cover").visible and game.get_node("%CoverAction").text == "Start game",
		"Launching the game presents the start screen")
	_check(game.get_node("Cover/Backdrop").size.is_equal_approx(root.get_visible_rect().size),
		"The cover fills the viewport and hides the board underneath")
	_press_key(KEY_RIGHT)
	_press_key(KEY_R)
	_check(game.get_node("Cover").visible and game.board == null,
		"Movement and restart inputs wait for the player to start")
	_press_key(KEY_ENTER)
	_check(not game.get_node("Cover").visible and game.level_index == 0 and game.cell == game.board.start,
		"Enter starts the first maze from the title")
	_report("Start screen", before)
	before = failures
	await _test_restart(game, Vector2i.RIGHT)
	await _test_input_during_slide(game, Vector2i.RIGHT)
	_report("Restart and input during a slide", before)
	_check(Levels.LEVELS.size() == SOLUTIONS.size(), "Every maze has a recorded solution")
	for index in range(mini(Levels.LEVELS.size(), SOLUTIONS.size())):
		before = failures
		await _play_solution(game, index, 0.01)
		if index == 0:
			await _play_solution(game, index, 0.04)
		var final_maze := index == Levels.LEVELS.size() - 1
		_check(game.get_node("Cover").visible == final_maze,
			"Only the final fish opens the victory screen")
		if final_maze:
			var final_cell: Vector2i = game.cell
			_press_key(KEY_LEFT)
			_press_key(KEY_R)
			_check(game.get_node("Cover").visible and game.cell == final_cell and game.won,
				"Movement and restart do not dismiss the victory screen")
		_press_key(KEY_ENTER)
		var next_index := (index + 1) % Levels.LEVELS.size()
		_check(game.level_index == next_index and game.cell == game.board.start and not game.won,
			"Enter advances one maze and wraps after the final maze")
		_report("Level %d solution" % (index + 1), before)
	before = failures
	await _test_gate_restart(game)
	await _test_over_par_finish(game)
	_report("Ice gates and optional move target", before)
	before = failures
	_check(game.get_node("%CoverBody").text.contains("40 moves") and game.get_node("%CoverBody").text.contains("38 moves"),
		"Victory shows actual moves and the shortest route separately")
	_check(game.get_node("Cover").visible and game.get_node("%CoverAction").text == "Play again",
		"Winning over par still offers a new run")
	_click_cover_button(game)
	_check(not game.get_node("Cover").visible and game.level_index == 0 and game.move_count == 0 and not game.won,
		"Clicking Play again starts a fresh first maze")
	_report("Victory screen and replay", before)
	game.free()
	print("Ice Slide Maze: %d checks, %d failures." % [checks, failures])
	quit(1 if failures > 0 else 0)


func _press_key(key: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = key
	for pressed: bool in [true, false]:
		event.pressed = pressed
		root.push_input(event, true)


func _click_cover_button(game) -> void:
	var button: Button = game.get_node("%CoverAction")
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.position = button.get_global_rect().get_center()
	for pressed: bool in [true, false]:
		click.pressed = pressed
		root.push_input(click, true)


func _test_board_rules() -> void:
	var crossing = Board.new(PackedStringArray(["######", "#SF..#", "######"]))
	_check(crossing.start == Vector2i(1, 1) and crossing.goal == Vector2i(2, 1),
		"Board loads the start and fish from their marked cells")
	_check(crossing.slide(crossing.start, Vector2i.RIGHT) == Vector2i(4, 1),
		"Crossing a fish does not stop the slide")
	_check(crossing.slide(crossing.start, Vector2i.LEFT) == crossing.start,
		"Pushing against a wall keeps the penguin in place")
	_check(crossing.slide(crossing.start, Vector2i.ZERO) == crossing.start,
		"Zero direction keeps the penguin in place")
	_check(crossing.slide(crossing.start, Vector2i(1, 1)) == crossing.start,
		"Diagonal inputs are ignored")
	var landing = Board.new(PackedStringArray(["#####", "#S.F#", "#####"]))
	_check(landing.slide(landing.start, Vector2i.RIGHT) == landing.goal,
		"The penguin can stop on a fish backed by a wall")


func _test_gate_restart(game) -> void:
	var index := Levels.LEVELS.size() - 1
	game.start_level(index)
	game.seconds_per_tile = 0.01
	for stop: Vector2i in SOLUTIONS[index]:
		game.request_slide((stop - game.cell).sign())
		await _wait_for_rest(game)
		if game.board.gates_open:
			break
	_check(game.board.gates_open, "Landing on the first switch opens the gates")
	game.get_node("Action").pressed.emit()
	_check(not game.board.gates_open and game.cell == game.board.start and game.move_count == 0,
		"Restart closes the gates again and returns the penguin to spawn")


func _test_over_par_finish(game) -> void:
	var index := Levels.LEVELS.size() - 1
	var longer: Array = SOLUTIONS[index].duplicate()
	# Go down and back up from the first stop, adding two legal slides.
	longer.insert(1, Vector2i(5, 3))
	longer.insert(2, Vector2i(5, 1))
	await _play_solution(game, index, 0.01, longer)
	_check(game.won and game.get_node("Moves").text == "40 / 38",
		"Two extra slides still clear the finale and show the optional target")


func _test_restart(game, step: Vector2i) -> void:
	var origin: Vector2i = game.cell
	game.seconds_per_tile = 0.04
	game.request_slide(step)
	await create_timer(0.03).timeout
	_check(game.sliding, "Restart test begins with a slide in progress")
	var restart := InputEventKey.new()
	restart.keycode = KEY_R
	restart.physical_keycode = KEY_R
	restart.pressed = true
	game._unhandled_key_input(restart)
	# Wait past the abandoned slide so a stale completion callback is detectable.
	var old_stop: Vector2i = game.board.slide(origin, step)
	await create_timer(origin.distance_to(old_stop) * 0.04 + 0.2).timeout
	_check(game.cell == origin and game.move_count == 0 and not game.sliding and not game.won,
		"Restarting cancels the slide and keeps the level at its start")
	_check(game.view.penguin_position.is_equal_approx(Vector2(origin)),
		"The penguin is visually back at the start after restarting")


func _test_input_during_slide(game, step: Vector2i) -> void:
	var origin: Vector2i = game.cell
	var expected: Vector2i = game.board.slide(origin, step)
	game.request_slide(step)
	game.request_slide(-step)
	_check(game.cell == origin and game.sliding, "The endpoint is applied only at rest")
	await _wait_for_rest(game)
	_check(game.cell == expected and game.move_count == 1,
		"Another direction during a slide cannot reverse it or add a move")


func _play_solution(game, index: int, pace: float, route: Array = []) -> void:
	game.start_level(index)
	game.seconds_per_tile = pace
	var stops: Array = SOLUTIONS[index] if route.is_empty() else route
	var expected_open := false
	for move_number in range(stops.size()):
		var expected: Vector2i = stops[move_number]
		var step: Vector2i = (expected - game.cell).sign()
		game.request_slide(step)
		if game.board.rows[expected.y][expected.x] == "T":
			_check(game.board.gates_open == expected_open, "A switch waits for the penguin to stop")
			expected_open = not expected_open
		await _wait_for_rest(game)
		if game.board.has_gates:
			_check(game.board.gates_open == expected_open, "Only stopping on a switch changes the gates")
		_check(game.cell == expected, "Level %d, move %d: stop at %s" % [
			index + 1, move_number + 1, expected])
		_check(game.won == (move_number == stops.size() - 1),
			"Win only on the final stop of level %d" % (index + 1))
	_check(game.move_count == stops.size(), "Count one move per slide")


func _wait_for_rest(game) -> void:
	for frame in range(600):
		if not game.sliding:
			return
		await process_frame
	_check(false, "Slide timed out before returning to rest")


func _check(passed: bool, message: String) -> void:
	checks += 1
	if not passed:
		failures += 1
		printerr("FAIL: ", message)


func _report(group: String, previous_failures: int) -> void:
	print("PASS: " if failures == previous_failures else "FAIL: ", group)
