# đảm nhận điều phối game mechanic hoạt động

extends Node2D

@onready var timer = $Timer
@onready var board = $Board
@onready var dice = $Dice

@onready var roll_button = %Player1/Buttons/RollButton
@onready var skip_button = %Player1/Buttons/SkipButton

@onready var player2_roll_button = %Player2/Buttons/RollButton
@onready var player2_skip_button = %Player2/Buttons/SkipButton

@onready var player1_status_notification = %Player1/StatusNotification
@onready var player2_status_notification = %Player2/StatusNotification

@onready var player1_status_label: Label = %Player1/TimeStatusLabel
@onready var player2_status_label: Label = %Player2/TimeStatusLabel

@onready var player1_movement_points = %Player1/PlayerInfo/MovementPoints
@onready var player2_movement_points = %Player2/PlayerInfo/MovementPoints

@onready var player2_error_points: Label = %Player2/PlayerInfo/ErrorPoints
@onready var player1_error_points: Label = %Player1/PlayerInfo/ErrorPoints

@onready var player1_movement_label: Label = %Player1/TimeRow/TimeBarContainer/TimeBar/MovementLabel
@onready var player2_movement_label: Label = %Player2/TimeRow/TimeBarContainer/TimeBar/MovementLabel

@onready var game_handle = $".."

@onready var dice_result = %DiceResult
@onready var notification_layer = $UI/NotificationLayer

@onready var bot: Node = $Bot

@onready var game_over_ui = $UI/GameOver
@onready var game_over_animation = $UI/GameOver/AnimationPlayer
@onready var game_over_content = $UI/GameOver/GameOverContent

@onready var pvp_white_win = $UI/GameOver/GameOverContent/PvPWhiteWin
@onready var pvp_black_win = $UI/GameOver/GameOverContent/PvPBlackWin
@onready var pve_white_win = $UI/GameOver/GameOverContent/PvEWhiteWin
@onready var pve_white_lose = $UI/GameOver/GameOverContent/PvEWhiteLose

@onready var pvp_white_restart = $UI/GameOver/GameOverContent/PvPWhiteWin/MainContainer/ButtonContainer/RestartButton
@onready var pvp_white_menu = $UI/GameOver/GameOverContent/PvPWhiteWin/MainContainer/ButtonContainer/BakcToMenuButton

@onready var pvp_black_restart = $UI/GameOver/GameOverContent/PvPBlackWin/MainContainer/ButtonContainer/RestartButton
@onready var pvp_black_menu = $UI/GameOver/GameOverContent/PvPBlackWin/MainContainer/ButtonContainer/BakcToMenuButton

@onready var pve_win_restart = $UI/GameOver/GameOverContent/PvEWhiteWin/MainContainer/ButtonContainer/RestartButton
@onready var pve_win_menu = $UI/GameOver/GameOverContent/PvEWhiteWin/MainContainer/ButtonContainer/BakcToMenuButton

@onready var pve_lose_restart = $UI/GameOver/GameOverContent/PvEWhiteLose/MainContainer/ButtonContainer/RestartButton
@onready var pve_lose_menu = $UI/GameOver/GameOverContent/PvEWhiteLose/MainContainer/ButtonContainer/BakcToMenuButton

@onready var player1_score_label: Label = $UI/InfoPanel/Player1/PlayerInfo/ScorePoints
@onready var player2_score_label: Label = $UI/InfoPanel2/Player2/PlayerInfo/ScorePoints

@onready var pvp_white_score_label: Label = $UI/GameOver/GameOverContent/PvPWhiteWin/MainContainer/FinalScoreLabel
@onready var pvp_black_score_label: Label = $UI/GameOver/GameOverContent/PvPBlackWin/MainContainer/FinalScoreLabel
@onready var pve_white_win_score_label: Label = $UI/GameOver/GameOverContent/PvEWhiteWin/MainContainer/FinalScoreLabel
@onready var pve_white_lose_score_label: Label = $UI/GameOver/GameOverContent/PvEWhiteLose/MainContainer/FinalScoreLabel

# =========================================
# FORM TOP 5 - PVE
# =========================================
@onready var pve_top5_entry_container: VBoxContainer = $UI/GameOver/GameOverContent/PvEWhiteWin/MainContainer/Top5EntryContainer
@onready var pve_top5_message_label: Label = $UI/GameOver/GameOverContent/PvEWhiteWin/MainContainer/Top5EntryContainer/Top5MessageLabel
@onready var pve_player_name_input: LineEdit = $UI/GameOver/GameOverContent/PvEWhiteWin/MainContainer/Top5EntryContainer/PlayerNameInput
@onready var pve_save_name_button: Button = $UI/GameOver/GameOverContent/PvEWhiteWin/MainContainer/Top5EntryContainer/SaveNameButton

# =========================================
# FORM TOP 5 - PVP TRẮNG THẮNG
# =========================================
@onready var pvp_white_top5_entry_container: VBoxContainer = $UI/GameOver/GameOverContent/PvPWhiteWin/MainContainer/Top5EntryContainer
@onready var pvp_white_top5_message_label: Label = $UI/GameOver/GameOverContent/PvPWhiteWin/MainContainer/Top5EntryContainer/Top5MessageLabel
@onready var pvp_white_player_name_input: LineEdit = $UI/GameOver/GameOverContent/PvPWhiteWin/MainContainer/Top5EntryContainer/PlayerNameInput
@onready var pvp_white_save_name_button: Button = $UI/GameOver/GameOverContent/PvPWhiteWin/MainContainer/Top5EntryContainer/SaveNameButton

