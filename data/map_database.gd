# map_database.gd
extends SQLite

var cityTable: String   = "ground"
var insideTable: String = "first_floor"
var caveTable: String   = "catacombs"

signal tile_saved(table: String, pos: Vector2i, new_data: Dictionary)

func _ready() -> void:
	add_to_group("mapDatabases")
	Globals.map_db = self
	#_test_write()  #Test write test line

# READ — exact pattern from your example, with added error check
func getCityMap() -> Array:
	var sql := "SELECT x, y, type_int, sprite_int, texture_int, north_wall, west_wall, second_floor FROM ground"
	var query: SQLiteQuery = database.create_query(sql, [])
	var resultSet = query.execute()
	if resultSet.error != "":
		push_error("getCityMap failed: " + resultSet.error)
		return []
	return resultSet.result

func getInsideCityMap() -> Array:
	var sql := "SELECT x, y, type_int, sprite_int, texture_int, north_wall, west_wall, second_floor FROM first_floor_generated"
	#var sql := "SELECT x, y, type_int, sprite_int, texture_int, north_wall, west_wall, second_floor FROM first_floor"
	var query: SQLiteQuery = database.create_query(sql, [])
	var resultSet = query.execute()
	if resultSet.error != "":
		push_error("getInsideCityMap failed: " + resultSet.error)
		return []
	return resultSet.result

func getCaveMap() -> Array:
	var sql := "SELECT x, y, type_int, sprite_int, texture_int, north_wall, west_wall, second_floor FROM catacombs"
	var query: SQLiteQuery = database.create_query(sql, [])
	var resultSet = query.execute()
	if resultSet.error != "":
		push_error("getCaveMap failed: " + resultSet.error)
		return []
	return resultSet.result

func get_tile_from_ground(x: int, y: int) -> Dictionary:
	var sql := "SELECT * FROM ground WHERE x = ? AND y = ?"
	var params := [x, y]
	var query: SQLiteQuery = database.create_query(sql, params)
	var resultSet = query.execute()
	if resultSet.error != "":
		push_error("get_tile_from_ground failed: " + resultSet.error)
		return {}
	if resultSet.result.is_empty():
		return {}
	return resultSet.result[0]

# WRITE — parameterized, with correct error check (resultSet.error)
func save_tile_to_ground(x: int, y: int, data: Dictionary) -> bool:
	var existing := get_tile_from_ground(x, y)
	if existing.is_empty():
		push_error("No existing tile at %d,%d" % [x, y])
		return false
	
	# Merge changes into existing (partial update support)
	for key in data.keys():
		if key in existing and key != "x" and key != "y":  # Skip x/y to avoid confusion
			existing[key] = data[key]
	
	var sql := """
		UPDATE ground SET
			type_int = ?,
			sprite_int = ?,
			texture_int = ?,
			north_wall = ?,
			west_wall = ?,
			second_floor = ?
		WHERE x = ? AND y = ?
	"""
	
	var params := [
		existing.type_int,
		existing.sprite_int,
		existing.texture_int,
		1 if existing.north_wall else 0,
		1 if existing.west_wall else 0,
		1 if existing.second_floor else 0,
		x,
		y
	]
	
	print("Params:")
	print(params)
	
	var query: SQLiteQuery = database.create_query(sql, params)
	var resultSet = query.execute()
	
	print("Error")
	print(resultSet.error)
	
	if resultSet.error != "":
		push_error("save_tile_to_ground failed at %d,%d → %s" % [x, y, resultSet.error])
		return false
	
	emit_signal("tile_saved", "ground", Vector2i(x, y), existing)  # Emit full data
	print("save_tile_to_ground success + signal emitted")
	return true

func get_tile(table_name: String, x: int, y: int) -> Dictionary:
	var sql := "SELECT * FROM " + table_name + " WHERE x = ? AND y = ?"
	var params := [x, y]
	var query: SQLiteQuery = database.create_query(sql, params)
	var resultSet = query.execute()
	if resultSet.error != "":
		push_error("get_tile failed for " + table_name + ": " + resultSet.error)
		return {}
	if resultSet.result.is_empty():
		return {}
	return resultSet.result[0]

# Generic version for other tables
func save_tile(table_name: String, x: int, y: int, data: Dictionary) -> bool:
	print ("Save tile called")
	var existing := get_tile(table_name, x, y)
	if existing.is_empty():
		push_error("No existing tile in " + table_name + " at %d,%d" % [x, y])
		return false
	
	# Merge changes into existing (partial update support)
	for key in data.keys():
		if key in existing and key != "x" and key != "y":
			existing[key] = data[key]
	
	var sql := """
		UPDATE %s SET
			type_int = ?,
			sprite_int = ?,
			texture_int = ?,
			north_wall = ?,
			west_wall = ?,
			second_floor = ?
		WHERE x = ? AND y = ?
	""" % table_name
	
	print("Sql fire:"+sql)
	
	var params := [
		existing.type_int,
		existing.sprite_int,
		existing.texture_int,
		1 if existing.north_wall else 0,
		1 if existing.west_wall else 0,
		1 if existing.second_floor else 0,
		x,
		y
	]
	
	var query: SQLiteQuery = database.create_query(sql, params)
	var resultSet = query.execute()
	
	if resultSet.error != "":
		push_error("save_tile(%s) failed at %d,%d → %s" % [table_name, x, y, resultSet.error])
		return false
	
	emit_signal("tile_saved", table_name, Vector2i(x, y), existing)
	return true
	
func _test_write() -> void:
	var test_sql := "UPDATE ground SET texture_int = 999 WHERE x = 10 AND y = 10"
	var query: SQLiteQuery = database.create_query(test_sql, [])
	var result = query.execute()
	print("=== DEBUG WRITE TEST ===")
	#print("result keys: ", result.keys())
	print("full result: ", result)
	print("error field: ", result.error if "error" in result else "NO ERROR FIELD")
	print("error_message field: ", result.error_message if "error_message" in result else "NO ERROR_MESSAGE FIELD")
	print("=========================")
