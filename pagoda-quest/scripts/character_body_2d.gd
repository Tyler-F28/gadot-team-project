extends CharacterBody2D

signal health_changed(new_health)

const SPEED = 130.0
const JUMP_VELOCITY = -300.0
const KNOCKBACK_SPEED = 200.0
const ATTACK_REACH = 12

var health = 3
var attack_damage = 1 # <-- 1. ADDED: Default attack damage
var is_invincible = false
var is_attacking = false
var is_dead = false
var knockback_timer = 0.0

@onready var animated_sprite = $AnimatedSprite2D
@onready var attack_area = $AttackArea

func _ready():
	health_changed.emit(health)

const MAX_HEALTH = 3

func collect_heart() -> bool:
	if health < MAX_HEALTH:
		health += 1
		health_changed.emit(health)
		print("Heart collected! Health is now: ", health)
		return true

	return false
func _physics_process(delta: float) -> void:
	# --- GRAVITY ---
	if not is_on_floor():
		velocity += get_gravity() * delta

	# --- DEAD: just fall, no controls ---
	if is_dead:
		move_and_slide()
		return

	# --- KNOCKBACK: being pushed, no controls ---
	if knockback_timer > 0:
		knockback_timer -= delta
		move_and_slide()
		return

	# --- JUMP ---
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# --- ATTACK ---
	if Input.is_action_just_pressed("attack") and not is_attacking:
		attack()

	# --- INPUT DIRECTION ---
	var direction := Input.get_axis("move_left", "move_right")

	# --- FACE THE RIGHT WAY ---
	if direction > 0:
		animated_sprite.flip_h = false
		attack_area.position.x = ATTACK_REACH
	elif direction < 0:
		animated_sprite.flip_h = true
		attack_area.position.x = -ATTACK_REACH

	# --- PICK THE ANIMATION ---
	if not is_attacking:
		if is_on_floor():
			if direction == 0:
				animated_sprite.play("idle")
			else:
				animated_sprite.play("run")
		else:
			animated_sprite.play("jump")

	# --- MOVE ---
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	move_and_slide()

func attack():
	is_attacking = true
	animated_sprite.play("attack")

	for area in attack_area.get_overlapping_areas():
		var enemy = area.owner
		if enemy and enemy.has_method("take_damage"):
			enemy.take_damage(attack_damage) # <-- 2. CHANGED: Uses variable instead of 1

	await animated_sprite.animation_finished
	is_attacking = false

# <-- 3. ADDED: Call this when the player collects the silver sword
func collect_silver_sword():
	attack_damage = 2
	print("Silver Sword collected! Attack damage is now: ", attack_damage)

func take_damage(amount, from_position):
	if is_invincible or is_dead:
		return

	health -= amount
	health_changed.emit(health)
	print("Player health: ", health)

	if health <= 0:
		die()
		return

	var push = sign(global_position.x - from_position.x)
	if push == 0:
		push = 1

	velocity.x = push * KNOCKBACK_SPEED
	velocity.y = -150
	knockback_timer = 0.2

	is_invincible = true
	animated_sprite.modulate = Color(1, 0.4, 0.4)
	await get_tree().create_timer(1.0).timeout
	animated_sprite.modulate = Color(1, 1, 1)
	is_invincible = false
func instant_kill():
	if is_dead:
		return

	health = 0
	health_changed.emit(health)
	die()
func die():
	is_dead = true
	print("You died!")
	Engine.time_scale = 0.5
	$CollisionShape2D.queue_free()
	await get_tree().create_timer(0.6).timeout
	Engine.time_scale = 1.0
	get_tree().reload_current_scene()