# =========================================
# FORM TOP 5 - PVP ĐEN THẮNG
# =========================================
@onready var pvp_black_top5_entry_container: VBoxContainer = $UI/GameOver/GameOverContent/PvPBlackWin/MainContainer/Top5EntryContainer
@onready var pvp_black_top5_message_label: Label = $UI/GameOver/GameOverContent/PvPBlackWin/MainContainer/Top5EntryContainer/Top5MessageLabel
@onready var pvp_black_player_name_input: LineEdit = $UI/GameOver/GameOverContent/PvPBlackWin/MainContainer/Top5EntryContainer/PlayerNameInput
@onready var pvp_black_save_name_button: Button = $UI/GameOver/GameOverContent/PvPBlackWin/MainContainer/Top5EntryContainer/SaveNameButton

@onready var pvp_white_winner_label: Label = $UI/GameOver/GameOverContent/PvPWhiteWin/MainContainer/WinnerLabel
@onready var pvp_black_winner_label: Label = $UI/GameOver/GameOverContent/PvPBlackWin/MainContainer/WinnerLabel
@onready var pve_white_winner_label: Label = $UI/GameOver/GameOverContent/PvEWhiteWin/MainContainer/WinnerLabel
@onready var pve_white_lose_label: Label = $UI/GameOver/GameOverContent/PvEWhiteLose/MainContainer/WinnerLabel
# =========================================
# FORM TOP 5 ĐANG ĐƯỢC SỬ DỤNG
# =========================================
var top5_entry_container: VBoxContainer
var top5_message_label: Label
var player_name_input: LineEdit
var save_name_button: Button

var active_game_over_panel: Panel
var has_moved_this_turn: bool = false
var has_swapped_this_turn = false
var first_roll: bool = true
var timer_max_time = 0
var current_player: Globals.COLORS = Globals.COLORS.WHITE

# Giới hạn lượt chơi
const MAX_TURNS_PER_PLAYER: int = 1

# Số lượt hoàn thành của từng bên
var completed_turns = {
	Globals.COLORS.WHITE: 0,
	Globals.COLORS.BLACK: 0
}

var phase = Globals.PHASE.MOVEMENT
var movement_phase_finished: bool = false
var game_ended = false

var timeout_errors = {
	Globals.COLORS.BLACK: 0,
	Globals.COLORS.WHITE: 0
}

var top5_entry_saved: bool = false

# Điểm thưởng khi bắt quân
const SCORE_PAWN = 10
const SCORE_BISHOP = 30
const SCORE_ROOK = 50
const SCORE_QUEEN = 90

# Điểm thưởng khi di chuyển
const SCORE_MOVE = 2

# Điểm thưởng và điểm phạt
const SCORE_WIN_BONUS = 100
const SCORE_ERROR_PENALTY = 10

# Tổng điểm bắt quân của từng bên
var capture_scores = {
	Globals.COLORS.WHITE: 0,
	Globals.COLORS.BLACK: 0
}

# Tổng điểm di chuyển của từng bên
var move_scores = {
	Globals.COLORS.WHITE: 0,
	Globals.COLORS.BLACK: 0
}



var game_winner: int = -1

# Trạng thái đủ điều kiện ghi danh Top 5
var can_enter_top5: bool = false

# Điểm đang chờ ghi danh
var pending_top5_score: int = 0

func _ready():
	print("🎮 Chế độ chơi: ", Globals.player_2_type)
	print("🤖 Độ khó Bot: ", Globals.ai_difficulty)
	board.game_handle = self
	board.piece_captured.connect(_on_board_piece_captured)
	timer.timer_finished.connect(_on_timer_finished)
	
	roll_button.pressed.connect(_on_roll_button_pressed.bind(Globals.COLORS.WHITE))
	skip_button.pressed.connect(_on_skip_button_pressed.bind(Globals.COLORS.WHITE))
	player2_roll_button.pressed.connect(_on_roll_button_pressed.bind(Globals.COLORS.BLACK))
	player2_skip_button.pressed.connect(_on_skip_button_pressed.bind(Globals.COLORS.BLACK))
	
	update_player_buttons()
	update_time_status()
	update_visible_player()
	update_score_ui()
	update_gameplay_ui_texts()
	player1_movement_points.text = tr("MOVEMENT_LABEL") + "0"
	player2_movement_points.text = tr("MOVEMENT_LABEL") + "0"

	player1_error_points.text = tr("FOUL_LABEL") + "0"
	player2_error_points.text = tr("FOUL_LABEL") + "0"
	#timer.start_roll_phase()
	bot.setup(self, board)
	
	pvp_white_restart.pressed.connect(restart_game)
	pvp_black_restart.pressed.connect(restart_game)
	pve_win_restart.pressed.connect(restart_game)
	pve_lose_restart.pressed.connect(restart_game)

	pvp_white_menu.pressed.connect(back_to_menu)
	pvp_black_menu.pressed.connect(back_to_menu)
	pve_win_menu.pressed.connect(back_to_menu)
	pve_lose_menu.pressed.connect(back_to_menu)
	#board.piece_captured.connect(%CapturedPanel.add_capture)
	%ModeLabel.text = get_mode_text()
	
	var top5_buttons: Array[Button] = [
	pve_save_name_button,
	pvp_white_save_name_button,
	pvp_black_save_name_button
]

	for button in top5_buttons:
		if not button.pressed.is_connected(
			_on_save_name_button_pressed
		):
			button.pressed.connect(
				_on_save_name_button_pressed
			)
	
