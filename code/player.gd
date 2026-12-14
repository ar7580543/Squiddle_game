extends CharacterBody2D
var movement_speed = 130
var sprint_speed = 220
var stamina = 100.00
var current_speed = 0
var in_mud = false
var shove_cooldown = 3.0
var shove_timer = 0
var shove_force = 1000.0
var base_scale = Vector2.ONE

@onready var shove_label: Label = $"../CanvasLayer/ShoveLabel"
@onready var progress_bar: ProgressBar = $"../ProgressBar"
@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var shove_area: Area2D = $ShoveArea

func _ready() -> void:
	base_scale = anim.scale
func _physics_process(delta: float) -> void:
	current_speed = movement_speed
	if Input.is_action_pressed("shift_left") :
		current_speed = sprint_speed
		stamina = stamina - 80 * delta
	else :
		if stamina < 100 :
			stamina = stamina + 15 * delta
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
	if Input.is_action_just_pressed("shove") and shove_timer <= 0.0:
		try_shove()
#player in or out of mud
func _on_mud_body_entered(_body: Node2D) -> void:
	if _body == self:
		in_mud = true

func _on_mud_body_exited(_body: Node2D) -> void:
	if _body == self:
		in_mud = false

func try_shove()-> void:
	var hit_someone = false
	for body in shove_area.get_overlapping_bodies():
		if body.is_in_group("bots") and body.alive and not body.finished:
			var push_dir = (body.global_position - global_position).normalized()
			if push_dir == Vector2.ZERO:
				push_dir = Vector2.UP
			body.shove(push_dir, shove_force)
			hit_someone = true
	if hit_someone:
		shove_timer = shove_cooldown
		var tween = create_tween()
		tween.tween_property(anim, "scale", base_scale * Vector2(1.25, 0.85), 0.06)
		tween.tween_property(anim, "scale", base_scale, 0.12)
