extends Node

# Đường dẫn database và file JSON cũ
const DATABASE_PATH = "user://match_history.db"
const HISTORY_PATH = "user://match_history.json"

# Phiên bản cấu trúc database
const DATABASE_VERSION = 1

var db: SQLite = null
var storage_ready := false
var last_saved_match_id: int = -1

# SQL thêm một trận đấu.
# match_id = NULL: SQLite tự động cấp ID mới.
const INSERT_MATCH_SQL = """
INSERT INTO matches (
    match_id,
    date,
    mode,
    difficulty,
    white_player,
    black_player,
    winner,
    white_errors,
    black_errors,
    white_score,
    black_score
)
VALUES (
    :match_id,
    :date,
    :mode,
    :difficulty,
    :white_player,
    :black_player,
    :winner,
    :white_errors,
    :black_errors,
    :white_score,
    :black_score
);
"""


func _ready() -> void:
	initialize_database()


# =========================================
# KHỞI TẠO DATABASE
# =========================================

func initialize_database() -> void:
	db = SQLite.new()
	db.path = DATABASE_PATH

	if not db.open_db():
		push_error("Không thể mở SQLite: " + db.error_message)
		db = null
		return

	print("Đã kết nối database lịch sử đấu!")

	# Tạo bảng nếu chưa tồn tại
	var create_table_sql = """
    CREATE TABLE IF NOT EXISTS matches (
        match_id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT NOT NULL,
        mode TEXT NOT NULL,
        difficulty TEXT,
        white_player TEXT NOT NULL,
        black_player TEXT NOT NULL,
        winner TEXT NOT NULL,
        white_errors INTEGER NOT NULL DEFAULT 0,
        black_errors INTEGER NOT NULL DEFAULT 0,
		white_score INTEGER NOT NULL DEFAULT -1,
		black_score INTEGER NOT NULL DEFAULT -1
    );
	"""

	if not db.query(create_table_sql):
		push_error("Không thể tạo bảng matches: " + db.error_message)
		db.close_db()
		db = null
		return
		
	if not ensure_match_score_columns():
		db.close_db()
		db = null
		return
# Bật hỗ trợ khóa ngoại
	if not db.query("PRAGMA foreign_keys = ON;"):
		push_error("Không thể bật khóa ngoại: " + db.error_message)
		db.close_db()
		db = null
		return

	# Tạo bảng lưu sự kiện quân cờ
	var create_piece_events_sql = """
	CREATE TABLE IF NOT EXISTS match_piece_events (
	    event_id INTEGER PRIMARY KEY AUTOINCREMENT,
	    match_id INTEGER NOT NULL,
	    event_type TEXT NOT NULL,
	    actor_side TEXT NOT NULL,
	    removed_piece_type TEXT,
	    reserve_piece_type TEXT,

	    FOREIGN KEY (match_id)
	        REFERENCES matches(match_id)
	        ON DELETE CASCADE
	);
	"""

	if not db.query(create_piece_events_sql):
		push_error("Không thể tạo bảng match_piece_events: " + db.error_message)
		db.close_db()
		db = null
		return

	print("Đã tạo bảng match_piece_events!")
	
	# =========================================
	# TẠO BẢNG XẾP HẠNG TOP 5
	# =========================================

	var create_leaderboard_sql = """
	CREATE TABLE IF NOT EXISTS leaderboard (
	    leaderboard_id INTEGER PRIMARY KEY AUTOINCREMENT,
	    player_name TEXT NOT NULL,
	    score INTEGER NOT NULL,
	    achieved_at TEXT NOT NULL
	);
	"""

	if not db.query(create_leaderboard_sql):
		push_error(
	        "Không thể tạo bảng leaderboard: "
			+ db.error_message
		)
		db.close_db()
		db = null
		return

	print("Đã tạo bảng leaderboard!")
	
	# Chuyển dữ liệu JSON cũ sang SQLite
	if not migrate_legacy_history():
		push_error("Chuyển dữ liệu lịch sử cũ thất bại!")
		return

	storage_ready = true
	
	print("✅ Hệ thống lịch sử SQLite đã sẵn sàng!")

	print("========== KIỂM TRA TOP 5 ==========")

	print("Danh sách hiện tại: ", load_top5())

	print(
		"Kiểm tra điểm 100: ",
		is_top5_eligible(100)
	)

	print("===================================")

