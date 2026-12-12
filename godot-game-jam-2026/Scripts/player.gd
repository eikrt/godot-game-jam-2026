extends CharacterBody2D
@onready var bodyAnimation: AnimatedSprite2D = $BodyAnimation
@onready var eatTimer = $EatTimer
@onready var tentacleLashTimer = $TentaclePivot/TentacleLashTimer
@onready var tentacleShapeCast = $TentaclePivot/ShapeCast2D
@onready var tentacleAnim = $TentaclePivot/TentacleAnimation
@onready var tentaclePivot = $TentaclePivot
@export var tentacleCurve : Curve
@export var SPEED = 300.0
@export var JUMP_VELOCITY = -400.0

const deadzone = 0.2

var grippedEnemy : Area2D

var eating: bool = false
var inputVector: Vector2
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("Eat") and not eating:
		eating = true
		velocity = Vector2.ZERO
		var inputAngle = atan2(inputVector.x,inputVector.y)+PI
		tentaclePivot.global_rotation = inputAngle
		print(inputAngle)
		tentacleAnim.play()
		tentacleLashTimer.start()
		eatTimer.start()

func _physics_process(delta: float) -> void:
	if not eating:
		_movement_update(delta)
	
	
		
func _movement_update(delta) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	inputVector = Input.get_vector("left","right","down","up")
	if abs(inputVector.x) >= deadzone:
		if inputVector.x < 0:
			velocity.x = -1 * SPEED
		else:
			velocity.x = 1 * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		
	move_and_slide()
	if inputVector.x >= deadzone:
		bodyAnimation.flip_h = false
		tentacleAnim.flip_v = false
	elif inputVector.x <= -deadzone:
		bodyAnimation.flip_h = true 
		tentacleAnim.flip_v = true


func _on_eat_timer_timeout() -> void:
	eating = false


func _on_eat_anim_trigger_area_entered(area: Area2D) -> void:
	var bodies = area.get_overlapping_bodies()
	for body in bodies:
		if (body.isGripped):
			print("")
		
	if eating and grippedEnemy:
		bodyAnimation.animation = "player_eat"
