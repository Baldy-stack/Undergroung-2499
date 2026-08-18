class_name PartData
extends Resource

enum SlotType { HEAD, TORSO, ARM_L, ARM_R, LEGS }

@export var part_name: String = "Pezzo Base"
@export var slot: SlotType 
#@export var slot_rightarm: SlotType =SlotType.ARM_R
#@export var slot_leftarm: SlotType =SlotType.ARM_L
#@export var slot_chest: SlotType =SlotType.TORSO
#@export var slot_legs: SlotType =SlotType.LEGS
@export var mesh_model: Mesh
@export var cards_provided: Array[CardData] = [] # Le carte aggiunte al mazzo!
@export var is_unlocked: bool = true
