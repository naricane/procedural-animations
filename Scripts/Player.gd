extends Node2D
class_name Player

var normal_speed = 150;
var sneak_speed = 60;
var turn_speed = 120;

var fish_body: FishBody = FishBody.new();

var speed = 0;
var direction = 0;

var last_pos: Vector2

@onready var follow_head = $FollowHead;

func _ready():
	create_body();
	
func create_body() -> void:
	fish_body = FishBody.new();
	add_child(fish_body)
	
	var core_config = FishCoreConfig.new();
	core_config.radius = randf_range(10, 25);
	core_config.bend_angle = randf_range(10, 60);
	core_config.length = randi_range(5, 25);
	fish_body.spawn_core(core_config);
	
	fish_body.core.teleport(last_pos)
	
	for i in range(1, core_config.length - 1):
		if randi_range(0, 4) == 0:
			var limb = FishLimbConfig.new();
			limb.angle = randf_range(10, 300);
			limb.length = randi_range(3, 8);
			limb.radius = randf_range(10, 25);
			limb.core_anchor = i;
			limb.softness = randf_range(0.05, 0.3);
			
			if randi_range(0, 1):
				limb.up_direction = true;
			else:
				limb.up_direction = false;
				
			if randi_range(0, 1):
				limb.curly = true;
			else:
				limb.curly = false;
			
			fish_body.spawn_limb(limb);
			
			var limb2 = FishLimbConfig.new();
			limb2.angle = -limb.angle;
			limb2.length = limb.length;
			limb2.radius = limb.radius;
			limb2.core_anchor = limb.core_anchor;
			limb2.softness = limb.softness;
			limb2.up_direction = limb.up_direction;
			limb2.curly = limb.curly;
			fish_body.spawn_limb(limb2);

func _process(dt: float):
	if Input.is_action_just_pressed("Generate"):
		last_pos = fish_body.core.core_line.points[0]
		create_body();
	
	follow_head.global_position = fish_body.core.head_position();

	if Input.is_action_pressed("Right"):
		direction += turn_speed * dt;
	if Input.is_action_pressed("Left"):
		direction -= turn_speed * dt;
		
	var direction_rad = deg_to_rad(direction);
	
	if Input.is_action_pressed("Sneak"):
		speed = move_toward(speed, sneak_speed, 20.0 * dt);
	else:
		speed = move_toward(speed, normal_speed, 20.0 * dt);
	
	fish_body.core.move(Vector2(cos(direction_rad), sin(direction_rad)) * speed * dt);
