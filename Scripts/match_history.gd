extends Node

# Đường dẫn database và file JSON cũ
const DATABASE_PATH = "user://match_history.db"
const HISTORY_PATH = "user://match_history.json"

# Phiên bản cấu trúc database
const DATABASE_VERSION = 1

var db: SQLite = null
var storage_ready := false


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
    black_errors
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
    :black_errors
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
        black_errors INTEGER NOT NULL DEFAULT 0
    );
	"""

	if not db.query(create_table_sql):
		push_error("Không thể tạo bảng matches: " + db.error_message)
		db.close_db()
		db = null
		return

	# Chuyển dữ liệu JSON cũ sang SQLite
	if not migrate_legacy_history():
		push_error("Chuyển dữ liệu lịch sử cũ thất bại!")
		return

	storage_ready = true
	
	print("✅ Hệ thống lịch sử SQLite đã sẵn sàng!")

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

	if winner not in ["WHITE", "BLACK"]:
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
		"black_errors": int(match_data.get("black_errors", 0))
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
		push_error("Database chưa sẵn sàng để lưu trận đấu!")
		return false

	# Không truyền ID cũ.
	# SQLite sẽ tự động tạo ID mới.
	if insert_match_record(match_data, false):
		print(
			"✅ Đã lưu trận đấu. ID: ",
			db.last_insert_rowid
		)
		return true

	push_error("Không thể lưu trận đấu: " + db.error_message)
	return false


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
        black_errors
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
			"black_errors": int(row.get(&"black_errors", 0))
		}

		matches.append(match_data)

	return matches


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
# ĐÓNG DATABASE KHI THOÁT GAME
# =========================================

func _exit_tree() -> void:

	if db != null:
		db.close_db()
		db = null
		storage_ready = false
