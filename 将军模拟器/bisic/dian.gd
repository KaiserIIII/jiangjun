extends Sprite2D

# 玩家传送位置
var teleport_position := Vector2(868, 707)

# 事件生成位置
var event_spawn_position := Vector2(893.0, 561.0)

# 事件场景路径模板
const EVENT_SCENE_PATH = "res://event/diplomacy/%d.tscn"
"res://event/main/"
# 事件管理变量
var available_events = []
var used_events = []
var current_event = null

# 检测区域引用 - 只使用 ddianArea2D 进行检测
@onready var ddian_detection: Area2D = $%ddianArea2D
# 只引用 Area2D 用于禁用/启用（不用于检测）
@onready var area2d_detection: Area2D = $%Area2D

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
	# 重新启用两个检测区域
	if ddian_detection:
		ddian_detection.set_deferred("monitoring", true)
		print("ddian检测区域已重新启用")
	
	if area2d_detection:
		area2d_detection.set_deferred("monitoring", true)
		print("Area2D检测区域已重新启用")
	
	# 重置事件状态
	event_active = false
	detection_cooldown = false
	event_processing = false
	print("事件处理状态已重置")
	
	# 删除当前事件
	if current_event:
		current_event.queue_free()
		current_event = null
		print("当前事件已清除")
	
	# 隐藏背景
	if background:
		background.visible = false
		print("背景已隐藏")
	
	# 打印状态
	print("事件系统已刷新")

func _ready():
	# 只连接 ddianArea2D 检测区域信号
	if ddian_detection:
		ddian_detection.body_entered.connect(_on_ddian_area_2d_body_entered)
		print("ddian检测区域已连接")
	else:
		push_error("未找到ddian检测区域")
	
	# 初始隐藏背景
	if background:
		background.visible = false
		print("背景初始状态: 隐藏")
	else:
		push_warning("未找到背景节点")
	
	# 初始隐藏天数字体动画
	if day_animation:
		day_animation.visible = false
		day_animation.stop()
		print("天数字体动画初始状态: 隐藏")
	
	# 初始化事件池
	reset_event_pool()
	
	# 调试信息
	print("事件触发器初始化完成")
	print("ddian检测区域: ", "存在" if ddian_detection else "未找到")
	print("Area2D区域: ", "存在" if area2d_detection else "未找到")
	print("背景: ", "存在" if background else "未找到")
	print("天数字体动画: ", "存在" if day_animation else "未找到")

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

# 生成事件
func spawn_event(event_id: int):
	if current_event:
		current_event.queue_free()
		current_event = null
	
	var scene_path = EVENT_SCENE_PATH % event_id
	if ResourceLoader.exists(scene_path):
		var event_scene = load(scene_path)
		current_event = event_scene.instantiate()
		
		# 添加到场景并设置位置
		get_parent().add_child(current_event)
		current_event.global_position = event_spawn_position
		
		# 确保事件显示在最上层
		current_event.z_index = 100
		current_event.z_as_relative = false
		
		# 将事件节点移动到所有其他节点之上
		get_parent().move_child(current_event, get_parent().get_child_count() - 1)
		
		print("已生成事件: ", event_id)
		
		# 设置事件完成回调
		if current_event.has_method("set_on_completed"):
			current_event.set_on_completed(Callable(self, "_on_event_completed"))
		else:
			push_warning("事件场景没有设置完成回调方法")
	else:
		push_error("事件场景不存在: " + scene_path)

# 事件完成回调
func _on_event_completed():
	print("事件已完成")
	refresh_event_system()

# 处理天数字体动画播放
func _handle_day_animation():
	if day_animation:
		# 确保动画在事件之下
		day_animation.z_index = 0
		
		# 显示动画节点
		day_animation.visible = true
		
		# 重置动画状态
		day_animation.set_frame(0)
		day_animation.play()
		print("天数字体动画开始播放")
		
		# 创建2秒定时器
		var timer = get_tree().create_timer(2.0)
		await timer.timeout
		
		# 停止动画并隐藏节点
		day_animation.stop()
		day_animation.visible = false
		print("天数字体动画播放2秒后隐藏")
	else:
		push_warning("未找到天数字体动画节点")

# 玩家进入 ddianArea2D 区域时触发
func _on_ddian_area_2d_body_entered(body: Node):
	# 检查事件处理状态
	if event_processing:
		print("事件正在处理中，跳过触发")
		return
		
	# 检查冷却状态
	if detection_cooldown:
		print("检测区域处于冷却状态，跳过触发")
		return
	
	if body is CharacterBody2D and !event_active:
		# 设置事件处理状态
		event_processing = true
		print("开始处理事件")
		
		# 设置冷却状态
		detection_cooldown = true
		event_active = true
		print("玩家进入ddianArea2D区域")
		
		# 立即禁用两个检测区域
		if ddian_detection:
			ddian_detection.set_deferred("monitoring", false)
			print("ddian检测区域已禁用")
		
		if area2d_detection:
			area2d_detection.set_deferred("monitoring", false)
			print("Area2D区域已禁用")
		
		# 1. 传送玩家
		body.global_position = teleport_position
		print("玩家传送到: ", teleport_position)
		
		# 2. 显示背景
		if background:
			background.visible = true
			print("背景已显示")
		else:
			push_warning("无法显示背景，节点未找到")
		
		# 3. 生成事件
		spawn_event(get_random_event())
		
		# 4. 播放天数字体动画
		_handle_day_animation()
	else:
		print("进入的物体不是玩家或事件已激活")

# 全局刷新函数
func global_refresh_event_trigger():
	refresh_event_system()
