extends Node3D
class_name Robot

# Riferimenti visivi ai nodi figli (le ancore importate da Blender)
@onready var head_anchor: Node3D = $Torso_test_ancors/A_head
@onready var left_arm_anchor: Node3D = $Torso_test_ancors/A_left_arm
@onready var right_arm_anchor: Node3D = $Torso_test_ancors/A_right_arm
@onready var legs_anchor: Node3D = $Torso_test_ancors/A_legs
@onready var slot_anchors = {
	"head": $Torso_test_ancors/A_head,
	"left_arm": $Torso_test_ancors/A_left_arm,
	"right_arm": $Torso_test_ancors/A_right_arm,
	"legs": $Torso_test_ancors/A_legs
}
var is_rotating: bool = false
var rotation_speed: float = 0.005 # Sensibilità della rotazione


# Il dizionario dei pezzi equipaggiati attivamente (collegato ai dati)
var equipped_parts = {
	PartData.SlotType.HEAD: null,
	PartData.SlotType.TORSO: null,
	PartData.SlotType.ARM_L: null,
	PartData.SlotType.ARM_R: null,
	PartData.SlotType.LEGS: null
}


# Funzione per equipaggiare un pezzo tramite dati (PartData)
func equip_part_data(part: PartData) -> void:
	if not part:
		return
		
	# 1. Salviamo il pezzo nel dizionario in base al suo slot
	equipped_parts[part.slot] = part
	
	# 2. Aggiorniamo la parte visiva 3D sul robot
	update_visuals(part.slot, part.mesh_model)

# Funzione corretta per gestire la mesh visiva usando le ancore Node3D
func update_visuals(slot: PartData.SlotType, new_mesh: Mesh) -> void:
	var target_anchor: Node3D = null
	
	# Mappatura tra SlotType del PartData e l'ancora corrispondente
	match slot:
		PartData.SlotType.HEAD:
			target_anchor = head_anchor
		PartData.SlotType.ARM_L:
			target_anchor = left_arm_anchor
		PartData.SlotType.ARM_R:
			target_anchor = right_arm_anchor
		PartData.SlotType.LEGS:
			target_anchor = legs_anchor
			
	if target_anchor and new_mesh:
		# Rimuoviamo eventuali vecchie mesh figlie collegate a questa ancora
		for child in target_anchor.get_children():
			child.queue_free()
			
		# Creiamo dinamicamente una MeshInstance3D per visualizzare il pezzo
		var mesh_instance = MeshInstance3D.new()
		mesh_instance.mesh = new_mesh
		
		# La inseriamo come figlia dell'ancora di Blender
		target_anchor.add_child(mesh_instance)
		
		# Azzeriamo posizione e rotazione locali per farlo combaciare perfettamente
		mesh_instance.position = Vector3.ZERO
		mesh_instance.rotation = Vector3.ZERO

# Funzione che raccoglie TUTTE le carte di tutti i pezzi equipaggiati per formare il mazzo
func generate_deck_from_parts() -> Array[CardData]:
	var current_deck: Array[CardData] = []
	
	for slot in equipped_parts:
		var part: PartData = equipped_parts[slot]
		if part and part.cards_provided:
			for card in part.cards_provided:
				current_deck.append(card)
				
	print("Mazzo generato con successo! Totale carte: ", current_deck.size())
	return current_deck	

# Funzione per agganciare un nodo 3D esistente (es. trascinato dalla dropzone)
# Teniamo traccia dei pezzi equipaggiati per slot (es. {"head": nodo_pezzo})
#var equipped_parts: Dictionary = {}

func equipaggia_pezzo_da_drop(slot_name: String, pezzo: Node3D):
	if not "part_data" in pezzo or not pezzo.part_data:
		return
		
	var slot_type = pezzo.part_data.slot
	
	if slot_anchors.has(slot_name):
		var anchor_nodo = slot_anchors[slot_name]
		
		# 1. GESTIONE SOSTITUZIONE (SWAP): Se c'è già un pezzo in questo slot
		if equipped_parts.has(slot_type) and is_instance_valid(equipped_parts[slot_type]):
			var vecchio_pezzo = equipped_parts[slot_type]
			
			# Rimuoviamo il vecchio pezzo dal robot
			anchor_nodo.remove_child(vecchio_pezzo)
			
			# Lo riaggiungiamo alla radice della scena o direttamente allo scaffale 
			# (assicurati che il genitore sia il livello principale o lo scaffale)
			var main_scene = get_tree().current_scene
			main_scene.add_child(vecchio_pezzo)
			
			# Lo rimandiamo alla sua posizione originale salvata sullo scaffale
			if "original_position" in vecchio_pezzo:
				vecchio_pezzo.global_position = vecchio_pezzo.original_position
			
			# Riattiviamo la sua fisica e il trascinamento affinché torni cliccabile
			if vecchio_pezzo is CollisionObject3D:
				vecchio_pezzo.input_ray_pickable = true
				vecchio_pezzo.collision_layer = 1
				vecchio_pezzo.collision_mask = 1
				
			if vecchio_pezzo.has_method("set_process"):
				vecchio_pezzo.set_process(true)
				
			vecchio_pezzo.visible = true
			print("Vecchio pezzo disincastrato e mandato allo scaffale.")

		# 2. Spostiamo il NUOVO pezzo sul robot
		var old_parent = pezzo.get_parent()
		if old_parent:
			old_parent.remove_child(pezzo)
			
		anchor_nodo.add_child(pezzo)
		
		# 3. Snap perfetto del nuovo pezzo
		pezzo.global_transform = anchor_nodo.global_transform
		pezzo.scale = Vector3.ONE
		pezzo.visible = true
		
		# 4. Disattiviamo fisica e drag del nuovo pezzo indossato
		if pezzo is CollisionObject3D:
			pezzo.input_ray_pickable = false
			pezzo.collision_layer = 0
			pezzo.collision_mask = 0
			
		if pezzo.has_method("set_process"):
			pezzo.set_process(false)
			pezzo.set_physics_process(false)
			
		# 5. Aggiorniamo il dizionario con il nuovo pezzo
		equipped_parts[slot_type] = pezzo
		
		print("Pezzo sostituito e agganciato con successo nello slot: ", slot_name)


func _ready() -> void:
	# Test di caricamento iniziale
	pass
