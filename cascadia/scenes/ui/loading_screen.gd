extends Control

@export var label : Label

var count = 0
var label_text = "Loading"

func _on_timer_timeout() -> void:
	count = (count + 1) % 4
	var text = label_text
	for i in count:
		text = text + "."
	label.text = text
	
	
