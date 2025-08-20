extends Label

# 连接到全局脚本的天数变化信号
func _ready():
	print("天数标签初始化")
	
	# 初始设置文本
	update_days_text()
	
	# 尝试连接全局信号
	connect_to_global_signal()

# 连接到全局脚本的天数变化信号
func connect_to_global_signal():
	var global = get_node_or_null("/root/Global")
	if global:
		# 检查信号是否存在
		if global.has_user_signal("days_changed"):
			# 检查信号是否已连接
			if not global.days_changed.is_connected(update_days_text):
				# 连接信号
				if global.days_changed.connect(update_days_text) == OK:
					print("成功连接到全局days_changed信号")
				else:
					print("连接全局信号失败")
					# 添加定期检查定时器作为后备
					add_backup_timer()
			else:
				print("信号已连接")
		else:
			print("全局脚本缺少days_changed信号")
			# 添加定期检查定时器作为后备
			add_backup_timer()
	else:
		print("未找到全局脚本")
		# 添加定期检查定时器作为后备
		add_backup_timer()

# 当节点退出场景时断开连接
func _exit_tree():
	var global = get_node_or_null("/root/Global")
	if global and global.has_user_signal("days_changed") and global.days_changed.is_connected(update_days_text):
		global.days_changed.disconnect(update_days_text)
		print("断开全局信号连接")

# 更新天数文本
func update_days_text():
	var global = get_node_or_null("/root/Global")
	if global:
		# 直接尝试访问属性，如果不存在会返回null
		var days_value = global.get("days")
		if days_value != null:
			text = "天数：" + str(days_value)
			print("DayLabel: 更新天数显示: ", days_value)
			return
	
	# 如果无法获取天数，显示未知
	text = "天数：未知"
	print("DayLabel: 无法获取全局天数")

# 添加定期检查的定时器（备用）
func add_backup_timer():
	# 检查是否已存在定时器
	if has_node("BackupTimer"):
		print("已存在备用定时器")
		return
		
	var timer = Timer.new()
	timer.name = "BackupTimer"
	timer.wait_time = 0.5  # 每0.5秒检查一次
	timer.autostart = true
	timer.timeout.connect(update_days_text)
	add_child(timer)
	print("添加定期检查定时器")
