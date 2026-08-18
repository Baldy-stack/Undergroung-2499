extends Area3D
class_name DropZone3D

# Specifica quale slot rappresenta questa zona (es. "head", "left_arm", ecc.)
@export var target_slot: String = "head" 
@export var accepted_slot: PartData.SlotType # Es. SlotType.HEAD

func _ready() -> void:
	# Collega automaticamente il segnale di entrata dell'area (assicurati che il nodo sia un Area3D)
	if not is_connected("body_entered", _on_body_entered):
		body_entered.connect(_on_body_entered)
	if not is_connected("area_entered", _on_area_entered):
		area_entered.connect(_on_area_entered)

# Funzione nativa richiamata se entri con un PhysicsBody3D (es. RigidBody3D o CharacterBody3D)
func _on_body_entered(body: Node3D) -> void:
	_prova_a_agganciare(body)

# Funzione nativa richiamata se entri con un'altra Area3D (se il tuo pezzo è un'Area3D)
func _on_area_entered(area: Area3D) -> void:
	_prova_a_agganciare(area)

# Logica comune per verificare il pezzo e passarlo al Robot
func _prova_a_agganciare(pezzo: Node3D) -> void:
	# Verifica se l'oggetto ha un riferimento a PartData (o se è il pezzo giusto)
	# Se il pezzo trascinato ha uno script che contiene i dati, controlliamo lo slot
	if pezzo.has_method("get_part_data") or "part_data" in pezzo:
		var dati = pezzo.part_data if "part_data" in pezzo else pezzo.get_part_data()
		if dati and dati.slot != accepted_slot:
			print("Questo pezzo non appartiene a questo slot!")
			return

	# Trova il nodo Robot nella scena (aggiusta il percorso se necessario, es. get_parent().get_node("Robot"))
	var robot = get_node_or_null("../RobotPivot/Robot") 
	if robot and robot.has_method("equipaggia_pezzo_da_drop"):
		robot.equipaggia_pezzo_da_drop(target_slot, pezzo)
	else:
		print("Errore: Impossibile trovare il nodo Robot o il metodo di aggancio!")

func ricevi_pezzo(pezzo) -> void:
	var robot = get_node_or_null("/root/Garage/RobotPivot/Robot")
	if not robot:
		robot = get_node_or_null("../RobotPivot/Robot")
		
	if robot and robot.has_method("equipaggia_pezzo_da_drop"):
		robot.equipaggia_pezzo_da_drop(target_slot, pezzo)
	else:
		print("ERRORE: Robot non trovato dalla DropZone!")
