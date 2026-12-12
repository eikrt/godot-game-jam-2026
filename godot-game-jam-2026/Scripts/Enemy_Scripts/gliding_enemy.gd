extends Area2D
@onready var timer: Timer = $Timer
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

const SPEED = 100

var direction = 1
var grabbed = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if grabbed:
		return
	position.x += direction * SPEED * delta

func _on_timer_timeout() -> void:
	if grabbed:
		return
	direction *= -1
	if direction == 1:
		animated_sprite_2d.flip_h = false
	if direction == -1:
		animated_sprite_2d.flip_h = true
	timer.start(randi_range(4, 6))
	
func get_grabbed():
	print("I GOT GRABEDED")
	grabbed = true
	monitoring = false
	animated_sprite_2d.pause()
	
