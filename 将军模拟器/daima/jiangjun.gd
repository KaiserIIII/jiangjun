extends CharacterBody2D

# 可调整的移动速度（像素/秒）
@export var move_speed: float = 200.0

# 目标位置
var target_position: Vector2 = Vector2.ZERO
# 是否正在移动
var is_moving: bool = false
# 精灵节点引用 - 使用更可靠的方式获取
var sprite: Sprite2D = null

# 调试用 - 可视化翻转方向
var debug_text: Label = null

func _ready():
	# 初始目标位置设为当前位置
	target_position = global_position
	
	# 查找精灵节点 - 更健壮的方法
	find_sprite_node()
	
# 查找精灵节点
func find_sprite_node():
	# 方法1: 按类型查找
	for child in get_children():
		if child is Sprite2D:
			sprite = child
			print("找到精灵节点: ", child.name)
			return

# 创建调试文本
func create_debug_text():
	debug_text = Label.new()
	debug_text.name = "DebugText"
	debug_text.position = Vector2(10, 10)
	debug_text.z_index = 100
	debug_text.add_theme_font_size_override("font_size", 20)
	add_child(debug_text)

func _input(event):
	# 检测鼠标左键点击
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		# 获取点击位置（转换为全局坐标）
		target_position = get_global_mouse_position()
		is_moving = true
		
		# 更新调试信息
		update_debug_info("点击位置: " + str(target_position))
		
		# 根据点击位置立即翻转角色
		if sprite:
			update_flip_based_on_click(target_position)
		else:
			print("尝试翻转时精灵节点为空")

# 根据点击位置更新翻转方向
func update_flip_based_on_click(click_position: Vector2):
	# 计算点击位置相对于角色的方向
	var relative_click = click_position - global_position
	

	# 如果点击位置在角色左侧
	if relative_click.x < 0:
		# 翻转角色向左
		sprite.flip_h = true
		update_debug_info("面向左")
	# 如果点击位置在角色右侧
	else:
		# 翻转角色向右
		sprite.flip_h = false
		update_debug_info("面向右")

# 更新调试信息
func update_debug_info(text: String):
	if debug_text:
		debug_text.text = text
	print(text)

func _physics_process(delta):
	# 如果正在移动
	if is_moving:
		# 计算当前位置到目标位置的方向向量
		var direction = global_position.direction_to(target_position)
		
		# 计算到目标的距离
		var distance_to_target = global_position.distance_to(target_position)
		
		# 如果距离很小（到达目标）
		if distance_to_target < 5.0:
			# 停止移动
			velocity = Vector2.ZERO
			is_moving = false
		else:
			# 计算移动速度向量
			velocity = direction * move_speed
	
	# 根据移动方向翻转精灵
	if sprite and velocity.length() > 0:
		# 只在水平移动时翻转
		if abs(velocity.x) > 10:
			sprite.flip_h = velocity.x < 0
	
	# 移动角色
	if velocity != Vector2.ZERO:
		move_and_slide()
