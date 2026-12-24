extends SceneTree
var farm
var shots = DisplayServer.get_name() != "headless"

func _initialize():
	call_deferred("test")

func tap(p):
	for down in [true,false]:
		var e = InputEventScreenTouch.new()
		e.position = p
		e.pressed = down
		if shots:
			Input.parse_input_event(e)
		else:
			var click = InputEventMouseButton.new()
			click.button_index = MOUSE_BUTTON_LEFT
			click.position = p
			click.pressed = down
			root.push_input(click,true)
		await process_frame
		await process_frame

func shot(n):
	if shots:
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://"+str(n)+".png")

func enter():
	change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
	await scene_changed
	farm = current_scene
	await process_frame
	await shot("menu")
	await tap(Vector2(640,484))
	assert(farm.started)

func test():
	if not OS.get_cmdline_user_args().has("isolated"):
		quit(2)
		return
	await enter()
	assert(farm.ledger.step==0)
	await tap(Vector2(75,340))
	assert(farm.world.scale.x>1.)
	await tap(Vector2(75,420))
	for i in 11:
		if i in [6,7,8]:
			await enter()
		assert(farm.ledger.step==i%8)
		if i==7:
			assert(farm.ledger.coins==120)
		if i==8:
			assert(farm.ledger.coins==40 and farm.ledger.pump)
		await shot(i)
		await tap(Vector2(198,650))
		if i==10:
			assert(farm.duration==3.)
		if farm.running:
			for k in 21:
				farm._process(farm.duration/20.)
				if i==5 or k==9:
					await process_frame
				if k==9:
					await shot(str(i)+"mid")
				if not farm.running:
					break
			assert(not farm.running)
	print("PASS: entry, zoom, touch loop, reload, sale, upgrade, faster irrigation")
	quit()
