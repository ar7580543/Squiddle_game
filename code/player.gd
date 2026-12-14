extends CharacterBody2D
var movement_speed = 130
var sprint_speed = 220
var stamina = 100.00
var current_speed = 0
var in_mud = false
var shove_cooldown = 3.0
var shove_timer = 0
var shove_force = 350.0
var shove_range = 120.0
var base_scale = Vector2.ONE
var flash_tween: Tween

@onready var shove_label: Label = $"../CanvasLayer/ShoveLabel"
@onready var progress_bar: ProgressBar = $"../ProgressBar"
@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	base_scale = anim.scale
	
	var num_label = Label.new()
	num_label.text = "456"
	num_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	num_label.add_theme_font_size_override("font_size", 11)
	num_label.size = Vector2(40, 20)
	num_label.position = Vector2(-20, -45)
	anim.add_child(num_label)
func _physics_process(delta: float) -> void:
	current_speed = movement_speed
	if Input.is_action_pressed("shift_left") and stamina > 0.0:
		current_speed = sprint_speed
		stamina = max(stamina - 80.0 * delta, 0.0)
	else:
		stamina = min(stamina + 15.0 * delta, 100.0)
	#movement
	var direction := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if in_mud == true:
		current_speed = 80
	velocity = direction * current_speed
	move_and_slide()
	#animation
	if velocity != Vector2.ZERO :
		anim.play("run")
		if direction.x !=0 :
			anim.flip_h = direction.x < 0
	else :
		anim.play("idle")
	progress_bar.value = stamina
	if shove_timer > 0.0:
		shove_timer = max(shove_timer - delta, 0.0)
		shove_label.text = "Shove: %.1fs" % shove_timer
	else:
		shove_label.text = "Shove [Space]: Ready"
	var shove_pressed = Input.is_action_just_pressed("ui_accept") or (InputMap.has_action("shove") and Input.is_action_just_pressed("shove"))
	if shove_pressed and shove_timer <= 0.0:
		try_shove()
#player in or out of mud
func _on_mud_body_entered(_body: Node2D) -> void:
	if _body == self:
		in_mud = true

func _on_mud_body_exited(_body: Node2D) -> void:
	if _body == self:
		in_mud = false

func try_shove() -> void:
	var bots = get_tree().get_nodes_in_group("bots")
	var player_pos = anim.global_position
	var hit_someone = false

	for bot in bots:
		var bot_pos = bot.get_node("CollisionShape2D").global_position
		var dist = player_pos.distance_to(bot_pos)
		if bot.alive and not bot.finished and dist <= shove_range:
			var push_dir = (bot_pos - player_pos).normalized()
			if push_dir == Vector2.ZERO:
				push_dir = Vector2.UP
			bot.shove(push_dir, shove_force)
			hit_someone = true

	var tween = create_tween()
	tween.tween_property(anim, "scale", base_scale * Vector2(1.25, 0.85), 0.06)
	tween.tween_property(anim, "scale", base_scale, 0.12)

	if hit_someone:
		shove_timer = shove_cooldown
