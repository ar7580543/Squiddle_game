extends Node
var game_over = 0
var light_state = "Green"
var time_left = 30

func _ready() -> void:
	#green on, doll facing back. show UI
	$TimerLabel.text = str(time_left)
	$GreenOn.visible = true
	$RedOn.visible = false
	$Doll.play("back")
	$CanvasLayer/StartOverlay.visible = true
	$CanvasLayer/StartOverlay/RestartButton.text = "Play"
func _on_light_timer_timeout() :
	if game_over == 1 :
		return
	if light_state == "Green" :
		light_state = "Yellow"
		$RedOn.visible = false
		$GreenOn.visible = false
		$Doll.play("turn")
		$LightTimer.start(0.5)
	elif light_state == "Yellow" :
		light_state = "Red"
		$RedOn.visible = true
		$GreenOn.visible = false
		$Doll.play("front")
		$LightTimer.start(randf_range(1.5, 3.5))
	else :
		light_state = "Green"
		$GreenOn.visible = true
		$RedOn.visible = false
		$Doll.play("back")
		$LightTimer.start(randf_range(1.5, 3.5))

func _on_finish_line_body_entered(body: Node2D):
	if body.name == "Player" :
		print("You, Win!")
		$CanvasLayer/StartOverlay/ResultLabel.text = "You Win!!!"
		$CanvasLayer/StartOverlay.visible = true
		$Player.set_physics_process(false)
		$LightTimer.stop()
		game_over = 1

func _process(_delta: float):
	if game_over == 0 and light_state == "Red" and $Player.velocity != Vector2.ZERO :
		print("Eliminated!")
		$CanvasLayer/StartOverlay/ResultLabel.text = "Game Over"
		game_over = 1
		$LightTimer.stop()
		$Player.set_physics_process(false)
		$CanvasLayer/StartOverlay.visible = true

func _on_count_down_timeout() -> void:
	time_left = time_left -1
	$TimerLabel.text = str(time_left)
	if time_left <= 0:
		game_over = 1
		$LightTimer.stop()
		$CountDown.stop()
		$Player.set_physics_process(false)
		$CanvasLayer/StartOverlay/ResultLabel.text = "Time's Up!"
		$CanvasLayer/StartOverlay.visible = true

func _on_restart_button_pressed() -> void:
	# Game hasn't started yet, so hide overlay and start
	if game_over == 1:
		# Round ended: reload everything (player position, timer, stamina, lights)
		get_tree().reload_current_scene()
	else:
		# First start: hide overlay and begin the round
		$CanvasLayer/StartOverlay.visible = false
		$Player.set_physics_process(true)
		$LightTimer.start(2.0)
		$CountDown.start()
