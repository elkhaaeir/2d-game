extends Node

func show_hit(target: CanvasItem, amount: int, player_hit: bool) -> void:
	var flash := create_tween()
	flash.tween_property(target, "modulate", Color(1.0, 0.3, 0.3), 0.07)
	flash.tween_property(target, "modulate", Color.WHITE, 0.3)
	var label := Label.new()
	label.text = ("KAMU TERKENA  -%d HP" if player_hit else "MUSUH TERKENA  -%d HP") % amount
	label.add_theme_font_size_override("font_size", 25)
	label.add_theme_font_override("font", preload("res://Assets-menu/Font/Black Pixel.ttf"))
	label.add_theme_color_override("font_color", Color(1.0, 0.86, 0.4))
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 5)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.z_index = 100
	var battle := get_parent() as Control
	battle.add_child(label)
	label.position = Vector2(24 if player_hit else maxf(24, battle.size.x - 350), 115)
	var movement := create_tween()
	movement.tween_property(label, "position:y", label.position.y - 24.0, 0.65)
	movement.parallel().tween_property(label, "modulate:a", 0.0, 0.65).set_delay(0.3)
	movement.tween_callback(label.queue_free)
