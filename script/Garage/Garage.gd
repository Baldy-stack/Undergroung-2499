extends Node3D
class_name GarageScreen

# Called when the node enters the scene tree for the first time.
# Esempio da mettere nello script che gestisce lo scaffale o il garage
@export var target_robot: Robot # Trascina qui il nodo Robot dalla scena
@export var head_part_data: PartData # Qui trascini "head_bender.tres" nell'Inspector

func _ready() -> void:
	# Quando apri il garage, carichiamo la testa nello scaffale corrispondente
	if head_part_data:
		setup_shelf_item(head_part_data)

func setup_shelf_item(part: PartData) -> void:
	# Qui crei o attivi il bottone/icona nello scaffale degli HeadsShelve
	# Ad esempio, impostando il nome o l'anteprima basata su part.part_name
	print("Pezzo caricato sullo scaffale: ", part.part_name)


# Questa funzione viene chiamata quando il giocatore clicca su un pezzo dentro uno scaffale
func _on_shelf_item_selected(part_data: PartData) -> void:
	if target_robot:
		# Dice al robot di equipaggiare il pezzo selezionato nello scaffale
		target_robot.equip_part(part_data)
