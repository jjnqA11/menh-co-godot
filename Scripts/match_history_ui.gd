
extends Control

var history_list: VBoxContainer
var count_label: Label

var confirm_dialog: ConfirmationDialog
var notice_dialog: AcceptDialog

var pending_delete_id: int = -1
var pending_delete_all: bool = false
@onready var back_button: Button = %BackButton

const VVM_AYU_MINCHO_REGULAR = preload("uid://iyeglmdqpkge")
var history_theme: Theme
var dialog_dim_overlay: ColorRect

func _ready():
	build_ui()
	build_dialogs()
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

	var row = HBoxContainer.new()
	row.add_theme_constant_override("separation", 15)
	margin.add_child(row)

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
	var winner_key = "WHITE_WINS" if item.get("winner") == "WHITE" else "BLACK_WINS"
	var winner = tr(winner_key)

	var difficulty = get_difficulty_text(item.get("difficulty"))

	var result_label = Label.new()
	result_label.text = tr("RESULT_LINE") % [
		winner,
		difficulty
	]
	result_label.add_theme_color_override(
		"font_color",
		Color("#8fe0b0") if item.get("winner") == "WHITE" else Color("#ffb2a8")
	)
	content.add_child(result_label)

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


func _on_delete_cancelled():
	dialog_dim_overlay.hide()

	pending_delete_all = false
	pending_delete_id = -1

# =====================================================
# QUAY LẠI
# =====================================================

func _on_back_pressed():
	get_tree().change_scene_to_file("res://Scenes/TestMenu.tscn")
