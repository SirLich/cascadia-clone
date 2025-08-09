class_name Notification extends PanelContainer

@export var label : Label

func configure(text):
	label.text = text

func _on_button_button_up() -> void:
	self.queue_free()
