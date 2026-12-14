extends Node

var game_over = 0
var light_state = "Green"
var time_left = 30
var player_won = false
static var skip_start_screen = false

# Difficulty settings
var fakeout_chance = 0.0
var min_green_time = 1.5
var max_green_time = 3.5
static var round_number = 1

# Visual FX
var shake_strength = 0.0
var doll_eye_offset = Vector2(0, -15)

@onready var laser_line: Line2D = $LaserLine
@onready var camera: Camera2D = $Camera2D
@onready var red_tint: ColorRect = $CanvasLayer/RedTint

func _ready() -> void:
	apply_difficulty()
	update_alive_count()
	$TimerLabel.text = str(time_left)
	$GreenOn.visible = true
	$RedOn.visible = false
	$Doll.play("back")

	if skip_start_screen == true:
		$CanvasLayer/StartOverlay.visible = false
		$Player.set_physics_process(true)
		$LightTimer.start(2.0)
		$CountDown.start()
	else:
		$Player.set_physics_process(false)
		$CanvasLayer/StartOverlay/RestartButton.text = "Play"
		$CanvasLayer/StartOverlay.visible = true

func _on_light_timer_timeout():
	if game_over == 1:
		return
	if light_state == "Green":
		if randf() < fakeout_chance:
			light_state = "Yellow"
			$GreenOn.visible = false
			$RedOn.visible = false
			$Doll.stop()
			$Doll.play("turn")
			await get_tree().create_timer(0.25).timeout
			if game_over == 1:
				return
			light_state = "Green"
			$GreenOn.visible = true
			$Doll.play_backwards("turn")
			await $Doll.animation_finished
			if game_over == 1:
				return

			$Doll.play("back")
			$LightTimer.start(randf_range(0.6, 1.5))
		else:
			light_state = "Yellow"
			$GreenOn.visible = false
			$RedOn.visible = false
			$Doll.stop()
			$Doll.play("turn")

			await $Doll.animation_finished
			if game_over == 1:
				return

			light_state = "Red"
			$RedOn.visible = true
			red_tint.visible = true
			$Doll.play("front")
			$LightTimer.start(randf_range(1.2, 3.0))
	else:
		light_state = "Green"
		$GreenOn.visible = true
		$RedOn.visible = false
		red_tint.visible = false
		$Doll.play("back")
		$LightTimer.start(randf_range(min_green_time, max_green_time))

func _on_finish_line_body_entered(body: Node2D):
	if body.name == "Player" and game_over == 0:
		player_won = true
		game_over = 1
		red_tint.visible = false
		$LightTimer.stop()
		$CountDown.stop()
		$Player.set_physics_process(false)
		$CanvasLayer/StartOverlay/ResultLabel.text = "Round " + str(round_number) + " Cleared!"
		$CanvasLayer/StartOverlay/RestartButton.text = "Next Round"
		$CanvasLayer/StartOverlay.visible = true
	elif body.is_in_group("bots") and body.alive and not body.finished:
		body.finished = true
		update_alive_count()

func _process(delta: float):
	if shake_strength > 0.0:
		shake_strength = move_toward(shake_strength, 0.0, 28.0 * delta)
		camera.offset = Vector2(randf_range(-shake_strength, shake_strength), randf_range(-shake_strength, shake_strength))
	else:
		camera.offset = Vector2.ZERO

	if game_over == 0 and light_state == "Red" and $Player.velocity != Vector2.ZERO:
		print("Eliminated!")
		trigger_elimination_fx($Player/AnimatedSprite2D.global_position)
		game_over = 1
		player_won = false
		red_tint.visible = false
		$LightTimer.stop()
		$CountDown.stop()
		$Player.set_physics_process(false)
		$CanvasLayer/StartOverlay/ResultLabel.text = "Game Over"
		$CanvasLayer/StartOverlay/RestartButton.text = "Try Again"
		$CanvasLayer/StartOverlay.visible = true
		update_alive_count()

