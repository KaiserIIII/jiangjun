extends Sprite2D

# 玩家节点名称
const PLAYER_NAME = "CharacterBody2D"

# 检测区域节点
@onready var detection_area: Area2D = $DetectionArea

# 事件场景列表
var event_scenes = [
	"res://event/main/1.tscn",
	"res://event/main/2.tscn",
	"res://event/main/3.tscn",
	"res://event/main/4.tscn",
	"res://event/main/5.tscn"
]
var used_events = []
var current_event = null

# 天数字体动画节点
@onready var day_animation: AnimatedSprite2D = $%day  # 确保节点名为 "day"

func _ready():
	print("55gong节点初始化")
	
	# 确保检测区域存在
	if not detection_area:
		push_error("未找到检测区域节点！请添加Area2D子节点并命名为'DetectionArea'")
		return
	
	# 设置只检测玩家层（第1层）
	detection_area.collision_mask = 0
	detection_area.set_collision_mask_value(1, true)
	
	# 连接信号
	if detection_area.body_entered.connect(_on_gong_body_entered) != OK:
		push_error("无法连接body_entered信号")
	else:
		print("body_entered信号连接成功")
	
	# 初始化天数字体动画
	if day_animation:
		day_animation.visible = false
		day_animation.stop()
		print("天数字体动画初始化完成")
	else:
		push_warning("未找到天数字体动画节点")
	
	# 打印调试信息
	print("玩家名称: ", PLAYER_NAME)
	print("碰撞掩码: ", detection_area.collision_mask)

# 玩家进入区域时调用
func _on_gong_body_entered(body: Node2D) -> void:
	print("\n===== 检测到物体进入55gong区域 =====")
	print("时间: ", Time.get_time_string_from_system())
	print("进入物体: ", body.name, " 类型: ", body.get_class())
	
	# 简化检测 - 只检查类型
	if body is CharacterBody2D:
		print("玩家进入 - 触发事件")
		handle_player_entered(body)
	else:
		print("进入的物体不是玩家")

# 处理玩家进入事件
func handle_player_entered(player: CharacterBody2D):
	# 1. 增加全局天数
	increment_global_day()
	
	# 2. 重启检测区域
	reset_detection_areas()
	
	# 3. 播放天数字体动画
	handle_day_animation()
	
	# 4. 生成随机事件
	spawn_random_event()
	
	# 5. 打印成功消息
	print("55gong事件处理完成")

# 增加全局天数 (已修复)
func increment_global_day():
	print("===== 尝试增加全局天数 =====")
	var global = get_node_or_null("/root/Global")
	if global:
		print("找到全局节点: ", global)
		
		# 检查全局节点是否有days属性
		if "days" in global:
			global.days += 1
			print("天数增加成功: ", global.days)
			
			# 检查游戏结束
			if "check_game_over" in global:
				global.check_game_over()
		else:
			push_error("全局脚本缺少days属性")
	else:
		push_error("未找到全局脚本 - 天数无法增加")

# 重启检测区域
func reset_detection_areas():
	# 直接执行，不再检查游戏状态
	print("重置检测区域")
	
	# 这里调用您原有的重置函数
	var gover = get_node_or_null("/root/Node2D/Gover")
	if gover and "refresh_event_system" in gover:
		gover.refresh_event_system()
	
	var dian = get_node_or_null("/root/Node2D/殿")
	if dian and "refresh_event_system" in dian:
		dian.refresh_event_system()

# 处理天数字体动画播放
func handle_day_animation():
	# 直接执行，不再检查游戏状态
	print("===== 处理天数字体动画 =====")
	
	if day_animation:
		# 确保动画在最上层
		day_animation.z_index = 100
		day_animation.z_as_relative = false
		
		# 显示动画节点
		day_animation.visible = true
		print("天数字体动画已显示")
		
		# 重置动画状态
		day_animation.frame = 0
		day_animation.play()
		print("天数字体动画开始播放")
		
		# 创建2秒定时器
		var timer = Timer.new()
		timer.one_shot = true
		timer.wait_time = 2.0
		add_child(timer)
		timer.start()
		await timer.timeout
		
		# 停止动画并隐藏节点
		day_animation.stop()
		day_animation.visible = false
		print("天数字体动画播放2秒后隐藏")
		
		timer.queue_free()
	else:
		push_warning("未找到天数字体动画节点")

# 生成随机事件
func spawn_random_event():
	print("===== 生成随机事件 =====")
	
	# 如果所有事件都已使用过，重置列表
	if used_events.size() >= event_scenes.size():
		used_events = []
		print("所有事件已使用，重置事件列表")
	
	# 获取可用的事件索引
	var available_events = []
	for i in range(event_scenes.size()):
		if not used_events.has(i):
			available_events.append(i)
	
	if available_events.size() > 0:
		var random_index = available_events[randi() % available_events.size()]
		used_events.append(random_index)
		
		var scene_path = event_scenes[random_index]
		print("尝试加载场景: ", scene_path)
		
		if ResourceLoader.exists(scene_path):
			print("场景存在，正在加载...")
			var event_scene = load(scene_path)
			current_event = event_scene.instantiate()
			
			# 安全添加场景 - 检查场景树是否存在
			if is_inside_tree() and get_tree():
				# 添加到场景并设置位置
				get_tree().root.add_child(current_event)
				current_event.global_position = Vector2(893.0, 561.0)
				
				# 确保事件显示在最上层
				current_event.z_index = 100
				current_event.z_as_relative = false
				
				# 将事件节点移动到所有其他节点之上
				get_tree().root.move_child(current_event, get_tree().root.get_child_count() - 1)
				
				print("成功生成事件: ", scene_path)
			else:
				push_error("无法添加事件 - 场景树不存在")
		else:
			push_error("事件场景不存在: " + scene_path)
	else:
		print("没有可用的事件")

# 强制触发事件（测试用）
func force_trigger():
	print("===== 强制触发55gong事件 =====")
	# 创建虚拟玩家
	var dummy = CharacterBody2D.new()
	dummy.name = PLAYER_NAME
	
	# 添加碰撞体
	var collision = CollisionShape2D.new()
	collision.shape = RectangleShape2D.new()
	collision.shape.size = Vector2(10, 10)
	dummy.add_child(collision)
	
	if is_inside_tree() and get_tree():
		get_tree().root.add_child(dummy)
		dummy.global_position = detection_area.global_position if detection_area else global_position
	else:
		push_error("无法添加虚拟玩家 - 场景树不存在")
		return
	
	# 手动调用进入函数
	_on_gong_body_entered(dummy)
	
	# 移除虚拟玩家
	if is_inside_tree():
		await get_tree().create_timer(0.1).timeout
		dummy.queue_free()
