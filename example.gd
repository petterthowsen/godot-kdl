extends Node

## Example usage of the KDL parser and writer


func _ready() -> void:
	print("=== KDL Parser and Writer Example ===\n")

	example_basic_parsing()
	print("\n" + "=".repeat(50) + "\n")

	example_with_dictionary()
	print("\n" + "=".repeat(50) + "\n")

	example_complex_document()
	print("\n" + "=".repeat(50) + "\n")

	example_roundtrip()


func example_basic_parsing() -> void:
	print("Example 1: Basic Parsing")
	print("-" * 30)

	var kdl_text := """
node1 "arg1" arg2=123
node2 {
    child1 "nested"
    child2 key="value"
}
"""

	print("Input KDL:")
	print(kdl_text)

	var nodes := KDL.parse(kdl_text)
	print("\nParsed %d nodes:" % nodes.size())
	for node in nodes:
		print("  - %s" % node)

	print("\nWriting back to KDL:")
	var output := KDL.write(nodes)
	print(output)


func example_with_dictionary() -> void:
	print("Example 2: Working with Dictionaries")
	print("-" * 30)

	var kdl_text := """
config version="1.0" {
    database host="localhost" port=5432 name="mydb"
    logging level="debug" file="app.log"
}
"""

	print("Input KDL:")
	print(kdl_text)

	# Parse to dictionary
	var dicts := KDL.parse_to_dict(kdl_text)
	print("\nParsed to Dictionary:")
	print(JSON.stringify(dicts, "  "))

	# Write from dictionary
	print("\nWriting from Dictionary:")
	var output := KDL.write_from_dict(dicts)
	print(output)


func example_complex_document() -> void:
	print("Example 3: Complex Document with All Features")
	print("-" * 30)

	var kdl_text := """
// This is a comment
package name="my-package" version="1.0.0" {
    // Dependencies with type annotations
    dependencies {
        (library)dep name="godot" version="4.0"
        (library)dep name="utils" version="2.1"
    }

    /* Multi-line comment
       spanning multiple lines */
    metadata {
        author "John Doe"
        license "MIT"
        tags "game" "godot" "kdl"
    }

    // Different number formats
    numbers {
        decimal 42
        hex 0xFF
        octal 0o755
        binary 0b1010
        float 3.14
        scientific 1.5e10
    }

    // Special values
    special {
        truth #true
        lies #false
        nothing #null
        infinity #inf
        not-a-number #nan
    }
}
"""

	print("Input KDL:")
	print(kdl_text)

	var nodes := KDL.parse(kdl_text)
	print("\nParsed successfully: %d top-level nodes" % nodes.size())

	print("\nWriting back:")
	var output := KDL.write(nodes)
	print(output)


func example_roundtrip() -> void:
	print("Example 4: Creating KDL from Code")
	print("-" * 30)

	# Create nodes programmatically
	var root := KDLNode.new("game")
	root.properties["title"] = "My Awesome Game"
	root.properties["version"] = "1.0"

	var player := KDLNode.new("player")
	player.arguments.append("PlayerOne")
	player.properties["health"] = 100
	player.properties["mana"] = 50
	root.children.append(player)

	var enemy := KDLNode.new("enemy")
	enemy.arguments.append("Goblin")
	enemy.properties["health"] = 30
	enemy.properties["damage"] = 5
	root.children.append(enemy)

	var nodes: Array[KDLNode] = [root]

	print("Created KDL structure in code")
	print("\nWriting to KDL:")
	var output := KDL.write(nodes)
	print(output)

	print("\nParsing back:")
	var parsed := KDL.parse(output)
	print("Successfully parsed %d nodes" % parsed.size())
	print("First node: %s" % parsed[0])

	print("\nConverting to Dictionary:")
	var dict_output := KDL.parse_to_dict(output)
	print(JSON.stringify(dict_output, "  "))
