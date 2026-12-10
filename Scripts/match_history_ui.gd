
extends Control

var history_list: VBoxContainer
var count_label: Label

# Quản lý Accordion
var expanded_match_id: int = -1

var expanded_detail_clip: Control = null
var expanded_toggle_button: Button = null

var accordion_tween: Tween

var confirm_dialog: ConfirmationDialog
var notice_dialog: AcceptDialog

var pending_delete_id: int = -1
var pending_delete_all: bool = false
@onready var back_button: Button = %BackButton

const VVM_AYU_MINCHO_REGULAR = preload("uid://iyeglmdqpkge")
const CHESS_SPRITE_SHEET = preload(
    "res://Assets/Chess/32x32 Chess Detailed (SpriteSheet).png"
)

const PIECE_SPRITE_SIZE = 34
var history_theme: Theme
var dialog_dim_overlay: ColorRect

var top5_list: VBoxContainer
var top5_count_label: Label
# Quản lý Accordion Top 5
var top5_clip: Control
var top5_body_panel: PanelContainer
var top5_toggle_button: Button

var top5_tween: Tween
var top5_expanded: bool = false

func _ready():
	build_ui()
	build_dialogs()

	top5_expanded = false

	display_top5()
	display_history()

	history_theme = Theme.new()
	history_theme.default_font = VVM_AYU_MINCHO_REGULAR
	theme = history_theme
# =====================================================
# GIAO DIỆN CHÍNH
# =====================================================

func build_ui():
	# Panel chính
	var panel = PanelContainer.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel.offset_left = 70
	panel.offset_top = 40
	panel.offset_right = -70
	panel.offset_bottom = -40
	add_child(panel)

	# Margin
	var margin = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 25)
	margin.add_theme_constant_override("margin_right", 25)
	margin.add_theme_constant_override("margin_top", 22)
	margin.add_theme_constant_override("margin_bottom", 22)
	panel.add_child(margin)

	# Layout
	var layout = VBoxContainer.new()
	layout.add_theme_constant_override("separation", 18)
	margin.add_child(layout)

	# Header
	var header = HBoxContainer.new()
	header.add_theme_constant_override("separation", 12)
	layout.add_child(header)

	var title = Label.new()
	title.text = tr("HISTORY_TITLE")
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", Color("#f1f5ff"))
	header.add_child(title)

	count_label = Label.new()
	count_label.add_theme_font_size_override("font_size", 14)
	count_label.add_theme_color_override("font_color", Color("#9baac4"))
	count_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	header.add_child(count_label)

	var spacer = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(spacer)

	# Nút xóa tất cả
	var clear_button = Button.new()
	clear_button.text = tr("CLEAR_ALL")
	clear_button.custom_minimum_size = Vector2(110, 38)
	clear_button.add_theme_color_override("font_color", Color("#ffb4b4"))
	clear_button.add_theme_stylebox_override(
		"normal",
		make_style(Color("#482b36"), Color("#79404d"), 7, 1)
	)
	clear_button.add_theme_stylebox_override(
		"hover",
		make_style(Color("#663542"), Color("#a94d60"), 7, 1)
	)
	clear_button.pressed.connect(_confirm_delete_all)
	header.add_child(clear_button)

	# Nút quay lại
	back_button.text = tr("BACK_BUTTON")
	back_button.pressed.connect(_on_back_pressed)

	# =========================================
	# BẢNG XẾP HẠNG TOP 5
	# =========================================

	var top5_panel = PanelContainer.new()

	top5_panel.add_theme_stylebox_override(
		"panel",
		make_style(
			Color("#202a3b"),
			Color("#40516d"),
			10,
			1
		)
	)

	layout.add_child(top5_panel)

	var top5_margin = MarginContainer.new()
	top5_margin.add_theme_constant_override("margin_left", 14)
	top5_margin.add_theme_constant_override("margin_right", 14)
	top5_margin.add_theme_constant_override("margin_top", 10)
	top5_margin.add_theme_constant_override("margin_bottom", 10)

	top5_panel.add_child(top5_margin)

	var top5_content = VBoxContainer.new()
	top5_content.add_theme_constant_override("separation", 7)

	top5_margin.add_child(top5_content)

	# Header Top 5
	var top5_header = HBoxContainer.new()
	top5_content.add_child(top5_header)

	var top5_title = Label.new()

	top5_title.text = (
		"🏆 BẢNG XẾP HẠNG TOP 5"
		if _is_vietnamese()
		else "🏆 TOP 5 LEADERBOARD"
	)

	top5_title.add_theme_font_size_override("font_size", 19)
	top5_title.add_theme_color_override(
		"font_color",
		Color("#f1f5ff")
	)

	top5_header.add_child(top5_title)

	var top5_spacer = Control.new()
	top5_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top5_header.add_child(top5_spacer)

	top5_count_label = Label.new()
	top5_count_label.add_theme_color_override(
		"font_color",
		Color("#8fc7ff")
	)

	top5_header.add_child(top5_count_label)
	# Nút mở rộng / thu gọn Top 5
	top5_toggle_button = Button.new()

	top5_toggle_button.text = "⌄"
	top5_toggle_button.tooltip_text = (
		"Hiển thị bảng xếp hạng"
		if _is_vietnamese()
		else "Show leaderboard"
	)

	top5_toggle_button.custom_minimum_size = Vector2(42, 34)

	top5_toggle_button.add_theme_font_size_override(
		"font_size", 20
	)

	top5_toggle_button.add_theme_stylebox_override(
		"normal",
		make_style(
			Color("#303e55"),
			Color("#526783"),
			7,
			1
		)
	)

	top5_toggle_button.add_theme_stylebox_override(
		"hover",
		make_style(
			Color("#405573"),
			Color("#7292b8"),
			7,
			1
		)
	)

	top5_toggle_button.pressed.connect(_toggle_top5)

	top5_header.add_child(top5_toggle_button)
