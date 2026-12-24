extends Node2D

const ACTIONS = ["شخم زمین","کاشت قلمه","آبیاری","رشد نیشکر","برداشت","حمل به باسکول","فروش بار","خرید پمپ"]
const GOALS = ["زمین را برای کشت آماده کن","قلمه‌ها را در شیارها بکار","آب کانال را به مزرعه برسان","از جوانه تا ساقهٔ رسیده","نیشکر را بچین و تریلی را پر کن","بار را برای فروش به باسکول ببر","۲ تن نیشکر را به ۱۲۰ سکه بفروش","با ۸۰ سکه زمان آبیاری را نصف کن"]
const TIMES = [3.,2.5,6.,7.,4.,7.,0.,0.]
var ledger = preload("res://Ledger.gd").new()
var world = preload("res://Landscape.gd").new()
var hud = preload("res://Hud.gd").new()
var running = false
var elapsed = 0.
var duration = 0.
var started = false
var drag = false

func _ready():
	if OS.is_debug_build() and OS.get_cmdline_user_args().has("isolated"):
		ledger.path = "user://test.dat"
	ledger.restore()
	add_child(world)
	add_child(hud)
	hud.build()
	hud.action.pressed.connect(act)
	hud.plus.pressed.connect(zoom.bind(0.2))
	hud.minus.pressed.connect(zoom.bind(-0.2))
	refresh()
	hud.menu(ledger.step != 0 or ledger.coins > 0)

func refresh():
	world.stage = ledger.step
	world.progress = 0.
	world.queue_redraw()
	hud.action.text = ACTIONS[ledger.step]
	hud.goal.text = GOALS[ledger.step]
	hud.balance.text = hud.fa(ledger.coins)+" سکه    •    "+("۲ تن" if ledger.step in [5,6] else "بار خالی")
	hud.title.text = "قطعهٔ یک    •    "+("پمپ سریع" if ledger.pump else "شوشتر")

func act():
	if not started:
		started = true
		hud.show_game()
		refresh()
		return
	if running:
		return
	duration = TIMES[ledger.step]
	if ledger.step == 2 and ledger.pump:
		duration *= 0.5
	elapsed = 0
	running = true
	hud.action.disabled = true
	if ledger.step == 5:
		zoom(-2)
	if duration == 0:
		finish()

func finish():
	running = false
	hud.action.disabled = false
	var before = ledger.step
	var success = ledger.advance()
	refresh()
	if not success:
		hud.goal.text = "ذخیره نشد، دوباره تلاش کن"
	elif before == 6:
		hud.title.text = "فروش موفق    •    ۱۲۰ سکه"
	elif before == 7:
		hud.goal.text = "پمپ نصب شد، کشت بعدی را شروع کن"

func _process(delta):
	world.clock += delta
	if running:
		elapsed += delta
		world.progress = min(1.,elapsed/duration)
		hud.action.text = ACTIONS[ledger.step]+"   "+hud.fa(int(world.progress*100))+"٪"
		if elapsed >= duration:
			finish()
	world.queue_redraw()

func zoom(amount):
	world.scale = Vector2.ONE*clamp(world.scale.x+amount,1.,2.)
	world.position = Vector2(640,360)*(1.-world.scale.x)

func _unhandled_input(event):
	if not started:
		return
	if event is InputEventMouseButton:
		if event.button_index == 1:
			drag = event.pressed
		elif event.pressed:
			zoom(0.2 if event.button_index == 4 else -0.2)
	elif event is InputEventMouseMotion and drag and event.button_mask & 1:
		world.position = (world.position+event.relative).clamp(Vector2(1280,720)*(1.-world.scale.x),Vector2.ZERO)

func _notification(what):
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		drag = false
