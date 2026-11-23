extends VBoxContainer
#
#const SHEET: Texture2D = preload("res://Assets/Chess/32x32 Chess Detailed (SpriteSheet).png")
#const SPRITE_SIZE := 34
#
#var TYPES := [
	#Globals.PIECE_TYPES.KING,
	#Globals.PIECE_TYPES.QUEEN,
	#Globals.PIECE_TYPES.ROOK,
	#Globals.PIECE_TYPES.BISHOP,
	#Globals.PIECE_TYPES.PAWN,
#]
#
#var labels := {}   # labels[color][type] = Label
#var counts := {}
#
#func _ready() -> void:
	#mouse_filter = Control.MOUSE_FILTER_IGNORE
	#for color in [Globals.COLORS.BLACK, Globals.COLORS.WHITE]:
		#labels[color] = {}
		#counts[color] = {}
		#var row := HBoxContainer.new()
		#row.add_theme_constant_override("separation", 10)
		#row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		#add_child(row)
#
		#var visual := get_piece_visual(color)
		#var sprite_color: Globals.COLORS = visual["sprite_color"]
		#var visual_color: Color = visual["visual_color"]
#
		#for type in TYPES:
			#counts[color][type] = 0
			#var slot := VBoxContainer.new()
			#slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
			#row.add_child(slot)
#
			#var atlas := AtlasTexture.new()
			#atlas.atlas = SHEET
			#var pos: Vector2i = Globals.SPRITE_MAPPING[sprite_color][type]
			#atlas.region = Rect2(pos.x * SPRITE_SIZE, pos.y * SPRITE_SIZE, SPRITE_SIZE, SPRITE_SIZE)
#
			#var icon := TextureRect.new()
			#icon.texture = atlas
			#icon.modulate = visual_color
			#icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			#icon.custom_minimum_size = Vector2(SPRITE_SIZE, SPRITE_SIZE)
			#icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
			#slot.add_child(icon)
#
			#var label := Label.new()
			#label.text = "0"
			#label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			#label.mouse_filter = Control.MOUSE_FILTER_IGNORE
			#slot.add_child(label)
			#labels[color][type] = label
#
#func get_piece_visual(color: Globals.COLORS) -> Dictionary:
	#var sprite_color = color
	#var visual_color = Color.WHITE
#
	#if color == Globals.COLORS.BLACK and Globals.player_2_type == Globals.PLAYER_2_TYPE.AI:
		#match Globals.ai_difficulty:
			#Globals.AI_DIFFICULTY.EASY:
				#sprite_color = Globals.COLORS.BLACK
				#visual_color = Color.WHITE
			#Globals.AI_DIFFICULTY.MEDIUM:
				#sprite_color = Globals.COLORS.WHITE
				#visual_color = Color(0.65, 0.2, 0.9)
			#Globals.AI_DIFFICULTY.HARD:
				#sprite_color = Globals.COLORS.WHITE
				#visual_color = Color(0.588, 0.0, 0.065, 1.0)
			#Globals.AI_DIFFICULTY.INSANE:
				#sprite_color = Globals.COLORS.WHITE
				#visual_color = Color(1.0, 0.8, 0.1)
			#Globals.AI_DIFFICULTY.EXTREME:
				#sprite_color = Globals.COLORS.WHITE
				#visual_color = Color(0.45, 0.03, 0.03)
#
	#return {
		#"sprite_color": sprite_color,
		#"visual_color": visual_color
	#}
#
#func add_capture(color, type) -> void:
	#if not counts.has(color) or not counts[color].has(type):
		#return
	#counts[color][type] += 1
	#labels[color][type].text = str(counts[color][type])
