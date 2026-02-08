extends Node2D
class_name FishBody

var core: FishCore;
var limbs: Array[FishLimb];

func spawn_core(core_config: FishCoreConfig) -> void:
	core = FishCore.new();
	core.config = core_config;
	get_parent().add_child(core);

func spawn_limb(limb_config: FishLimbConfig) -> void:
	var limb := FishLimb.new();
	limb.config = limb_config;
	limbs.push_back(limb);
	add_child(limb);

func _ready() -> void:
	pass;

func _process(_dt: float) -> void:
	if core:
		core.process_line();
		
		for limb in limbs:
			limb.process_line(core.get_points());