# =========================================
# CHUYỂN DỮ LIỆU JSON SANG SQLITE
# =========================================

func migrate_legacy_history() -> bool:

	# Kiểm tra phiên bản database
	if not db.query("PRAGMA user_version;"):
		push_error("Không đọc được phiên bản database!")
		return false

	var version_rows: Array = db.query_result
	var current_version := 0

	if not version_rows.is_empty():
		current_version = int(
			version_rows[0].get(&"user_version", 0)
		)

	# Đã chuyển đổi rồi thì không làm lại
	if current_version == DATABASE_VERSION:
		print("Database đã được chuyển đổi trước đó.")
		return true

	if current_version > DATABASE_VERSION:
		push_error("Database có phiên bản mới hơn code hiện tại!")
		return false

	# Đọc file JSON cũ
	var legacy_matches: Array = []

	if FileAccess.file_exists(HISTORY_PATH):

		var file = FileAccess.open(HISTORY_PATH, FileAccess.READ)

		if file == null:
			push_error("Không thể mở file JSON lịch sử!")
			return false

		var content = file.get_as_text()
		file.close()

		if not content.strip_edges().is_empty():

			var json_data: Variant = JSON.parse_string(content)

			if not json_data is Dictionary:
				push_error("File JSON lịch sử không hợp lệ!")
				return false

			var matches_data: Variant = json_data.get("matches", [])

			if not matches_data is Array:
				push_error("Danh sách trận đấu JSON không hợp lệ!")
				return false

			legacy_matches = matches_data

	# Bắt đầu giao dịch để tránh nhập dữ liệu dở dang
	if not db.query("BEGIN IMMEDIATE TRANSACTION;"):
		push_error("Không thể bắt đầu transaction: " + db.error_message)
		return false

	# Chuyển từng trận đấu
	for item in legacy_matches:

		if not item is Dictionary:
			return rollback_migration("Bản ghi JSON không hợp lệ!")

		var match_data: Dictionary = item

		if not insert_match_record(match_data, true):
			var error_text = db.error_message
			return rollback_migration(
				"Không thể chuyển một trận đấu: " + error_text
			)

	# Đánh dấu đã chuyển đổi
	if not db.query(
		"PRAGMA user_version = %d;" % DATABASE_VERSION
	):
		var error_text = db.error_message
		return rollback_migration(
			"Không thể cập nhật phiên bản database: " + error_text
		)

	# Xác nhận transaction
	if not db.query("COMMIT;"):
		var error_text = db.error_message
		return rollback_migration(
			"Không thể hoàn tất chuyển đổi: " + error_text
		)

	print(
        "✅ Đã chuyển %d trận đấu từ JSON sang SQLite!"
		% legacy_matches.size()
	)

	return true


# Hoàn tác nếu quá trình chuyển đổi gặp lỗi
func rollback_migration(message: String) -> bool:
	db.query("ROLLBACK;")
	push_error(message)
	return false


# =========================================
# THÊM MỘT TRẬN ĐẤU VÀO DATABASE
# =========================================

func insert_match_record(
	match_data: Dictionary,
	preserve_id: bool
) -> bool:

	# Chỉ giữ ID cũ khi nhập dữ liệu JSON
	var match_id_value: Variant = null

	if preserve_id:
		var old_id = int(match_data.get("match_id", 0))

		if old_id > 0:
			match_id_value = old_id

	var winner = str(match_data.get("winner", ""))

	if winner not in ["WHITE", "BLACK", "DRAW"]:
		push_error("Bên chiến thắng không hợp lệ!")
		return false

	# Các tham số được bind riêng, tránh ghép dữ liệu trực tiếp vào SQL
	var bindings: Dictionary = {
		"match_id": match_id_value,
		"date": str(match_data.get("date", "")),
		"mode": str(match_data.get("mode", "PvP")),
		"difficulty": match_data.get("difficulty", null),
		"white_player": str(
			match_data.get("white_player", "Người chơi 1")
		),
		"black_player": str(
			match_data.get("black_player", "Người chơi 2")
		),
		"winner": winner,
		"white_errors": int(match_data.get("white_errors", 0)),
		"black_errors": int(match_data.get("black_errors", 0)),
		"white_score": int(match_data.get("white_score", -1)),
		"black_score": int(match_data.get("black_score", -1))
	}

	return db.query_with_named_bindings(
		INSERT_MATCH_SQL,
		bindings
	)


