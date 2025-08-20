extends Node

# 音乐文件路径
const MUSIC_DIR = "res://source/Music/"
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

# 音频播放器
var audio_player: AudioStreamPlayer
# 当前播放索引
var current_index: int = 0
# 是否正在播放
var is_playing: bool = false

# 自定义信号
signal music_changed
signal song_changed(index)
signal playback_paused
signal playback_resumed
signal playback_stopped

func _ready():
	# 创建音频播放器
	audio_player = AudioStreamPlayer.new()
	add_child(audio_player)
	
	# 连接播放结束信号
	audio_player.finished.connect(_on_music_finished)
	
	# 确保在场景切换时不会暂停
	audio_player.bus = "Master"
	audio_player.autoplay = false
	
	# 设置为全局处理模式（即使在暂停时也继续播放）
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	# 默认播放第一首
	play_specific_song(0)

# 播放指定歌曲
func play_specific_song(index: int):
	# 更新索引
	current_index = index
	
	# 加载并播放新歌曲
	var file_path = MUSIC_DIR + music_files[index]
	var audio_stream = load(file_path)
	
	if audio_stream:
		audio_player.stream = audio_stream
		audio_player.play()
		is_playing = true
		print("全局播放: ", music_files[index].get_basename())
		emit_signal("music_changed")
		emit_signal("song_changed", index)
	else:
		push_error("无法加载音乐文件: " + file_path)

# 播放下一首
func play_next():
	current_index = (current_index + 1) % music_files.size()
	play_specific_song(current_index)

# 切换播放/暂停
func toggle_play_pause():
	if is_playing:
		audio_player.stream_paused = !audio_player.stream_paused
		if audio_player.stream_paused:
			print("全局音乐已暂停")
			emit_signal("playback_paused")
		else:
			print("全局音乐继续播放")
			emit_signal("playback_resumed")
		emit_signal("music_changed")
	else:
		# 如果没有在播放，开始播放当前歌曲
		play_specific_song(current_index)

# 停止播放
func stop_music():
	audio_player.stop()
	is_playing = false
	print("全局音乐已停止")
	emit_signal("playback_stopped")
	emit_signal("music_changed")

# 音乐播放结束处理
func _on_music_finished():
	print("全局播放完成: ", music_files[current_index].get_basename())
	# 自动播放下一首
	play_next()

# 获取当前播放信息
func get_current_song_info() -> String:
	if is_playing and not audio_player.stream_paused:
		var current_song = music_files[current_index].get_basename()
		var progress = audio_player.get_playback_position()
		var duration = audio_player.stream.get_length() if audio_player.stream else 0
		
		# 格式化时间
		var progress_min = int(progress / 60)
		var progress_sec = int(progress) % 60
		var duration_min = int(duration / 60)
		var duration_sec = int(duration) % 60
		
		return "当前播放: %s\n进度: %02d:%02d / %02d:%02d" % [
			current_song,
			progress_min, progress_sec,
			duration_min, duration_sec
		]
	elif audio_player.stream_paused:
		return "已暂停: " + music_files[current_index].get_basename()
	else:
		return "音乐已停止"
