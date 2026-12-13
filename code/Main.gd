extends Node
var game_over = 0
var light_state = "Green"
var time_left = 30

func _ready() -> void:
	$TimerLabel.text = str(time_left)
	$LightTimer.start(2.0)
	$GreenOn.visible = true
	$RedOn.visible = false
	$CountDown.start()
	$RestartButton.visible = false

func _on_light_timer_timeout() :
	if game_over == 1 :
		return
	if light_state == "Green" :
		light_state = "Yellow"
		$RedOn.visible = false
		$GreenOn.visible = false
		$LightTimer.start(0.5)
	elif light_state == "Yellow" :
		light_state = "Red"
		$RedOn.visible = true
		$GreenOn.visible = false
		$LightTimer.start(randf_range(1.5, 3.5))
	else :
		light_state = "Green"
		$GreenOn.visible = true
		$RedOn.visible = false
		$LightTimer.start(randf_range(1.5, 3.5))

func _on_finish_line_body_entered(body: Node2D):
	if body.name == "Player" :
		print("You, Win!")
		$LightTimer.stop()
		game_over = 1
		$RestartButton.visible = true

func _process(_delta: float):
	if game_over == 0 and light_state == "Red" and $Player.velocity != Vector2.ZERO :
		print("Eliminated!")
		game_over = 1
		$LightTimer.stop()
		$Player.set_physics_process(false)
		$RestartButton.visible = true

func _on_count_down_timeout() -> void:
	time_left = time_left -1
	$TimerLabel.text = str(time_left)
	if game_over == 1 :
		return
	if time_left <=0 :
		game_over = 1
		$LightTimer.stop()
		$CountDownTimer.stop()
		$Player.set_physics_process(false)

func _on_restart_button_pressed() -> void:
	get_tree().reload_current_scene()
