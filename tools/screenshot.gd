extends SceneTree

## Usage: godot --path . -s tools/screenshot.gd -- res://scenes/main.tscn screenshot.png
## Requires a real renderer (no --headless). On Linux, wrap with xvfb-run.

func _init() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	if args.size() != 2:
		printerr("Usage: godot --path . -s tools/screenshot.gd -- <scene_path> <output.png>")
		quit(1)
		return

	var scene_path: String = args[0]
	var output_path: String = args[1]

	# Load and instantiate the scene
	var scene: PackedScene = load(scene_path)
	if scene == null:
		printerr("Failed to load scene: ", scene_path)
		quit(1)
		return

	var instance: Node = scene.instantiate()
	get_root().add_child(instance)

	# Wait for the first frame to be drawn
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw

	# Capture and save
	var img: Image = get_root().get_texture().get_image()
	if img.is_empty():
		printerr("ERROR: Viewport image is empty. Are you running with --headless?")
		quit(1)
		return

	var full_path: String = ProjectSettings.globalize_path(output_path) if output_path.is_relative_path() else output_path
	var err: Error = img.save_png(full_path)
	if err != OK:
		printerr("ERROR: save_png failed: ", err)
		quit(1)
		return

	print("Saved %d x %d screenshot to %s" % [img.get_width(), img.get_height(), full_path])
	quit(0)
