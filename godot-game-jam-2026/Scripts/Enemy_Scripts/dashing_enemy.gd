extends Area2D
@onready var ray_cast_2d: RayCast2D = $RayCast2D
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D


const BASE_SPEED = 200

var speed = 200
var direction = 1
var dashing = false
var grabbed = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if grabbed:
		return
	position.x += direction * speed * delta

func _physics_process(delta: float) -> void:
	if grabbed:
		return
	if ray_cast_2d.is_colliding():
		if ray_cast_2d.get_collider().name == "Player" and !dashing:
			dashing = true
			speed *= 2
			animated_sprite_2d.play("Dash")

func _on_body_entered(body: Node2D) -> void:
	if body.name.contains("Geometry"):
		direction *= -1
		speed = BASE_SPEED
		dashing = false
		animated_sprite_2d.play("Run")
		ray_cast_2d.target_position = Vector2 (-ray_cast_2d.target_position.x, 0)
		if direction == -1:
			animated_sprite_2d.flip_h = true
		else:
			animated_sprite_2d.flip_h = false

func get_grabbed():
	print("I GOT GRABEDED")
	grabbed = true
	monitoring = false
	animated_sprite_2d.pause()
	
