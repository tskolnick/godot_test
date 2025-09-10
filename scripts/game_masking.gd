extends Node2D

# Grid storage for snake movement
var grid_rectangles: Array[Array] = []
var grid_width: int = 3
var grid_height: int = 3
var grid_start_x: float
var grid_start_y: float
var rect_size: int = 10
var spacing: int = 5
var tweens_running = 0

# gemini key - AIzaSyCQ9qdZSRulsmwGL1otjuLa7oqTkVOSivk

# Animation settings
var animation_duration: float = 0.3

func _ready():
	# Set up the viewport effect
	setup_viewport()
	
	# Create the grid of rectangles
	create_rectangle_grid()

func setup_viewport():
	# The ViewportContainer automatically clips its contents
	# The moving rectangle is now inside the Viewport, so it's only visible there
	# The blue background covers everything else
	pass

func _create_tween():
	tweens_running += 1
	var tween = create_tween()
	tween.finished.connect(_on_tween_finished)
	return tween

func _on_tween_finished():
	tweens_running -= 1

func create_rectangle_grid():
	var grid_cutout = find_child("grid_cutout", true, true)

	# Get the available area inside grid_cutout
	var cutout_size = grid_cutout.size


	# Calculate max rect size to fit grid with spacing, and leave even margin
	var min_spacing = 3
	var max_rect_width = (cutout_size.x - (grid_width + 1) * min_spacing) / grid_width
	var max_rect_height = (cutout_size.y - (grid_height + 1) * min_spacing) / grid_height
	rect_size = int(min(max_rect_width, max_rect_height))
	spacing = int(min_spacing + min((cutout_size.x - (rect_size * grid_width)) / (grid_width + 1), (cutout_size.y - (rect_size * grid_height)) / (grid_height + 1)))

	# Recalculate total grid size and margins for centering
	var total_width = grid_width * rect_size + (grid_width + 1) * spacing
	var total_height = grid_height * rect_size + (grid_height + 1) * spacing
	var margin_x = (cutout_size.x - (grid_width * rect_size + (grid_width - 1) * spacing)) / 2
	var margin_y = (cutout_size.y - (grid_height * rect_size + (grid_height - 1) * spacing)) / 2

	grid_start_x = margin_x
	grid_start_y = margin_y

	# Clear previous grid
	grid_rectangles.clear()
	for row in range(grid_height):
		grid_rectangles.append([])
		for col in range(grid_width):
			grid_rectangles[row].append(null)

	var rect_scene = preload("res://scenes/rect.tscn")
	var rect_number = 1

	# Create rectangles in a grid pattern
	for row in range(grid_height):
		for col in range(grid_width):
			var new_rect = rect_scene.instantiate()
			# Calculate position for this rectangle
			var pos_x = grid_start_x + col * (rect_size + spacing)
			var pos_y = grid_start_y + row * (rect_size + spacing)
			new_rect.position = Vector2(pos_x, pos_y)
			new_rect.set_number(rect_number)
			rect_number += 1
			new_rect.set_size(Vector2(rect_size, rect_size)) #if new_rect.has_method("set_size") else null
			grid_rectangles[row][col] = new_rect
			grid_cutout.add_child(new_rect)

	# Optionally, create the arrow controller below the grid
	# create_arrow_controller(grid_start_x, grid_start_y + total_height + 30)

