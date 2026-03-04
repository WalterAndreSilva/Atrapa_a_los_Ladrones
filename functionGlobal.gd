extends Node

# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.

#con esta funcion cierro el juego con escape
func _unhandled_input(event):
    if event is InputEventKey:
        if event.pressed and event.scancode == KEY_ESCAPE:
            get_tree().quit()