# =========================================
# LƯU LỊCH SỬ TRẬN ĐẤU
# =========================================

func save_match(match_data: Dictionary) -> bool:

	if not storage_ready or db == null:
		push_error("Database chưa sẵn sàng!")
		return false

	last_saved_match_id = -1

	if not insert_match_record(match_data, false):
		push_error("Không thể lưu trận đấu: " + db.error_message)
		return false

	# Lấy ID bằng câu lệnh SQL
	if not db.query(
        "SELECT last_insert_rowid() AS match_id;"
	):
		push_error("Không thể truy vấn ID trận đấu!")
		return true

	var result = db.query_result

	if result.is_empty():
		push_error("Không tìm thấy ID trận đấu vừa lưu!")
		return true

	last_saved_match_id = int(
		result[0].get(&"match_id", -1)
	)

	if last_saved_match_id <= 0:
		push_error(
            "ID trận đấu không hợp lệ: "
			+ str(last_saved_match_id)
		)
		return true

	print(
		"✅ Đã lưu trận đấu. ID: ",
		last_saved_match_id
	)

	return true

# =========================================
# ĐỌC CHI TIẾT SỰ KIỆN QUÂN CỜ
# =========================================

func load_piece_events(match_id: int) -> Array:

	if not storage_ready or db == null:
		push_error("Database chưa sẵn sàng!")
		return []

	var sql = """
    SELECT
        event_id,
        match_id,
        event_type,
        actor_side,
        removed_piece_type,
        reserve_piece_type
    FROM match_piece_events
    WHERE match_id = :match_id
    ORDER BY event_id ASC;
	"""

	var bindings = {
		"match_id": match_id
	}

	if not db.query_with_named_bindings(sql, bindings):
		push_error(
            "Không thể đọc sự kiện quân cờ: "
			+ db.error_message
		)
		return []

	return db.query_result.duplicate(true)


# =========================================
# ĐỌC DANH SÁCH LỊCH SỬ TRẬN ĐẤU
# =========================================

func load_match_history() -> Array:

	if not storage_ready or db == null:
		return []

	var sql = """
    SELECT
        match_id,
        date,
        mode,
        difficulty,
        white_player,
        black_player,
        winner,
        white_errors,
        black_errors,
		white_score,
		black_score
    FROM matches
    ORDER BY match_id ASC;
	"""

	if not db.query(sql):
		push_error("Không thể đọc lịch sử: " + db.error_message)
		return []

	var rows: Array = db.query_result
	var matches: Array = []

	for row in rows:

		# Chuẩn hóa kết quả thành Dictionary
		# Giữ nguyên tên trường mà giao diện đang sử dụng.
		var match_data: Dictionary = {
			"match_id": int(row.get(&"match_id", 0)),
			"date": str(row.get(&"date", "")),
			"mode": str(row.get(&"mode", "")),
			"difficulty": row.get(&"difficulty", null),
			"white_player": str(row.get(&"white_player", "")),
			"black_player": str(row.get(&"black_player", "")),
			"winner": str(row.get(&"winner", "")),
			"white_errors": int(row.get(&"white_errors", 0)),
			"black_errors": int(row.get(&"black_errors", 0)),
			"white_score": int(row.get(&"white_score", -1)),
			"black_score": int(row.get(&"black_score", -1))
		}

		matches.append(match_data)

	return matches

func load_top5() -> Array:

	if not storage_ready or db == null:
		push_error("Database chưa sẵn sàng!")
		return []

	var sql = """
	SELECT
		leaderboard_id,
		player_name,
		score,
		achieved_at
	FROM leaderboard
	ORDER BY
		score DESC,
		achieved_at ASC,
		leaderboard_id ASC
	LIMIT 5;
	"""

	if not db.query(sql):
		push_error(
			"Không thể tải Top 5: " + db.error_message
		)
		return []

	var entries: Array = []

	for row in db.query_result:
		entries.append({
			"leaderboard_id": int(row.get(&"leaderboard_id", 0)),
			"player_name": str(row.get(&"player_name", "")),
			"score": int(row.get(&"score", 0)),
			"achieved_at": str(row.get(&"achieved_at", ""))
		})

	return entries

