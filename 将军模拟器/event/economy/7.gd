extends Control

# 引用全局变量
var global

# 按钮配置：可以在编辑器中调整
@export var button1_finance: float = 1.0
@export var button1_sovereignty: float = -1.0
@export var button1_pressure: int = 1

@export var button2_finance: float = -1.0
@export var button2_sovereignty: float = 1.0
@export var button2_pressure: int = 1

@export var button3_finance: float = 0.0
@export var button3_sovereignty: float = 0.0
@export var button3_pressure: int = -1

# 使用 @onready 安全获取按钮引用
@onready var button1: Button = $Button
@onready var button2: Button = $Button2
@onready var button3: Button = $Button3

# 添加对事件面板根节点的引用
@onready var event_panel_root = get_parent()

func _ready():
	# 获取全局节点
	global = get_node("/root/Global")
	
	# 安全连接按钮信号
	if button1:
		button1.pressed.connect(_on_button_pressed)
	else:
		push_error("Button 节点未找到!")
	
	if button2:
		button2.pressed.connect(_on_button_2_pressed)
	else:
		push_error("Button2 节点未找到!")
	
	if button3:
		button3.pressed.connect(_on_button_3_pressed)
	else:
		push_error("Button3 节点未找到!")

# 根据当前压力调整基础值
func adjust_FS(base: float, P: int) -> float:
	if P == 0:    return base + 1.0   # 巅峰状态
	elif P <= 3:  return base + 0.5   # 轻度亢奋
	elif P <= 6:  return base         # 正常
	elif P <= 9:  return base - 0.5   # 决策疲劳
	else:         return base - 1.0   # 崩溃

# 通用按钮处理函数
func process_button_click(finance_base: float, sovereignty_base: float, pressure_change: int):
	# 应用压力调整
	var finance_change = adjust_FS(finance_base, global.pressure)
	var sovereignty_change = adjust_FS(sovereignty_base, global.pressure)
	
	# 更新全局数值
	global.finance += roundi(finance_change)
	global.sovereignty += roundi(sovereignty_change)
	global.pressure += pressure_change
	
	# 确保数值在合理范围内
	global.finance = clamp(global.finance, 0, 10)
	global.sovereignty = clamp(global.sovereignty, 0, 10)
	global.pressure = clamp(global.pressure, 0, 10)
	
	# 检查游戏状态
	global.check_game_over()
	
	# 删除整个事件面板（父节点）
	if event_panel_root:
		event_panel_root.queue_free()
	else:
		# 如果无法获取父节点，则删除当前节点作为后备方案
		queue_free()

# 按钮1点击处理
func _on_button_pressed():
	process_button_click(button1_finance, button1_sovereignty, button1_pressure)

# 按钮2点击处理
func _on_button_2_pressed():
	process_button_click(button2_finance, button2_sovereignty, button2_pressure)

# 按钮3点击处理
func _on_button_3_pressed():
	process_button_click(button3_finance, button3_sovereignty, button3_pressure)
