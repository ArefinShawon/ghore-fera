extends SceneTree
## Extracts the few clips the game uses from the Quaternius Universal Animation Library
## (CC0) into a small AnimationLibrary resource. Run once:
##   godot --headless -s tools/make_anim_library.gd
## with UAL1_Standard.glb temporarily placed in assets/animations (not kept in the repo).

const CLIPS := ["Idle", "Walk", "Jog_Fwd", "Sprint", "Interact", "PickUp_Table"]
const LOOPED := ["Idle", "Walk", "Jog_Fwd", "Sprint"]
const SRC := "res://assets/animations/UAL1_Standard.glb"
const OUT := "res://assets/animations/avatar_anims.res"


func _init() -> void:
	var root: Node = (load(SRC) as PackedScene).instantiate()
	var ap: AnimationPlayer = root.find_children("*", "AnimationPlayer", true, false)[0]
	var lib := AnimationLibrary.new()
	for clip in CLIPS:
		var a: Animation = ap.get_animation(clip).duplicate()
		a.loop_mode = Animation.LOOP_LINEAR if clip in LOOPED else Animation.LOOP_NONE
		lib.add_animation(clip, a)
	var err := ResourceSaver.save(lib, OUT, ResourceSaver.FLAG_COMPRESS)
	print("saved ", OUT, " err=", err)
	root.free()
	quit(err)
