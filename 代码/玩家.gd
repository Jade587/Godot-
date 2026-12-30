extends CharacterBody2D

@export var speed: float = 100.0
@export var gravity: float = 1200.0
@export var jump_force: float = -450.0 * 1.2
@export var jump_count_max: int = 2 # 最大跳跃次数，2=二段跳
@export var second_jump_multiplier: float = 0.65 # 第二段跳跃倍率

# 冲刺参数
@export var dash_power: float = 1000.0
@export var dash_duration: float = 0.18
# 站立攻击持续时间
@export var attack_duration: float = 0.3
# 闪避参数
@export var skip_duration: float = 0.18
@export var skip_power: float = 1000.0

@onready var anim = $AnimatedSprite2D

var is_dashing: bool = false
var dash_timer: float = 0.0
var dash_dir: float = 1 # 1右，-1左，保存面朝方向

var is_attacking: bool = false
var attack_timer: float = 0.0

var jump_count: int = jump_count_max # 当前剩余跳跃次数

var is_skipping: bool = false
var skip_timer : float = 0.0
var skip_dir : float = 1


func _physics_process(delta):
	var x_axis = Input.get_axis("left", "right")

	# 优先更新面朝方向（走路时）
	if abs(x_axis) > 0.1:
		dash_dir = x_axis

	# ========== 状态优先级：冲刺 > 攻击 > 闪避 > 正常 ==========
	if is_dashing:
		dash_timer -= delta
		velocity.x = dash_dir * dash_power

		# 冲刺期间二段跳
		if Input.is_action_just_pressed("jump") and jump_count > 0:
			if jump_count == jump_count_max:
				velocity.y = jump_force
			else:
				velocity.y = jump_force * second_jump_multiplier
			jump_count -= 1

		if dash_timer <= 0:
			is_dashing = false

	elif is_attacking:
		attack_timer -= delta
		velocity.x = 0
		if attack_timer <= 0:
			is_attacking = false

	elif is_skipping:
		skip_timer -= delta
		velocity.x = skip_dir * skip_power
		# 如果你想闪避时也能跳，在这里加跳跃逻辑，不想就注释掉
		if Input.is_action_just_pressed("jump") and jump_count > 0:
			if jump_count == jump_count_max:
				velocity.y = jump_force
			else:
				velocity.y = jump_force * second_jump_multiplier
			jump_count -= 1
		if skip_timer <= 0:
			is_skipping = false

	else:
		# 正常状态
		if is_on_floor():
			jump_count = jump_count_max

		if not is_on_floor():
			velocity.y += gravity * delta
		else:
			velocity.y = 0

		velocity.x = x_axis * speed

		# Shift：有方向=冲刺，无方向=原地攻击
		if Input.is_action_just_pressed("dash"):
			if abs(x_axis) > 0.1:
				is_dashing = true
				dash_timer = dash_duration
				dash_dir = x_axis
			else:
				is_attacking = true
				attack_timer = attack_duration

		# 二段跳
		if Input.is_action_just_pressed("jump") and jump_count > 0:
			if jump_count == jump_count_max:
				velocity.y = jump_force
			else:
				velocity.y = jump_force * second_jump_multiplier
			jump_count -= 1

		# 【闪避触发】按下skip，使用当前面朝方向
		if Input.is_action_just_pressed("skip"):
			is_skipping = true
			skip_timer = skip_duration*1.15
			skip_dir = dash_dir*1.15


	move_and_slide()

	# ========== 动画 ==========
	if is_dashing:
		anim.play("冲刺攻击")
		anim.flip_h = dash_dir < 0
	elif is_attacking:
		anim.play("站立攻击")
		anim.flip_h = dash_dir < 0
	elif is_skipping:
		anim.play("闪避") # 记得在AnimatedSprite加上名叫闪避的动画
		anim.flip_h = skip_dir < 0
	elif not is_on_floor():
		if velocity.y < 0:
			anim.play("跳跃")
		else:
			anim.play("下落")
	elif abs(velocity.x) > 0.1:
		anim.play("跑步")
		anim.flip_h = dash_dir < 0
	else:
		anim.play("待机")
		
		
func _process(delta):
	if Input.is_action_just_pressed("restart"):
		get_tree().reload_current_scene()
