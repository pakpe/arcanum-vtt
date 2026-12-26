extends SceneTree

func _initialize():
	var args = OS.get_cmdline_user_args()
	if args.size()!=2 or not args[0].is_absolute_path() or args[1] not in ["2d","3d"]:
		printerr("Expected absolute path and 2d or 3d")
		quit(2)
		return
	var folder = args[0]
	if DirAccess.dir_exists_absolute(folder) or DirAccess.make_dir_recursive_absolute(folder)!=OK:
		printerr("Choose a new writable directory")
		quit(2)
		return
	var flat = args[1]=="2d"
	var kind = "Node2D" if flat else "Node3D"
	var config = 'config_version=5\n[application]\nconfig/name="Orbit Demo"\nrun/main_scene="res://main.tscn"\n[rendering]\nrenderer/rendering_method="gl_compatibility"\n'
	var scene = '[gd_scene load_steps=2 format=3]\n[ext_resource path="res://main.gd" type="Script" id="1"]\n[node name="Main" type="'+kind+'"]\nscript = ExtResource("1")\n'
	var code = """extends Node2D
func _ready():
	position = get_viewport_rect().size/2

func _draw():
	draw_circle(Vector2.ZERO,22,Color.CORNFLOWER_BLUE)

func _physics_process(delta):
	var axis = Input.get_vector("ui_left","ui_right","ui_up","ui_down")
	position = (position+axis*240*delta).clamp(Vector2.ONE*22,get_viewport_rect().size-Vector2.ONE*22)
"""
	if not flat:
		code = """extends Node3D
var player = MeshInstance3D.new()

func _ready():
	player.mesh = BoxMesh.new()
	add_child(player)
	var light = DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-50,-35,0)
	add_child(light)
	var camera = Camera3D.new()
	add_child(camera)
	camera.position = Vector3(0,6,8)
	camera.look_at(Vector3.ZERO)
	camera.current = true

func _physics_process(delta):
	var axis = Input.get_vector("ui_left","ui_right","ui_up","ui_down")
	player.position = (player.position+Vector3(axis.x,0,axis.y)*4*delta).clamp(Vector3(-3,0,-3),Vector3(3,0,3))
"""
	var files = {"main.gd":code,"main.tscn":scene,"project.godot":config}
	for key in files:
		var file = FileAccess.open(folder.path_join(key),FileAccess.WRITE)
		if file==null:
			quit(1)
			return
		file.store_string(files[key])
		file.close()
	print("CREATED ",args[1])
	quit()
