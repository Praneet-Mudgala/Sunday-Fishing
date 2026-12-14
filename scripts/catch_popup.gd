extends Control

signal popup_closed

@onready var catch_label = $Panel/VBoxContainer/CatchLabel
@onready var fish_texture = $Panel/VBoxContainer/FishTexture

var can_close = false


func _process(_delta):
	if not Input.is_action_just_pressed("reel"):
		can_close = true


func _input(event):
	if can_close and event.is_action_pressed("reel") and not event.is_echo():
		popup_closed.emit()
		queue_free()


func show_catch(rarity: String, fish_name: String, texture: Texture2D):
	catch_label.text = "You caught a " + rarity + " " + fish_name + "!"
	fish_texture.texture = texture
	visible = true
	can_close = false
