## Main KDL class providing static methods for parsing and writing KDL documents
class_name KDL
extends RefCounted


## Parse KDL text into an array of KDLNode objects
static func parse(text: String) -> Array[KDLNode]:
	var lexer := KDLLexer.new(text)
	var tokens := lexer.tokenize()
	var parser := KDLParser.new(tokens)
	return parser.parse()


## Write an array of KDLNode objects to KDL text
static func write(nodes: Array, indent: String = "    ") -> String:
	var writer := KDLWriter.new(indent)
	return writer.write(nodes)


## Parse KDL text into an array of Dictionary objects
static func parse_to_dict(text: String) -> Array:
	var nodes := parse(text)
	var result: Array = []
	for node in nodes:
		result.append(node.to_dict())
	return result


## Write an array of Dictionary objects to KDL text
static func write_from_dict(dicts: Array, indent: String = "    ") -> String:
	var nodes: Array[KDLNode] = []
	for dict_data in dicts:
		if dict_data is Dictionary:
			var node := KDLNode.from_dict(dict_data)
			if node:
				nodes.append(node)
	return write(nodes, indent)


## Parse a KDL file and return an array of KDLNode objects
static func parse_file(file_path: String) -> Array[KDLNode]:
	if not FileAccess.file_exists(file_path):
		push_error("File not found: " + file_path)
		return []

	var file := FileAccess.open(file_path, FileAccess.READ)
	if not file:
		push_error("Failed to open file: " + file_path)
		return []

	var text := file.get_as_text()
	file.close()

	return parse(text)


## Write an array of KDLNode objects to a KDL file
static func write_file(file_path: String, nodes: Array, indent: String = "    ") -> bool:
	var file := FileAccess.open(file_path, FileAccess.WRITE)
	if not file:
		push_error("Failed to open file for writing: " + file_path)
		return false

	var text := write(nodes, indent)
	file.store_string(text)
	file.close()

	return true


## Parse a KDL file into an array of Dictionary objects
static func parse_file_to_dict(file_path: String) -> Array:
	var nodes := parse_file(file_path)
	var result: Array = []
	for node in nodes:
		result.append(node.to_dict())
	return result


## Write an array of Dictionary objects to a KDL file
static func write_file_from_dict(file_path: String, dicts: Array, indent: String = "    ") -> bool:
	var nodes: Array[KDLNode] = []
	for dict_data in dicts:
		if dict_data is Dictionary:
			var node := KDLNode.from_dict(dict_data)
			if node:
				nodes.append(node)
	return write_file(file_path, nodes, indent)