func _on_roll_button_pressed(_player):
	
	if game_ended:
		return

	if _player != current_player:
		notification_layer.show_notification(tr("NOT_YOUR_TURN"))
		return
	
	if not first_roll:
		if not has_moved_this_turn and dice.remaining_points > 0:
			notification_layer.show_notification(tr("MOVE_REQUIRED"))
			return
		if has_moved_this_turn and phase != Globals.PHASE.ROLL:
			notification_layer.show_notification(tr("POINTS_REMAIN"))
			return
	
	if dice.is_rolling:
		return
		
	var _rolling_player: int = current_player
	timer.stop()
	var _result = await dice.roll(dice_result)
	hide_status_notification(_player)
	update_movement_points_ui(Globals.COLORS.BLACK if _player == Globals.COLORS.WHITE else Globals.COLORS.WHITE)
	
	var player_name = "WHITE" if current_player == Globals.COLORS.WHITE else "BLACK"
	
	print("Đến lượt: ", player_name)
	print("Điểm di chuyển: ", dice.remaining_points)
	
	if first_roll:
		first_roll = false
		
		print("🎲 Bạn đã gieo lần đầu.")
		
		switch_player()
		update_time_status()
		board.scan_board()
		
		if current_player == Globals.COLORS.BLACK:
			if Globals.player_2_type == Globals.PLAYER_2_TYPE.AI:
				print("🤖 Bot nhận điểm và sẽ di chuyển.")
				start_bot_turn()
	else:
		if register_completed_turn(_rolling_player):
			return
		switch_player()
		phase = Globals.PHASE.MOVEMENT
		update_time_status()
		movement_phase_finished = false
		
		var next_player_name = "WHITE" if current_player == Globals.COLORS.WHITE else "BLACK"
		print("🔄 Chuyển lượt cho: ", next_player_name)
		board.scan_board()
		
		if current_player == Globals.COLORS.BLACK:
			if Globals.player_2_type == Globals.PLAYER_2_TYPE.AI:
				start_bot_turn()
			
	board.deselect_piece()
	board.ui.deselect_reserve()

func start_turn():
	has_moved_this_turn = false
	has_swapped_this_turn = false
	board.reset_piece_directions()

func register_completed_turn(player_color: int) -> bool:

	if game_ended:
		return true

	completed_turns[player_color] += 1

	var player_name = (
        "WHITE"
		if player_color == Globals.COLORS.WHITE
		else "BLACK"
	)

	print(
		"✅ ", player_name,
		" hoàn thành lượt: ",
		completed_turns[player_color],
		"/", MAX_TURNS_PER_PLAYER
	)

	# Chỉ kết thúc khi cả hai bên đều đạt giới hạn.
	if (
		completed_turns[Globals.COLORS.WHITE] >= MAX_TURNS_PER_PLAYER
		and
		completed_turns[Globals.COLORS.BLACK] >= MAX_TURNS_PER_PLAYER
	):

		var white_score = calculate_match_score(
			Globals.COLORS.WHITE
		)

		var black_score = calculate_match_score(
			Globals.COLORS.BLACK
		)

		print("========== FINAL MATCH SCORE ==========")
		print("WHITE: ", white_score)
		print("BLACK: ", black_score)

		var winner: int = -1
		if white_score > black_score:
			winner = Globals.COLORS.WHITE
		elif black_score > white_score:
			winner = Globals.COLORS.BLACK
		else:
			winner = -1

		print("========== MATCH RESULT ==========")
		print("WHITE SCORE: ", white_score)
		print("BLACK SCORE: ", black_score)
		print("WINNER: ", winner)

		game_over(winner)
		return true

	return false

func switch_player():
	if current_player == Globals.COLORS.WHITE:
		current_player = Globals.COLORS.BLACK
		var player_name = "WHITE" if current_player == Globals.COLORS.WHITE else "BLACK"
		print("Sau khi đổi lượt: ", player_name)
	else:
		current_player = Globals.COLORS.WHITE
		var player_name = "WHITE" if current_player == Globals.COLORS.WHITE else "BLACK"
		print("Sau khi đổi lượt: ", player_name)
	
	update_player_buttons()
	#eupdate_player_layers()
	update_visible_player()
	 # Reset TimeBar của người chơi mới
	if current_player == Globals.COLORS.WHITE:
		%Player1/TimeRow/TimeBarContainer/TimeBar.value = 40
	else:
		%Player2/TimeRow/TimeBarContainer/TimeBar.value = 40

	# Bắt đầu lại Timer cho lượt mới
	timer_max_time = timer.MOVEMENT_TIME
	timer.start_movement_phase()
	start_turn()

func _on_skip_button_pressed(_player):
	if game_ended:
		return
	if first_roll:
		notification_layer.show_notification(tr("ROLL_FIRST"))
		return
	if _player != current_player:
		notification_layer.show_notification(tr("NOT_YOUR_TURN"))
		return
	
	if phase == Globals.PHASE.ROLL:
		notification_layer.show_notification(tr("SKIP_UNAVAILABLE"))
		return
	
	print("Skip được bấm - phase hiện tại: ", phase)
	
	dice.remaining_points = 0
	update_movement_points_ui(_player)
	
	if check_action_error():
		return
	
	movement_phase_finished = true
	phase = Globals.PHASE.ROLL
	
	update_time_status()
	
	board.deselect_piece()
	board.clear_highlight_cells()
	show_status_notification(_player)
	
	timer_max_time = timer.ROLL_TIME
	timer.start_roll_phase()
	board.ui.deselect_reserve()
	
