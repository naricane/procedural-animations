extends Line2D
class_name FishLimb

@onready var limb_scene := preload("res://Scenes/Fish/Player/Limb.tscn");
var line: Line2D;
var config: FishLimbConfig;
var smoothed_dir := Vector2.ZERO

func _ready():
	line = limb_scene.instantiate();
	for i in config.length:
		line.add_point(Vector2.ZERO);
	add_child(line);

func process_line(core_pts: PackedVector2Array) -> void:
	var pts := line.points;
	var anchor_idx := config.core_anchor;
	
	pts[0] = core_pts[anchor_idx];
	
	var core_dir := (core_pts[anchor_idx] - core_pts[anchor_idx - 1]).normalized();
	
	for i in range(1, pts.size()):
		var ratio := 1.0;
		if config.curly:
			ratio = float(i) / float(pts.size() - 1);
		
		var target_dir := core_dir.rotated(deg_to_rad(config.angle) * ratio);
		var ideal_pos = pts[i - 1] - target_dir * config.radius;;
		if config.up_direction:
			ideal_pos = pts[i - 1] + target_dir * config.radius;
		pts[i] = pts[i].lerp(ideal_pos, config.softness);
		pts[i] = pts[i - 1] + (pts[i] - pts[i - 1]).normalized() * config.radius;

	line.points = pts;
