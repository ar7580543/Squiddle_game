extends CharacterBody2D
var movement_speed = 130
var sprint_speed = 220
var stamina = 100.00
var current_speed = 0
var in_mud = false

@onready var progress_bar: ProgressBar = $"../ProgressBar"
@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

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
#player in or out of mud
func _on_mud_body_entered(_body: Node2D) -> void:
	if _body == self:
		in_mud = true

func _on_mud_body_exited(_body: Node2D) -> void:
	if _body == self:
		in_mud = false
