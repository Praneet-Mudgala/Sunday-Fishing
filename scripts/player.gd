extends CharacterBody2D

const MIN_X = 32.0
const MAX_X = 1888.0

@export var speed: float = 150.0

@onready var boat_sprite = $Boat
@onready var camera = $Camera2D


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