# =========================================
# VÙNG HIỂN THỊ TOP 5 CÓ THỂ THU GỌN
# =========================================

	top5_clip = Control.new()
	top5_clip.name = "Top5Clip"
	top5_clip.clip_contents = true

	top5_clip.custom_minimum_size = Vector2(0, 0)
	top5_clip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top5_clip.visible = false

	top5_content.add_child(top5_clip)

	# Panel chứa danh sách thành tích
	top5_body_panel = PanelContainer.new()

	top5_body_panel.set_anchors_and_offsets_preset(
		Control.PRESET_TOP_WIDE
	)

	top5_body_panel.offset_left = 0
	top5_body_panel.offset_top = 0
	top5_body_panel.offset_right = 0
	top5_body_panel.offset_bottom = 0

	top5_body_panel.add_theme_stylebox_override(
		"panel",
		make_style(
			Color("#192536"),
			Color("#40516d"),
			8,
			1
		)
	)

	top5_clip.add_child(top5_body_panel)

	# Margin
	var top5_body_margin = MarginContainer.new()

	top5_body_margin.add_theme_constant_override("margin_left", 8)
	top5_body_margin.add_theme_constant_override("margin_right", 8)
	top5_body_margin.add_theme_constant_override("margin_top", 8)
	top5_body_margin.add_theme_constant_override("margin_bottom", 8)

	top5_body_panel.add_child(top5_body_margin)

	# Danh sách thành tích
	top5_list = VBoxContainer.new()

	top5_list.add_theme_constant_override("separation", 5)

	top5_body_margin.add_child(top5_list)

	# Đường phân cách
	var separator = HSeparator.new()
	layout.add_child(separator)

	# Khu vực danh sách
	var scroll = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	layout.add_child(scroll)

	history_list = VBoxContainer.new()
	history_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	history_list.add_theme_constant_override("separation", 12)
	scroll.add_child(history_list)


# =====================================================
# HỘP THOẠI XÁC NHẬN
# =====================================================

func build_dialogs():
	confirm_dialog = ConfirmationDialog.new()
	confirm_dialog.title = tr("CONFIRM_DELETE")
	confirm_dialog.ok_button_text = tr("DELETE")
	confirm_dialog.cancel_button_text = tr("CANCEL")
	confirm_dialog.confirmed.connect(_on_delete_confirmed)
	add_child(confirm_dialog)

	notice_dialog = AcceptDialog.new()
	notice_dialog.title = tr("NOTICE")
	notice_dialog.ok_button_text = tr("CLOSE")
	add_child(notice_dialog)

	_setup_delete_dialog_ui()

func _confirm_delete_match(match_id: int):
	pending_delete_id = match_id
	pending_delete_all = false

	confirm_dialog.dialog_text = (
		tr("CONFIRM_DELETE_MATCH_MESSAGE") % match_id
	)

	_show_confirm_dialog(Vector2i(430, 170))


func _confirm_delete_all():
	var matches = MatchHistory.load_match_history()

	if matches.is_empty():
		show_notice(tr("NOTICE_NO_MATCH_HISTORY"))
		return

	pending_delete_all = true
	pending_delete_id = -1

	confirm_dialog.dialog_text = (
		tr("CONFIRM_DELETE_ALL_MESSAGE") % matches.size()
	)

	_show_confirm_dialog(Vector2i(450, 180))


func _on_delete_confirmed():
	dialog_dim_overlay.hide()

	var success = false

	if pending_delete_all:
		success = MatchHistory.clear_history()

		if success:
			show_notice(tr("NOTICE_DELETE_ALL_SUCCESS"))

	else:
		success = MatchHistory.delete_match(pending_delete_id)

		if success:
			show_notice(
				tr("NOTICE_DELETE_MATCH_SUCCESS") % pending_delete_id
			)

	pending_delete_all = false
	pending_delete_id = -1

	if success:
		display_history()
	else:
		show_notice(tr("NOTICE_DELETE_FAILED"))


func show_notice(message: String):
	notice_dialog.dialog_text = message
	notice_dialog.popup_centered(Vector2i(400, 140))


# =====================================================
# HIỂN THỊ LỊCH SỬ
# =====================================================

func display_history():
	# Reset Accordion khi tải lại danh sách
	if accordion_tween != null and accordion_tween.is_running():
		accordion_tween.kill()

	expanded_match_id = -1
	expanded_detail_clip = null
	expanded_toggle_button = null
	# Xóa giao diện cũ
	for child in history_list.get_children():
		history_list.remove_child(child)
		child.queue_free()

	var matches = MatchHistory.load_match_history()

	count_label.text = tr("HISTORY_COUNT") % matches.size()

	if matches.is_empty():
		var empty_panel = PanelContainer.new()
		empty_panel.custom_minimum_size = Vector2(0, 150)
		empty_panel.add_theme_stylebox_override(
			"panel",
			make_style(Color("#202a3b"), Color("#35415a"), 10, 1)
		)
		history_list.add_child(empty_panel)

		var empty_label = Label.new()
		empty_label.text = (
			tr("NO_HISTORY_TITLE")
			+ "\n\n"
			+ tr("NO_HISTORY_SUBTITLE")
		)
		empty_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		empty_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		empty_label.add_theme_font_size_override("font_size", 17)
		empty_label.add_theme_color_override("font_color", Color("#aab7ce"))
		empty_panel.add_child(empty_label)
		return

	# Trận mới nhất hiển thị trước
	for i in range(matches.size() - 1, -1, -1):
		var item = matches[i]

		if not item is Dictionary:
			continue

		create_match_card(item, i)



