extends Node2D

const CELL := 8
const WORLD_W := 150
const WORLD_H := 90
const EMPTY := 0
const SAND := 1
const WATER := 2
const STONE := 3
const WOOD := 4
const FIRE := 5
const STEAM := 6

var cells: Array = []
var machines: Array[Dictionary] = []
var selected := "Sand"
var camera_offset := Vector2.ZERO
var zoom_level := 1.0
var sim_running := true
var sim_speed := 1.0
var energy := 0.0
var temperature := 20.0
var tick := 0
var dragging := false
var last_pointer := Vector2.ZERO
var place_cooldown := 0.0
var status_label: Label
var energy_label: Label
var pause_button: Button
var tool_buttons: Dictionary = {}

const TOOLS := ["Sand", "Water", "Stone", "Wood", "Fire", "Boiler", "Steam Engine", "Generator", "Pipe", "Conveyor", "Eraser"]

func _ready() -> void:
	cells.resize(WORLD_H)
	for y in range(WORLD_H):
		cells[y] = PackedInt32Array()
		cells[y].resize(WORLD_W)
		cells[y].fill(EMPTY)
	_build_hud()
	# Starter workshop: a small platform and a pre-placed boiler-engine set.
	for x in range(12, 39):
		cells[52][x] = STONE
	machines.append({"kind":"Boiler", "x":17, "y":49, "rotation":0, "heat":0.0})
	machines.append({"kind":"Steam Engine", "x":25, "y":49, "rotation":0, "angle":0.0})
	machines.append({"kind":"Generator", "x":33, "y":49, "rotation":0, "power":0.0})
	camera_offset = Vector2(0, 245)
	set_process(true)
	queue_redraw()

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_PASS
	layer.add_child(root)

	var top := PanelContainer.new()
	top.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top.offset_left = 12
	top.offset_top = 10
	top.offset_right = -12
	top.offset_bottom = 54
	var top_row := HBoxContainer.new()
	top.add_child(top_row)
	var title := Label.new()
	title.text = "  SANDBOX: ENGINEERING"
	title.add_theme_color_override("font_color", Color("#f4d84b"))
	title.add_theme_font_size_override("font_size", 17)
	top_row.add_child(title)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_row.add_child(spacer)
	energy_label = Label.new()
	energy_label.text = "⚡ 0.0 kW"
	top_row.add_child(energy_label)
	status_label = Label.new()
	status_label.text = "   WORKSHOP  •  READY   "
	top_row.add_child(status_label)
	root.add_child(top)

	var bottom := PanelContainer.new()
	bottom.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bottom.offset_left = 8
	bottom.offset_right = -8
	bottom.offset_top = -104
	bottom.offset_bottom = -8
	var vertical := VBoxContainer.new()
	bottom.add_child(vertical)
	var info := HBoxContainer.new()
	var hint := Label.new()
	hint.text = "  BUILD  /  MATERIALS & MACHINES"
	hint.add_theme_color_override("font_color", Color("#aab5ce"))
	info.add_child(hint)
	var fill := Control.new()
	fill.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_child(fill)
	pause_button = Button.new()
	pause_button.text = "Ⅱ  PAUSE"
	pause_button.pressed.connect(_toggle_pause)
	info.add_child(pause_button)
	var clear_button := Button.new()
	clear_button.text = "CLEAR"
	clear_button.pressed.connect(_clear_world)
	info.add_child(clear_button)
	vertical.add_child(info)
	var tools_row := HBoxContainer.new()
	tools_row.add_theme_constant_override("separation", 4)
	for tool in TOOLS:
		var b := Button.new()
		b.text = _tool_icon(tool) + " " + tool
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, 42)
		b.add_theme_font_size_override("font_size", 11)
		b.pressed.connect(_select_tool.bind(tool))
		tools_row.add_child(b)
		tool_buttons[tool] = b
	vertical.add_child(tools_row)
	root.add_child(bottom)
	_update_tool_buttons()

func _tool_icon(tool: String) -> String:
	var icons := {"Sand":"▨", "Water":"≈", "Stone":"◆", "Wood":"▥", "Fire":"♨", "Boiler":"♙", "Steam Engine":"⚙", "Generator":"ϟ", "Pipe":"═", "Conveyor":"▰", "Eraser":"⌫"}
	return icons.get(tool, "•")

func _select_tool(tool: String) -> void:
	selected = tool
	_update_tool_buttons()

func _update_tool_buttons() -> void:
	for tool in tool_buttons:
		var b: Button = tool_buttons[tool]
		b.modulate = Color("#f5d84b") if tool == selected else Color.WHITE

func _toggle_pause() -> void:
	sim_running = not sim_running
	pause_button.text = "▶ PLAY" if not sim_running else "Ⅱ  PAUSE"

func _clear_world() -> void:
	for y in range(WORLD_H):
		cells[y].fill(EMPTY)
	machines.clear()
	energy = 0.0
	queue_redraw()

