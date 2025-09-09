extends Node2D

@export var speed: float = 100.0  # Pixels per second
@export var distance: float = 200.0  # How far to move from center

var start_position: Vector2
var direction: int = 1
var number_label: Label
var rect_number: int = 0

func _ready():
	# Store the initial position
	start_position = position
	
	# Get reference to the number label using unique name
	number_label = find_child("boxNumber")
	update_number_display()
	
func get_number():
	return rect_number

func set_number(new_number: int):
	rect_number = new_number
	update_number_display()

func update_number_display():
	if number_label:
		number_label.text = str(rect_number)

func x_physics_process(delta):
	# Calculate the target position based on current direction
	var target_x = start_position.x + (direction * distance)
	
	# Move towards the target
	var current_x = position.x
	var movement = speed * delta * direction
	
	# Check if we've reached the boundary
	if direction > 0 and current_x >= target_x:
		# Reached right boundary, change direction
		direction = -1
		position.x = target_x
	elif direction < 0 and current_x <= target_x:
		# Reached left boundary, change direction
		direction = 1
		position.x = target_x
	else:
		# Move towards target
		position.x += movement
	
	# Keep the y position constant
	position.y = start_position.y
