extends Control

signal finished(success: bool)

const BAR_X = 160.0
const BAR_Y = 155.0
const BAR_WIDTH = 320.0
const BAR_HEIGHT = 24.0

var marker_position = 0.0
var marker_direction = 1.0
var target_position = 0.5
var progress = 0.0
var time_left = 15.0

var marker_speed = 0.7
var target_width = 0.25
var active = true


func _ready():
	target_position = randf_range(0.25, 0.75)
	queue_redraw()


func _process(delta):
	if not active:
		return
	
	time_left -= delta
	
	marker_position += marker_direction * marker_speed * delta
	
	if marker_position >= 1.0:
		marker_position = 1.0
		marker_direction = -1.0
	elif marker_position <= 0.0:
		marker_position = 0.0
		marker_direction = 1.0
	
	var inside_target = abs(marker_position - target_position) <= target_width / 2
	
	if Input.is_action_pressed("reel"):
		if inside_target:
			progress += delta * 0.7
		else:
			progress -= delta * 0.25
	
	progress = clampf(progress, 0.0, 1.0)
	
	if progress >= 1.0:
		end_game(true)
	elif time_left <= 0.0:
		end_game(false)
	
	queue_redraw()

func _draw():
	draw_rect(
		Rect2(50, 70, 540, 220),
		Color(0.05, 0.12, 0.18, 1)
	)
	
	draw_rect(
		Rect2(100, 90, 440, 190),
		Color(0.067, 0.148, 0.217, 0.95)
	)
	
	var bar = Rect2(BAR_X, BAR_Y, BAR_WIDTH, BAR_HEIGHT)
	
	draw_rect(bar, Color(0.281, 0.345, 0.37, 1.0))
	
	var target_x = BAR_X + (target_position - target_width / 2) * BAR_WIDTH
	
	draw_rect(
		Rect2(target_x, BAR_Y, target_width * BAR_WIDTH, BAR_HEIGHT),
		Color(0.103, 0.73, 1.0, 1.0)
	)
	
	var marker_x = BAR_X + marker_position * BAR_WIDTH
	
	draw_rect(
		Rect2(marker_x - 4, BAR_Y - 8, 8, BAR_HEIGHT + 16),
		Color.WHITE
	)
	
	draw_rect(
		Rect2(160, 215, 320, 14),
		Color.GRAY
	)
	
	draw_rect(
		Rect2(160, 215, 320 * progress, 14),
		Color.GREEN
	)
	
	draw_string(
		ThemeDB.fallback_font,
		Vector2(0, 115),
		"REEL IN THE FISH BY HOLDING SPACE IN THE LIGHT ZONE!",
		HORIZONTAL_ALIGNMENT_CENTER,
		640,
		14,
		Color.WHITE
	)
	
	draw_string(
		ThemeDB.fallback_font,
		Vector2(280, 255),
		"Time: " + str(ceili(time_left)),
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		16,
		Color.WHITE
	)


func end_game(success):
	active = false
	finished.emit(success)
	queue_free()