func create_match_card(item: Dictionary, index: int):
	var match_id = int(item.get("match_id", index + 1))

	var card = PanelContainer.new()
	var card_bg = Color("#222d40")
	card_bg.a = 0.25 # Opacity 65%
	card.custom_minimum_size = Vector2(0, 125)
	card.add_theme_stylebox_override(
		"panel",
		make_style(card_bg, Color("#3c4b65"), 9, 1)
	)
	history_list.add_child(card)

	var margin = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_top", 12)
	margin.add_theme_constant_override("margin_bottom", 12)
	card.add_child(margin)

	# Layout dọc cho toàn bộ thẻ trận đấu
	var card_layout = VBoxContainer.new()
	card_layout.add_theme_constant_override("separation", 8)
	margin.add_child(card_layout)

	# Hàng thông tin tổng quát
	var row = HBoxContainer.new()
	row.add_theme_constant_override("separation", 15)
	card_layout.add_child(row)

	# Thông tin trận đấu
	var content = VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 7)
	row.add_child(content)

	var top_row = HBoxContainer.new()
	top_row.add_theme_constant_override("separation", 10)
	content.add_child(top_row)

	# Tiêu đề trận đấu
	var title = Label.new()
	title.text = tr("MATCH_TITLE") % match_id
	title.add_theme_font_size_override("font_size", 19)
	title.add_theme_color_override("font_color", Color("#f1f5ff"))
	top_row.add_child(title)

	# Chế độ chơi
	var mode_key = "MODE_PVE" if item.get("mode") == "PvE" else "MODE_PVP"

	var mode_label = Label.new()
	mode_label.text = tr(mode_key)
	mode_label.add_theme_font_size_override("font_size", 13)
	mode_label.add_theme_color_override("font_color", Color("#8fc7ff"))
	mode_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	top_row.add_child(mode_label)

	# Ngày chơi
	var date_label = Label.new()
	date_label.text = tr("DATE_PLAYED") % str(item.get("date", ""))
	date_label.add_theme_font_size_override("font_size", 13)
	date_label.add_theme_color_override("font_color", Color("#aab7ce"))
	content.add_child(date_label)

	# Tên người chơi
	var white_player = str(item.get("white_player", tr("PLAYER_ONE")))
	var black_player = str(item.get("black_player", tr("PLAYER_TWO")))

	var players_label = Label.new()
	players_label.text = tr("PLAYER_NAMES_LINE") % [
		white_player,
		black_player
	]
	players_label.add_theme_color_override("font_color", Color("#d0d9e9"))
	content.add_child(players_label)

	# Kết quả trận đấu
	var winner_side = str(item.get("winner", ""))

	var winner = ""

	match winner_side:
		"WHITE":
			winner = tr("WHITE_WINS")
		"BLACK":
			winner = tr("BLACK_WINS")
		"DRAW":
			winner = "HÒA" if _is_vietnamese() else "DRAW"

	var difficulty = get_difficulty_text(item.get("difficulty"))

	var result_label = Label.new()
	result_label.text = tr("RESULT_LINE") % [
		winner,
		difficulty
	]
	var result_color = Color("#cbd5e1")

	if winner_side == "WHITE":
		result_color = Color("#8fe0b0")

	elif winner_side == "BLACK":
		result_color = Color("#ffb2a8")

	result_label.add_theme_color_override(
		"font_color",
		result_color
	)
	content.add_child(result_label)
	# =========================================
	# ĐIỂM SỐ HAI BÊN
	# =========================================

	var white_score = int(item.get("white_score", -1))
	var black_score = int(item.get("black_score", -1))

	var score_label = Label.new()

	if white_score >= 0 and black_score >= 0:

		if _is_vietnamese():
			score_label.text = "Điểm: Trắng %d - %d Đen" % [
				white_score,
				black_score
			]
		else:
			score_label.text = "Score: White %d - %d Black" % [
				white_score,
				black_score
			]

	else:

		score_label.text = (
	        "Điểm: Chưa lưu"
			if _is_vietnamese()
			else "Score: Not recorded"
		)

	score_label.add_theme_font_size_override("font_size", 14)

	score_label.add_theme_color_override(
		"font_color",
		Color("#8fc7ff")
	)

	content.add_child(score_label)
	# Số lỗi của hai người chơi
	var error_label = Label.new()
	error_label.text = tr("ERRORS_LINE") % [
		int(item.get("white_errors", 0)),
		int(item.get("black_errors", 0))
	]
	error_label.add_theme_font_size_override("font_size", 12)
	error_label.add_theme_color_override("font_color", Color("#9baac4"))
	content.add_child(error_label)

	# Nút xóa từng trận
	var delete_button = Button.new()
	delete_button.text = tr("DELETE")
	delete_button.custom_minimum_size = Vector2(75, 38)
	delete_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	delete_button.add_theme_color_override("font_color", Color("#ffb4b4"))
	delete_button.add_theme_stylebox_override(
		"normal",
		make_style(Color("#482b36"), Color("#79404d"), 7, 1)
	)
	delete_button.add_theme_stylebox_override(
		"hover",
		make_style(Color("#663542"), Color("#a94d60"), 7, 1)
	)
	delete_button.pressed.connect(_confirm_delete_match.bind(match_id))
	row.add_child(delete_button)

	# =========================================
	# NÚT MỞ RỘNG CHI TIẾT
	# =========================================

	var expand_button = Button.new()
	expand_button.text = "⌄"
	expand_button.tooltip_text = tr("VIEW_MATCH_DETAILS")
	expand_button.custom_minimum_size = Vector2(75, 38)
	expand_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	expand_button.add_theme_font_size_override("font_size", 20)

	expand_button.add_theme_stylebox_override(
		"normal",
		make_style(Color("#303e55"), Color("#526783"), 7, 1)
	)

	expand_button.add_theme_stylebox_override(
		"hover",
		make_style(Color("#405573"), Color("#7292b8"), 7, 1)
	)

	row.add_child(expand_button)


	# =========================================
	# VÙNG HIỂN THỊ CHI TIẾT
	# =========================================

	var details_clip = Control.new()
	details_clip.name = "DetailsClip"
	details_clip.clip_contents = true
	details_clip.custom_minimum_size = Vector2(0, 0)
	details_clip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	details_clip.visible = false

	card_layout.add_child(details_clip)


	# Panel chứa nội dung chi tiết
	var details_panel = PanelContainer.new()

	details_panel.set_anchors_and_offsets_preset(
		Control.PRESET_TOP_WIDE
	)

	details_panel.offset_left = 0
	details_panel.offset_top = 0
	details_panel.offset_right = 0
