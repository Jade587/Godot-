extends Node2D


func _on_button_pressed() -> void:
	get_tree().change_scene_to_file("res://第一关.tscn")


func _on_button_2_pressed() -> void:
	get_tree().quit()


func _on_载入_pressed() -> void:
	get_tree().change_scene_to_file("res://载入菜单.tscn")
