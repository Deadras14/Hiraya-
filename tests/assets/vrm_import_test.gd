extends Control

@onready var report_label: Label = $Panel/MarginContainer/ReportLabel


func _ready() -> void:
	var mtoon_exists := ResourceLoader.exists("res://addons/Godot-MToon-Shader/mtoon.gdshader")
	var vrm_exists := ResourceLoader.exists("res://addons/vrm/import_vrm.gd")
	var vrm_files := _find_vrm_files("res://assets")
	report_label.text = (
		"GODOT VRM & MTOON COMPATIBILITY CHECK (Godot 4.8)\n\n"
		+ "- Godot-MToon-Shader present: %s (MIT, compatible)\n" % str(mtoon_exists)
		+ "- godot-vrm importer present: %s (MIT, emits ext.is_null() at import_vrm.gd:40 on Godot 4.8)\n" % str(vrm_exists)
		+ "- Production .vrm character models in assets/: %d\n" % vrm_files.size()
		+ "- Note: vrm_samples/ excluded from production assets due to non-CC0/restricted sample licenses."
	)


func _find_vrm_files(path: String) -> Array[String]:
	var out: Array[String] = []
	var dir := DirAccess.open(path)
	if dir == null:
		return out
	dir.list_dir_begin()
	var name := dir.get_next()
	while name != "":
		if not name.begins_with("."):
			var full := path.path_join(name)
			if dir.current_is_dir():
				if name != "source_archives":
					out.append_array(_find_vrm_files(full))
			elif name.ends_with(".vrm"):
				out.append(full)
		name = dir.get_next()
	return out
