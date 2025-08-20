extends Sprite2D

# 玩家传送位置
var teleport_position := Vector2(868, 707)

# 事件生成位置
var event_spawn_position := Vector2(893.0, 561.0)

# 事件场景路径模板
const EVENT_SCENE_PATH = "res://event/economy/%d.tscn"

# 事件管理变量
var available_events = []
var used_events = []
var current_event = null

# 检测区域引用
@onready var area2d_detection: Area2D = $%Area2D
@onready var ddian_detection: Area2D = $%ddianArea2D

# 背景节点引用
@onready var background: Sprite2D = get_node_or_null("%主场景2")

# 天数字体动画节点引用
@onready var day_animation: AnimatedSprite2D = get_node_or_null("%day")

# 事件激活状态
var event_active = false
var detection_cooldown = false
var event_processing = false

# 全局刷新函数
func refresh_event_system():
	# 重新启用所有检测区域
	if area2d_detection:
		area2d_detection.set_deferred("monitoring", true)
	
	if ddian_detection:
		ddian_detection.set_deferred("monitoring", true)
	
	# 重置事件状态
	event_active = false
	detection_cooldown = false
	event_processing = false
	
	# 删除当前事件
	if current_event:
		current_event.queue_free()
		current_event = null
	
	# 隐藏背景
	if background:
		background.visible = false

func _ready():
	# 连接检测区域信号
	if area2d_detection:
		area2d_detection.body_entered.connect(_on_area_2d_body_entered)
	
	# 初始隐藏背景
	if background:
		background.visible = false
	
	# 初始隐藏天数字体动画
	if day_animation:
		day_animation.visible = false
		day_animation.stop()
	
	# 初始化事件池
	reset_event_pool()

# 重置事件池
func reset_event_pool():
	available_events = range(1, 16)  # 1到15
	used_events = []

# 随机抽取事件
func get_random_event():
	if available_events.size() == 0:
		available_events = used_events.duplicate()
		used_events = []
	
	var random_index = randi() % available_events.size()
	var event_id = available_events[random_index]
	available_events.remove_at(random_index)
	used_events.append(event_id)
	return event_id

# 生成事件 - 确保显示在最上层
func spawn_event(event_id: int):
	if current_event:
		current_event.queue_free()
		current_event = null
	
	var scene_path = EVENT_SCENE_PATH % event_id
	if ResourceLoader.exists(scene_path):
		var event_scene = load(scene_path)
		current_event = event_scene.instantiate()
		
		# 添加到场景
		get_parent().add_child(current_event)
		current_event.global_position = event_spawn_position
		
		# 确保事件显示在最上层
		current_event.z_index = 100
		current_event.z_as_relative = false
		
		# 移动到所有其他节点之上
		get_parent().move_child(current_event, get_parent().get_child_count() - 1)
		
		# 设置事件完成回调
		if current_event.has_method("set_on_completed"):
			current_event.set_on_completed(Callable(self, "_on_event_completed"))
	else:
		push_error("事件场景不存在: " + scene_path)

# 事件完成回调
func _on_event_completed():
	refresh_event_system()

# 播放天数字体动画
func play_day_animation():
	if day_animation:
		# 确保动画在事件之下
		day_animation.z_index = 0
		
		# 显示动画节点
		day_animation.visible = true
		day_animation.set_frame(0)
		day_animation.play()
		
		# 创建2秒定时器
		await get_tree().create_timer(2.0).timeout
		
		# 停止动画并隐藏节点
		day_animation.stop()
		day_animation.visible = false

# Area2D检测区域进入时触发
func _on_area_2d_body_entered(body: Node):
	_handle_detection(body, "Area2D")

# 处理检测区域进入
func _handle_detection(body: Node, area_name: String):
	# 防止重复触发
	if event_processing || detection_cooldown:
		return
	
	if body is CharacterBody2D and !event_active:
		# 设置事件处理状态
		event_processing = true
		detection_cooldown = true
		event_active = true
		
		# 立即禁用所有检测区域
		if area2d_detection:
			area2d_detection.set_deferred("monitoring", false)
		
		if ddian_detection:
			ddian_detection.set_deferred("monitoring", false)
		
		# 1. 传送玩家
		body.global_position = teleport_position
		
		# 2. 显示背景
		if background:
			background.visible = true
		
		# 3. 生成事件
		spawn_event(get_random_event())
		
		# 4. 播放天数字体动画
		play_day_animation()

# 全局刷新函数
func global_refresh_event_trigger():
	refresh_event_system()
