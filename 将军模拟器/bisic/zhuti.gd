extends HBoxContainer

# 预加载纹理资源
var full_zhuti = preload("res://source/zhuti/1zhuti.aseprite")
var half_zhuti = preload("res://source/zhuti/0.5zhuti.aseprite")
var empty_zhuti = preload("res://source/zhuti/0zhuti.aseprite")

func _ready():
	# 初始更新显示
	update_display()
	
	# 连接主体变化信号
	Global.sovereignty_changed.connect(update_display)

# 更新主体值显示
func update_display():
	# 获取主体值 (0-20范围)
	var value = Global.sovereignty
	
	# 确保有10个子节点
	if get_child_count() < 10:
		push_warning("需要10个子节点用于主体值显示")
		return
	
	# 更新所有子节点
	for i in range(10):
		var child = get_child(i)
		if child is TextureRect:
			# 每个图标对应2个单位值 (0-20范围)
			# 完整图标: 2个单位
			# 半图标: 1个单位
			# 空图标: 0个单位
			
			# 计算当前图标的起始值
			var start_value = i * 2
			
			if value >= start_value + 2:
				# 显示完整主体图标
				child.texture = full_zhuti
			elif value >= start_value + 1:
				# 显示半主体图标
				child.texture = half_zhuti
			else:
				# 显示空主体图标
				child.texture = empty_zhuti