# Để chiều cao tự động theo nội dung
	details_panel.offset_bottom = 0
	details_panel.custom_minimum_size = Vector2.ZERO

	details_panel.add_theme_stylebox_override(
		"panel",
		make_style(Color("#192536"), Color("#40516d"), 8, 1)
	)

	details_clip.add_child(details_panel)


	# Nội dung tạm thời
	var detail_margin = MarginContainer.new()

	detail_margin.add_theme_constant_override("margin_left", 16)
	detail_margin.add_theme_constant_override("margin_right", 16)
	detail_margin.add_theme_constant_override("margin_top", 12)
	detail_margin.add_theme_constant_override("margin_bottom", 12)

	details_panel.add_child(detail_margin)

	var detail_content = VBoxContainer.new()
	detail_content.add_theme_constant_override("separation", 8)

	detail_margin.add_child(detail_content)

	var detail_title = Label.new()
	detail_title.text = tr("MATCH_DETAILS_TITLE")
	detail_title.add_theme_font_size_override("font_size", 16)
	detail_title.add_theme_color_override(
		"font_color",
		Color("#8fc7ff")
	)

	detail_content.add_child(detail_title)

	# Khu vực hiển thị thống kê và sự kiện
	var event_list = VBoxContainer.new()
	event_list.name = "PieceEventsList"
	event_list.add_theme_constant_override("separation", 10)

	detail_content.add_child(event_list)

	# =========================================
	# NÚT THU GỌN Ở GÓC DƯỚI BÊN PHẢI
	# =========================================

	var collapse_row = HBoxContainer.new()
	collapse_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	detail_content.add_child(collapse_row)

	# Đẩy nút về phía bên phải
	var collapse_spacer = Control.new()
	collapse_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	collapse_row.add_child(collapse_spacer)

	var collapse_button = Button.new()
	collapse_button.text = tr("COLLAPSE_DETAILS")
	collapse_button.custom_minimum_size = Vector2(105, 36)

	collapse_button.add_theme_font_size_override(
		"font_size", 13
	)

	collapse_button.add_theme_color_override(
		"font_color", Color("#d0d9e9")
	)

	collapse_button.add_theme_stylebox_override(
		"normal",
		make_style(
			Color("#303e55"),
			Color("#526783"),
			7,
			1
		)
	)

	collapse_button.add_theme_stylebox_override(
		"hover",
		make_style(
			Color("#405573"),
			Color("#7292b8"),
			7,
			1
		)
	)

	collapse_row.add_child(collapse_button)

	# Kết nối chức năng thu gọn Accordion
	collapse_button.pressed.connect(
		func():
			_collapse_match_details()
	)

	# Kết nối sự kiện mở rộng
	expand_button.pressed.connect(
		_toggle_match_details.bind(
			match_id,
			details_clip,
			expand_button,
			details_panel,
			event_list
		)
	)



# =========================================
# TẠO NỘI DUNG CHI TIẾT TRẬN ĐẤU
# =========================================


func _populate_match_details(
	match_id: int,
	event_list: VBoxContainer
) -> void:

	# Xóa nội dung cũ
	for child in event_list.get_children():
		event_list.remove_child(child)
		child.queue_free()

	# Lấy dữ liệu SQLite
	var events = MatchHistory.load_piece_events(match_id)

	# Khởi tạo thống kê cho cả hai màu
	var capture_counts = {
		"BLACK": {
			"PAWN": 0,
			"ROOK": 0,
			"BISHOP": 0,
			"QUEEN": 0,
			"KING": 0
		},
		"WHITE": {
			"PAWN": 0,
			"ROOK": 0,
			"BISHOP": 0,
			"QUEEN": 0,
			"KING": 0
		}
	}

	var swap_count := 0

	# Phân loại sự kiện
	for event in events:

		var event_type = str(event.get(&"event_type", ""))
		var actor_side = str(event.get(&"actor_side", ""))
		var removed_piece = str(
			event.get(&"removed_piece_type", "")
		)

		if event_type == "RESERVE_SWAP":
			swap_count += 1
			continue

		if event_type != "CAPTURE":
			continue

		# actor_side là bên thực hiện ăn quân.
		# Màu quân bị ăn là màu đối thủ.
		var victim_side = (
			"BLACK" if actor_side == "WHITE" else "WHITE"
		)

		if actor_side not in ["WHITE", "BLACK"]:
			continue

		var side_counts: Dictionary = capture_counts[victim_side]

		if side_counts.has(removed_piece):
			side_counts[removed_piece] += 1
			capture_counts[victim_side] = side_counts

	# =====================================
	# TIÊU ĐỀ THỐNG KÊ
	# =====================================

	var summary_title = Label.new()

	summary_title.text = (
        "THỐNG KÊ QUÂN BỊ ĂN"
		if _is_vietnamese()
		else "CAPTURED PIECE STATISTICS"
	)

	summary_title.add_theme_font_size_override("font_size", 16)
	summary_title.add_theme_color_override(
		"font_color", Color("#8fc7ff")
	)

	event_list.add_child(summary_title)

	# =====================================
	# QUÂN ĐEN BỊ ĂN
	# =====================================

	_add_capture_piece_section(
		event_list,
		"BLACK",
		capture_counts["BLACK"]
	)

	# =====================================
	# QUÂN TRẮNG BỊ ĂN
	# =====================================

	_add_capture_piece_section(
		event_list,
		"WHITE",
		capture_counts["WHITE"]
	)

	event_list.add_child(HSeparator.new())

	# =====================================
	# THỐNG KÊ QUÂN DỰ BỊ
	# =====================================

	var swap_label = Label.new()

	swap_label.text = (
		("SỐ LẦN THAY QUÂN DỰ BỊ: %d" % swap_count)
		if _is_vietnamese()
		else ("RESERVE SWAPS: %d" % swap_count)
	)

	swap_label.add_theme_font_size_override("font_size", 14)
	swap_label.add_theme_color_override(
		"font_color", Color("#8fc7ff")
	)

	event_list.add_child(swap_label)

	event_list.add_child(HSeparator.new())

	# =====================================
	# CHI TIẾT TỪNG SỰ KIỆN
	# =====================================

	var events_title = Label.new()

	events_title.text = (
        "CHI TIẾT SỰ KIỆN"
		if _is_vietnamese()
		else "EVENT DETAILS"
	)

	events_title.add_theme_font_size_override("font_size", 15)
	events_title.add_theme_color_override(
		"font_color", Color("#8fc7ff")
	)

	event_list.add_child(events_title)

	if events.is_empty():

		var empty_label = Label.new()

		empty_label.text = (
            "Trận đấu chưa có dữ liệu quân cờ."
			if _is_vietnamese()
			else "No piece event data available."
		)

		empty_label.add_theme_color_override(
			"font_color", Color("#aab7ce")
		)

		event_list.add_child(empty_label)
		return

	for i in range(events.size()):

		_create_piece_event_row(
			event_list,
			events[i],
			i + 1
		)


