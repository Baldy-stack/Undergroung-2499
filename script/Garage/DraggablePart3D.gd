extends StaticBody3D
class_name DraggablePart3D

@export var part_data: PartData

var is_dragging: bool = false
var original_position: Vector3
var camera: Camera3D

signal dropped_on_target(part: PartData)

func _ready() -> void:
	original_position = global_position
	camera = get_viewport().get_camera_3d()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			if _is_mouse_over_this_object():
				start_drag()
				get_viewport().set_input_as_handled()
		elif is_dragging and not event.pressed:
			# Quando rilasci il mouse, controlliamo se siamo sopra una DropZone
			try_drop()

func _is_mouse_over_this_object() -> bool:
	if not camera:
		return false
	var mouse_pos = get_viewport().get_mouse_position()
	var ray_origin = camera.project_ray_origin(mouse_pos)
	var ray_end = ray_origin + camera.project_ray_normal(mouse_pos) * 1000.0
	
	var space_state = get_world_3d().direct_space_state
	var query = PhysicsRayQueryParameters3D.create(ray_origin, ray_end)
	query.collide_with_bodies = true
	
	var result = space_state.intersect_ray(query)
	if result and result.has("collider"):
		return result.collider == self
	return false

func start_drag() -> void:
	is_dragging = true
	# Disattiva temporaneamente la collisione del pezzo mentre lo trascini 
	# per evitare che interferisca con i raycast o le aree sottostanti
	collision_layer = 0
	collision_mask = 0

func _process(_delta: float) -> void:
	if is_dragging and camera:
		var mouse_pos = get_viewport().get_mouse_position()
		
		# Visto che il robot si trova a una certa profondità, usiamo un piano fisso 
		# basato sulla posizione iniziale (original_position) anziché una distanza fissa a caso.
		# Creiamo un piano che passa per la posizione originale del pezzo ed è rivolto verso la camera.
		var plane = Plane(camera.global_transform.basis.z, original_position)
		var ray_origin = camera.project_ray_origin(mouse_pos)
		var ray_normal = camera.project_ray_normal(mouse_pos)
		
		var intersection = plane.intersects_ray(ray_origin, ray_normal)
		if intersection != null:
			global_position = intersection
func try_drop() -> void:
	is_dragging = false
	
	# Disattiva subito i processi per evitare che continui a seguire il mouse o a fare calcoli
	set_process(false)
	
	var mouse_pos = get_viewport().get_mouse_position()
	var ray_origin = camera.project_ray_origin(mouse_pos)
	var ray_end = ray_origin + camera.project_ray_normal(mouse_pos) * 1000.0
	
	var space_state = get_world_3d().direct_space_state
	var query = PhysicsRayQueryParameters3D.create(ray_origin, ray_end)
	query.collide_with_areas = true
	query.collide_with_bodies = false
	
	var result = space_state.intersect_ray(query)
	var dropped_on_valid_zone = false
	
	if result and result.has("collider"):
		var collider = result.collider
		var target_node = collider
		if not target_node.has_method("ricevi_pezzo") and target_node.get_parent():
			target_node = target_node.get_parent()
			
		if target_node and target_node.has_method("ricevi_pezzo"):
			# Trovata! Chiamiamo la ricezione
			target_node.ricevi_pezzo(self)
			dropped_on_valid_zone = true
			
	# Se NON è stato rilasciato sulla zona valida, torna allo scaffale
	if not dropped_on_valid_zone:
		global_position = original_position
		# Riattiva le collisioni e il processo per poterlo ritrascinare
		collision_layer = 1
		collision_mask = 1
		set_process(true)
		print("Rilasciato fuori zona: il pezzo torna alla posizione originale.")