func _on_count_down_timeout() -> void:
	if game_over == 1:
		return
	time_left = time_left - 1
	$TimerLabel.text = str(time_left)
	if time_left <= 0:
		game_over = 1
		player_won = false
		red_tint.visible = false
		$LightTimer.stop()
		$CountDown.stop()
		$Player.set_physics_process(false)
		$CanvasLayer/StartOverlay/ResultLabel.text = "Time's Up!"
		$CanvasLayer/StartOverlay/RestartButton.text = "Try Again"
		$CanvasLayer/StartOverlay.visible = true
		update_alive_count()

func _on_restart_button_pressed() -> void:
	if game_over == 1:
		if player_won == true:
			round_number += 1
		else:
			round_number = 1
		skip_start_screen = true
		get_tree().reload_current_scene()
	else:
		$CanvasLayer/StartOverlay.visible = false
		$Player.set_physics_process(true)
		$LightTimer.start(2.0)
		$CountDown.start()

func apply_difficulty() -> void:
	$CanvasLayer/RoundLabel.text = "Round " + str(round_number)
	if round_number == 1:
		time_left = 30
		fakeout_chance = 0.15
		$Doll.speed_scale = 1.0
		min_green_time = 1.5
		max_green_time = 3.5
	elif round_number == 2:
		time_left = 25
		fakeout_chance = 0.35
		$Doll.speed_scale = 1.35
		min_green_time = 1.0
		max_green_time = 2.8
	else:
		time_left = 20
		fakeout_chance = 0.50
		$Doll.speed_scale = 1.7
		min_green_time = 0.7
		max_green_time = 2.2

func update_alive_count() -> void:
	var bots = get_tree().get_nodes_in_group("bots")
	var total = bots.size() + 1
	var alive_count = 0
	var finished_count = 0

	if game_over == 0 or player_won:
		alive_count += 1
	for bot in bots:
		if bot.alive:
			alive_count += 1
			if bot.finished:
				finished_count += 1

	$CanvasLayer/AliveLabel.text = "Alive: " + str(alive_count) + " / " + str(total)

	var lose_at = int(floor(alive_count / 2.0)) + 1
	$CanvasLayer/PassedLabel.text = "Passed: " + str(finished_count) + " (Lose at " + str(lose_at) + ")"

	if finished_count >= lose_at - 1 and game_over == 0:
		$CanvasLayer/PassedLabel.modulate = Color(1.0, 0.3, 0.3)
	else:
		$CanvasLayer/PassedLabel.modulate = Color.WHITE

	check_pass_limit()

func check_pass_limit() -> void:
	if game_over == 1:
		return
	var bots = get_tree().get_nodes_in_group("bots")
	var alive_total = 1
	var finished_count = 0
	for bot in bots:
		if bot.alive:
			alive_total += 1
			if bot.finished:
				finished_count += 1
	if finished_count > alive_total / 2.0:
		game_over = 1
		player_won = false
		red_tint.visible = false
		$LightTimer.stop()
		$CountDown.stop()
		$Player.set_physics_process(false)
		$CanvasLayer/StartOverlay/ResultLabel.text = "You Lose! Over half finished before you (" + str(finished_count) + "/" + str(alive_total) + ")"
		$CanvasLayer/StartOverlay/RestartButton.text = "Try Again"
		$CanvasLayer/StartOverlay.visible = true
		update_alive_count()

func add_shake(amount: float) -> void:
	shake_strength = max(shake_strength, amount)

func trigger_elimination_fx(target_pos: Vector2) -> void:
	add_shake(9.0)
	laser_line.clear_points()
	laser_line.add_point($Doll.global_position + doll_eye_offset)
	laser_line.add_point(target_pos)
	laser_line.visible = true
	await get_tree().create_timer(0.15).timeout
	if is_instance_valid(laser_line):
		laser_line.visible = false
