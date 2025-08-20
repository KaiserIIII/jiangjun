extends Node2D


func _on_button_pressed() -> void:
	var target_node = get_node("../gaozhi")  # 获取父节点下的gaozhi节点
	if target_node:
		target_node.visible = false  # 设置为不可见
	else:
		push_error("未找到名为'gaozhi'的节点")
