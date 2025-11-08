## Serializes KDLNode objects back to KDL text format
class_name KDLWriter
extends RefCounted

var indent_string: String = "    " # 4 spaces
var current_indent: int = 0


func _init(indent: String = "    ") -> void:
	indent_string = indent


func escape_string(s: String) -> String:
	var result := ""
	for i in range(s.length()):
		var c := s[i]
		match c:
			"\n":
				result += "\\n"
			"\r":
				result += "\\r"
			"\t":
				result += "\\t"
			"\\":
				result += "\\\\"
			'"':
				result += '\\"'
			_:
				result += c
	return result


func needs_quoting(s: String) -> bool:
	if s.is_empty():
		return true

	# Reserved keywords must be quoted
	if s in ["true", "false", "null", "inf", "-inf", "nan"]:
		return true

	# Check if it's a valid identifier
	# First character restrictions
	var first := s[0]
	if first.is_valid_int():
		return true

	# Check for special characters that require quoting
	for c in s:
		if not (c.is_valid_identifier() or c in "+-._"):
			return true

	return false


func format_value(value: Variant) -> String:
	match typeof(value):
		TYPE_STRING:
			var s: String = value
			if needs_quoting(s):
				return '"' + escape_string(s) + '"'
			return s

		TYPE_INT, TYPE_FLOAT:
			# Check for special float values
			if value is float:
				if is_inf(value):
					return "#inf" if value > 0 else "#-inf"
				if is_nan(value):
					return "#nan"
			return str(value)

		TYPE_BOOL:
			return "#true" if value else "#false"

		TYPE_NIL:
			return "#null"

		_:
			# For other types, convert to string and quote
			return '"' + escape_string(str(value)) + '"'


func write_node(node: KDLNode, indent: int = 0) -> String:
	var lines: Array[String] = []
	var line := ""

	# Add indentation
	for i in range(indent):
		line += indent_string

	# Add type annotation if present
	if node.type_annotation != "":
		line += "(" + node.type_annotation + ")"

	# Add node name
	if needs_quoting(node.name):
		line += '"' + escape_string(node.name) + '"'
	else:
		line += node.name

	# Add arguments
	for arg in node.arguments:
		line += " " + format_value(arg)

	# Add properties
	for key in node.properties.keys():
		var prop_key := key if not needs_quoting(key) else '"' + escape_string(key) + '"'
		line += " " + prop_key + "=" + format_value(node.properties[key])

	# Add children if present
	if not node.children.is_empty():
		line += " {"
		lines.append(line)

		# Write each child
		for child in node.children:
			lines.append(write_node(child, indent + 1))

		# Close children block
		var close_line := ""
		for i in range(indent):
			close_line += indent_string
		close_line += "}"
		lines.append(close_line)
	else:
		lines.append(line)

	return "\n".join(lines)


func write(nodes: Array) -> String:
	var lines: Array[String] = []

	for node in nodes:
		if node is KDLNode:
			lines.append(write_node(node, 0))

	return "\n".join(lines)
