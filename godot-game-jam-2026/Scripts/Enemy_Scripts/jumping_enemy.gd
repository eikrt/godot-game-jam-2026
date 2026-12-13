extends Area2D
@onready var timer: Timer = $Timer
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

const MAX_GRAVITY = 900
const SPEED = 100

var jump_velocity = -600
var on_ground = true
var jumping = false
var direction = 1.0
var second_jump = 0
var grabbed = false


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if grabbed:
		return
	jump(delta)


func jump(delta) -> void:
	if grabbed:
		return
	if jumping and !on_ground:
		position.x += direction * SPEED * delta
		position.y += jump_velocity * delta
		if jump_velocity < MAX_GRAVITY:
			jump_velocity += 600 * delta
		if jump_velocity < 10 and jump_velocity > -10:
			if second_jump == 1:
				animated_sprite_2d.play("Blue_jump")
				jump_velocity = -400
				second_jump = 0
			else:
				animated_sprite_2d.play("Blue_land")

func _on_body_entered(body: Node2D) -> void:
	if grabbed:
		return
	if body.name == "TileMapLayer":
		animated_sprite_2d.play("Blue_idle")
		on_ground = true
		jumping = false
		jump_velocity = -600
		timer.start(3)


func _on_timer_timeout() -> void:
	if grabbed:
		return
	on_ground = false
	jumping = true
	animated_sprite_2d.play("Blue_jump")
	second_jump = randi_range(0, 1)
	direction = randi_range(-5, 5)
	if direction > 0:
		direction = -1
		animated_sprite_2d.flip_h = true
	elif direction < 0:
		animated_sprite_2d.flip_h = false
		direction = 1
		
func get_grabbed():
	print("I GOT GRABEDED")
	grabbed = true
	monitoring = false
	animated_sprite_2d.pause()