func _add_capture_piece_section(
	parent: VBoxContainer,
	piece_side: String,
	piece_counts: Dictionary
) -> void:

	var section = VBoxContainer.new()
	section.add_theme_constant_override("separation", 6)

	parent.add_child(section)

	# Tiêu đề màu quân
	var title = Label.new()

	if _is_vietnamese():
		title.text = (
            "QUÂN ĐEN BỊ ĂN"
			if piece_side == "BLACK"
			else "QUÂN TRẮNG BỊ ĂN"
		)
	else:
		title.text = (
            "BLACK PIECES CAPTURED"
			if piece_side == "BLACK"
			else "WHITE PIECES CAPTURED"
		)

	title.add_theme_font_size_override("font_size", 13)
	title.add_theme_color_override(
		"font_color", Color("#aab7ce")
	)

	section.add_child(title)

	# Hàng chứa 5 loại quân
	var piece_row = HBoxContainer.new()

	piece_row.add_theme_constant_override("separation", 8)
	piece_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	section.add_child(piece_row)

	var piece_types = [
		"PAWN",
		"ROOK",
		"BISHOP",
		"QUEEN",
        "KING"
	]

	for piece_type in piece_types:

		var count = int(piece_counts.get(piece_type, 0))

		# Khung từng quân
		var cell = PanelContainer.new()

		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cell.custom_minimum_size = Vector2(48, 64)

		cell.add_theme_stylebox_override(
			"panel",
			make_style(
				Color("#25344a"),
				Color("#40516d"),
				7,
				1
			)
		)

		piece_row.add_child(cell)

		# Nội dung khung
		var cell_content = VBoxContainer.new()

		cell_content.alignment = BoxContainer.ALIGNMENT_CENTER
		cell_content.add_theme_constant_override("separation", 2)

		cell.add_child(cell_content)

		# Texture quân cờ
		var piece_icon = TextureRect.new()

		piece_icon.texture = _create_piece_atlas_texture(
			piece_side,
			piece_type
		)

		piece_icon.custom_minimum_size = Vector2(36, 36)

		piece_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		piece_icon.stretch_mode = (
			TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		)

		piece_icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER

		piece_icon.tooltip_text = (
			"%s %s: %d" % [
				_get_piece_display_name(piece_type),
				_get_side_display_name(piece_side),
				count
			]
		)

		cell_content.add_child(piece_icon)

		# Số lượng quân bị ăn
		var count_label = Label.new()

		count_label.text = str(count)

		count_label.horizontal_alignment = (
			HORIZONTAL_ALIGNMENT_CENTER
		)

		count_label.add_theme_font_size_override("font_size", 15)

		count_label.add_theme_color_override(
			"font_color", Color("#f1f5ff")
		)

		cell_content.add_child(count_label)


func _create_piece_atlas_texture(
	piece_side: String,
	piece_type: String
) -> AtlasTexture:

	# Xác định màu quân
	var color_enum: int

	if piece_side == "BLACK":
		color_enum = Globals.COLORS.BLACK
	else:
		color_enum = Globals.COLORS.WHITE

	# Xác định loại quân
	var type_enum: int

	match piece_type:
		"PAWN":
			type_enum = Globals.PIECE_TYPES.PAWN
		"ROOK":
			type_enum = Globals.PIECE_TYPES.ROOK
		"BISHOP":
			type_enum = Globals.PIECE_TYPES.BISHOP
		"QUEEN":
			type_enum = Globals.PIECE_TYPES.QUEEN
		"KING":
			type_enum = Globals.PIECE_TYPES.KING
		_:
			return null

	# Lấy tọa độ sprite từ Globals
	var color_mapping: Dictionary = (
		Globals.SPRITE_MAPPING.get(color_enum, {})
	)

	if not color_mapping.has(type_enum):
		return null

	var region_pos: Vector2i = color_mapping[type_enum]

	# Tạo AtlasTexture
	var atlas_texture = AtlasTexture.new()

	atlas_texture.atlas = CHESS_SPRITE_SHEET

	atlas_texture.region = Rect2(
		region_pos.x * PIECE_SPRITE_SIZE,
		region_pos.y * PIECE_SPRITE_SIZE,
		PIECE_SPRITE_SIZE,
		PIECE_SPRITE_SIZE
	)

	return atlas_texture


