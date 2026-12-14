extends Node2D

@onready var grid_container: GridContainer = $UI/GridContainer
@onready var status_label: Label = $UI/StatusLabel
@onready var level_label: Label = $UI/LevelLabel
@onready var score_label: Label = $UI/ScoreLabel
@onready var next_button: Button = $UI/NextButton
@onready var hint_button: Button = $UI/HintButton
@onready var test_badge: Label = $UI/TestBadge

const COLORS = [
	Color("#FF6B6B"), # red
	Color("#4ECDC4"), # teal
	Color("#FFE66D"), # yellow
	Color("#95E1D3"), # mint
	Color("#F38181"), # coral
	Color("#AA96DA"), # purple
]

var grid_size: int = 6
var cell_size: int = 90
var current_level: int = 1
var score: int = 0
var grid_data: Array = []  # 2D array of color indices (-1 = empty)
var selected_path: Array[Vector2i] = []
var is_drawing: bool = false

func _ready() -> void:
	randomize()
	if GameConfig.IS_TEST_BUILD:
		test_badge.visible = true
		test_badge.text = "TEST BUILD — NO ADS"
	else:
		test_badge.visible = false
	
	next_button.pressed.connect(_on_next_pressed)
	hint_button.pressed.connect(_on_hint_pressed)
	
	_generate_level()
	_update_ui()


func _generate_level() -> void:
	grid_data.clear()
	selected_path.clear()
	is_drawing = false
	
	# Простая генерация: заполняем сетку случайными цветами
	var colors_count = mini(3 + current_level / 3, COLORS.size())
	
	for y in range(grid_size):
		var row = []
		for x in range(grid_size):
			row.append(randi() % colors_count)
		grid_data.append(row)
	
	_draw_grid()


func _draw_grid() -> void:
	# Очищаем старые клетки
	for child in grid_container.get_children():
		child.queue_free()
	
	grid_container.columns = grid_size
	
	for y in range(grid_size):
		for x in range(grid_size):
			var cell = ColorRect.new()
			cell.custom_minimum_size = Vector2(cell_size, cell_size)
			cell.color = COLORS[grid_data[y][x]] if grid_data[y][x] >= 0 else Color(0.15, 0.15, 0.2)
			cell.mouse_filter = Control.MOUSE_FILTER_STOP
			cell.set_meta("pos", Vector2i(x, y))
			
			# Добавляем рамку
			var border = Panel.new()
			border.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			var style = StyleBoxFlat.new()
			style.bg_color = Color(0, 0, 0, 0)
			style.border_color = Color(0.3, 0.3, 0.35)
			style.set_border_width_all(2)
			border.add_theme_stylebox_override("panel", style)
			cell.add_child(border)
			
			cell.gui_input.connect(_on_cell_input.bind(Vector2i(x, y)))
			grid_container.add_child(cell)


func _on_cell_input(event: InputEvent, pos: Vector2i) -> void:
	if event is InputEventScreenTouch or event is InputEventMouseButton:
		if event.pressed:
			_start_path(pos)
		else:
			_end_path()
	elif (event is InputEventScreenDrag or event is InputEventMouseMotion) and is_drawing:
		_add_to_path(pos)


func _start_path(pos: Vector2i) -> void:
	if grid_data[pos.y][pos.x] < 0:
		return
	is_drawing = true
	selected_path = [pos]
	_highlight_path()


func _add_to_path(pos: Vector2i) -> void:
	if not is_drawing:
		return
	if pos in selected_path:
		return
	# Можно добавлять только соседние клетки того же цвета
	var last = selected_path.back()
	if abs(pos.x - last.x) + abs(pos.y - last.y) != 1:
		return
	if grid_data[pos.y][pos.x] != grid_data[last.y][last.x]:
		return
	if grid_data[pos.y][pos.x] < 0:
		return
	
	selected_path.append(pos)
	_highlight_path()


func _end_path() -> void:
	if not is_drawing:
		return
	is_drawing = false
	
	if selected_path.size() >= 3:
		# Успешный путь — убираем клетки
		var points = selected_path.size() * 10
		score += points
		for p in selected_path:
			grid_data[p.y][p.x] = -1
		
		status_label.text = "+%d points!" % points
		_check_level_complete()
	else:
		status_label.text = "Need at least 3 cells"
	
	selected_path.clear()
	_draw_grid()
	_update_ui()


func _highlight_path() -> void:
	# Простая подсветка — перерисовываем с альфой
	var idx = 0
	for child in grid_container.get_children():
		var pos: Vector2i = child.get_meta("pos")
		if pos in selected_path:
			child.modulate = Color(1.3, 1.3, 1.3, 1.0)
		else:
			child.modulate = Color.WHITE


func _check_level_complete() -> void:
	var remaining = 0
	for row in grid_data:
		for cell in row:
			if cell >= 0:
				remaining += 1
	
	if remaining == 0:
		status_label.text = "Level Complete!"
		# В тестовой сборке реклама не показывается
		AdsManager.show_interstitial()


func _on_next_pressed() -> void:
	current_level += 1
	_generate_level()
	_update_ui()
	status_label.text = "Level %d" % current_level


func _on_hint_pressed() -> void:
	# Пример использования rewarded рекламы
	AdsManager.show_rewarded(func(success: bool):
		if success:
			status_label.text = "Hint: connect 3+ same colors!"
			# Здесь можно подсветить возможный ход
	)


func _update_ui() -> void:
	level_label.text = "Level: %d" % current_level
	score_label.text = "Score: %d" % score
