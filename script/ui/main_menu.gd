class_name MainMenu
extends Control

@onready var play_button: Button = $MenuContainer/PlayButton
@onready var settings_button: Button = $MenuContainer/SettingsButton
@onready var quit_button: Button = $MenuContainer/QuitButton

func _ready() -> void:
	# Collega i segnali dei bottoni alle funzioni corrispondenti
	play_button.pressed.connect(_on_play_pressed)
	settings_button.pressed.connect(_on_settings_pressed)
	quit_button.pressed.connect(_on_quit_pressed)

func _on_play_pressed() -> void:
	print("Avvio del gioco: caricamento scena Garage...")
	# Cambia la scena corrente con quella del Garage
	get_tree().change_scene_to_file("res://scene/garage/Garage.tscn")
	# Qui useremo il SceneManager per cambiare scena
	# Esempio: SceneManager.change_scene("res://scenes/garage/Garage.tscn")

func _on_settings_pressed() -> void:
	print("Apertura impostazioni...")
	# Qui potremo istanziare il pannello delle impostazioni

func _on_quit_pressed() -> void:
	print("Chiusura del gioco...")
	get_tree().quit()