func update_player_buttons():
	# =========================
	# PVP
	# =========================
	if Globals.player_2_type == Globals.PLAYER_2_TYPE.HUMAN:
		# PvP → cả hai người đều có thể bấm nút
		# Logic _on_roll / _on_skip sẽ kiểm tra có đúng lượt hay không
		
		roll_button.disabled = false
		skip_button.disabled = false
		
		player2_roll_button.disabled = false
		player2_skip_button.disabled = false
		
		roll_button.modulate.a = 1.0
		skip_button.modulate.a = 1.0
		
		player2_roll_button.modulate.a = 1.0
		player2_skip_button.modulate.a = 1.0
		
		return
	
	
	# =========================
	# PVE
	# =========================
	if current_player == Globals.COLORS.WHITE:
		# White là người chơi
		roll_button.disabled = false
		skip_button.disabled = false
		
		roll_button.modulate.a = 1.0
		skip_button.modulate.a = 1.0
		
		# Black là Bot → khóa nút
		player2_roll_button.disabled = true
		player2_skip_button.disabled = true
		
		player2_roll_button.modulate.a = 0.5
		player2_skip_button.modulate.a = 0.5
		
	else:
		# Black là Bot → White cũng không được thao tác
		roll_button.disabled = true
		skip_button.disabled = true
		
		roll_button.modulate.a = 0.5
		skip_button.modulate.a = 0.5
		
		player2_roll_button.disabled = true
		player2_skip_button.disabled = true
		
		player2_roll_button.modulate.a = 0.5
		player2_skip_button.modulate.a = 0.5

#func update_player_layers():
	#if current_player == Globals.COLORS.WHITE:
		#%Player2Layer.modulate.a = 1.0
		#%Player1Layer.modulate.a = 0.35
	#else:
		#%Player2Layer.modulate.a = 0.35
		#%Player1Layer.modulate.a = 1.0

func update_time_status():
	# Xóa trạng thái cũ
	%Player1/TimeStatusLabel.text = ""
	%Player2/TimeStatusLabel.text = ""

	# Chưa tung xúc xắc lần đầu
	if first_roll:
		return

	# Game kết thúc
	if game_ended:
		return

	# Kiểm tra trạng thái Reserve
	var reserve_selected = $UI.selected_reserve_slot != null

	# =========================
	# PHASE MOVEMENT
	# =========================
	if phase == Globals.PHASE.MOVEMENT:

		# Đang chuẩn bị Swap
		if reserve_selected:

			if current_player == Globals.COLORS.WHITE:
				%Player1/TimeStatusLabel.text = tr("PLAYER_PREPARING_SWAP")

			else:
				if Globals.player_2_type == Globals.PLAYER_2_TYPE.AI:
					%Player2/TimeStatusLabel.text = tr("BOT_PREPARING_SWAP")
				else:
					%Player2/TimeStatusLabel.text = tr("PLAYER2_PREPARING_SWAP")

		# Movement bình thường
		else:

			if current_player == Globals.COLORS.WHITE:
				%Player1/TimeStatusLabel.text = tr("PLAYER_MOVING")

			else:
				if Globals.player_2_type == Globals.PLAYER_2_TYPE.AI:
					%Player2/TimeStatusLabel.text = tr("BOT_MOVING")
				else:
					%Player2/TimeStatusLabel.text = tr("PLAYER2_MOVING")

	# =========================
	# PHASE ROLL
	# =========================
	elif phase == Globals.PHASE.ROLL:

		if current_player == Globals.COLORS.WHITE:
			%Player1/TimeStatusLabel.text = tr("PREPARING_ROLL")

		else:
			%Player2/TimeStatusLabel.text = tr("PREPARING_ROLL")

func show_status_notification(player):
	if player == Globals.COLORS.WHITE:
		player1_status_notification.text = ""
		return
	else:
		player2_status_notification.text = ""
		return

func end_movement_phase_notification(player):
	if player == Globals.COLORS.WHITE:
		player1_status_notification.text = tr("MOVEMENT_TIME_UP")
		return
	else:
		player2_status_notification.text = tr("MOVEMENT_TIME_UP")
		return

func hide_status_notification(player):
	if player == Globals.COLORS.WHITE:
		player1_status_notification.text = ""
	else:
		player2_status_notification.text = ""

func update_movement_points_ui(player):
	if player == Globals.COLORS.WHITE:
		player1_movement_points.text = (
			tr("MOVEMENT_LABEL") + str(dice.remaining_points)
		)

		player1_error_points.text = (
			tr("FOUL_LABEL") + str(timeout_errors[player])
		)

	else:
		player2_movement_points.text = (
			tr("MOVEMENT_LABEL") + str(dice.remaining_points)
		)

		player2_error_points.text = (
			tr("FOUL_LABEL") + str(timeout_errors[player])
		)


func _on_timer_finished():
	print("🎮 Game.gd nhận được tín hiệu Timer hết giờ!")
	
	if phase == Globals.PHASE.MOVEMENT:
		update_time_status()
		dice.remaining_points = 0
		board.clear_highlight_cells()
		
		for piece in board.movable_pieces:
			piece.set_highlighted(false)
		
		board.deselect_piece()
		update_movement_points_ui(current_player)
		
		if check_action_error():
			return
		
		phase = Globals.PHASE.ROLL
		end_movement_phase_notification(current_player)
		update_time_status()
		print("🔄 Game chuyển sang phase ROLL")
		print("Phase hiện tại: ", phase)
		
		timer_max_time = timer.ROLL_TIME
		timer.start_roll_phase()
	else:
		board.deselect_piece()
		hide_status_notification(current_player)
		print("⏰ ROLL đã hết thời gian!")
		print("Người chơi hết thời gian: ", current_player)
		
		var _completed_player: int = current_player
		var _result = await dice.roll(dice_result)
		if game_ended:
			return
		register_completed_turn(_completed_player)
		var next_player = Globals.COLORS.WHITE if current_player == Globals.COLORS.BLACK else Globals.COLORS.BLACK
		update_movement_points_ui(next_player)
		
		switch_player()
		board.scan_board()
		phase = Globals.PHASE.MOVEMENT
		timer_max_time = timer.MOVEMENT_TIME
		update_time_status()
		timer.start_movement_phase()
		start_bot_turn()
		#timeout_errors += 1
		#print("⚠️ Số lỗi câu giờ: ", timeout_errors)
		
		#if timeout_errors >= 3:
			#print("💀 Người chơi đã thua vì câu giờ!")

