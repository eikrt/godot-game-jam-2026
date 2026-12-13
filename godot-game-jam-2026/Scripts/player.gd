extends CharacterBody2D
@onready var bodyAnimation: AnimatedSprite2D = $BodyAnimation
@onready var eatTimer = $EatTimer
@onready var tentacleLashTimer = $TentaclePivot/TentacleLashTimer
@onready var grabFreezeTimer = $GrabFreezeTimer
@onready var tentacleShapeCast = $TentaclePivot/ShapeCast2D
@onready var tentacleAnim = $TentaclePivot/TentacleAnimation
@onready var tentaclePivot = $TentaclePivot
@export var tentacleCurve : Curve
@export var SPEED = 300.0
@export var JUMP_VELOCITY = -400.0
@onready var dash_timer: Timer = $DashTimer

const deadzone = 0.2

var direction = 1
var grabbedEnemy : Area2D
var enemyStartPos : Vector2
var eating: bool = false
var pulling: bool = false
var inputVector: Vector2

var hasJump = false
var hasGlide = false
var hasDash = false
var hasSmash = false


var doubleJumpUsed = false
var isGliding = false
var isDashing = false
var hasDashed = false
var dashSpeed = 700

func _process(delta: float) -> void:
	eatingUpdate()
	attack()

func eatingUpdate() -> void:
	if Input.is_action_just_pressed("Eat") and not eating:
		eating = true
		velocity = Vector2.ZERO
		var inputAngle = atan2(inputVector.x,inputVector.y)+PI
		tentaclePivot.global_rotation = inputAngle
		print(inputAngle)
		tentacleAnim.play("tentacle_out")
		tentacleLashTimer.start()
		eatTimer.start()
	if pulling:
		grabbedEnemy.position = lerp(enemyStartPos,position,tentacleAnim.frame/5.0)


func attack():
	if Input.is_action_just_pressed("attack"):
		print(hasDash)
		if hasDash and !isDashing and !hasDashed:
			isDashing = true
			velocity.x = dashSpeed * direction
			velocity.y = 0
			dash_timer.start(0.5)
			hasDashed = true
			
		elif hasSmash:
			pass


func _physics_process(delta: float) -> void:
	if not eating:
		_movement_update(delta)
	if is_on_floor():
		hasDashed = false
		isGliding = false
		
func _movement_update(delta) -> void:
	# Add the gravity.
	if not is_on_floor() and !isGliding and !isDashing:
		velocity += get_gravity() * delta

	
	if !isDashing:
		# Handle jump.
		if Input.is_action_just_pressed("jump"):
			
			if is_on_floor() and !isGliding:
				doubleJumpUsed = false
				velocity.y = JUMP_VELOCITY
				
			elif hasJump and !doubleJumpUsed:
				velocity.y = JUMP_VELOCITY
				doubleJumpUsed = true
				
		if hasGlide and velocity.y > 0:
			if Input.is_action_pressed("jump") and !is_on_floor():
				isGliding = true
				velocity.y += 50*delta 
				
			else:
				isGliding = false
				

		# Get the input direction and handle the movement/deceleration.
		inputVector = Input.get_vector("left","right","down","up")
		if abs(inputVector.x) >= deadzone:
			if inputVector.x < 0:
				velocity.x = -1 * SPEED
				direction = -1
			else:
				velocity.x = 1 * SPEED
				direction = 1
		else:
			velocity.x = move_toward(velocity.x, 0, SPEED)
			
	move_and_slide()
	if inputVector.x >= deadzone:
		bodyAnimation.flip_h = false
	elif inputVector.x <= -deadzone:
		bodyAnimation.flip_h = true 

func _on_tentacle_animation_animation_finished() -> void:
	print("animfinish")
	if (tentacleAnim.animation == "tentacle_out"):
		if (tentacleShapeCast.is_colliding()):
			var collider = tentacleShapeCast.get_collider(0)
			if collider.has_method("get_grabbed"):
				collider.get_grabbed()
				grabbedEnemy = collider
				enemyStartPos = grabbedEnemy.global_position
				grabFreezeTimer.start()
				return
			else:
				_on_grab_freeze_timer_timeout()
		else:
			_on_grab_freeze_timer_timeout()
	if (tentacleAnim.animation == "tentacle_in"):
		pulling = false
		if not grabbedEnemy:
			eating = false

func _on_grab_freeze_timer_timeout() -> void:
	print("grabfreezetimeout")
	tentacleAnim.play("tentacle_in")
	pulling = true
	if (grabbedEnemy):
		bodyAnimation.play("eat")

func _on_body_animation_animation_finished() -> void:
	print("ANY")
	if (bodyAnimation.animation == "eat"):
		print("THING")
		eating = false
		print(eating)
		add_ability(grabbedEnemy)
		grabbedEnemy.queue_free()
		grabbedEnemy = null



func add_ability(enemy):
	if enemy.name.contains("Jumping"):
		if hasGlide:
			hasGlide = false
		hasJump = true
		
	elif grabbedEnemy.name.contains("Gliding"):
		if hasJump:
			hasJump = false
		hasGlide = true
		
	elif enemy.name.contains("Dashing"):
		if hasSmash:
			hasSmash = false
		hasDash = true
		
	elif grabbedEnemy.name.contains("Smashing"):
		if hasDash:
			hasDash = false
		hasSmash = true

func _on_dash_timer_timeout() -> void:
	isDashing = false
