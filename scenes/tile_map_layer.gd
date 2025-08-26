extends TileMapLayer

enum TileType {
	AIR,
	GRASS,
	STONE,
	WATER
}

const GRASS_ATLAS_COORDS:Vector2i = Vector2(0,0)
const STONE_ATLAS_COORDS:Vector2i = Vector2(1,0)

const HALF_MAP_SIZE:int = 100
const CHUNK_SIZE:int = 16
const PIXEL_SIZE:int = 8
const CHUNK_MARGIN:int = 2 #how many more chunks to generate beyond the viewport borders

@export var camera_zoom:float = 1

@export_group("Random")
@export var randomize_seed:bool = true
@export var seed = 12345
@export var noise1:FastNoiseLite = FastNoiseLite.new()
@export var noise2:FastNoiseLite = FastNoiseLite.new()

@export_group("Grass Threshold")
@export_range(-1,1,0.01) var grass_min_threshold:float = 0
@export_range(-1,1,0.01) var grass_max_threshold:float = 0

@export_group("Stone Threshold")
@export_range(-1,1,0.01) var stone_min_threshold:float = 0
@export_range(-1,1,0.01) var stone_max_threshold:float = 0

var rng:RandomNumberGenerator = RandomNumberGenerator.new()

## 2d array that holds all chunks. Index using chunk coordinates.
## Instead of arrays, it uses dictionaries that uses ints as the keys. 
var chunks = Dictionary()

#chunks
	#column (Dictionary)
		#row (Dictionary)
			#chunk (Chunk)
				#column (Array)
					#row (Array)
						#tile (Tile)


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	seed = randi()
	noise1.seed = seed
	noise2.seed = seed
	#for x in range(-10,10):
		#for y in range (-10,10):
			#set_cell(Vector2i(x,y),0,STONE_ATLAS_COORDS)
	analyze_noise(1000)
	#generate_map()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_key_pressed(KEY_R):
		generate_map()


func generate_map() ->void:
	
	var screen_size = get_viewport().size
	
	for x in range(
			-ceili(0.5 * screen_size.x / CHUNK_SIZE / PIXEL_SIZE / camera_zoom),
			ceili(0.5 * screen_size.x / CHUNK_SIZE / PIXEL_SIZE / camera_zoom)):
		for y in range(
				-ceili(0.5 * screen_size.y / CHUNK_SIZE / PIXEL_SIZE / camera_zoom),
				ceili(0.5 * screen_size.y / CHUNK_SIZE / PIXEL_SIZE / camera_zoom)):
			var chunk_pos = Vector2i(x,y)
			generate_chunk(chunk_pos)
			load_chunk(chunk_pos)

func sample_noise(pos:Vector2i)->float:
	var noise1_value:float = noise1.get_noise_2d(pos.x, pos.y)
	noise1_value = (noise1_value + 1) * 2 - 1 # remap to 0,0
	var noise2_value:float = noise2.get_noise_2d(pos.x, pos.y)
	var noise_value = noise1_value
	return noise_value

#chunks are groups of 16x16 tiles
class Chunk:
	var tiles #2d array of tiles
	var chunk_pos:Vector2i
	func _init(chunk_pos:Vector2i):
		self.chunk_pos = chunk_pos
				


## @param chunk_pos Vector2i
func generate_chunk(chunk_pos:Vector2i) -> Chunk:
	var chunk = Chunk.new(chunk_pos)
	chunk.tiles = []
	for x in range(CHUNK_SIZE):
		var row = []
		chunk.tiles.append(row)
		for y in range(CHUNK_SIZE):
			var abs_coord:Vector2i = chunk_pos * CHUNK_SIZE + Vector2i(x,y)
			row.append(Tile.new(generate_tile(abs_coord),abs_coord))
	
	return chunk
	

## Gets the chunk at given chunk coordinates. Returns null if it doesn't exist
func get_chunk(chunk_pos:Vector2i)->Chunk:
	var chunk_row = chunks.get(chunk_pos.x)
	if chunk_row == null:
		return null
	var chunk = chunk_row.get(chunk_pos.y)
	if chunk == null:
		return null
	else:
		return chunk
	

# Places the chunk at the given chunk_pos into the tilemap
func load_chunk(chunk_pos:Vector2i)->void:
	var chunk_row = chunks.get(chunk_pos.x)
	if chunk_row == null:
		chunk_row = Dictionary()
		chunks[chunk_pos.x] = chunk_row
	var chunk = chunk_row.get(chunk_pos.y)
	if chunk == null:
		chunk = generate_chunk(chunk_pos)
		chunk_row[chunk_pos.y] = chunk
	
	for x in range(CHUNK_SIZE):
		for y in range(CHUNK_SIZE):
			var tile:Tile = chunk.tiles[x][y]
			var tile_pos = chunk.chunk_pos * CHUNK_SIZE + Vector2i(x,y)
			set_tile(tile, tile_pos)


class Tile: #metadata for an individual tile
	var type :TileType
	var tile_pos:Vector2i
	func _init(type:TileType, tile_pos):
		self.type = type
		self.tile_pos = tile_pos


## Use the generation algorithm to get the tile type at a specific tile coordinate
func generate_tile(tile_pos:Vector2i) -> TileType:
	var noise_value:float = sample_noise(tile_pos)
	if grass_min_threshold <= noise_value and noise_value <= grass_max_threshold:
		return TileType.GRASS
	elif stone_min_threshold <= noise_value and noise_value <= stone_max_threshold:
		return TileType.STONE
	else:
		return TileType.AIR


func set_tile(tile:Tile, tile_pos:Vector2i):
	if tile.type == TileType.AIR:
		erase_cell(tile_pos)
	elif tile.type == TileType.GRASS:
		set_cell(tile_pos,0,GRASS_ATLAS_COORDS)
	elif tile.type == TileType.STONE:
		set_cell(tile_pos,0,STONE_ATLAS_COORDS)
		
		
func analyze_noise(range:int, offset:Vector2i = Vector2i.ZERO)->void:
	const INTERVAL = 0.1
	const MAX_BAR_LENGTH:float = 50
	
	var aggregate:Array[float] = []
	for x in range(range):
		for y in range(range):
			aggregate.append(sample_noise(Vector2i(x,y)))
			
	var chart:Array[int] = []
	for i in range(2/INTERVAL+1):
		chart.append(0)
	for value:float in aggregate:
		var index:int = floori((value + 1) / INTERVAL)
		chart[index]+=1
		
	var chart_max:float = chart.max()
	for i in range(chart.size()):
		#print(chart[i])
		var barlength:int = roundi(float(chart[i]) / chart_max * MAX_BAR_LENGTH)
		var barname:float = -1 + i * INTERVAL
		print("%f: %s" % [barname, "#".repeat(barlength)])
		#print("%f: %d" % [barname, barlength])
	
