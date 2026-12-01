extends Node2D

const SPEED = 60

var direction = 1      # 1 = right, -1 = left
var health = 3         # how many hits it takes to defeat
var is_hurt = false    # true for a moment after the player hits it
var is_dead = false

@onready var ray_cast_right = $RayCastRight
@onready var ray_cast_left = $RayCastLeft
@onready var animated_sprite = $Sprite2D
@onready var hitbox = $Hitbox


func _process(delta):
	# Do nothing while dead or hurt. This gives the player a moment to get away.
	if is_dead or is_hurt:
		return

	# --- ATTACK ---
	# Check every body inside the Hitbox. Because of the mask, that can only be the player.
	var touching_player = false
	for body in hitbox.get_overlapping_bodies():
		if body.has_method("take_damage"):
			touching_player = true
			# Send our position so the player knows which way to get pushed.
			body.take_damage(1, global_position)
			# The player's invincibility stops this from hitting 60 times a second.

	if touching_player:
		animated_sprite.play("attack")
		return   # stand still while attacking

	# --- WALK (same as the tutorial) ---
	animated_sprite.play("idle")

	if ray_cast_right.is_colliding():
		direction = -1
		animated_sprite.flip_h = true

	if ray_cast_left.is_colliding():
		direction = 1
		animated_sprite.flip_h = false

	position.x += direction * SPEED * delta


# Called by the player's attack.
func take_damage(amount):
	if is_dead:
		return

	health -= amount
	print("Enemy health: ", health)

	if health <= 0:
		die()
		return

	# Get hurt: play the hurt animation and stop for a moment.
	is_hurt = true
	animated_sprite.play("hurt")
	await get_tree().create_timer(0.4).timeout

	# If it died while we were waiting, stop here.
	if is_dead:
		return
	is_hurt = false


func die():
	is_dead = true
	print("Enemy defeated!")
	
	# Find the GameManager and award 100 points
	var game_manager = get_tree().get_first_node_in_group("game_manager")
	if game_manager:
		game_manager.add_point(100)
	
	# Turn off the Hitbox so it can't hurt the player or get hit again.
	hitbox.set_deferred("monitoring", false)
	hitbox.set_deferred("monitorable", false)
	
	animated_sprite.play("hurt")
	
	# Fade out and remove the enemy
	var tween = create_tween()
	tween.tween_property(animated_sprite, "modulate:a", 0.0, 0.5)
	await tween.finished
	queue_free()
