# SceneManager.gd
extends Node

var scene_stack = []  # 存储场景历史记录

func change_scene(scene: PackedScene, save_current: bool = true):
	if save_current and get_tree().current_scene:
		# 保存当前场景到历史记录
		scene_stack.push_back(get_tree().current_scene.scene_file_path)
	
	# 切换场景
	get_tree().change_scene_to_packed(scene)

func go_back():
	if scene_stack.size() > 0:
		var previous_scene_path = scene_stack.pop_back()
		var scene = load(previous_scene_path)
		get_tree().change_scene_to_packed(scene)
	else:
		# 如果栈为空，则返回主菜单
		get_tree().change_scene_to_file("res://bisic/main.tscn")
