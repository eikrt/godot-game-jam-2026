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
@onready var smash_box: CollisionShape2D = $SmashAttack/SmashBox
@onready var smash_timer: Timer = $SmashTimer
@onready var smash_anim: AnimatedSprite2D = $SmashAttack/SmashAnim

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

var falling = false
var running = false

var isSmashing = false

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
		var progress = tentacleAnim.frame/5.0
		grabbedEnemy.position = lerp(enemyStartPos,position,progress)
		grabbedEnemy.get_child(0).scale = lerp(1.0,0.5,progress)*Vector2.ONE


func attack():
	if Input.is_action_just_pressed("attack"):
		print(hasDash)
		if hasDash and !isDashing and !hasDashed:
			isDashing = true
			velocity.x = dashSpeed * direction
			velocity.y = 0
			dash_timer.start(0.5)
			hasDashed = true
			bodyAnimation.play("dash")
			print("ANIM DASH")
			
		elif hasSmash:
			velocity.x = 0
			smash_anim.play("smash")
			isSmashing = true
			smash_box.disabled = false
			smash_timer.start(0.5)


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
		if velocity.y > 0 && not falling:
			if bodyAnimation.animation == "double_jump":
				bodyAnimation.play("bunny_fall")
				print("BUNNYFALL ANIM")
				
			else:
				bodyAnimation.play("fall")
				print("FALL ANIM")
			
			falling = true
		
	if is_on_floor() and falling:
		falling = false
		bodyAnimation.play("land")
		print("LAND ANIM")
		
		

	
	if !isDashing and !isSmashing:
		# Handle jump.
		if Input.is_action_just_pressed("jump"):
			
			if is_on_floor() and !isGliding:
				doubleJumpUsed = false
				velocity.y = JUMP_VELOCITY
				bodyAnimation.play("jump")
				print("JUMP ANIM")
				
				
			elif hasJump and !doubleJumpUsed:
				velocity.y = JUMP_VELOCITY
				doubleJumpUsed = true
				bodyAnimation.play("double_jump")
				print("DOUBLEJUMP ANIM")
				
		if hasGlide and velocity.y > 0:
			if Input.is_action_pressed("jump") and !is_on_floor():
				isGliding = true
				bodyAnimation.play("glide")
				print("GLIDE ANIM")
				velocity.y += 50*delta 
				
			else:
				isGliding = false
				defaultAnimState()

		# Get the input direction and handle the movement/deceleration.
		inputVector = Input.get_vector("left","right","down","up")
		if abs(inputVector.x) >= deadzone:
			if not running:
				running = true
				if is_on_floor():
					bodyAnimation.play("run")
					print("RUN ANIM")
			
			if inputVector.x < 0:
				velocity.x = -1 * SPEED
				direction = -1
				smash_box.position.x = -27
				smash_anim.position.x = -28
				smash_anim.flip_h = true
			else:
				velocity.x = 1 * SPEED
				direction = 1
				smash_box.position.x = 27
				smash_anim.position.x = 28
				smash_anim.flip_h = false
		else:
			velocity.x = move_toward(velocity.x, 0, SPEED)
			if running:
				running = false
				if is_on_floor():
					defaultAnimState()
			
			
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
		if grabbedEnemy:
			add_ability(grabbedEnemy)
			grabbedEnemy.queue_free()
			grabbedEnemy = null
		else:
			eating = false
			

func _on_grab_freeze_timer_timeout() -> void:
	print("grabfreezetimeout")
	tentacleAnim.play("tentacle_in")
	pulling = true
	if (grabbedEnemy):
		bodyAnimation.play("eat")

func _on_body_animation_animation_finished() -> void:
	if (bodyAnimation.animation == "eat"):
		eating = false
		
	defaultAnimState()
	
	

func defaultAnimState():
	
	var anim: String
	if is_on_floor():
		if running:
			anim = "run"
		else:
			anim = "idle"
	else:
		anim = "fall"
	bodyAnimation.play(anim)
	print("DEFAULT ANIM STATE: ",anim)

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
	defaultAnimState()


func _on_smash_timer_timeout() -> void:
	smash_anim.play("idle")
	isSmashing = false
	smash_box.disabled = true
