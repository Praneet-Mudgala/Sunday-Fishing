extends CharacterBody2D

const MIN_X = 32.0
const MAX_X = 1888.0

@export var speed: float = 150.0
@export var minigame_scene: PackedScene

@onready var boat_sprite = $Boat
@onready var camera = $Camera2D

var is_fishing = false
var bite_waiting = false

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


func _physics_process(_delta):
	var direction = Input.get_axis("left", "right")
	
	velocity.x = direction * speed
	velocity.y = 0
	
	move_and_slide()
	
	global_position.x = clampf(global_position.x, MIN_X, MAX_X)
	
	if direction != 0:
		boat_sprite.flip_h = direction < 0


func _input(event):
	if event.is_action_pressed("fish") and not is_fishing:
		start_fishing()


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
		catch_fish()
	else:
		print("Oops! The fish got away!")
	
	is_fishing = false
	boat_sprite.play("Idle")


func catch_fish():
	var roll = randf()
	var rarity = ""
	
	if roll < 0.5:
		rarity = "Common"
	elif roll < 0.7:
		rarity = "Uncommon"
	elif roll < 0.8:
		rarity = "Rare"
	elif roll < 0.9:
		rarity = "Epic"
	elif roll < 1:
		rarity = "Legendary"
	
	var fish_list = fish_data[rarity]
	var caught_fish = fish_list.pick_random()
	
	print("You caught a ", rarity, " ", caught_fish, "!")
