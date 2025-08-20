extends Control

var music = preload("res://bisic/set.tscn")
var mu = preload("res://bisic/you.tscn")

func _on_button_3_pressed() -> void:
	SceneManager.change_scene(mu)


func _on_button_2_pressed() -> void:
	get_tree().quit()


func _on_button_pressed() -> void:
	SceneManager.change_scene(music)
