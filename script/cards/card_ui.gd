extends Control
class_name CardUI

# Riferimenti ai nodi figli che abbiamo creato
@onready var title_label: Label = $VBoxContainer/TitleLabel
@onready var icon_rect: TextureRect = $VBoxContainer/IconRect
@onready var description_label: Label = $VBoxContainer/DescriptionLabel

# La carta attualmente assegnata a questa UI
var card_data: CardData

# Funzione per popolare la grafica usando i dati della risorsa
func setup(data: CardData) -> void:
	card_data = data
	
	if card_data:
		title_label.text = card_data.card_name_key # O il nome diretto
		description_label.text = card_data.get_formatted_description()
		
		if card_data.card_icon:
			icon_rect.texture = card_data.card_icon
