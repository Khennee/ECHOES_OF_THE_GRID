extends CharacterBody2D


@export var SPEED = 50
var input_dir = Vector2.ZERO
var movement_dir = ""

func _ready() -> void:
	$AnimatedSprite2D.play("idle_front")
	

func _process(_delta: float) -> void:
	move_and_slide()
	player_movement()
	movement_direction()
	player_animation()

func player_movement():
	input_dir = Input.get_vector("left", "right", "up", "down")
	velocity = input_dir * SPEED

func movement_direction():
	if Input.is_action_pressed("left"):
		movement_dir = "left"
	if Input.is_action_pressed("right"):
		movement_dir = "right"
	if Input.is_action_pressed("up"):
		movement_dir = "up"
	if Input.is_action_pressed("down"):
		movement_dir = "down"

func player_animation():
	if velocity:
		if movement_dir == "left":
			$AnimatedSprite2D.play("walk_side")
			$AnimatedSprite2D.flip_h = true
		elif movement_dir == "right":
			$AnimatedSprite2D.play("walk_side")
			$AnimatedSprite2D.flip_h = false 
		elif movement_dir == "up":
			$AnimatedSprite2D.play("walk_back")
		elif movement_dir == "down":
			$AnimatedSprite2D.play("walk_front")
	else:
		if movement_dir == "left":
			$AnimatedSprite2D.play("idle_side")
			$AnimatedSprite2D.flip_h = true
		elif movement_dir == "right":
			$AnimatedSprite2D.play("idle_side")
			$AnimatedSprite2D.flip_h = false 
		elif movement_dir == "up":
			$AnimatedSprite2D.play("idle_back")
		elif movement_dir == "down":
			$AnimatedSprite2D.play("idle_front")

#func player_movement():
	#if Input.is_action_pressed("up"):
		#velocity.y = - SPEED
		#velocity.x = 0
	#elif Input.is_action_pressed("down"):
		#velocity.y = SPEED
		#velocity.x = 0
	#elif Input.is_action_pressed("left"):
		#velocity.y = 0
		#velocity.x = - SPEED
	#elif Input.is_action_pressed("right"):
		#velocity.y = 0
		#velocity.x = SPEED
	#else:
		#velocity.y = 0
		#velocity.x = 0
