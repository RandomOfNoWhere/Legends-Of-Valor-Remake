## HTMLDebugger.gd
## Attach to any node to export its variables to HTML on demand
#
extends Node
#
#@export var export_key: String = "ui_accept"	# Change to any input action
#@export var output_path: String = "user://debug_export.html"
#
#func _ready():
	#print("HTML Debugger ready. Press '%s' to export." % export_key)
#
#func _input(event):
	#if event.is_action_pressed(export_key):
		#export_to_html()
		#get_viewport().set_input_as_handled()
#
## Main function: Export all variables to HTML
#func export_to_html(path: String = output_path) -> void:
	#var file = FileAccess.open(path, FileAccess.WRITE)
	#if not file:
		#push_error("Failed to open file for writing: %s" % path)
		#return
#
	#var html = _generate_html()
	#file.store_string(html)
	#file.close()
#
	#var full_path = ProjectSettings.globalize_path(path)
	#print("Exported debug HTML to: %s" % full_path)
	#OS.shell_open(full_path.get_base_dir())	# Optional: open folder
#
## Generate full HTML page
#func _generate_html() -> String:
	#var title = "%s Debug Export" % get_parent().name
	#var timestamp = Time.get_datetime_string_from_system()
#
	#var body = "<h1>%s</h1>\n" % title
	#body += "<p><em>Exported at: %s</em></p>\n" % timestamp
	#body += "<pre style='background:#f4f4f4; padding:15px; border:1px solid #ddd; font-family:monospace;'>\n"
#
	#body += _format_object(self, 0)
#
	#body += "</pre>"
#
	#return """<!DOCTYPE html>
#<html>
#<head>
	#<meta charset="utf-8">
	#<title>%s</title>
	#<style>
		#body { font-family: system-ui, sans-serif; margin: 2rem; background: #fafafa; }
		#pre { overflow-x: auto; }
		#.indent { margin-left: 1.5em; }
		#.key { color: #d73a49; font-weight: bold; }
		#.string { color: #032f62; }
		#.number { color: #005cc5; }
		#.bool { color: #d73a49; }
		#.null { color: #999; font-style: italic; }
	#</style>
#</head>
#<body>
	#%s
#</body>
#</html>""" % [title, body]
#
## Recursively format any value with indentation
#func _format_object(obj: Variant, depth: int) -> String:
	#var indent = "\t".repeat(depth)
	#var next_indent = "\t".repeat(depth + 1)
#
	#if obj == null:
		#return "<span class='null'>null</span>"
#
	#var type = typeof(obj)
	#match type:
		#TYPE_NIL:
			#return "<span class='null'>null</span>"
		#TYPE_BOOL:
			#return "<span class='bool'>%s</span>" % obj
		#TYPE_INT, TYPE_FLOAT:
			#return "<span class='number'>%s</span>" % obj
		#TYPE_STRING:
			#return "<span class='string'>\"%s\"</span>" % obj   # ← FIXED
		#TYPE_ARRAY:
			#if obj.is_empty():
				#return "[]"
			#var s = "[\n"
			#for i in obj.size():
				#s += next_indent + "\t[%d]: %s" % [i, _format_object(obj[i], depth + 2)]
				#if i < obj.size() - 1:
					#s += ","
				#s += "\n"
			#s += next_indent + "]"
			#return s
		#TYPE_DICTIONARY:
			#if obj.is_empty():
				#return "{}"
			#var s = "{\n"
			#var keys = obj.keys()
			#for i in keys.size():
				#var k = keys[i]
				#var v = obj[k]
				#var key_str = _format_value(k)
				#s += next_indent + "\t<span class='key'>%s</span>: %s" % [key_str, _format_object(v, depth + 2)]
				#if i < keys.size() - 1:
					#s += ","
				#s += "\n"
			#s += next_indent + "}"
			#return s
		#TYPE_OBJECT:
			#if obj.has_method("_to_string") and obj != self:
				#return str(obj)
			#var obj_class = obj.get_class() if obj.has_method("get_class") else "Object"
			#var s = "<%s> {\n" % obj_class
			#for prop in obj.get_property_list():
				#var name = prop.name
				#if name.begins_with("__") or name.begins_with("script") or name == "DynamicObject":
					#continue
				#if not obj.has_method("get") or (obj.get(name) == null and not (prop.usage & PROPERTY_USAGE_STORAGE)):
					#continue
				#var value = obj.get(name)
				#s += next_indent + "\t<span class='key'>%s</span>: %s\n" % [name, _format_object(value, depth + 2)]
			#s += next_indent + "}"
			#return s
		#_:
			#return "<span class='string'>%s</span>" % str(obj)
#
## Format simple values (for dict keys, etc.)
#func _format_value(val: Variant) -> String:
	#match typeof(val):
		#TYPE_STRING:
			#return '"%s"' % val
		#TYPE_INT, TYPE_FLOAT:
			#return "<span class='number'>%s</span>" % val
		#_:
			#return str(val)
