extends SceneTree

const Board = preload("res://scripts/ice_board.gd")
const Levels = preload("res://scripts/levels.gd")
const Game = preload("res://scenes/main.tscn")
# Each entry lists the expected stops of one known solution in order.
const SOLUTIONS := [
	[Vector2i(5, 4), Vector2i(5, 2)],
	# First slide passes the fish at (3, 3). Only the fourth slide wins.
	[Vector2i(5, 3), Vector2i(5, 1), Vector2i(3, 1), Vector2i(3, 3)],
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
	game.start_level(0)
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
		var advance := InputEventKey.new()
		advance.keycode = KEY_ENTER
		advance.pressed = true
		root.push_input(advance, true)
		advance.pressed = false
		root.push_input(advance, true)
		var next_index := (index + 1) % Levels.LEVELS.size()
		_check(game.level_index == next_index and game.cell == game.board.start and not game.won,
			"Enter advances one maze and wraps after the final maze")
		_report("Level %d solution" % (index + 1), before)
	game.free()
	print("Ice Slide Maze: %d checks, %d failures." % [checks, failures])
	quit(1 if failures > 0 else 0)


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


func _play_solution(game, index: int, pace: float) -> void:
	game.start_level(index)
	game.seconds_per_tile = pace
	var stops: Array = SOLUTIONS[index]
	for move_number in range(stops.size()):
		var expected: Vector2i = stops[move_number]
		var step: Vector2i = (expected - game.cell).sign()
		game.request_slide(step)
		await _wait_for_rest(game)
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