#func update_timer_bar():
	#if current_player == Globals.COLORS.WHITE:
		#%Player1/TimerBar.value = timer.time_left
	#else:
		#%Player2/TimerBar.value = timer.time_left

func get_timer_bar_value():
	if timer_max_time <= 0:
		return 0

	if phase == Globals.PHASE.MOVEMENT:
		return 10 + (timer.time_left / timer_max_time) * 30

	else:
		return (timer.time_left / timer_max_time) * 10

func get_timer_display_seconds():
	return ceili(get_timer_bar_value())

func _process(_delta):
	if not timer.is_stopped():
		var bar_value = get_timer_bar_value()
		var time_seconds = get_timer_display_seconds()

		if current_player == Globals.COLORS.WHITE:
			%Player1/TimeRow/TimeBarContainer/TimeBar.value = bar_value
			%Player1/TimeRow/TimeLabel.text = str(time_seconds) + "s"

			%Player2/TimeRow/TimeLabel.text = "0s"

		else:
			%Player2/TimeRow/TimeBarContainer/TimeBar.value = bar_value
			%Player2/TimeRow/TimeLabel.text = str(time_seconds) + "s"

			%Player1/TimeRow/TimeLabel.text = "0s"

func check_no_action():
	if not has_moved_this_turn and not has_swapped_this_turn:
		print("❌ Lượt này không thực hiện hành động!")
		return true
	
	return false

func check_action_error():
	if has_moved_this_turn or has_swapped_this_turn:
		print("✅ Người chơi đã thực hiện hành động.")
		return

	timeout_errors[current_player] += 1
	update_score_ui()
	
	print("⚠️ ", current_player, " không thực hiện hành động!")
	print("Số lỗi: ", timeout_errors[current_player])
	
	update_movement_points_ui(current_player)
	
	if timeout_errors[current_player] >= 3:
		var winner = (
			Globals.COLORS.WHITE
			if current_player == Globals.COLORS.BLACK
			else Globals.COLORS.BLACK
		)

		print("❌ ", current_player, " đã mắc 3 lỗi!")
		game_over(winner)
		return true

func start_bot_turn():
	if Globals.player_2_type != Globals.PLAYER_2_TYPE.AI:
		return
	if current_player != Globals.COLORS.BLACK:
		return
	
	if phase != Globals.PHASE.MOVEMENT:
		return
	
	print("🤖 Đến lượt Bot!")
	print("🤖 Bot có ", dice.remaining_points, " điểm.")
	
	await bot.make_move()
	if game_ended:
		return
	timer_max_time = timer.ROLL_TIME
	timer.start_roll_phase()
	update_time_status()
	finish_bot_turn()

func finish_bot_turn():
	if current_player != Globals.COLORS.BLACK:
		return
	
	print("🤖 Bot đã hoàn thành lượt.")
	
	phase = Globals.PHASE.ROLL
	update_time_status()
	# Bot chờ ngẫu nhiên từ 1 đến 10 giây trước khi tung xúc xắc
	var roll_wait_time = randi_range(1, 5)
	
	print("🎲 Bot sẽ tung xúc xắc sau ", roll_wait_time, " giây.")
	
	await get_tree().create_timer(roll_wait_time).timeout
	
	# Kiểm tra lại để tránh Bot tung trong trạng thái không hợp lệ
	if game_ended:
		return
	
	if current_player != Globals.COLORS.BLACK:
		return
	
	print("🤖 Bot đang tung xúc xắc...")
	
	var _bot_color: int = current_player
	timer.stop()
	var result = await dice.roll(dice_result)
	if game_ended or current_player != _bot_color:
		return
	register_completed_turn(_bot_color)
	update_movement_points_ui(Globals.COLORS.WHITE)
	
	print("🤖 Bot tung được: ", result)
	print("🏃 White nhận ", dice.remaining_points, " điểm.")
	
	switch_player()
	
	phase = Globals.PHASE.MOVEMENT
	update_time_status()
	movement_phase_finished = false
	
	board.scan_board()


