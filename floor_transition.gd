extends CanvasLayer

var _overlay: ColorRect
var _label: Label
var _is_playing: bool = false  # ← GARDE

func _ready() -> void:
	layer = 100
	_overlay = ColorRect.new()
	_overlay.color = Color.BLACK
	_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.modulate.a = 0.0
	add_child(_overlay)

	_label = Label.new()
	_label.set_anchors_preset(Control.PRESET_CENTER)
	_label.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_label.grow_vertical = Control.GROW_DIRECTION_BOTH
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.add_theme_font_size_override("font_size", 52)
	_label.modulate.a = 0.0
	add_child(_label)

func play(floor_number: int, next_scene_path: String) -> void:
	if _is_playing:
		return
	_is_playing = true

	var t1 = create_tween()
	t1.tween_property(_overlay, "modulate:a", 1.0, 0.35)
	await t1.finished

	_label.text = "ÉTAGE  %d" % floor_number
	var t2 = create_tween()
	t2.tween_property(_label, "modulate:a", 1.0, 0.25)
	await t2.finished

	await get_tree().create_timer(0.9).timeout

	get_tree().change_scene_to_file(next_scene_path)
	await get_tree().process_frame
	await get_tree().process_frame

	var t3 = create_tween()
	t3.set_parallel(true)
	t3.tween_property(_overlay, "modulate:a", 0.0, 0.4)
	t3.tween_property(_label, "modulate:a", 0.0, 0.25)
	await t3.finished

	_is_playing = false  # ← LIBÈRE

func play_death() -> void:
	if _is_playing:
		return
	_is_playing = true

	var t1 = create_tween()
	t1.tween_property(_overlay, "modulate:a", 1.0, 0.6)
	await t1.finished

	_label.text = "GAME OVER"
	var t2 = create_tween()
	t2.tween_property(_label, "modulate:a", 1.0, 0.4)
	await t2.finished

	await get_tree().create_timer(1.5).timeout

	_is_playing = false  # ← LIBÈRE avant le nouveau run
	RunManager.start_run()
