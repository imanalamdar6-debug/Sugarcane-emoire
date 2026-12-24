extends RefCounted

var step := 0
var coins := 0
var pump := false
var path := "user://farm.dat"

func restore():
	if FileAccess.file_exists(path):
		var data = FileAccess.get_file_as_bytes(path)
		if data.size() == 6 and data[0] <= 7:
			step = data[0]
			coins = data.decode_u32(1)
			pump = bool(data[5])

func advance():
	var old = [step,coins,pump]
	match step:
		6:
			coins += 120
			step = 0 if pump else 7
		7:
			if coins < 80:
				return false
			coins -= 80
			pump = true
			step = 0
		_:
			step += 1
	var f = FileAccess.open(path+".new",FileAccess.WRITE)
	if f:
		f.store_8(step)
		f.store_32(coins)
		f.store_8(int(pump))
		f.flush()
		var valid = f.get_error() == OK
		f.close()
		if valid and DirAccess.rename_absolute(path+".new",path) == OK:
			return true
	step = old[0]
	coins = old[1]
	pump = old[2]
	return false
