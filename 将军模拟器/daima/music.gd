extends MenuButton

# 全局音乐播放器路径
const GLOBAL_MUSIC_PLAYER = "/root/GlobalMusicPlayer"

# 音乐文件列表
var music_files = [
	"SamheroY - 没有您就没有祖国.mp3",
	"普天堡电子乐团 - 공격전이다.mp3",
	"普天堡电子乐团 - 단숨에.mp3",
	"群星 - 朝鲜国歌-爱国歌.mp3",
	"神霄周证易 - 你若三冬来换我一场雪白（想吃广东菜DJ） - 周证易_变调变速.mp3",
	"神霄周证易 - 牵丝戏DJ.mp3",
	"神霄周证易 - 青丝（等什么君）.mp3"
]

# 当前播放索引 (用于UI显示)
var current_index: int = 0
# 是否正在播放 (用于UI显示)
var is_playing: bool = false

# 全局音乐播放器引用
var global_music

func _ready():
	# 获取全局音乐播放器
	global_music = get_node_or_null(GLOBAL_MUSIC_PLAYER)
	
	# 如果全局音乐播放器不存在，创建一个
	if not global_music:
		push_warning("全局音乐播放器未找到，创建临时本地播放器")
		create_local_player()
	
	# 设置菜单
	setup_menu()
	
	# 连接全局音乐播放器的信号
	connect_to_global_signals()

# 如果全局音乐播放器不存在，创建本地播放器
func create_local_player():
	global_music = Node.new()
	global_music.name = "TemporaryLocalMusicPlayer"
	
	# 添加音频播放器
	var audio_player = AudioStreamPlayer.new()
	global_music.add_child(audio_player)
	audio_player.name = "AudioPlayer"
	
	# 添加基本功能
	global_music.play_specific_song = func(index):
		current_index = index
		var file_path = "res://source/Music/" + music_files[index]
		var audio_stream = load(file_path)
		if audio_stream:
			audio_player.stream = audio_stream
			audio_player.play()
			is_playing = true
			print("本地播放: ", music_files[index].get_basename())
	
	global_music.play_next = func():
		current_index = (current_index + 1) % music_files.size()
		global_music.play_specific_song(current_index)
	
	global_music.toggle_play_pause = func():
		if is_playing:
			audio_player.stream_paused = !audio_player.stream_paused
			print("本地音乐已", "暂停" if audio_player.stream_paused else "继续")
		else:
			global_music.play_specific_song(current_index)
	
	global_music.stop_music = func():
		audio_player.stop()
		is_playing = false
		print("本地音乐已停止")
	
	global_music.get_current_song_info = func():
		if is_playing and !audio_player.stream_paused:
			var current_song = music_files[current_index].get_basename()
			var progress = audio_player.get_playback_position()
			var duration = audio_player.stream.get_length() if audio_player.stream else 0
			var progress_min = int(progress / 60)
			var progress_sec = int(progress) % 60
			var duration_min = int(duration / 60)
			var duration_sec = int(duration) % 60
			return "当前播放: %s\n进度: %02d:%02d / %02d:%02d" % [
				current_song, progress_min, progress_sec, duration_min, duration_sec
			]
		elif audio_player.stream_paused:
			return "已暂停: " + music_files[current_index].get_basename()
		else:
			return "音乐已停止"
	
	# 连接播放结束信号
	audio_player.finished.connect(func():
		print("本地播放完成: ", music_files[current_index].get_basename())
		global_music.play_next()
	)
	
	# 添加到场景
	add_child(global_music)

# 连接全局音乐播放器的信号
func connect_to_global_signals():
	if global_music.has_signal("music_changed"):
		global_music.connect("music_changed", Callable(self, "_on_music_changed"))
	
	# 如果全局播放器没有信号，创建一个定时器来更新状态
	else:
		var timer = Timer.new()
		timer.wait_time = 0.5
		timer.autostart = true
		timer.timeout.connect(_update_music_state)
		add_child(timer)

# 设置菜单选项
func setup_menu():
	var popup = get_popup()
	popup.clear()
	
	# 添加所有音乐文件选项
	for i in range(music_files.size()):
		# 提取歌曲名称（去掉.mp3）
		var song_name = music_files[i].get_basename()
		popup.add_item(song_name, i)
	
	# 添加分隔线
	popup.add_separator()
	
	# 添加播放控制选项
	popup.add_item("播放/暂停", 100)
	popup.add_item("下一首", 101)
	popup.add_item("停止", 102)
	
	# 连接菜单选择信号
	popup.id_pressed.connect(_on_menu_item_selected)

# 菜单项选择处理
func _on_menu_item_selected(id: int):
	# 处理播放控制
	if id == 100: # 播放/暂停
		global_music.toggle_play_pause.call()
	elif id == 101: # 下一首
		global_music.play_next.call()
	elif id == 102: # 停止
		global_music.stop_music.call()
	elif id < music_files.size(): # 选择具体歌曲
		global_music.play_specific_song.call(id)

# 音乐状态改变时的处理
func _on_music_changed():
	# 更新UI显示
	update_ui()

# 更新音乐状态
func _update_music_state():
	# 尝试从全局播放器获取状态
	if global_music.has_method("get_current_song_info"):
		var info = global_music.get_current_song_info.call()
		# 这里可以根据需要更新UI显示
		print("当前音乐状态: ", info)

# 更新UI显示
func update_ui():
	# 在实际使用中，您可以在UI中显示这些信息
	# 例如：设置按钮状态、显示当前歌曲等
	pass

# 获取当前播放信息
func get_current_song_info() -> String:
	if global_music and global_music.has_method("get_current_song_info"):
		return global_music.get_current_song_info.call()
	return "无法获取音乐信息"
