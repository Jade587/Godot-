extends Camera2D

@export var target_node: Node2D  # 在编辑器中拖拽赋值玩家节点
@export var lerp_speed: float = 10.0  # 平滑速度，越大越跟得紧

func _process(delta):
	if target_node:
		# 线性插值实现平滑跟随
		global_position = global_position.lerp(
			target_node.global_position,
			lerp_speed * delta
		)