# =========================================
# HIỂN THỊ MỘT SỰ KIỆN QUÂN CỜ
# =========================================

func _create_piece_event_row(
	parent: VBoxContainer,
	event: Dictionary,
	event_number: int
) -> void:

	var event_type = str(
		event.get(&"event_type", "")
	)

	var actor_side = str(
		event.get(&"actor_side", "")
	)

	var removed_piece = str(
		event.get(&"removed_piece_type", "")
	)

	var reserve_piece = str(
		event.get(&"reserve_piece_type", "")
	)

	var event_panel = PanelContainer.new()

	event_panel.add_theme_stylebox_override(
		"panel",
		make_style(
			Color("#202d40"),
			Color("#354b65"),
			7,
			1
		)
	)

	parent.add_child(event_panel)

	var row = HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)

	event_panel.add_child(row)

	# Số thứ tự
	var number_label = Label.new()
	number_label.text = "%02d" % event_number

	number_label.add_theme_color_override(
		"font_color", Color("#9baac4")
	)

	row.add_child(number_label)

	# Loại sự kiện
	var type_label = Label.new()

	if event_type == "CAPTURE":

		type_label.text = (
			"ĂN QUÂN" if _is_vietnamese() else "CAPTURE"
		)

		type_label.add_theme_color_override(
			"font_color", Color("#8fe0b0")
		)

	elif event_type == "RESERVE_SWAP":

		type_label.text = (
			"THAY DỰ BỊ" if _is_vietnamese() else "RESERVE"
		)

		type_label.add_theme_color_override(
			"font_color", Color("#8fc7ff")
		)

	type_label.custom_minimum_size.x = 90

	row.add_child(type_label)

	# Nội dung sự kiện
	var description = Label.new()

	description.text = _get_piece_event_description(
		event_type,
		actor_side,
		removed_piece,
		reserve_piece
	)

	description.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	description.add_theme_color_override(
		"font_color", Color("#d0d9e9")
	)

	row.add_child(description)


# =========================================
# TẠO MÔ TẢ SỰ KIỆN
# =========================================

func _get_piece_event_description(
	event_type: String,
	actor_side: String,
	removed_piece: String,
	reserve_piece: String
) -> String:

	var actor = _get_side_display_name(actor_side)

	var piece = _get_piece_display_name(
		removed_piece
	)

	if event_type == "CAPTURE":

		var opponent_side = (
			"BLACK" if actor_side == "WHITE" else "WHITE"
		)

		var opponent = _get_side_display_name(
			opponent_side
		)

		if _is_vietnamese():
			return "%s ăn %s %s" % [
				actor,
				piece,
				opponent
			]

		return "%s captured %s %s" % [
			actor,
			opponent,
			piece
		]

	elif event_type == "RESERVE_SWAP":

		var reserve = _get_piece_display_name(
			reserve_piece
		)

		if _is_vietnamese():
			return "%s thay %s bằng %s" % [
				actor,
				piece,
				reserve
			]

		return "%s replaced %s with %s" % [
			actor,
			piece,
			reserve
		]

	return event_type


# =========================================
# TÊN QUÂN CỜ VÀ BÊN CHƠI
# =========================================

func _get_piece_display_name(piece_type: String) -> String:

	var pieces_vi = {
		"PAWN": "Tốt",
		"ROOK": "Xe",
		"BISHOP": "Tượng",
		"QUEEN": "Hậu",
		"KING": "Vua"
	}

	var pieces_en = {
		"PAWN": "Pawn",
		"ROOK": "Rook",
		"BISHOP": "Bishop",
		"QUEEN": "Queen",
		"KING": "King"
	}

	var piece_key = piece_type.to_upper()

	if _is_vietnamese():
		return str(pieces_vi.get(piece_key, piece_type))

	return str(pieces_en.get(piece_key, piece_type))


func _get_side_display_name(side: String) -> String:

	if _is_vietnamese():
		return "Trắng" if side == "WHITE" else "Đen"

	return "White" if side == "WHITE" else "Black"


func _is_vietnamese() -> bool:

	return TranslationServer.get_locale().to_lower().begins_with("vi")


# =========================================
# TẠO Ô THỐNG KÊ
# =========================================

func _add_stat_box(
	parent: HBoxContainer,
	caption: String,
	value: int
) -> void:

	var panel = PanelContainer.new()

	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	panel.add_theme_stylebox_override(
		"panel",
		make_style(
			Color("#25344a"),
			Color("#40516d"),
			7,
			1
		)
	)

	parent.add_child(panel)

	var content = VBoxContainer.new()
	content.add_theme_constant_override("separation", 3)

	panel.add_child(content)

	var value_label = Label.new()
	value_label.text = str(value)

	value_label.add_theme_font_size_override(
		"font_size", 22
	)

	value_label.add_theme_color_override(
		"font_color", Color("#f1f5ff")
	)

	content.add_child(value_label)

	var caption_label = Label.new()
	caption_label.text = caption
	caption_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	caption_label.add_theme_font_size_override(
		"font_size", 12
	)

	caption_label.add_theme_color_override(
		"font_color", Color("#aab7ce")
	)

	content.add_child(caption_label)


# =========================================
# ACCORDION
# =========================================


# =========================================
# ACCORDION - MỞ RỘNG CHI TIẾT TRẬN ĐẤU
# =========================================


# =========================================
# ACCORDION - MỞ RỘNG CHI TIẾT TRẬN ĐẤU
# =========================================

