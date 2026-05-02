extends Node

@export var mob_scene: PackedScene
var score = 0

@onready var hud = $HUD
@onready var mob_timer = $MobTimer
@onready var score_timer = $ScoreTimer
@onready var start_timer = $StartTimer
@onready var player = $PLayer  # Add reference to player

func _ready():
	randomize()
	hud.start_game.connect(_on_hud_start_game)
	# Hide player initially
	player.hide()

func _on_hud_start_game():
	start_timer.start()
	hud.show_message("Starting in 2...")

func _on_start_timer_timeout():
	start_game()

func start_game():
	# 1. Destroy all existing monsters
	destroy_all_monsters()
	
	# 2. Reset and reposition player
	reset_player()
	
	# 3. Reset score and timers
	score = 0
	score_timer.start()
	$Music.play()
	mob_timer.start()
	hud.update_score(score)
	
	# 4. Show "Go!" message
	hud.show_message("Go!")

func destroy_all_monsters():
	# Find and remove all mobs in the scene
	for child in get_children():
		if child.is_in_group("mobs"):  # We'll add this group in Mob.gd
			child.queue_free()

func reset_player():
	# Reset player position to center or specific spawn point
	var spawn_position = get_viewport().get_visible_rect().size / 2
	player.start(spawn_position)
	player.show()
	# Ensure player collision is enabled
	player.get_node("CollisionShape2D").disabled = false

func game_over():
	score_timer.stop()
	mob_timer.stop()
	start_timer.stop()
	hud.show_game_over()
	# Don't hide player here - let the HUD button handle restart
	$Music.stop()
	$DeathSound.play()
func _on_mob_timer_timeout():
	var mob_spawn_location = $MobPath/MobSpawnLocation
	mob_spawn_location.progress_ratio = randf()
	
	var mob = mob_scene.instantiate()
	add_child(mob)
	
	# Add mob to "mobs" group for easy cleanup
	mob.add_to_group("mobs")
	
	mob.position = mob_spawn_location.position
	
	var direction = mob_spawn_location.rotation + PI / 2
	direction += randf_range(-PI / 4, PI / 4)
	mob.rotation = direction
	
	var velocity = Vector2(randf_range(mob.min_speed, mob.max_speed), 0)
	mob.linear_velocity = velocity.rotated(direction)

func _on_score_timer_timeout():
	score += 1
	hud.update_score(score)
