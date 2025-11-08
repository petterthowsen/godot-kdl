## Represents a KDL node with name, optional type, arguments, properties, and children
class_name KDLNode
extends RefCounted

## Node name (required)
var name: String = ""

## Optional type annotation (e.g., "(string)" becomes "string")
var type_annotation: String = ""

## Ordered array of arguments (values)
var arguments: Array = []

## Dictionary of properties (key-value pairs)
var properties: Dictionary = {}

## Array of child KDLNode objects
var children: Array[KDLNode] = []


func _init(node_name: String = "", type_annot: String = "") -> void:
	name = node_name
	type_annotation = type_annot


## Convert this node to a Dictionary representation
func to_dict() -> Dictionary:
	var result := {
		"name": name,
	}

	if type_annotation != "":
		result["type"] = type_annotation

	if not arguments.is_empty():
		result["args"] = arguments.duplicate()

	if not properties.is_empty():
		result["props"] = properties.duplicate()

	if not children.is_empty():
		var children_array: Array = []
		for child in children:
			children_array.append(child.to_dict())
		result["children"] = children_array

	return result


## Create a KDLNode from a Dictionary representation
static func from_dict(data: Dictionary) -> KDLNode:
	if not data.has("name"):
		push_error("KDLNode dictionary must have 'name' key")
		return null

	var node := KDLNode.new(data["name"], data.get("type", ""))

	if data.has("args"):
		node.arguments = data["args"].duplicate()

	if data.has("props"):
		node.properties = data["props"].duplicate()

	if data.has("children"):
		for child_data in data["children"]:
			var child := from_dict(child_data)
			if child:
				node.children.append(child)

	return node


func _to_string() -> String:
	return "KDLNode(%s, args=%s, props=%s, children=%d)" % [name, arguments, properties, children.size()]
