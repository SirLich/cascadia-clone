extends Camera2D


@export var drag: float = 0.2

var clicked
var current_pos
var last_pos
var new_position = null
var stored_position = position

var click_timer = Timer.new()
const click_threshold = 0.2

func _ready():
	click_timer.one_shot = true
	add_child(click_timer)

	last_pos = get_viewport().get_mouse_position()

func _process(delta):
	current_pos = get_viewport().get_mouse_position()
	if clicked:
		new_position = position - (current_pos - last_pos) * zoom
	elif new_position: position = position + (new_position - position) * drag
	last_pos = current_pos

func _input(event):
	if event is InputEventMouseButton:
		clicked = event.pressed
		if clicked:
			if click_timer.is_stopped():
				click_timer.start(click_threshold)
		else:
			if !click_timer.is_stopped():
				click_timer.stop()
	elif event is InputEventMouseMotion:
		if clicked:
			stored_position -= event.relative * zoom
			if click_timer.is_stopped():
				position = stored_position
		else:
			stored_position = position
