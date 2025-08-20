extends HBoxContainer

# 预加载纹理资源
var yali_full = preload("res://source/yali/1yali.aseprite")
var yali_empty = preload("res://source/yali/0yali.aseprite")

func _ready():
	# 确保有10个子节点（压力点）
	if get_child_count() < 10:
		push_warning("需要10个子节点用于压力显示")
		return
	
	# 初始更新显示
	update_pressure_display()
	
	# 正确连接全局信号（Godot 4.x语法）
	Global.pressure_changed.connect(update_pressure_display)

# 更新压力显示
func update_pressure_display():
	var pressure_value = Global.pressure
	
	for i in range(get_child_count()):
		var child = get_child(i)
		if child is TextureRect:
			if i < pressure_value:
				child.texture = yali_full
			else:
				child.texture = yali_empty