func _toggle_match_details(
	match_id: int,
	details_clip: Control,
	toggle_button: Button,
	details_panel: PanelContainer,
	event_list: VBoxContainer
) -> void:

	# Nếu đang mở chính trận này thì thu gọn
	if expanded_match_id == match_id:
		_collapse_match_details()
		return

	# Đóng Accordion trước đó
	if expanded_detail_clip != null:
		_collapse_match_details(false)

	# Đăng ký Accordion đang mở
	expanded_match_id = match_id
	expanded_detail_clip = details_clip
	expanded_toggle_button = toggle_button

	# Reset kích thước cũ
	details_panel.custom_minimum_size.y = 0
	details_panel.offset_bottom = 0

	details_clip.custom_minimum_size.y = 0
	details_clip.visible = true

	toggle_button.text = "⌃"

	# Tạo nội dung dựa trên dữ liệu SQLite
	_populate_match_details(match_id, event_list)

	# Chờ Godot hoàn thành việc bố trí các Control
	await get_tree().process_frame
	await get_tree().process_frame

	# Kiểm tra Accordion vẫn đang được mở
	if not is_instance_valid(details_clip):
		return

	if expanded_match_id != match_id:
		return

	# Lấy chiều cao tối thiểu thực tế
	var content_size = details_panel.get_combined_minimum_size()

	var target_height = maxf(
		ceilf(content_size.y),
		110.0
	)

	# Đặt chiều cao thực tế cho Panel
	details_panel.offset_bottom = target_height

	#print(
		#"Accordion Match #", match_id,
		#" | Content height: ", content_size.y,
		#" | Target height: ", target_height
	#)

	# Tạo hiệu ứng mở rộng
	accordion_tween = create_tween()

	accordion_tween.tween_property(
		details_clip,
		"custom_minimum_size:y",
		target_height,
		0.22
	).set_trans(
		Tween.TRANS_CUBIC
	).set_ease(
		Tween.EASE_OUT
	)

func _collapse_match_details(animated: bool = true) -> void:

	if expanded_detail_clip == null:
		return

	if not is_instance_valid(expanded_detail_clip):
		expanded_detail_clip = null
		expanded_toggle_button = null
		expanded_match_id = -1
		return

	var old_clip = expanded_detail_clip
	var old_button = expanded_toggle_button

	if accordion_tween != null and accordion_tween.is_running():
		accordion_tween.kill()

	expanded_detail_clip = null
	expanded_toggle_button = null
	expanded_match_id = -1

	if not animated:
		old_clip.custom_minimum_size.y = 0
		old_clip.hide()

		if is_instance_valid(old_button):
			old_button.text = "⌄"

		return

	accordion_tween = create_tween()

	accordion_tween.tween_property(
		old_clip,
		"custom_minimum_size:y",
		0.0,
		0.18
	).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)

	accordion_tween.tween_callback(
		func():
			if is_instance_valid(old_clip):
				old_clip.hide()

			if is_instance_valid(old_button):
				old_button.text = "⌄"
	)


# =====================================================
# STYLE
# =====================================================

func make_style(
	bg: Color,
	border_color: Color,
	corner: int = 8,
	border_width: int = 1
) -> StyleBoxFlat:
	var style = StyleBoxFlat.new()
	style.bg_color = bg
	style.border_color = border_color
	style.set_border_width_all(border_width)
	style.set_corner_radius_all(corner)
	style.content_margin_left = 8
	style.content_margin_right = 8
	style.content_margin_top = 6
	style.content_margin_bottom = 6
	return style


func get_difficulty_text(value: Variant) -> String:
	if value == null or str(value).is_empty():
		return tr("NOT_APPLICABLE")

	var difficulty = str(value).strip_edges().to_lower()

	if difficulty in ["easy", "dễ"]:
		return tr("DIFFICULTY_EASY")

	if difficulty in ["medium", "trung bình"]:
		return tr("DIFFICULTY_MEDIUM")

	if difficulty in ["hard", "khó"]:
		return tr("DIFFICULTY_HARD")

	return str(value)

func _setup_delete_dialog_ui():
	# Lớp phủ làm tối giao diện phía sau
	dialog_dim_overlay = ColorRect.new()
	dialog_dim_overlay.name = "DialogDimOverlay"
	dialog_dim_overlay.color = Color(0, 0, 0, 0.55)
	dialog_dim_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	dialog_dim_overlay.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)
	dialog_dim_overlay.z_index = 100
	dialog_dim_overlay.visible = false
	add_child(dialog_dim_overlay)

	# Kích thước chung của hai nút
	confirm_dialog.add_theme_constant_override(
		"buttons_min_width", 110
	)
	confirm_dialog.add_theme_constant_override(
		"buttons_min_height", 44
	)

	confirm_dialog.dialog_autowrap = true

	# Nút XÓA
	var delete_button = confirm_dialog.get_ok_button()

	delete_button.add_theme_font_size_override("font_size", 17)
	delete_button.add_theme_color_override(
		"font_color", Color("#ffffff")
	)
	delete_button.add_theme_color_override(
		"font_hover_color", Color("#ffffff")
	)
	delete_button.add_theme_color_override(
		"font_pressed_color", Color("#ffffff")
	)

	delete_button.add_theme_stylebox_override(
		"normal",
		make_style(Color("#842e3d"), Color("#b94c5c"), 8, 1)
	)

	delete_button.add_theme_stylebox_override(
		"hover",
		make_style(Color("#a43b4e"), Color("#d86677"), 8, 1)
	)

	delete_button.add_theme_stylebox_override(
		"pressed",
		make_style(Color("#652431"), Color("#984152"), 8, 1)
	)

	# Nút HỦY: không ghi đè màu, giữ Theme mặc định

	# Kết nối tín hiệu
	if not confirm_dialog.confirmed.is_connected(_on_delete_confirmed):
		confirm_dialog.confirmed.connect(_on_delete_confirmed)

	if not confirm_dialog.canceled.is_connected(_on_delete_cancelled):
		confirm_dialog.canceled.connect(_on_delete_cancelled)

