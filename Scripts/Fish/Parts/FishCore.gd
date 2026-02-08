extends Node2D
class_name FishCore

@onready var core_scene = preload("res://Scenes/Fish/Player/Core.tscn");
@export var config: FishCoreConfig;

var core_line: Line2D;

func _ready() -> void:
	create();

func create() -> void:
	if !core_line:
		core_line = core_scene.instantiate();
		for i in config.length:
			core_line.add_point(Vector2.ZERO);
		add_child(core_line);

func move(shift: Vector2) -> void:
	core_line.points[0] += shift;
	
func teleport(position: Vector2) -> void:
	for i in range(0, core_line.points.size()):
		core_line.points[i] = position;
	
func head_position() -> Vector2:
	return core_line.points[0];

func get_points():
	return core_line.points;

func apply_angle_constrain(pts: PackedVector2Array, max_angle: float, radius: float) -> void:
	for i in range(2, pts.size()):
		var a := pts[i - 2];
		var b := pts[i - 1];
		var c := pts[i];

		var dir1 := (b - a).normalized();
		var dir2 := (c - b).normalized();

		var angle := dir1.angle_to(dir2);

		if abs(angle) > max_angle:
			var clamped_angle = clamp(angle, -max_angle, max_angle);
			var correction = clamped_angle - angle;

			var t := float(i) / float(pts.size() - 1);
			var strength = lerp(1.0, 0.1, t * t);

			dir2 = dir2.rotated(correction * strength);
			pts[i] = b + dir2 * radius;

func process_line() -> void:
	var pts := core_line.points;
	
	for i in range(1, pts.size()):
		pts[i] = pts[i - 1] + (pts[i] - pts[i - 1]).limit_length(config.radius);

	apply_angle_constrain(pts, deg_to_rad(config.bend_angle), config.radius);

	core_line.points = pts;
