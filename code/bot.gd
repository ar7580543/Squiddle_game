extends CharacterBody2D

var speed = 80.0
var alive = true
var finished = false
var in_mud = false
var knockback = Vector2.ZERO
var knockback_friction = 450.0
var base_color = Color.WHITE
var flash_tween: Tween

var reaction_timer = 0.0
var last_light = "Green"

func  _ready() -> void:
	add_to_group("bots")
	speed = randf_range(90.0, 150.0)
	base_color = Color(randf_range(0.55, 0.9), randf_range(0.7, 1.0), randf_range(0.55, 0.9))
	modulate = base_color
	
	var num_label = Label.new()
	num_label.text = "%03d" % randi_range(1, 455)
	num_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	num_label.add_theme_font_size_override("font_size", 11)
	num_label.size = Vector2(40, 20)
	num_label.position = Vector2(-20, -45)
	$CollisionShape2D.add_child(num_label)
func _physics_process(delta: float) -> void:
	var main = get_tree().current_scene
	if main == null or not alive or finished:
		velocity = Vector2.ZERO
		return
	if main.game_over == 1 or main.get_node("CanvasLayer/StartOverlay").visible:
		velocity = Vector2.ZERO
		return

	if main.light_state != last_light:
		if main.light_state == "Yellow":
			reaction_timer = randf_range(0.05, 0.30)
		elif main.light_state == "Red":
			if randf() < 0.25:
				reaction_timer = 0.2
			else:
				reaction_timer = 0.0
		last_light = main.light_state
	var current_speed = speed * 0.3 if in_mud else speed
	var move_vel = Vector2.ZERO
	if main.light_state == "Green":
		move_vel = Vector2(0, -current_speed)
	elif reaction_timer > 0.0:
		reaction_timer -= delta
		move_vel = Vector2(0, -current_speed)
	knockback = knockback.move_toward(Vector2.ZERO, knockback_friction * delta)
	velocity = move_vel + knockback
	move_and_slide()
	if main.light_state == "Red" and velocity != Vector2.ZERO:
		eliminate()
	
func shove(direction: Vector2, force: float) -> void:
	if not alive or finished:
		return
	knockback = direction.normalized() * force
	if flash_tween != null and flash_tween.is_valid():
		flash_tween.kill()
	modulate = Color(1.5, 1.5, 0.6)
	flash_tween = create_tween()
	flash_tween.tween_property(self, "modulate", base_color, 0.2)

func eliminate() -> void:
	alive = false
	velocity = Vector2.ZERO
	knockback = Vector2.ZERO
	if flash_tween != null and flash_tween.is_valid():
		flash_tween.kill()
	modulate = Color(1.0, 0.25, 0.25, 0.75)
	rotation_degrees = 90
	$CollisionShape2D.set_deferred("disabled", true)
	var main = get_tree().current_scene
	if main != null and main.has_method("update_alive_count"):
		main.update_alive_count()

func _on_mud_body_entered(body: Node2D) -> void:
	if body.is_in_group("bots"):
		body.in_mud = true

func _on_mud_body_exited(body: Node2D) -> void:
	if body.is_in_group("bots"):
		body.in_mud = false
