extends CharacterBody2D

var speed = 80.0
var alive = true
var finished = false
var in_mud = false

var reaction_timer = 0.0
var last_light = "Green"

func  _ready() -> void:
	add_to_group("bots")
	speed = randf_range(90.0, 150.0)
	modulate = Color(randf_range(0.55, 0.9), randf_range(0.7, 1.0), randf_range(0.55, 0.9))
	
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
	if main.light_state == "Green":
		velocity = Vector2(0, -current_speed)
	elif reaction_timer > 0.0:
		reaction_timer -= delta
		velocity = Vector2(0, -current_speed)
	else:
		velocity = Vector2.ZERO
	move_and_slide()
	if main.light_state == "Red" and velocity != Vector2.ZERO:
		eliminate()


func eliminate() -> void:
	alive = false
	velocity = Vector2.ZERO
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
