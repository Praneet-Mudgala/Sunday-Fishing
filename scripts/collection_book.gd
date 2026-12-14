extends Control

var discovered_fish: Array = []
var fish_textures: Dictionary = {}

var fish_data = [
	{"name": "Ruby-fin", "rarity": "Common"},
	{"name": "Sapphire-fin", "rarity": "Common"},
	{"name": "Emerald-fin", "rarity": "Common"},
	{"name": "Amythest Darter", "rarity": "Uncommon"},
	{"name": "Morganite Salmon", "rarity": "Uncommon"},
	{"name": "Carnelian-tail", "rarity": "Uncommon"},
	{"name": "Krill", "rarity": "Rare"},
	{"name": "Pufferfish", "rarity": "Rare"},
	{"name": "Swamp Monster", "rarity": "Epic"},
	{"name": "Anglerfish", "rarity": "Epic"},
	{"name": "Blobfish", "rarity": "Epic"},
	{"name": "Blargh", "rarity": "Legendary"}
]


func setup(discovered: Array, textures: Dictionary):
	discovered_fish = discovered.duplicate()
	fish_textures = textures
	build_book()


func build_book():
	var grid = $Panel/VBoxContainer/FishGrid
	var progress_label = $Panel/VBoxContainer/Header/ProgressLabel
	
	for child in grid.get_children():
		child.queue_free()
	
	progress_label.text = str(discovered_fish.size()) + "/12 Discovered"
	
	for fish in fish_data:
		var fish_name = fish["name"]
		var is_discovered = discovered_fish.has(fish_name)
		
		var entry = VBoxContainer.new()
		entry.custom_minimum_size = Vector2(120, 50)
		entry.alignment = BoxContainer.ALIGNMENT_CENTER
		
		var picture = TextureRect.new()
		picture.custom_minimum_size = Vector2(44, 44)
		picture.expand_mode = TextureRect.EXPAND_KEEP_SIZE
		picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		
		if fish_textures.has(fish_name):
			picture.texture = fish_textures[fish_name]
		
		if not is_discovered:
			picture.modulate = Color(0.004, 0.137, 0.226, 1.0)
		
		picture.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		entry.add_child(picture)
		
		var name_label = Label.new()
		name_label.text = fish_name if is_discovered else "???"
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name_label.add_theme_constant_override("outline_size", 5)
		entry.add_child(name_label)
		
		var rarity_label = Label.new()
		rarity_label.text = fish["rarity"]
		rarity_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		rarity_label.add_theme_font_size_override("font_size", 10)
		rarity_label.add_theme_constant_override("outline_size", 3)
		entry.add_child(rarity_label)
		
		grid.add_child(entry)


func _on_close_button_pressed():
	queue_free()
