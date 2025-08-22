extends Sprite2D

@export var fastNoiseLite:FastNoiseLite = FastNoiseLite.new()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	texture = ImageTexture.create_from_image(fastNoiseLite.get_image(300,300))

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
