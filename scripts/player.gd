extends CharacterBody2D


@export var speed: float = 150.0
@export var min_x: float = 80.0
@export var max_x: float = 580.0



func _ready():
	$Boat.play("Idle")


func _physics_process(_delta):
	var direction = Input.get_axis("left", "right")
	
	velocity.x = direction * speed
	velocity.y = 0
	
	move_and_slide()
	
	global_position.x = clampf(global_position.x, min_x, max_x)