func is_top5_eligible(score: int) -> bool:

	if not storage_ready or db == null:
		return false

	if score < 0:
		return false

	var top5 = load_top5()

	# Chưa đủ 5 thành tích
	if top5.size() < 5:
		return true

	# So sánh với thành tích đứng thứ 5
	var lowest_score = int(top5[4]["score"])

	return score > lowest_score

# Ghi lại toàn bộ danh sách trận đấu

# =========================================
# GHI / XÓA LỊCH SỬ TRONG SQLITE
# =========================================

# Xóa một trận đấu theo match_id
func delete_match(match_id: int) -> bool:

	if not storage_ready or db == null:
		push_error("Database chưa sẵn sàng để xóa!")
		return false

	# Kiểm tra trận đấu có tồn tại không
	var check_sql = """
	SELECT match_id
	FROM matches
	WHERE match_id = :match_id;
	"""

	var bindings = {
		"match_id": match_id
	}

	if not db.query_with_named_bindings(check_sql, bindings):
		push_error("Không thể kiểm tra trận đấu: " + db.error_message)
		return false

	if db.query_result.is_empty():
		push_warning("Không tìm thấy trận đấu ID: %d" % match_id)
		return false

	# Xóa trực tiếp trong SQLite
	var delete_sql = """
	DELETE FROM matches
	WHERE match_id = :match_id;
	"""

	if not db.query_with_named_bindings(delete_sql, bindings):
		push_error("Không thể xóa trận đấu: " + db.error_message)
		return false

	print("Đã xóa trận đấu ID: ", match_id)
	return true


# Xóa toàn bộ lịch sử
func clear_history() -> bool:

	if not storage_ready or db == null:
		push_error("Database chưa sẵn sàng để xóa!")
		return false

	if not db.query("DELETE FROM matches;"):
		push_error("Không thể xóa toàn bộ lịch sử: " + db.error_message)
		return false

	print("Đã xóa toàn bộ lịch sử đấu trong SQLite!")
	return true

# =========================================
# LƯU SỰ KIỆN QUÂN CỜ
# =========================================

func insert_piece_event_record(
	match_id: int,
	event_data: Dictionary
) -> bool:

	if not storage_ready or db == null:
		push_error("Database chưa sẵn sàng!")
		return false

	if match_id <= 0:
		push_error("Match ID không hợp lệ!")
		return false

	var event_type = str(event_data.get("event_type", ""))
	var actor_side = str(event_data.get("actor_side", ""))

	if event_type not in ["CAPTURE", "RESERVE_SWAP"]:
		push_error("Loại sự kiện không hợp lệ!")
		return false

	if actor_side not in ["WHITE", "BLACK"]:
		push_error("Bên thực hiện không hợp lệ!")
		return false

	var removed_piece = event_data.get(
		"removed_piece_type",
		null
	)

	var reserve_piece = event_data.get(
		"reserve_piece_type",
		null
	)

	if removed_piece == null or str(removed_piece).is_empty():
		push_error("Thiếu thông tin quân cờ bị loại!")
		return false

	if event_type == "RESERVE_SWAP":
		if reserve_piece == null or str(reserve_piece).is_empty():
			push_error("Thiếu thông tin quân dự bị!")
			return false

	var sql = """
    INSERT INTO match_piece_events (
        match_id,
        event_type,
        actor_side,
        removed_piece_type,
        reserve_piece_type
    )
    VALUES (
        :match_id,
        :event_type,
        :actor_side,
        :removed_piece_type,
        :reserve_piece_type
    );
	"""

	var bindings = {
		"match_id": match_id,
		"event_type": event_type,
		"actor_side": actor_side,
		"removed_piece_type": removed_piece,
		"reserve_piece_type": reserve_piece
	}

	if not db.query_with_named_bindings(sql, bindings):
		push_error(
            "Không thể lưu sự kiện quân cờ: "
			+ db.error_message
		)
		return false

	return true