func _process(delta: float) -> void:
	place_cooldown = maxf(0.0, place_cooldown - delta)
	if sim_running:
		var steps := maxi(1, int(sim_speed))
		for i in range(steps):
			_simulate()
			if sim_speed < 1.0:
				break
		_update_machines(delta * sim_speed)
		energy = move_toward(energy, _generated_power(), delta * 2.0)
	energy_label.text = "⚡ %.1f kW" % energy
	status_label.text = "   %s  •  %s   " % ["RUNNING" if sim_running else "PAUSED", selected.to_upper()]
	queue_redraw()

func _simulate() -> void:
	tick += 1
	for y in range(WORLD_H - 2, 0, -1):
		var left_to_right := (tick % 2 == 0)
		for n in range(WORLD_W):
			var x := n if left_to_right else WORLD_W - 1 - n
			var v: int = cells[y][x]
			if v == SAND:
				if cells[y + 1][x] == EMPTY:
					cells[y + 1][x] = SAND
					cells[y][x] = EMPTY
				elif cells[y + 1][x] == WATER and randf() < 0.25:
					cells[y + 1][x] = SAND
					cells[y][x] = WATER
				elif randf() < 0.5:
					var d := -1 if randf() < 0.5 else 1
					if _inside(x + d, y + 1) and cells[y + 1][x + d] == EMPTY:
						cells[y + 1][x + d] = SAND
						cells[y][x] = EMPTY
			elif v == WATER or v == STEAM:
				var dy := 1 if v == WATER else -1
				if _inside(x, y + dy) and cells[y + dy][x] == EMPTY:
					cells[y + dy][x] = v
					cells[y][x] = EMPTY
				else:
					var dir := -1 if randf() < 0.5 else 1
					if _inside(x + dir, y) and cells[y][x + dir] == EMPTY:
						cells[y][x + dir] = v
						cells[y][x] = EMPTY
					elif v == STEAM and randf() < 0.02:
						cells[y][x] = EMPTY
			elif v == FIRE:
				for dx in [-1, 0, 1]:
					for dy in [-1, 0, 1]:
						if _inside(x + dx, y + dy):
							if cells[y + dy][x + dx] == WOOD and randf() < 0.08:
								cells[y + dy][x + dx] = FIRE
				if randf() < 0.035:
					cells[y][x] = EMPTY
	# Steam from active boilers.
	for m in machines:
		if m.kind == "Boiler" and float(m.heat) > 0.1:
			var sx: int = m.x + 1
			var sy: int = m.y - 1
			if _inside(sx, sy) and cells[sy][sx] == EMPTY and randf() < 0.45:
				cells[sy][sx] = STEAM

func _update_machines(delta: float) -> void:
	for m in machines:
		if m.kind == "Boiler":
			var has_fire := _near_material(m.x, m.y, FIRE)
			m.heat = move_toward(float(m.heat), 1.0 if has_fire else 0.0, delta * (0.18 if has_fire else 0.07))
			temperature = lerpf(temperature, 20.0 + float(m.heat) * 180.0, delta * 0.1)
		elif m.kind == "Steam Engine":
			var steam_near := _near_machine(m.x, m.y, "Boiler") and _boiler_hot()
			m.angle = float(m.angle) + delta * (5.0 if steam_near else 0.3)
		elif m.kind == "Generator":
			m.power = 4.0 if _near_machine(m.x, m.y, "Steam Engine") and _boiler_hot() else 0.0

func _generated_power() -> float:
	var total := 0.0
	for m in machines:
		if m.kind == "Generator":
			total += float(m.power)
	return total

func _boiler_hot() -> bool:
	for m in machines:
		if m.kind == "Boiler" and float(m.heat) > 0.35:
			return true
	return false

func _near_machine(x: int, y: int, kind: String) -> bool:
	for m in machines:
		if m.kind == kind and abs(m.x - x) <= 10 and abs(m.y - y) <= 4:
			return true
	return false

func _near_material(x: int, y: int, material: int) -> bool:
	for yy in range(maxi(0, y - 2), mini(WORLD_H, y + 4)):
		for xx in range(maxi(0, x - 2), mini(WORLD_W, x + 4)):
			if cells[yy][xx] == material:
				return true
	return false

func _inside(x: int, y: int) -> bool:
	return x >= 0 and y >= 0 and x < WORLD_W and y < WORLD_H

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed:
			zoom_level = minf(2.5, zoom_level * 1.12)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed:
			zoom_level = maxf(0.5, zoom_level / 1.12)
		elif event.button_index == MOUSE_BUTTON_LEFT:
			dragging = event.pressed
			last_pointer = event.position
			if event.pressed:
				_try_place(event.position)
	elif event is InputEventMouseMotion and dragging:
		camera_offset -= (event.position - last_pointer) / zoom_level
		last_pointer = event.position
	elif event is InputEventScreenTouch:
		if event.pressed:
			dragging = true
			last_pointer = event.position
			_try_place(event.position)
		else:
			dragging = false
	elif event is InputEventScreenDrag and dragging:
		var movement: Vector2 = event.position - last_pointer
		if movement.length() > 12.0:
			camera_offset -= movement / zoom_level
		last_pointer = event.position

