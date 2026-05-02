extends Area2D

signal hit

@export var speed: float = 400.0
var screen_size = Vector2.ZERO
var is_alive = true  # Track if player is alive

func _ready():
	screen_size = get_viewport_rect().size
	print(screen_size)
	hide()  # Start hidden

func _process(delta):
	if not is_alive:  # Don't move if dead
		return
		
	var direction = Vector2.ZERO
	if Input.is_action_pressed("move_right"):
		direction.x += 1
	if Input.is_action_pressed("move_left"):
		direction.x -= 1
		
	if Input.is_action_pressed("move_down"):
		direction.y += 1
	if Input.is_action_pressed("move_up"):
		direction.y -= 1
		
	if direction.length() > 0:
		direction = direction.normalized()
		$AnimatedSprite2D.play()
	else: 
		$AnimatedSprite2D.stop()
   
	position += direction * speed * delta
	position.x = clamp(position.x, 0, screen_size.x)
	position.y = clamp(position.y, 0, screen_size.y)
	
	if direction.x != 0:
		$AnimatedSprite2D.animation = "right"
		$AnimatedSprite2D.flip_h = direction.x < 0
		$AnimatedSprite2D.flip_v = false
	elif direction.y != 0:
		$AnimatedSprite2D.animation = "up"
		$AnimatedSprite2D.flip_v = direction.y > 0 
		
func start(new_position):
	position = new_position
	is_alive = true
	show()
	$CollisionShape2D.disabled = false

func die():
	is_alive = false
	hide()
	$CollisionShape2D.set_deferred("disabled", true)
	emit_signal("hit")
	
func _on_body_entered(_body):
	if is_alive:  # Only trigger if alive
		die()