func create_arrow_controller(grid_start_x: float, grid_bottom_y: float):
	# Create a container for the arrow controller
	var controller_container = Control.new()
	controller_container.position = Vector2(grid_start_x, grid_bottom_y)
	controller_container.size = Vector2(120, 120)
	find_child( "grid_cutout", true, true ).add_child(controller_container)
	
	# Create the four arrow buttons
	var arrow_size = 30
	var center_x = 60
	var center_y = 60
	
	# North arrow (up)
	var north_arrow = Button.new()
	north_arrow.text = "↑"
	north_arrow.size = Vector2(arrow_size, arrow_size)
	north_arrow.position = Vector2(center_x - arrow_size/2, center_y - arrow_size - 10)
	north_arrow.pressed.connect(_on_up_arrow_pressed)
	controller_container.add_child(north_arrow)
	
	# South arrow (down)
	var south_arrow = Button.new()
	south_arrow.text = "↓"
	south_arrow.size = Vector2(arrow_size, arrow_size)
	south_arrow.position = Vector2(center_x - arrow_size/2, center_y + 10)
	south_arrow.pressed.connect(_on_down_arrow_pressed)
	controller_container.add_child(south_arrow)
	
	# West arrow (left)
	var west_arrow = Button.new()
	west_arrow.text = "←"
	west_arrow.size = Vector2(arrow_size, arrow_size)
	west_arrow.position = Vector2(center_x - arrow_size - 10, center_y - arrow_size/2)
	west_arrow.pressed.connect(_on_left_arrow_pressed)
	controller_container.add_child(west_arrow)
	
	# East arrow (right)
	var east_arrow = Button.new()
	east_arrow.text = "→"
	east_arrow.size = Vector2(arrow_size, arrow_size)
	east_arrow.position = Vector2(center_x + 10, center_y - arrow_size/2)
	east_arrow.pressed.connect(_on_right_arrow_pressed)
	controller_container.add_child(east_arrow)

# Snake movement functions
func _on_up_arrow_pressed():
	move_column_up(0)  # Move column 1 (index 0)

func _on_down_arrow_pressed():
	move_column_down(0)  # Move column 1 (index 0)

func _on_left_arrow_pressed():
	move_row_left(0)  # Move row 1 (index 0)

func _on_right_arrow_pressed():
	move_row_right(0)  # Move row 1 (index 0)

func move_column_up(col: int):
	move_column_vertical(col, true)

func move_column_down(col: int):
	move_column_vertical(col, false)

func _unhandled_input(event):
	if tweens_running > 0:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_UP:
				_on_up_arrow_pressed()
			KEY_DOWN:
				_on_down_arrow_pressed()
			KEY_LEFT:
				_on_left_arrow_pressed()
			KEY_RIGHT:
				_on_right_arrow_pressed()

func clone_and_animate(rect, direction: String):
	var clone_rect = rect.duplicate()
	clone_rect.set_number(rect.get_number())
	find_child( "grid_cutout", true, true ).add_child(clone_rect)

	var offset = Vector2.ZERO
	match direction:
		"N":
			offset = Vector2(0, -(rect_size + spacing))
		"S":
			offset = Vector2(0, rect_size + spacing)
		"E":
			offset = Vector2(rect_size + spacing, 0)
		"W":
			offset = Vector2(-(rect_size + spacing), 0)
	var target_pos = clone_rect.position + offset
	var tween = _create_tween()
	tween.tween_property(clone_rect, "position", target_pos, animation_duration)
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.tween_callback(Callable(clone_rect, "queue_free"))


func move_column_vertical(col: int, move_up: bool):
	# Create a temporary list with all columns starting from column 0, alternating directions
	
	
	var temp_list: Array = []
	for c in range(grid_width):
		# Alternate reading direction: even columns read top-to-bottom, odd columns read bottom-to-top
		if c % 2 == 0:
			# Even columns (0, 2, 4...) read from top to bottom
			for row in range(grid_height):
				temp_list.append(grid_rectangles[row][c])
		else:
			# Odd columns (1, 3, 5...) read from bottom to top
			for row in range(grid_height - 1, -1, -1):
				temp_list.append(grid_rectangles[row][c])
	
	# Modify the list based on direction
	if move_up:
		clone_and_animate(grid_rectangles[0][0], "N")

		
		#place upper left rect just below lower right 
		grid_rectangles[0][0].position = grid_rectangles[grid_height - 1][grid_width - 1].position 
		grid_rectangles[0][0].position += Vector2(0, rect_size + spacing)

		# Clone the upper-left rectangle and animate it moving up
		
		# Move the 0th element to the very end of the list
		var first_element = temp_list.pop_front()
		temp_list.append(first_element)
		
	else:
		clone_and_animate(grid_rectangles[grid_height - 1][grid_width - 1], "S")
		# Move the last element to the very beginning of the list
		grid_rectangles[grid_height - 1][grid_width - 1].position = grid_rectangles[0][0].position 
		grid_rectangles[grid_height - 1][grid_width - 1].position -= Vector2(0, rect_size + spacing)
		

		var last_element = temp_list.pop_back()
		temp_list.push_front(last_element)
	
	# Repopulate the grid based on the elements in the list
	var list_index = 0
	for c in range(grid_width):
		# Alternate filling direction: even columns fill top-to-bottom, odd columns fill bottom-to-top
		if c % 2 == 0:
			# Even columns (0, 2, 4...) fill from top to bottom
			for row in range(grid_height):
				var rect = temp_list[list_index]
				grid_rectangles[row][c] = rect
				
				# Animate to new position
				var new_x = grid_start_x + (c * (rect_size + spacing))
				var new_y = grid_start_y + (row * (rect_size + spacing))
				var tween = _create_tween()
				tween.tween_property(rect, "position", Vector2(new_x, new_y), animation_duration)
				tween.set_ease(Tween.EASE_IN_OUT)
				
				list_index += 1
		else:
			# Odd columns (1, 3, 5...) fill from bottom to top
			for row in range(grid_height - 1, -1, -1):
				var rect = temp_list[list_index]
				grid_rectangles[row][c] = rect
				
				# Animate to new position
				var new_x = grid_start_x + (c * (rect_size + spacing))
				var new_y = grid_start_y + (row * (rect_size + spacing))
				var tween = _create_tween()
				tween.tween_property(rect, "position", Vector2(new_x, new_y), animation_duration)
				tween.set_ease(Tween.EASE_IN_OUT)
				
				list_index += 1

