extends Area2D
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var timer: Timer = $Timer

const BASE_SPEED = 150
const MAX_GRAVITY = 900

var starting_position
var jump_velocity = -600
var speed = 150
var direction = 1
var jumping = false
var grabbed = false


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if grabbed:
		return
	starting_position = position

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if grabbed:
		return
	if !jumping:
		position.x += direction * speed * delta
	else:
		position.y += jump_velocity * delta
		if jump_velocity < MAX_GRAVITY:
			jump_velocity += 1250 * delta

func _on_body_entered(body: Node2D) -> void:
	if grabbed:
		return
	if body.name.contains("Geometry"):
		if !jumping:
			direction *= -1
			if direction == -1:
				animated_sprite_2d.flip_h = true
			else:
				animated_sprite_2d.flip_h = false
		else:
			position.y = starting_position.y
			jumping = false
			jump_velocity = -600
			animated_sprite_2d.play("default")


func _on_timer_timeout() -> void:
	if grabbed:
		return
	jumping = true
	animated_sprite_2d.play("jump")
	
func get_grabbed():
	print("I GOT GRABEDED")
	grabbed = true
	monitoring = false
	animated_sprite_2d.pause()
