extends CharacterBody2D

const MIN_X = 170.0
const MAX_X = 1800.0

@export var speed: float = 150.0
@export var minigame_scene: PackedScene
@export var stored_fish_scene: PackedScene
@export var fish_textures: Array[Texture2D] = []
@export var catch_popup_scene: PackedScene
@export var collection_book_scene: PackedScene

@onready var fish_display = $FishDisplay
@onready var boat_sprite = $Boat
@onready var camera = $Camera2D
@onready var upgrade_shop = get_tree().current_scene.get_node("UI/UpgradeShop")
@onready var storage_button = upgrade_shop.get_node("StorageButton")
@onready var luck_button = upgrade_shop.get_node("LuckButton")

var fish_sprite_map = {}
var is_fishing = false
var bite_waiting = false
var inventory = []
var storage_capacity = 5
var money = 0
var near_dock = false
var dock: Node2D
var sell_prompt: Label
var storage_label: Label
var money_label: Label
var storage_level = 0
var luck_level = 0
var storage_prices = [30, 50, 70]
var luck_prices = [50, 75, 100]
var discovered_fish = []
var active_collection_book = null

var fish_data = {
	"Common": ["Ruby-fin", "Sapphire-fin", "Emerald-fin"],
	"Uncommon": ["Amythest Darter", "Morganite Salmon", "Carnelian-tail"],
	"Rare": ["Krill", "Pufferfish"],
	"Epic": ["Swamp Monster", "Anglerfish", "Blobfish"],
	"Legendary": ["Blargh"]
}

func _ready():
	$Boat.play("Idle")
	
	camera.limit_left = 0
	camera.limit_right = 1920
	camera.limit_top = 0
	camera.limit_bottom = 360
	
	setup_fish_textures()
	
	dock = get_tree().current_scene.get_node("Dock")
	
	sell_prompt = get_tree().current_scene.get_node("UI/SellPrompt")
	sell_prompt.visible = false
	
	storage_label = get_tree().current_scene.get_node("UI/StorageLabel")
	update_storage_label()
	
	money_label = get_tree().current_scene.get_node("UI/MoneyDisplay/MoneyLabel")
	update_money_label()
	
	upgrade_shop.visible = false
	
	upgrade_shop.get_node("StorageButton").pressed.connect(buy_storage_upgrade)
	upgrade_shop.get_node("LuckButton").pressed.connect(buy_luck_upgrade)
	upgrade_shop.get_node("CloseButton").pressed.connect(close_upgrade_shop)


func _physics_process(_delta):
	var direction = Input.get_axis("left", "right")
	
	velocity.x = direction * speed
	velocity.y = 0
	
	move_and_slide()
	
	global_position.x = clampf(global_position.x, MIN_X, MAX_X)
	
	if direction != 0:
		boat_sprite.flip_h = direction < 0
	
	check_dock_distance()


func _input(event):
	if event.is_action_pressed("fish") and not is_fishing:
		start_fishing()
	
	if event.is_action_pressed("interact") and near_dock:
		sell_fish()
	
	if event.is_action_pressed("shop") and near_dock:
		upgrade_shop.visible = true
	
	if event.is_action_pressed("book") and not event.is_echo() and not is_fishing:
		open_collection_book()



func start_fishing():
	is_fishing = true
	
	boat_sprite.play("Casting")
	await boat_sprite.animation_finished
	
	boat_sprite.play("Fishing")
	
	await get_tree().create_timer(randf_range(2.0, 4.5)).timeout
	
	if not is_fishing:
		return
	
	start_minigame()


func start_minigame():
	var minigame = minigame_scene.instantiate()
	
	var ui = get_tree().current_scene.get_node("UI")
	ui.add_child(minigame)
	
	minigame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	minigame.z_index = 100
	
	print("A fish bit your bait!")
	
	minigame.finished.connect(_on_minigame_finished)


func _on_minigame_finished(success):
	if success:
		await catch_fish()
	else:
		print("Oops! The fish got away!")
	
	is_fishing = false
	boat_sprite.play("Idle")


func catch_fish():
	if inventory.size() >= storage_capacity:
		print("Your storage is full!")
		return
	
	var luck_bonus = luck_level
	
	var common_chance = 50.0 - (3.0 * luck_bonus)
	var uncommon_chance = 20.0
	var rare_chance = 10 + (3.0 * luck_bonus)
	var epic_chance = 4.0 + (1.5 * luck_bonus)
	
	var roll = randf() * 100.0
	var rarity = ""
	
	if roll < common_chance:
		rarity = "Common"
	elif roll < common_chance + uncommon_chance:
		rarity = "Uncommon"
	elif roll < common_chance + uncommon_chance + rare_chance:
		rarity = "Rare"
	elif roll < common_chance + uncommon_chance + rare_chance + epic_chance:
		rarity = "Epic"
	else:
		rarity = "Legendary"
	
	var fish_list = fish_data[rarity]
	var caught_fish = fish_list.pick_random()
	
	inventory.append({
		"name": caught_fish,
		"rarity": rarity
	})
	
	if not discovered_fish.has(caught_fish):
		discovered_fish.append(caught_fish)
	
	print("You caught a ", rarity, " ", caught_fish, "!")
	print("Storage: ", inventory.size(), "/", storage_capacity)
	
	update_fish_display()
	update_storage_label()
	
	var popup = catch_popup_scene.instantiate()
	var ui = get_tree().current_scene.get_node("UI")
	ui.add_child(popup)
	
	popup.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	popup.z_index = 200
	
	var fish_texture = fish_sprite_map[caught_fish]
	
	popup.show_catch(rarity, caught_fish, fish_texture)
	
	await popup.popup_closed


