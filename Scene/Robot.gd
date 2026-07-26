extends Node2D
class_name Robot

# Riferimenti visivi ai nodi figli
@onready var head_sprite: Sprite2D = $Head
@onready var torso_sprite: Sprite2D = $Torso
@onready var arm_l_sprite: Sprite2D = $Arm_L
@onready var arm_r_sprite: Sprite2D = $Arm_R
@onready var legs_sprite: Sprite2D = $Legs

# Il "Garage" o inventario dei pezzi equipaggiati attivamente
var equipped_parts = {
	PartData.SlotType.HEAD: null,
	PartData.SlotType.TORSO: null,
	PartData.SlotType.ARM_L: null,
	PartData.SlotType.ARM_R: null,
	PartData.SlotType.LEGS: null
}

# Funzione per equipaggiare un pezzo
func equip_part(part: PartData) -> void:
	if not part:
		return
		
	# 1. Salva il pezzo nello slot corrispondente
	equipped_parts[part.slot] = part
	
	# 2. Aggiorna la grafica visiva sul robot
	update_visuals_for_slot(part.slot, part.texture)
	
	print("Equipaggiato: ", part.part_name, " nello slot ", part.slot)

# Aggiorna lo Sprite corrispondente
func update_visuals_for_slot(slot: PartData.SlotType, texture: Texture2D) -> void:
	match slot:
		PartData.SlotType.HEAD:
			head_sprite.texture = texture
		PartData.SlotType.TORSO:
			torso_sprite.texture = texture
		PartData.SlotType.ARM_L:
			arm_l_sprite.texture = texture
		PartData.SlotType.ARM_R:
			arm_r_sprite.texture = texture
		PartData.SlotType.LEGS:
			legs_sprite.texture = texture

# Funzione che raccoglie TUTTE le carte di tutti i pezzi equipaggiati per formare il mazzo!
func generate_deck_from_parts() -> Array[CardData]:
	var current_deck: Array[CardData] = []
	
	for slot in equipped_parts:
		var part: PartData = equipped_parts[slot]
		if part and part.cards_provided:
			# Aggiunge tutte le carte di questo pezzo al mazzo
			for card in part.cards_provided:
				current_deck.append(card)
				
	print("Mazzo generato con successo! Totale carte: ", current_deck.size())
	return current_deck
	
func _ready() -> void:
	# Creiamo un'istanza di test del nostro pezzo creato prima
	var test_braccio = preload("res://Resources/PartiRobot/arm_right_base.tres") as PartData
	
	# Lo equipaggiamo nello slot corrispondente
	if test_braccio:
		equip_part(test_braccio)
		
		# Generiamo il mazzo e vediamo quante/quali carte contiene
		var mazzo = generate_deck_from_parts()
		for c in mazzo:
			print("Carta nel mazzo: ", c.card_name, " (Danno: ", c.damage, ")")