func game_over(winner):
	print("🔥 GAME OVER! Người thắng: ", winner)

	if game_ended:
		return

	game_ended = true
	game_winner = winner

	update_score_ui()

	# =========================================
	# KIỂM TRA ĐIỀU KIỆN THAM GIA TOP 5
	# =========================================

	can_enter_top5 = false
	pending_top5_score = 0

	update_game_over_scores(winner)
	# Chỉ đổi màu panel khi hòa.
	if winner == -1:
		apply_draw_panel_style()
	# Lưu điểm cuối cùng của cả hai bên.
	var final_white_score: int = calculate_player_score(
		Globals.COLORS.WHITE
	)

	var final_black_score: int = calculate_player_score(
		Globals.COLORS.BLACK
	)

	print("========== SAVE MATCH SCORE ==========")
	print("WHITE SCORE: ", final_white_score)
	print("BLACK SCORE: ", final_black_score)
	timer.stop()
		# =========================
	# LƯU LỊCH SỬ VÁN ĐẤU
	# =========================

	var game_mode = "PvP" if Globals.player_2_type == Globals.PLAYER_2_TYPE.HUMAN else "PvE"

	var difficulty = null
	var _winner_result = "DRAW"

	if winner == Globals.COLORS.WHITE:
		_winner_result = "WHITE"

	elif winner == Globals.COLORS.BLACK:
		_winner_result = "BLACK"
	if game_mode == "PvE":
		var difficulty_names = ["Dễ", "Trung bình", "Khó", "Insane", "Extreme"]

		if Globals.ai_difficulty >= 0 and Globals.ai_difficulty < difficulty_names.size():
			difficulty = difficulty_names[Globals.ai_difficulty]
	
	var match_data = {
		"match_id": MatchHistory.load_match_history().size() + 1,
		"date": Time.get_datetime_string_from_system(),
		"mode": game_mode,
		"difficulty": difficulty,
		"white_player": "Người chơi 1" if game_mode == "PvP" else "Người chơi",
		"black_player": "Người chơi 2" if game_mode == "PvP" else "Bot",
		"winner": _winner_result,
		"white_errors": timeout_errors[Globals.COLORS.WHITE],
		"black_errors": timeout_errors[Globals.COLORS.BLACK],
		"white_score": final_white_score,
		"black_score": final_black_score
	}

	if MatchHistory.save_match(match_data):
		print("✅ Đã lưu lịch sử ván đấu!")

		# Lấy ID thực tế vừa được SQLite tạo
		var saved_match_id = MatchHistory.last_saved_match_id

		if saved_match_id > 0:
			for event_data in board.pending_piece_events:
				var success = MatchHistory.insert_piece_event_record(
					saved_match_id,
					event_data
				)

				if not success:
					push_warning("Không thể lưu sự kiện quân cờ!")
				# Kiểm tra dữ liệu thực tế trong SQLite
			MatchHistory.debug_print_piece_events(saved_match_id)
		# Xóa dữ liệu tạm sau khi xử lý
		board.pending_piece_events.clear()

	else:
		push_warning("Không thể lưu lịch sử ván đấu!")
	board.clear_highlight_cells()
	board.ui.deselect_reserve()
	board.ui.clear_reserve_highlights()

	game_over_ui.show()

	game_over_content.modulate = Color.WHITE
	game_over_content.scale = Vector2.ONE

	pvp_white_win.hide()
	pvp_black_win.hide()
	pve_white_win.hide()
	pve_white_lose.hide()

	board.clear_highlight_cells()
	board.ui.deselect_reserve()
	board.ui.clear_reserve_highlights()

	# Hiển thị Game Over
	game_over_ui.show()
	game_over_content.show()

	game_over_content.modulate = Color.WHITE
	game_over_content.scale = Vector2.ONE

	pvp_white_win.hide()
	pvp_black_win.hide()
	pve_white_win.hide()
	pve_white_lose.hide()

	if Globals.player_2_type == Globals.PLAYER_2_TYPE.AI:
		if winner == Globals.COLORS.BLACK:
			pve_white_lose.show()
		else:
			pve_white_win.show()
			if winner == -1:
				apply_draw_panel_style()
				pve_white_winner_label.text = get_draw_result_text()
	else:
		if winner == Globals.COLORS.BLACK:
			pvp_black_win.show()
		else:
			pvp_white_win.show()
			if winner == -1:
				apply_draw_panel_style()
				pvp_white_winner_label.text = get_draw_result_text()
	var show_top5_form = can_enter_top5
	update_game_over_panel_size(show_top5_form)
	game_over_animation.play("GameOverAppear")
	get_tree().paused = true

func restart_game():
	get_tree().paused = false
	get_tree().reload_current_scene()

func back_to_menu():
	get_tree().paused = false
	get_tree().change_scene_to_file("res://Scenes/TestMenu.tscn")

func update_visible_player() -> void:
	%Player1.visible = true
	%Player2.visible = true

func get_mode_text() -> String:
	if Globals.player_2_type == Globals.PLAYER_2_TYPE.HUMAN:
		return tr("MODE_LABEL") + tr("MODE_PVP")

	var names := [
		tr("DIFFICULTY_EASY"),
		tr("DIFFICULTY_MEDIUM"),
		tr("DIFFICULTY_HARD"),
		tr("DIFFICULTY_INSANE"),
		tr("DIFFICULTY_EXTREME")
	]

	return (
		tr("MODE_LABEL")
		+ tr("MODE_PVE")
		+ " - "
		+ names[Globals.ai_difficulty]
	)

func get_capture_points(piece_type: int) -> int:
	match piece_type:
		Globals.PIECE_TYPES.PAWN:
			return SCORE_PAWN

		Globals.PIECE_TYPES.BISHOP:
			return SCORE_BISHOP

		Globals.PIECE_TYPES.ROOK:
			return SCORE_ROOK

		Globals.PIECE_TYPES.QUEEN:
			return SCORE_QUEEN

		Globals.PIECE_TYPES.KING:
			return 0

	return 0

func get_move_points(move_distance: int) -> int:
	return move_distance * SCORE_MOVE

func add_move_score(
	piece_color: int,
	move_distance: int
) -> void:

	if move_distance <= 0:
		return
	var points = get_move_points(move_distance)
	move_scores[piece_color] += points

	print(
		"Bên ",
		piece_color,
		" nhận được ",
		points,
        " điểm di chuyển"
	)

	update_score_ui()

func _on_board_piece_captured(
	captured_color: int,
	piece_type: int
) -> void:

	var scorer_color = (
		Globals.COLORS.WHITE
		if captured_color == Globals.COLORS.BLACK
		else Globals.COLORS.BLACK
	)

	var points = get_capture_points(piece_type)
	capture_scores[scorer_color] += points
	print("Bên bắt quân nhận được: ", points, " điểm")
	update_score_ui()

func _on_board_piece_moved(
	piece_color: int,
	from_cell: Vector2i,
	to_cell: Vector2i
) -> void:

	var move_distance = maxi(
		absi(to_cell.x - from_cell.x),
		absi(to_cell.y - from_cell.y)
	)

	var points = get_move_points(move_distance)

	move_scores[piece_color] += points

	print("Điểm di chuyển nhận được: ", points)

	update_score_ui()

func calculate_player_score(player_color: int) -> int:

	var score = (
		capture_scores[player_color]
		+ move_scores[player_color]
		- timeout_errors[player_color] * SCORE_ERROR_PENALTY
	)

	if game_ended and player_color == game_winner:
		score += SCORE_WIN_BONUS

	return maxi(0, score)