func sell_fish():
	if inventory.is_empty():
		print("Go catch some fish first!")
		return
	
	var total_earned = 0
	
	for fish in inventory:
		match fish["rarity"]:
			"Common":
				total_earned += 1
			"Uncommon":
				total_earned += 5
			"Rare":
				total_earned += 10
			"Epic":
				total_earned += 25
			"Legendary":
				total_earned += 100
	
	money += total_earned
	
	inventory.clear()
	
	print("Sold all your fish for $", total_earned)
	print("Total money: $", money)
	
	update_fish_display()
	update_storage_label()
	update_money_label()


func setup_fish_textures():
	var fish_names = [
		"Ruby-fin",
		"Sapphire-fin",
		"Emerald-fin",
		"Amythest Darter",
		"Morganite Salmon",
		"Carnelian-tail",
		"Krill",
		"Pufferfish",
		"Swamp Monster",
		"Anglerfish",
		"Blobfish",
		"Blargh"
	]
	
	for i in range(mini(fish_names.size(), fish_textures.size())):
		fish_sprite_map[fish_names[i]] = fish_textures[i]


func update_fish_display():
	for child in fish_display.get_children():
		child.queue_free()
	
	for i in range(inventory.size()):
		var fish_name = inventory[i]["name"]
		
		if not fish_sprite_map.has(fish_name):
			continue
		
		var fish_sprite = stored_fish_scene.instantiate()
		
		fish_sprite.texture = fish_sprite_map[fish_name]
		fish_display.add_child(fish_sprite)
		
		fish_sprite.position = Vector2(
			(i - (inventory.size() - 1) / 2.0) * 22,
			0
		)
		
		fish_sprite.scale = Vector2(0.5, 0.5)


func check_dock_distance():
	if dock == null:
		return
	
	var distance = global_position.distance_to(dock.global_position)
	near_dock = distance < 150.0
	
	sell_prompt.visible = near_dock 


func update_storage_label():
	storage_label.text = "Fish: " + str(inventory.size()) + "/" + str(storage_capacity)
	


func update_money_label():
	money_label.text = "$" + str(money)


func buy_storage_upgrade():
	if storage_level >= storage_prices.size():
		print("Storage is already maxxed!")
		return
	
	var price = storage_prices[storage_level]
	
	if money < price:
		print("Not enough money!")
		return
	
	money -= price
	storage_level += 1
	storage_capacity += 5
	
	update_money_label()
	update_storage_label()
	update_shop_buttons()
	
	print("Storage upgraded! Capacity: ", storage_capacity)


func buy_luck_upgrade():
	if luck_level >= luck_prices.size():
		print("Luck is already maxxed!")
		return
	
	var price = luck_prices[luck_level]
	
	if money < price:
		print("Not enough money!")
		return
	
	money -= price
	luck_level += 1
	
	update_money_label()
	update_shop_buttons()
	
	print("Luck upgraded! Level: ", luck_level)


func close_upgrade_shop():
	upgrade_shop.visible = false


func update_shop_buttons():
	if storage_level >= storage_prices.size():
		storage_button.text = "Storage maxxed!"
	else:
		storage_button.text = "Bigger Storage (+5) - $" + str(storage_prices[storage_level])
	
	if luck_level >= luck_prices.size():
		luck_button.text = "Luck maxxed!"
	else:
		luck_button.text = "Better Luck - $" + str(luck_prices[luck_level])


func open_collection_book():
	if is_instance_valid(active_collection_book):
		return
	
	var book = collection_book_scene.instantiate()
	var ui = get_tree().current_scene.get_node("UI")
	ui.add_child(book)
	
	book.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	book.z_index = 150
	book.visible = true
	
	book.setup(discovered_fish, fish_sprite_map)
	
	active_collection_book = book






#Read me
## Sunday Fishing
### Made for Hack Club Terra Week 8 in Godot 4.7.2
#
#Sunday fishing is a cozy fishing game where you set sail in a small lake
#to catch the rarest fish you can and make some money as the sun sets.
#When you get a bite, press space while in the blue zone to reel it in.
#Use your money from rare catches to upgrade your boat!
#
### Fish Encyclopedia
#Common: Ruby-fin, Sapphire-fin, Emerald-fin
#Uncommon: Amythest Darter, Morganite Salmon, Carnelian-tail
#Rare: Krill, Pufferfish
#Epic: Swamp Monster, Anglerfish, Blobfish
#Legendary: Blargh
#
### Controls
#A + D / Left Arrow + Right Arrow - Movement
#F - Cast your rod
#Space - Reel in fish in the minigame
#E - Sell fish at the dock
#Q - Open shop at the dock
#
### Source Code
#To look at the source code:
#1. Clone or download this repo
#2. Import the project.godot file into Godot 4.7.2