func move_row_left(row: int):
	move_row_horizontal(row, true)

func move_row_right(row: int):
	move_row_horizontal(row, false)

func move_row_horizontal(row: int, move_left: bool):
	# Create a temporary list with all rows starting from row 0, alternating directions
	var temp_list: Array = []
	for r in range(grid_height):
		# Alternate reading direction: even rows read left-to-right, odd rows read right-to-left
		if r % 2 == 0:
			# Even rows (0, 2, 4...) read from left to right
			for col in range(grid_width):
				temp_list.append(grid_rectangles[r][col])
		else:
			# Odd rows (1, 3, 5...) read from right to left
			for col in range(grid_width - 1, -1, -1):
				temp_list.append(grid_rectangles[r][col])
	
	# Modify the list based on direction
	if move_left:
		clone_and_animate(grid_rectangles[0][0], "W")

		grid_rectangles[0][0].position = grid_rectangles[grid_height - 1][grid_width - 1].position 
		grid_rectangles[0][0].position += Vector2( rect_size + spacing, 0 )
		
		# Move the 0th element to the very end of the list
		var first_element = temp_list.pop_front()
		temp_list.append(first_element)
	else:
		clone_and_animate(grid_rectangles[grid_height - 1][grid_width - 1], "E")
		 #place upper left rect just below lower right
		grid_rectangles[grid_height - 1][grid_width - 1].position = grid_rectangles[0][0].position 
		grid_rectangles[grid_height - 1][grid_width - 1].position -= Vector2( rect_size + spacing, 0 )
		# Move the last element to the very beginning of the list
		var last_element = temp_list.pop_back()
		temp_list.push_front(last_element)
	
	# Repopulate the grid based on the elements in the list
	var list_index = 0
	for r in range(grid_height):
		# Alternate filling direction: even rows fill left-to-right, odd rows fill right-to-left
		if r % 2 == 0:
			# Even rows (0, 2, 4...) fill from left to right
			for col in range(grid_width):
				var rect = temp_list[list_index]
				grid_rectangles[r][col] = rect
				
				# Animate to new position
				var new_x = grid_start_x + (col * (rect_size + spacing))
				var new_y = grid_start_y + (r * (rect_size + spacing))
				var tween = _create_tween()
				tween.tween_property(rect, "position", Vector2(new_x, new_y), animation_duration)
				tween.set_ease(Tween.EASE_IN_OUT)
				
				list_index += 1
		else:
			# Odd rows (1, 3, 5...) fill from right to left
			for col in range(grid_width - 1, -1, -1):
				var rect = temp_list[list_index]
				grid_rectangles[r][col] = rect
				
				# Animate to new position
				var new_x = grid_start_x + (col * (rect_size + spacing))
				var new_y = grid_start_y + (r * (rect_size + spacing))
				var tween = _create_tween()
				tween.tween_property(rect, "position", Vector2(new_x, new_y), animation_duration)
				tween.set_ease(Tween.EASE_IN_OUT)
				
				list_index += 1