func calculate_match_score(player_color: int) -> int:

	var score = (
		capture_scores[player_color]
		+ move_scores[player_color]
		- timeout_errors[player_color] * SCORE_ERROR_PENALTY
	)

	return maxi(0, score)

func update_score_ui() -> void:
	player1_score_label.text = (
		tr("SCORE_LABEL")
		+ str(calculate_player_score(Globals.COLORS.WHITE))
	)
	player2_score_label.text = (
		tr("SCORE_LABEL")
		+ str(calculate_player_score(Globals.COLORS.BLACK))
	)

func update_game_over_scores(winner: int) -> void:

	# Tính điểm cuối cùng của hai bên
	var white_score = calculate_player_score(
		Globals.COLORS.WHITE
	)

	var black_score = calculate_player_score(
		Globals.COLORS.BLACK
	)

	# Cập nhật điểm cho từng giao diện
	pvp_white_score_label.text = tr("SCORE_LABEL") + str(white_score)
	pvp_black_score_label.text = tr("SCORE_LABEL") + str(black_score)

	pve_white_win_score_label.text = tr("SCORE_LABEL") + str(white_score)
	pve_white_lose_score_label.text = tr("SCORE_LABEL") + str(white_score)

	print("========== GAME OVER SCORE ==========")
	print("Điểm Trắng: ", white_score)
	print("Điểm Đen: ", black_score)
	
	# Ẩn biểu mẫu Top 5 trên TẤT CẢ các panel trước.
	pve_top5_entry_container.hide()
	pvp_white_top5_entry_container.hide()
	pvp_black_top5_entry_container.hide()
	
	# Chọn form phù hợp với chế độ và người chiến thắng
	if Globals.player_2_type == Globals.PLAYER_2_TYPE.AI:

		set_active_top5_form(
			pve_white_win,
			pve_top5_entry_container,
			pve_top5_message_label,
			pve_player_name_input,
			pve_save_name_button
		)

	elif winner == Globals.COLORS.WHITE:

		set_active_top5_form(
			pvp_white_win,
			pvp_white_top5_entry_container,
			pvp_white_top5_message_label,
			pvp_white_player_name_input,
			pvp_white_save_name_button
		)

	else:

		set_active_top5_form(
			pvp_black_win,
			pvp_black_top5_entry_container,
			pvp_black_top5_message_label,
			pvp_black_player_name_input,
			pvp_black_save_name_button
		)
	
	# Reset trạng thái ghi danh
	can_enter_top5 = false
	top5_entry_saved = false
	pending_top5_score = 0

	# Khôi phục trạng thái các node nhập tên
	player_name_input.editable = true
	save_name_button.disabled = false
	save_name_button.text = tr("TOP5_SAVE_BUTTON")

	# Khôi phục thông báo ban đầu
	top5_message_label.text = (
		tr("TOP5_READY")
	)

	top5_message_label.add_theme_color_override(
		"font_color",
		Color("#8fc7ff")
	)

	# Ẩn toàn bộ form trước khi kiểm tra điều kiện
	top5_entry_container.hide()

	player_name_input.clear()

	# Chỉ xét Top 5 khi người chơi thắng Bot
		# =========================================
	# XÉT ĐIỀU KIỆN THAM GIA TOP 5
	# =========================================

	var top5_candidate_color: int = -1

	if Globals.player_2_type == Globals.PLAYER_2_TYPE.AI:
		# PvE: Chỉ người chơi thắng Bot mới được xét
		if winner == Globals.COLORS.WHITE:
			top5_candidate_color = Globals.COLORS.WHITE
		else:
			can_enter_top5 = false
			top5_entry_container.hide()
			print("Không xét Top 5: trận đấu hòa hoặc Bot thắng.")
	else:
		 # PvP: Chỉ hai người chơi thật được xét Top 5.
		if winner == Globals.COLORS.WHITE or winner == Globals.COLORS.BLACK:
			top5_candidate_color = winner
		else:
			can_enter_top5 = false
			top5_entry_container.hide()
			print("Không xét Top 5: trận đấu hòa hoặc Bot thắng.")
	if top5_candidate_color != -1:

		pending_top5_score = calculate_player_score(
			top5_candidate_color
		)

		can_enter_top5 = MatchHistory.is_top5_eligible(
			pending_top5_score
		)

		if can_enter_top5:
			top5_entry_container.show()
			top5_message_label.text = tr("TOP5_READY")
		else:
			top5_entry_container.hide()
	else:
		# Bot thắng hoặc không có người chơi đủ điều kiện.
		top5_entry_container.hide()

func update_game_over_panel_size(show_top5: bool) -> void:

	var target_size = Vector2(420, 300)

	if show_top5:
		target_size = Vector2(500, 460)

	game_over_content.custom_minimum_size = target_size

	game_over_content.offset_left = -target_size.x / 2
	game_over_content.offset_top = -target_size.y / 2
	game_over_content.offset_right = target_size.x / 2
	game_over_content.offset_bottom = target_size.y / 2

	game_over_content.pivot_offset = target_size / 2

	if active_game_over_panel == null:
		return

	active_game_over_panel.custom_minimum_size = target_size
	active_game_over_panel.pivot_offset = target_size / 2

	var main_container = active_game_over_panel.get_node(
        "MainContainer"
	) as VBoxContainer

	if show_top5:
		main_container.offset_left = 25
		main_container.offset_top = 20
		main_container.offset_right = -25
		main_container.offset_bottom = -20

		main_container.add_theme_constant_override(
			"separation", 10
		)
	else:
		main_container.offset_left = 0
		main_container.offset_top = 0
		main_container.offset_right = 0
		main_container.offset_bottom = 0

		main_container.add_theme_constant_override(
			"separation", 20
		)