func _update_confirm_dialog_language():
	confirm_dialog.title = tr("CONFIRM_DELETE_TITLE")
	confirm_dialog.ok_button_text = tr("DELETE")
	confirm_dialog.cancel_button_text = tr("CONFIRM_CANCEL")


func _show_confirm_dialog(size: Vector2i):
	_update_confirm_dialog_language()

	dialog_dim_overlay.show()
	confirm_dialog.popup_centered(size)

func display_top5():

	# Xóa giao diện cũ
	for child in top5_list.get_children():
		top5_list.remove_child(child)
		child.queue_free()

	# Lấy dữ liệu từ SQLite
	var entries = MatchHistory.load_top5()

	top5_count_label.text = "%d/5" % entries.size()

	# Chưa có thành tích
	if entries.is_empty():

		var empty_label = Label.new()

		empty_label.text = (
			"Chưa có thành tích nào."
			if _is_vietnamese()
			else "No leaderboard records yet."
		)

		empty_label.add_theme_color_override(
			"font_color",
			Color("#9baac4")
		)

		top5_list.add_child(empty_label)
		return

	# Hiển thị từng vị trí
	for i in range(entries.size()):

		create_top5_row(
			entries[i],
			i + 1
		)

func create_top5_row(
	entry: Dictionary,
	rank: int
) -> void:

	var row_panel = PanelContainer.new()

	row_panel.custom_minimum_size = Vector2(0, 32)

	row_panel.add_theme_stylebox_override(
		"panel",
		make_style(
			Color("#29384d"),
			Color("#40516d"),
			6,
			1
		)
	)

	top5_list.add_child(row_panel)

	var row = HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)

	row_panel.add_child(row)

	# Màu thứ hạng
	var rank_colors = [
		Color("#f5d36b"),
		Color("#c7d4e7"),
		Color("#d9a06c"),
		Color("#aab7ce"),
		Color("#aab7ce")
	]

	# Thứ hạng
	var rank_label = Label.new()

	rank_label.text = "#%d" % rank
	rank_label.custom_minimum_size.x = 45

	rank_label.add_theme_color_override(
		"font_color",
		rank_colors[rank - 1]
	)

	rank_label.add_theme_font_size_override(
		"font_size", 15
	)

	row.add_child(rank_label)

	# Tên người chơi
	var name_label = Label.new()

	name_label.text = str(
		entry.get("player_name", "Unknown")
	)

	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	name_label.add_theme_color_override(
		"font_color",
		Color("#f1f5ff")
	)

	row.add_child(name_label)

	# Điểm số
	var score_label = Label.new()

	var score = int(entry.get("score", 0))

	score_label.text = (
		"%d điểm" % score
		if _is_vietnamese()
		else "%d pts" % score
	)

	score_label.custom_minimum_size.x = 115
	score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

	score_label.add_theme_color_override(
		"font_color",
		Color("#8fe0b0")
	)

	score_label.add_theme_font_size_override(
		"font_size", 15
	)

	row.add_child(score_label)

	# Ngày đạt thành tích
	var date_label = Label.new()

	date_label.text = str(
		entry.get("achieved_at", "")
	)

	date_label.custom_minimum_size.x = 170
	date_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

	date_label.add_theme_font_size_override(
		"font_size", 11
	)

	date_label.add_theme_color_override(
		"font_color",
		Color("#9baac4")
	)

	row.add_child(date_label)

func _on_delete_cancelled():
	dialog_dim_overlay.hide()

	pending_delete_all = false
	pending_delete_id = -1

func _toggle_top5() -> void:

	if top5_expanded:
		_collapse_top5()
	else:
		_expand_top5()

func _expand_top5() -> void:

	if top5_tween != null and top5_tween.is_running():
		top5_tween.kill()

	top5_expanded = true

	top5_clip.visible = true
	top5_clip.custom_minimum_size.y = 0

	top5_body_panel.offset_bottom = 0

	top5_toggle_button.text = "⌃"

	# Chờ Godot bố trí lại giao diện
	await get_tree().process_frame
	await get_tree().process_frame

	if not is_instance_valid(top5_clip):
		return

	if not top5_expanded:
		return

	# Lấy chiều cao nội dung
	var content_size = top5_body_panel.get_combined_minimum_size()

	var target_height = maxf(
		ceilf(content_size.y),
		40.0
	)

	top5_body_panel.offset_bottom = target_height

	# Hiệu ứng mở rộng
	top5_tween = create_tween()

	top5_tween.tween_property(
		top5_clip,
		"custom_minimum_size:y",
		target_height,
		0.25
	).set_trans(
		Tween.TRANS_CUBIC
	).set_ease(
		Tween.EASE_OUT
	)
	
func _collapse_top5() -> void:

	if top5_tween != null and top5_tween.is_running():
		top5_tween.kill()

	top5_expanded = false

	top5_toggle_button.text = "⌄"

	top5_toggle_button.tooltip_text = (
		"Hiển thị bảng xếp hạng"
		if _is_vietnamese()
		else "Show leaderboard"
	)

	top5_tween = create_tween()

	top5_tween.tween_property(
		top5_clip,
		"custom_minimum_size:y",
		0.0,
		0.2
	).set_trans(
		Tween.TRANS_CUBIC
	).set_ease(
		Tween.EASE_IN
	)

	top5_tween.tween_callback(
		func():
			if is_instance_valid(top5_clip) and not top5_expanded:
				top5_clip.hide()
	)
# =====================================================
# QUAY LẠI
# =====================================================


func _on_back_pressed():
	get_tree().change_scene_to_file("res://Scenes/TestMenu.tscn")
