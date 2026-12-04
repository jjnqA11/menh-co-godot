
extends Node

func _ready() -> void:
	var db = SQLite.new()
	db.path = "user://sqlite_probe.db"

	if not db.open_db():
		printerr(db.error_message)
		return

	print("1. Kết nối thành công")

	if not db.query("""
        CREATE TABLE IF NOT EXISTS test_match (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            player TEXT NOT NULL
        );
	"""):
		printerr("Lỗi tạo bảng: ", db.error_message)
		db.close_db()
		return

	print("2. Tạo bảng thành công")

	if not db.query("""
        INSERT INTO test_match (player)
        VALUES ('Nguoi choi 1');
	"""):
		printerr("Lỗi thêm dữ liệu: ", db.error_message)
		db.close_db()
		return

	print("3. Thêm dữ liệu thành công")

	if not db.query("SELECT * FROM test_match;"):
		printerr("Lỗi truy vấn: ", db.error_message)
		db.close_db()
		return

	print("4. Kết quả: ", db.query_result)

	db.close_db()
	print("5. Hoàn tất kiểm tra")