func _try_place(screen_pos: Vector2) -> void:
	if screen_pos.y > get_viewport_rect().size.y - 125 or screen_pos.y < 60:
		return
	var origin := Vector2(24, 24) - camera_offset * zoom_level
	var world_pos := (screen_pos - origin) / zoom_level
	var x := int(floor(world_pos.x / CELL))
	var y := int(floor(world_pos.y / CELL))
	if not _inside(x, y):
		return
	if selected == "Eraser":
		cells[y][x] = EMPTY
		for i in range(machines.size() - 1, -1, -1):
			if abs(machines[i].x - x) <= 2 and abs(machines[i].y - y) <= 2:
				machines.remove_at(i)
	elif selected in ["Boiler", "Steam Engine", "Generator", "Pipe", "Conveyor"]:
		var exists := false
		for m in machines:
			if m.x == x and m.y == y:
				exists = true
		if not exists:
			machines.append({"kind":selected, "x":x, "y":y, "rotation":0, "heat":0.0, "angle":0.0, "power":0.0})
	else:
		var mat := {"Sand":SAND, "Water":WATER, "Stone":STONE, "Wood":WOOD, "Fire":FIRE}
		cells[y][x] = mat.get(selected, EMPTY)

func _draw() -> void:
	var origin := Vector2(24, 24) - camera_offset * zoom_level
	draw_set_transform(origin, 0.0, Vector2.ONE * zoom_level)
	var view_w := int(get_viewport_rect().size.x / (CELL * zoom_level)) + 4
	var view_h := int(get_viewport_rect().size.y / (CELL * zoom_level)) + 4
	var start_x := clampi(int(camera_offset.x / CELL), 0, WORLD_W - 1)
	var start_y := clampi(int(camera_offset.y / CELL), 0, WORLD_H - 1)
	for x in range(start_x, mini(WORLD_W, start_x + view_w)):
		draw_line(Vector2(x * CELL, start_y * CELL), Vector2(x * CELL, mini(WORLD_H, start_y + view_h) * CELL), Color("#17213a"), 0.6)
	for y in range(start_y, mini(WORLD_H, start_y + view_h)):
		draw_line(Vector2(start_x * CELL, y * CELL), Vector2(mini(WORLD_W, start_x + view_w) * CELL, y * CELL), Color("#17213a"), 0.6)
	for y in range(WORLD_H):
		for x in range(WORLD_W):
			var v: int = cells[y][x]
			if v != EMPTY:
				draw_rect(Rect2(x * CELL + 0.5, y * CELL + 0.5, CELL - 1, CELL - 1), _material_color(v))
	for m in machines:
		_draw_machine(m)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _material_color(v: int) -> Color:
	match v:
		SAND: return Color("#e8c65c")
		WATER: return Color("#328bd1")
		STONE: return Color("#68758a")
		WOOD: return Color("#9b633c")
		FIRE: return Color("#ff743d")
		STEAM: return Color("#b7c8d8")
	return Color.TRANSPARENT

func _draw_machine(m: Dictionary) -> void:
	var p := Vector2(m.x * CELL, m.y * CELL)
	match m.kind:
		"Boiler":
			draw_rect(Rect2(p + Vector2(1, 1), Vector2(30, 30)), Color("#596579"))
			draw_rect(Rect2(p + Vector2(5, 5), Vector2(22, 22)), Color("#26364d"))
			draw_rect(Rect2(p + Vector2(9, 9), Vector2(14, 14)), Color("#d6a64b" if float(m.heat) > 0.3 else "#6c7889"))
			draw_rect(Rect2(p + Vector2(12, -5), Vector2(8, 7)), Color("#8997a9"))
		"Steam Engine":
			draw_rect(Rect2(p + Vector2(1, 8), Vector2(38, 20)), Color("#a9b5c5"))
			draw_rect(Rect2(p + Vector2(5, 11), Vector2(30, 14)), Color("#40546a"))
			var center := p + Vector2(20, 18)
			draw_arc(center, 12, 0, TAU, 24, Color("#f1cf55"), 3)
			draw_line(center, center + Vector2(cos(float(m.angle)), sin(float(m.angle))) * 11, Color("#f4e3a1"), 2)
		"Generator":
			draw_rect(Rect2(p + Vector2(1, 3), Vector2(30, 26)), Color("#3d967e"))
			draw_rect(Rect2(p + Vector2(6, 8), Vector2(20, 16)), Color("#183d3b"))
			draw_line(p + Vector2(15, 9), p + Vector2(11, 17), Color("#f5d84b"), 3)
			draw_line(p + Vector2(11, 17), p + Vector2(19, 17), Color("#f5d84b"), 3)
			if float(m.power) > 0:
				draw_circle(p + Vector2(26, 4), 3, Color("#f5d84b"))
		"Pipe":
			draw_rect(Rect2(p + Vector2(0, 12), Vector2(32, 8)), Color("#8295aa"))
		"Conveyor":
			draw_rect(Rect2(p + Vector2(0, 12), Vector2(36, 10)), Color("#66778a"))
			draw_line(p + Vector2(2, 12), p + Vector2(34, 12), Color("#f5d84b"), 2)
