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
@onready var basic_instructions: String = $HowTo.text


func _ready() -> void:
	$Action.pressed.connect(_on_action)
	%CoverAction.pressed.connect(_on_action)
	%CoverCaption.text = "%d PUZZLE MAZES" % Levels.LEVELS.size()


func start_level(index: int) -> void:
	if motion:
		motion.kill()
	$Cover.hide()
	level_index = index
	board = Board.new(PackedStringArray(Levels.LEVELS[index].rows))
	$HowTo.text = "Stop on a gold diamond to\nopen or close the blue gates." if board.has_gates else basic_instructions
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
	if $Cover.visible or sliding or won:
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
	board.land_on(stop)
	sliding = false
	won = cell == board.goal
	view.skating = false
	view.queue_redraw()
	_refresh_hud()
	if won and level_index == Levels.LEVELS.size() - 1:
		_show_victory()


func _show_victory() -> void:
	var finale: Dictionary = Levels.LEVELS[level_index]
	%CoverCaption.text = "FINAL MAZE  /  %s" % str(finale.name).to_upper()
	%CoverTitle.text = "All mazes\ncleared!"
	%CoverBody.text = "You caught the last fish in %d moves." % move_count
	if finale.has("par"):
		%CoverBody.text += "\nShortest route: %d moves." % finale.par
	%CoverAction.text = "Play again"
	%Lagoon.victory = true
	$Cover.show()


func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	var key: Key = event.keycode
	if $Cover.visible:
		if key not in [KEY_ENTER, KEY_KP_ENTER]:
			return
		_on_action()
	elif DIRECTIONS.has(key):
		request_slide(DIRECTIONS[key])
	elif key == KEY_R:
		start_level(level_index)
	elif key in [KEY_ENTER, KEY_KP_ENTER] and won:
		_on_action()
	else:
		return
	get_viewport().set_input_as_handled()


func _on_action() -> void:
	if $Cover.visible:
		start_level(0)
	elif won:
		start_level(level_index + 1)
	else:
		start_level(level_index)


func _refresh_hud() -> void:
	$LevelCount.text = "MAZE  %02d / %02d" % [level_index + 1, Levels.LEVELS.size()]
	$LevelName.text = Levels.LEVELS[level_index].name
	var level: Dictionary = Levels.LEVELS[level_index]
	$MovesCaption.text = "MOVES"
	$Moves.text = str(move_count)
	if won and level.has("par"):
		$MovesCaption.text = "YOUR MOVES   /   SHORTEST"
		$Moves.text = "%d / %d" % [move_count, level.par]
	if won:
		$Status.text = "Fish caught!"
		$Action.text = "Next maze    ↵"
	else:
		if board.has_gates:
			$Status.text = "Gates open · Find the fish" if board.gates_open else "Gates closed · Find the fish"
		else:
			$Status.text = "Stop on the fish."
		$Action.text = "Restart    R"
