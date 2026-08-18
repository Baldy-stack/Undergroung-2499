extends Node3D

var is_rotating: bool = false
var rotation_speed: float = 0.005
@export var camera: Camera3D # Assicurati di assegnare la telecamera nell'Inspector

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass


func _unhandled_input(event: InputEvent) -> void:
	# Usiamo il TASTO DESTRO del mouse per ruotare (così non blocca il trascinamento col sinistro)
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_RIGHT:
			is_rotating = event.pressed
			
	elif event is InputEventMouseMotion and is_rotating:
		rotate_y(-event.relative.x * rotation_speed)
