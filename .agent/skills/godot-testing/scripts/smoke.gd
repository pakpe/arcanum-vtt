extends SceneTree

func _initialize():
	call_deferred("check")

func check():
	var path = str(ProjectSettings.get_setting("application/run/main_scene",""))
	if path.is_empty() or change_scene_to_file(path)!=OK:
		printerr("Cannot load main scene")
		quit(1)
		return
	for i in 8:
		await process_frame
	if not is_instance_valid(current_scene):
		quit(1)
		return
	print("SCENE OK ",current_scene.scene_file_path)
	quit()
