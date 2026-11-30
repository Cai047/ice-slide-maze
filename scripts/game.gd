extends Node2D

const Board = preload("res://scripts/ice_board.gd")
const Levels = preload("res://scripts/levels.gd")
const DIRECTIONS := {
	KEY_UP: Vector2i.UP, KEY_DOWN: Vector2i.DOWN, KEY_LEFT: Vector2i.LEFT, KEY_RIGHT: Vector2i.RIGHT,
	KEY_W: Vector2i.UP, KEY_S: Vector2i.DOWN, KEY_A: Vector2i.LEFT, KEY_D: Vector2i.RIGHT,
}

@export_range(0.01, 0.5, 0.01) var seconds_per_tile := 0.10
var board: Board
var level_index := 0
var cell := Vector2i.ZERO
var move_count := 0
var sliding := false
var won := false
var motion: Tween

@onready var view = $BoardView


func _ready() -> void:
	$Action.pressed.connect(_on_action)
	start_level(0)


func start_level(index: int) -> void:
	if motion:
		motion.kill()
	level_index = index
	board = Board.new(PackedStringArray(Levels.LEVELS[index].rows))
	cell = board.start
	move_count = 0
	sliding = false
	won = false
	view.board = board
	view.skating = false
	view.facing = Vector2.DOWN
	view.penguin_position = Vector2(cell)
	_refresh_hud()


func request_slide(direction: Vector2i) -> void:
	if sliding or won:
		return
	var stop := board.slide(cell, direction)
	if stop == cell:
		return
	sliding = true
	view.skating = true
	view.facing = Vector2(direction)
	move_count += 1
	_refresh_hud()
	# The board decides the destination. The tween only controls how the trip looks.
	motion = create_tween()
	motion.tween_property(view, "penguin_position", Vector2(stop), cell.distance_to(stop) * seconds_per_tile
			).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	motion.tween_callback(_finish_slide.bind(stop))


func _finish_slide(stop: Vector2i) -> void:
	cell = stop
	sliding = false
	won = cell == board.goal
	view.skating = false
	view.queue_redraw()
	_refresh_hud()


func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	var key: Key = event.keycode
	if DIRECTIONS.has(key):
		request_slide(DIRECTIONS[key])
	elif key == KEY_R:
		start_level(level_index)
	elif key in [KEY_ENTER, KEY_KP_ENTER] and won:
		_on_action()
	else:
		return
	get_viewport().set_input_as_handled()


func _on_action() -> void:
	if won:
		start_level((level_index + 1) % Levels.LEVELS.size())
	else:
		start_level(level_index)


func _refresh_hud() -> void:
	$LevelCount.text = "MAZE  %02d / %02d" % [level_index + 1, Levels.LEVELS.size()]
	$LevelName.text = Levels.LEVELS[level_index].name
	$Moves.text = str(move_count)
	if won:
		var finished := level_index == Levels.LEVELS.size() - 1
		$Status.text = "All mazes cleared!" if finished else "Fish caught!"
		$Action.text = "Play again    ↵" if finished else "Next maze    ↵"
	else:
		$Status.text = "Stop on the fish."
		$Action.text = "Restart    R"
