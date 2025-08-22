extends TileMapLayer

const GRASS_ATLAS_COORDS:Vector2i = Vector2(0,0)
const STONE_ATLAS_COORDS:Vector2i = Vector2(1,0)

const HALF_MAP_SIZE:int = 100

@export var seed = 12345
@export var threshold:float = 0
@export var noise1:FastNoiseLite
@export var noise2:FastNoiseLite

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	generate()

func generate():
	seed = randi()
	noise1.seed = seed
	
	clear() #clear tiles
	#grid from (-10,-10) to (10,10)
	for x in range(-HALF_MAP_SIZE,HALF_MAP_SIZE+1,1):
		for y in range(-HALF_MAP_SIZE,HALF_MAP_SIZE+1,1):
			var noise1_value = noise1.get_noise_2d(x,y)
			var noise2_value = noise2.get_noise_2d(x,y)
			#var noise_value = 0.8 * noise1_value + 0.2 * noise2_value
			var noise_value = noise1_value
			if noise_value > threshold:
				set_cell(Vector2i(x,y),0,GRASS_ATLAS_COORDS)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_key_pressed(KEY_R):
		generate()
