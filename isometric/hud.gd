extends CanvasLayer

var ended := false
var warning := 0.0

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("restart"):
		get_tree().paused = false
		get_tree().reload_current_scene.call_deferred()
	elif not ended and event.is_action_pressed("pause"):
		get_tree().paused = not get_tree().paused
		$Message.visible = get_tree().paused
		$Message.text = "Paused\nEsc to resume    •    R to restart"

func show_blocked() -> void:
	warning = 1.4

func update_status(health: int, maximum: int, puppet: bool, collected: bool, hint: String, delta: float) -> void:
	var hearts := "◆ ".repeat(health) + "◇ ".repeat(maximum-health)
	var form := "Puppet" if puppet else "Shadow"
	var flame := "Flame recovered" if collected else "Flame missing"
	$Status.text = hearts + "     " + form + "      /      " + flame
	warning -= delta
	$Hint.text = "Clear the gate before turning back." if warning > 0 else hint

func finish(won: bool) -> void:
	ended = true
	if won:
		$Message.position = Vector2(98,482)
		$Message.size = Vector2(400,120)
		$Message.add_theme_font_size_override("font_size",25)
	$Message.show()
	$Message.text = "The Last Light\nThe theatre shines again" if won else "The light fades"
	$Hint.text = "R    •    Play again"
	$Keys.hide()
