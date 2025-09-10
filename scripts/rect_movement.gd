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

func set_size(size: Vector2):
	var color_rect = $Sprite2D/ColorRect
	color_rect.offset_right = size.x
	color_rect.offset_bottom = size.y
