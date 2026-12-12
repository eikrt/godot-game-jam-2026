extends Area2D
@onready var timer: Timer = $Timer

const MAX_GRAVITY = 900
const SPEED = 100

var jump_velocity = -600
var on_ground = true
var jumping = false
var direction = 1.0
var second_jump = 0


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	jump(delta)


func jump(delta) -> void:
	if jumping and !on_ground:
		position.x += direction * SPEED * delta
		position.y += jump_velocity * delta
		if jump_velocity < MAX_GRAVITY:
			jump_velocity += 600 * delta
		if second_jump == 1:
			if jump_velocity < 10 and jump_velocity > -10:
				jump_velocity = -400
				second_jump = 0

func _on_body_entered(body: Node2D) -> void:
	if body.name == "TileMapLayer":
		on_ground = true
		jumping = false
		jump_velocity = -600
		timer.start(3)


func _on_timer_timeout() -> void:
	on_ground = false
	jumping = true
	second_jump = randi_range(0, 1)
	direction = randi_range(-5, 5)
	if direction > 0:
		direction = -1
	elif direction < 0:
		direction = 1
