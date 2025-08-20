extends Node

# 添加状态变化信号
signal days_changed
signal finance_changed
signal sovereignty_changed
signal pressure_changed

# 游戏状态变量
var finance = 10  # 相当于5.0 (0-20范围)
var sovereignty = 10  # 相当于5.0 (0-20范围)
var pressure = 5  # 0-10范围保持不变
var days = 0

# 当修改天数时调用此函数
func set_days(value):
	days = value
	emit_signal("days_changed")
	print("天数变化信号已发出: ", days)
	
	# 使用call_deferred确保安全调用游戏结束检查
	call_deferred("check_game_over")

# 安全设置财政值 - 使用0-20范围
func set_finance(value: int):
	finance = clamp(value, 0, 20)
	emit_signal("finance_changed")
	print("财政值更新为: ", finance, " (相当于", finance/2.0, ")")
	call_deferred("check_game_over")

# 安全设置主体值 - 使用0-20范围
func set_sovereignty(value: int):
	sovereignty = clamp(value, 0, 20)
	emit_signal("sovereignty_changed")
	print("主体值更新为: ", sovereignty, " (相当于", sovereignty/2.0, ")")
	call_deferred("check_game_over")

# 安全设置压力值 - 保持0-10范围
func set_pressure(value: int):
	pressure = clamp(value, 0, 10)
	emit_signal("pressure_changed")
	print("压力值更新为: ", pressure)
	call_deferred("check_game_over")

# 增加天数
func add_day():
	set_days(days + 1)

# 重置游戏状态到初始值
func reset_game():
	set_finance(10)  # 相当于5.0
	set_sovereignty(10)  # 相当于5.0
	set_pressure(5)  # 保持5
	set_days(0)

# 检查游戏结束条件
func check_game_over():
	# 确保我们在主线程中
	if not is_inside_tree():
		push_warning("Global节点不在场景树中，无法检查游戏结束条件")
		return
	
	print("检查游戏结束条件: 天数=", days, " 财政=", finance, " (相当于", finance/2.0, ")", " 主体=", sovereignty, " (相当于", sovereignty/2.0, ")", " 压力=", pressure)
	
	# 条件1: 财政和主体同时>=20 -> 完美结局 (相当于10.0)
	if finance >= 20 and sovereignty >= 20:
		change_scene_safe("res://event/end/win.tscn")
		return
	
	# 条件2: 财政>=20 -> 财政胜利 (相当于10.0)
	if finance >= 20:
		change_scene_safe("res://event/end/caizhingwin.tscn")
		return
	
	# 条件3: 主体>=20 -> 主体胜利 (相当于10.0)
	if sovereignty >= 20:
		change_scene_safe("res://event/end/zhutiwin.tscn")
		return
	
	# 条件4: 财政<=0 -> 财政失败 (相当于0.0)
	if finance <= 0:
		change_scene_safe("res://event/end/caizhinglose.tscn")
		return
	
	# 条件5: 主体<=0 -> 主体失败 (相当于0.0)
	if sovereignty <= 0:
		change_scene_safe("res://event/end/zhutilose.tscn")
		return
	
	# 条件6: 双方同时<=0 -> 随机失败 (相当于0.0)
	if finance <= 0 and sovereignty <= 0:
		if randi() % 2 == 0:
			change_scene_safe("res://event/end/caizhinglose.tscn")
		else:
			change_scene_safe("res://event/end/zhutilose.tscn")
		return
	
	# 条件7: 天数>=11 -> 平庸结局
	if days >= 11:
		change_scene_safe("res://event/end/pingyong.tscn")
		return

# 安全切换场景方法
func change_scene_safe(scene_path: String):
	# 确保我们在主线程中
	if not is_inside_tree():
		push_warning("Global节点不在场景树中，无法切换场景")
		return
	
	# 确保场景树存在
	if get_tree():
		print("切换到场景: ", scene_path)
		get_tree().change_scene_to_file(scene_path)
	else:
		push_error("无法获取场景树，无法切换场景")
