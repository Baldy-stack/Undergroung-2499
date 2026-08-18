class_name CardData
extends Resource

@export var card_name: String = "Carta Base"
@export var energy_cost: int = 1
@export var base_damage: int = 0
@export var base_energy_shield: int = 0
@export_multiline var description_Key: String = "DESC_LASER"
@export var description: String = ""
@export var card_icon: Texture2D

func get_formatted_description() -> String:
	# 1. Prende la frase tradotta in base alla lingua corrente usando la chiave salvata nella risorsa
	var template = tr(description_Key) # es. "DESC_LASER"
	
	# 2. Riempie i dati dinamici
	return template.format({
		"damage": base_damage,
		"shield": base_energy_shield
	})
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass
