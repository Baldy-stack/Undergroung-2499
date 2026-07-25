class_name PartData
extends Resource

enum SlotType { HEAD, TORSO, ARM_L, ARM_R, LEGS }

@export var part_name: String = "Pezzo Base"
@export var slot: SlotType
@export var texture: Texture2D
@export var cards_provided: Array[CardData] = [] # Le carte aggiunte al mazzo!