func save_top5_entry(
	player_name: String,
	score: int
) -> bool:

	if not storage_ready or db == null:
		push_error("Database chưa sẵn sàng!")
		return false

	var clean_name = player_name.strip_edges()

	if clean_name.is_empty():
		push_error("Tên người chơi không được để trống!")
		return false

	# Kiểm tra điều kiện lần cuối
	if not is_top5_eligible(score):
		print("Điểm số không đủ điều kiện vào Top 5!")
		return false

	# Bắt đầu transaction
	if not db.query("BEGIN IMMEDIATE TRANSACTION;"):
		push_error("Không thể bắt đầu transaction!")
		return false

	var sql = """
	INSERT INTO leaderboard (
		player_name,
		score,
		achieved_at
	)
	VALUES (
		:player_name,
		:score,
		:achieved_at
	);
	"""

	var bindings = {
		"player_name": clean_name,
		"score": score,
		"achieved_at": Time.get_datetime_string_from_system()
	}

	if not db.query_with_named_bindings(sql, bindings):
		var error_text = db.error_message
		db.query("ROLLBACK;")
		push_error("Không thể lưu thành tích: " + error_text)
		return false

	# Chỉ giữ lại 5 thành tích cao nhất
	var cleanup_sql = """
	DELETE FROM leaderboard
	WHERE leaderboard_id NOT IN (
		SELECT leaderboard_id
		FROM leaderboard
		ORDER BY
			score DESC,
			achieved_at ASC,
			leaderboard_id ASC
		LIMIT 5
	);
	"""

	if not db.query(cleanup_sql):
		var error_text = db.error_message
		db.query("ROLLBACK;")
		push_error("Không thể cập nhật Top 5: " + error_text)
		return false

	if not db.query("COMMIT;"):
		var error_text = db.error_message
		db.query("ROLLBACK;")
		push_error("Không thể hoàn tất lưu Top 5: " + error_text)
		return false

	print("Đã lưu thành tích Top 5 thành công!")
	print("Top 5 hiện tại: ", load_top5())

	return true

# =========================================
# KIỂM TRA SỰ KIỆN QUÂN CỜ
# =========================================

func debug_print_piece_events(match_id: int) -> void:

	if not storage_ready or db == null:
		push_error("Database chưa sẵn sàng!")
		return

	var sql = """
    SELECT
        event_id,
        match_id,
        event_type,
        actor_side,
        removed_piece_type,
        reserve_piece_type
    FROM match_piece_events
    WHERE match_id = :match_id
    ORDER BY event_id ASC;
	"""

	var bindings = {
		"match_id": match_id
	}

	if not db.query_with_named_bindings(sql, bindings):
		push_error("Truy vấn thất bại: " + db.error_message)
		return

	print("========== PIECE EVENTS ==========")
	print("MATCH ID: ", match_id)

	if db.query_result.is_empty():
		print("Không tìm thấy sự kiện nào!")
	else:
		for event in db.query_result:
			print(event)

	print("==================================")

func clear_top5_test_data() -> bool:

	if not storage_ready or db == null:
		return false

	var sql = """
	DELETE FROM leaderboard
	WHERE player_name LIKE 'TEST - %';
	"""

	return db.query(sql)

func ensure_match_score_columns() -> bool:

	if not db.query("PRAGMA table_info(matches);"):
		push_error("Không thể kiểm tra cấu trúc bảng matches!")
		return false

	var columns: Dictionary = {}

	for column in db.query_result:
		var column_name = str(column.get(&"name", ""))
		columns[column_name] = true

	# Bổ sung cột điểm Trắng nếu chưa tồn tại.
	if not columns.has("white_score"):

		if not db.query("""
            ALTER TABLE matches
            ADD COLUMN white_score INTEGER NOT NULL DEFAULT -1;
		"""):
			push_error("Không thể thêm cột white_score!")
			return false

	# Bổ sung cột điểm Đen nếu chưa tồn tại.
	if not columns.has("black_score"):

		if not db.query("""
            ALTER TABLE matches
            ADD COLUMN black_score INTEGER NOT NULL DEFAULT -1;
		"""):
			push_error("Không thể thêm cột black_score!")
			return false

	print("✅ Các cột điểm trận đấu đã sẵn sàng!")

	return true

# =========================================
# ĐÓNG DATABASE KHI THOÁT GAME
# =========================================

func _exit_tree() -> void:

	if db != null:
		db.close_db()
		db = null
		storage_ready = false
