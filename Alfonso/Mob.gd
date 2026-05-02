extends RigidBody2D

@export var min_speed = 150.0
@export var max_speed = 250.0

func _ready():
	randomize()
	$AnimatedSprite2D.play()
	var mob_types = $AnimatedSprite2D.sprite_frames.get_animation_names()
	$AnimatedSprite2D.animation = mob_types[randi() % mob_types.size()]
	
	# Add to mobs group for easy cleanup
	add_to_group("mobs")

func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	queue_free()
