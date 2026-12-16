extends MeshInstance3D


func _exit_tree():
	# Godot 4.3's dummy renderer can release the RID before the instance
	# queries its surface count during teardown. Detach while both are alive.
	if DisplayServer.get_name() == "headless":
		mesh = null
