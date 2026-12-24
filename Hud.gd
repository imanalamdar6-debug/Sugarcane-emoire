extends CanvasLayer
var action = Button.new()
var plus = Button.new()
var minus = Button.new()
var title = Label.new()
var balance = Label.new()
var goal = Label.new()
var shade = ColorRect.new()
const FONT = preload("res://font.ttf")

func fa(n):
	var s = str(n)
	for i in 10:
		s = s.replace(str(i),"۰۱۲۳۴۵۶۷۸۹"[i])
	return s

func box(c):
	var b = StyleBoxFlat.new()
	b.bg_color = Color(c)
	b.set_corner_radius_all(22)
	b.shadow_size = 5
	b.shadow_color = Color("17251944")
	return b

func place(node,x,y,w,h,size,txt=""):
	if not node.is_inside_tree():
		add_child(node)
	node.text = ""
	node.add_theme_font_size_override("font_size",size)
	node.position = Vector2(x,y)
	node.custom_minimum_size = Vector2(w,h)
	node.size = Vector2(w,h)
	if node != plus and node != minus:
		node.add_theme_font_override("font",FONT)
	node.text = txt
	node.text_direction = Control.TEXT_DIRECTION_RTL
	if node is Label:
		node.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		node.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		node.add_theme_stylebox_override("normal",box("103c35f5"))
		node.add_theme_color_override("font_color",Color("fff4d6"))
	else:
		for state in ["normal","hover","pressed","disabled","focus"]:
			node.add_theme_stylebox_override(state,box("ffcb63" if state != "pressed" else "efab39"))
			node.add_theme_color_override("font_"+state+"_color",Color("123930"))
		node.add_theme_color_override("font_color",Color("123930"))
		node.focus_mode = Control.FOCUS_NONE

func build():
	add_child(shade)
	shade.size = Vector2(1280,720)
	shade.color = Color("06292177")
	place(plus,40,298,80,80,34,"+")
	place(minus,40,388,80,80,34,"−")
	place(balance,40,24,342,68,23)

func menu(saved):
	plus.hide()
	minus.hide()
	balance.hide()
	place(title,300,175,680,130,54,"امپراتوری نیشکر")
	place(goal,300,313,680,80,24,"الهام‌گرفته از کشت و صنعت امام خمینی شوشتر")
	place(action,470,445,340,86,30,"ادامهٔ بازی" if saved else "شروع کشت")

func show_game():
	shade.hide()
	plus.show()
	minus.show()
	balance.show()
	place(title,880,24,360,68,23)
	place(goal,390,606,850,88,26)
	place(action,40,606,335,88,26)
