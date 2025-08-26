extends Camera2D

@export var enable_camera_control = false
@export var camera_speed:float = 100

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if not enable_camera_control: return
	var speed = camera_speed * delta / zoom.x #zoom.x and zoom.y are the same number
	if Input.is_action_pressed("ui_right"):
		position.x += speed
	elif Input.is_action_pressed("ui_left"):
		position.x -= speed
	if Input.is_action_pressed("ui_up"):
		position.y -= speed
	elif Input.is_action_pressed("ui_down"):
		position.y += speed