func _on_save_name_button_pressed() -> void:

	# Không cho lưu nhiều lần
	if top5_entry_saved:
		return

	# Kiểm tra điều kiện Top 5
	if not can_enter_top5:
		top5_message_label.text = tr("TOP5_NOT_ELIGIBLE")

		top5_message_label.add_theme_color_override(
			"font_color",
			Color("#ff7777")
		)
		return

	# Lấy tên người chơi
	var player_name = player_name_input.text.strip_edges()

	# Không chấp nhận tên trống
	if player_name.is_empty():

		top5_message_label.text = tr("TOP5_NAME_REQUIRED")

		top5_message_label.add_theme_color_override(
			"font_color",
			Color("#ffd166")
		)

		player_name_input.grab_focus()
		return

	# Khóa nút trong lúc xử lý
	save_name_button.disabled = true

	# Lưu vào SQLite
	var success = MatchHistory.save_top5_entry(
		player_name,
		pending_top5_score
	)

	if success:

		top5_entry_saved = true

		# Thông báo thành công
		top5_message_label.text = tr("TOP5_SAVED_MESSAGE")

		top5_message_label.add_theme_color_override(
			"font_color",
			Color("#8fe0b0")
		)

		# Khóa thông tin sau khi lưu
		player_name_input.editable = false

		save_name_button.text = tr("TOP5_SAVED_BUTTON")
		save_name_button.disabled = true

		print("🏆 Đã ghi danh Top 5 thành công!")
		print("Tên: ", player_name)
		print("Điểm: ", pending_top5_score)

	else:

		# Lưu thất bại
		save_name_button.disabled = false

		top5_message_label.text = tr("TOP5_SAVE_FAILED")

		top5_message_label.add_theme_color_override(
			"font_color",
			Color("#ff7777")
		)

		push_warning("Không thể ghi danh Top 5!")

func set_active_top5_form(
	panel: Panel,
	entry_container: VBoxContainer,
	message_label: Label,
	name_input: LineEdit,
	save_button: Button
) -> void:

	active_game_over_panel = panel
	top5_entry_container = entry_container
	top5_message_label = message_label
	player_name_input = name_input
	save_name_button = save_button

func update_gameplay_ui_texts() -> void:

	# =========================
	# PLAYER 1
	# =========================
	player1_movement_label.text = tr("TIME_MOVEMENT_LABEL")

	roll_button.text = tr("ROLL_DICE_BUTTON")
	skip_button.text = tr("SKIP_BUTTON")

	# =========================
	# PLAYER 2
	# =========================
	player2_movement_label.text = tr("TIME_MOVEMENT_LABEL")

	player2_roll_button.text = tr("ROLL_DICE_BUTTON")
	player2_skip_button.text = tr("SKIP_BUTTON")

func update_game_over_ui_texts() -> void:

	# =========================================
	# WINNER LABELS
	# =========================================

	pvp_white_winner_label.text = tr("WHITE_WINS")
	pvp_black_winner_label.text = tr("BLACK_WINS")

	pve_white_winner_label.text = tr("WHITE_WINS")
	pve_white_lose_label.text = tr("YOU_LOSE")


	# =========================================
	# RESTART BUTTONS
	# =========================================

	var restart_buttons: Array[Button] = [
		pvp_white_restart,
		pvp_black_restart,
		pve_win_restart,
		pve_lose_restart
	]

	for button in restart_buttons:
		button.text = tr("RESTART_BUTTON")


	# =========================================
	# BACK TO MENU BUTTONS
	# =========================================

	var menu_buttons: Array[Button] = [
		pvp_white_menu,
		pvp_black_menu,
		pve_win_menu,
		pve_lose_menu
	]

	for button in menu_buttons:
		button.text = tr("RETURN_TO_MENU")


	# =========================================
	# TOP 5 - NAME INPUT PLACEHOLDERS
	# =========================================

	pvp_white_player_name_input.placeholder_text = tr("TOP5_NAME_PLACEHOLDER")
	pvp_black_player_name_input.placeholder_text = tr("TOP5_NAME_PLACEHOLDER")
	pve_player_name_input.placeholder_text = tr("TOP5_NAME_PLACEHOLDER")


	# =========================================
	# TOP 5 - SAVE BUTTONS
	# =========================================

	var top5_buttons: Array[Button] = [
		pvp_white_save_name_button,
		pvp_black_save_name_button,
		pve_save_name_button
	]

	for button in top5_buttons:
		button.text = tr("TOP5_SAVE_BUTTON")


	# =========================================
	# TOP 5 - DEFAULT MESSAGE
	# =========================================

	pvp_white_top5_message_label.text = tr("TOP5_READY")
	pvp_black_top5_message_label.text = tr("TOP5_READY")
	pve_top5_message_label.text = tr("TOP5_READY")

func _notification(what: int) -> void:

	if what == NOTIFICATION_TRANSLATION_CHANGED:
		if is_node_ready():
			update_gameplay_ui_texts()
			update_game_over_ui_texts()

func get_draw_result_text() -> String:

	var locale = TranslationServer.get_locale().to_lower()

	if locale.begins_with("vi"):
		return "HÒA"

	return "DRAW"

func apply_draw_panel_style() -> void:

	var draw_panel: Panel

	# Xác định chính xác panel đang hiển thị kết quả hòa.
	if Globals.player_2_type == Globals.PLAYER_2_TYPE.AI:
		draw_panel = pve_white_win
	else:
		draw_panel = pvp_white_win

	var original_style = (
		draw_panel.get_theme_stylebox("panel")
		as StyleBoxFlat
	)

	if original_style == null:
		return

	var draw_style = original_style.duplicate() as StyleBoxFlat

	draw_style.bg_color = Color("#D6A62C")
	draw_style.border_color = Color("#FFE08A")

	draw_panel.add_theme_stylebox_override(
		"panel",
		draw_style
	)
