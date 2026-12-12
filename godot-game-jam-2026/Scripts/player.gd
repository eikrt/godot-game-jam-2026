extends CharacterBody2D
@onready var bodyAnimation: AnimatedSprite2D = $BodyAnimation
@onready var eatTimer = $EatTimer
@onready var tentacleAnim = $TentaclePivot/TentacleAnimation
@onready var tentaclePivot = $TentaclePivot
@export var SPEED = 300.0
@export var JUMP_VELOCITY = -400.0
const deadzone = 0.2

var eating: bool = false
var inputVector: Vector2

func _physics_process(delta: float) -> void:
	if not eating:
		_movement_update(delta)
	
	if Input.is_action_just_pressed("Eat"):
		eating = true
		velocity = Vector2.ZERO
		var inputAngle = atan2(inputVector.x,inputVector.y)+PI
		tentaclePivot.global_rotation = inputAngle
		print(inputAngle)
		tentacleAnim.play()
		
		eatTimer.start()
		
func _movement_update(delta) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	inputVector = Input.get_vector("left","right","down","up")
	if inputVector:
		velocity.x = inputVector.x * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		
	move_and_slide()
	if inputVector.x >= deadzone:
		bodyAnimation.flip_h = false
	elif inputVector.x <= -deadzone:
		bodyAnimation.flip_h = true 


func _on_eat_timer_timeout() -> void:
	eating = false
