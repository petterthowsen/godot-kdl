# godot-kdl

A complete KDL (KDL Document Language) parser and writer implementation for Godot 4, written in GDScript.

## What is KDL?

KDL is a node-oriented document language designed for configuration files and data exchange. It offers a clean, readable syntax similar to XML but more concise, making it ideal for game configuration, save files, and data serialization.

Learn more at: https://kdl.dev/

## Features

- **Full KDL 2.0 Support** - Implements the latest KDL specification
- **Reader (Parser)** - Parse KDL text into GDScript data structures
- **Writer (Serializer)** - Convert GDScript data back to KDL format
- **Dictionary Conversion** - Easy conversion to/from Godot Dictionary objects
- **File I/O** - Direct file reading and writing support
- **Type Annotations** - Support for KDL type annotations
- **All Data Types** - Strings (quoted, raw, multiline), numbers (decimal, hex, octal, binary), booleans, null
- **Comments** - Single-line, multi-line, and slashdash comments
- **No Dependencies** - Pure GDScript implementation

## Installation

1. Copy all `.gd` files into your Godot project
2. Make sure the files are in the same directory
3. Use `KDL.parse()` and `KDL.write()` in your code

## Quick Start

### Parsing KDL Text

```gdscript
# Parse KDL text into nodes
var kdl_text = """
player name="Hero" level=5 {
    stats health=100 mana=50
    inventory "sword" "shield"
}
"""

var nodes = KDL.parse(kdl_text)
for node in nodes:
    print(node.name)  # "player"
    print(node.properties["name"])  # "Hero"
    print(node.properties["level"])  # 5
```

### Writing KDL Text

```gdscript
# Create KDL nodes programmatically
var player = KDLNode.new("player")
player.properties["name"] = "Hero"
player.properties["level"] = 5

var stats = KDLNode.new("stats")
stats.properties["health"] = 100
stats.properties["mana"] = 50
player.children.append(stats)

# Write to KDL text
var kdl_output = KDL.write([player])
print(kdl_output)
```

### Using Dictionaries

```gdscript
# Parse to Dictionary
var dicts = KDL.parse_to_dict(kdl_text)
print(dicts[0]["name"])  # "player"
print(dicts[0]["props"]["level"])  # 5

# Write from Dictionary
var dict_data = [
    {
        "name": "player",
        "props": {"name": "Hero", "level": 5},
        "children": [
            {"name": "stats", "props": {"health": 100}}
        ]
    }
]
var kdl_output = KDL.write_from_dict(dict_data)
```

### File Operations

```gdscript
# Read from file
var nodes = KDL.parse_file("res://config.kdl")

# Write to file
KDL.write_file("res://output.kdl", nodes)

# Dictionary file operations
var dicts = KDL.parse_file_to_dict("res://config.kdl")
KDL.write_file_from_dict("res://output.kdl", dicts)
```

## API Reference

### KDL Class (Main API)

Static methods for parsing and writing KDL documents.

#### `KDL.parse(text: String) -> Array[KDLNode]`
Parse KDL text into an array of KDLNode objects.

#### `KDL.write(nodes: Array, indent: String = "    ") -> String`
Write an array of KDLNode objects to KDL text.

#### `KDL.parse_to_dict(text: String) -> Array`
Parse KDL text into an array of Dictionary objects.

#### `KDL.write_from_dict(dicts: Array, indent: String = "    ") -> String`
Write an array of Dictionary objects to KDL text.

#### `KDL.parse_file(file_path: String) -> Array[KDLNode]`
Parse a KDL file and return an array of KDLNode objects.

#### `KDL.write_file(file_path: String, nodes: Array, indent: String = "    ") -> bool`
Write an array of KDLNode objects to a KDL file.

#### `KDL.parse_file_to_dict(file_path: String) -> Array`
Parse a KDL file into an array of Dictionary objects.

#### `KDL.write_file_from_dict(file_path: String, dicts: Array, indent: String = "    ") -> bool`
Write an array of Dictionary objects to a KDL file.

### KDLNode Class

Represents a single KDL node.

#### Properties

- `name: String` - Node name (required)
- `type_annotation: String` - Optional type annotation
- `arguments: Array` - Ordered array of argument values
- `properties: Dictionary` - Key-value pairs
- `children: Array[KDLNode]` - Child nodes

#### Methods

##### `KDLNode.new(node_name: String = "", type_annot: String = "")`
Create a new KDLNode.

##### `to_dict() -> Dictionary`
Convert the node to a Dictionary representation.

##### `KDLNode.from_dict(data: Dictionary) -> KDLNode`
Create a KDLNode from a Dictionary (static method).

### Dictionary Format

When converting to/from Dictionary, the structure is:

```gdscript
{
    "name": "node_name",        # Required
    "type": "type_annotation",  # Optional
    "args": [...],              # Optional - array of arguments
    "props": {...},             # Optional - property key-value pairs
    "children": [...]           # Optional - array of child dictionaries
}
```

## KDL Language Features

### Data Types

```kdl
// Strings
node "quoted string"
node identifier-string
node """
    multiline
    string
    """
node #"raw string with no escapes"#

// Numbers
decimal 42
negative -17
float 3.14
scientific 1.5e10
hex 0xDEADBEEF
octal 0o755
binary 0b1010

// Special values
truth #true
lies #false
nothing #null
infinity #inf
neg-infinity #-inf
not-a-number #nan
```

### Type Annotations

```kdl
(type)node "value"
property (i32)count=42
```

### Arguments and Properties

```kdl
// Arguments are ordered values
node arg1 arg2 arg3

// Properties are key-value pairs
node key1="value1" key2=123

// Mix arguments and properties
node arg1 key1="value1" arg2 key2=123
```

### Children

```kdl
parent {
    child1 "value"
    child2 key="value"
    child3 {
        grandchild "nested"
    }
}
```

### Comments

```kdl
// Single-line comment

/* Multi-line
   comment */

/-node "this node is commented out"
node /-"this argument is commented" "visible arg"
```

## Examples

See `example.gd` for comprehensive usage examples, including:
- Basic parsing and writing
- Working with dictionaries
- Complex documents with all features
- Creating KDL from code (roundtrip)

Run the example in Godot by adding `example.gd` as a script to a Node in your scene.

## Use Cases

### Game Configuration

```kdl
game title="My RPG" version="1.0" {
    graphics {
        resolution width=1920 height=1080
        fullscreen #true
        vsync #true
    }

    audio {
        master-volume 0.8
        music-volume 0.6
        sfx-volume 1.0
    }
}
```

### Save Files

```kdl
save-game slot=1 timestamp="2025-01-08T10:30:00Z" {
    player name="Hero" level=25 {
        position x=100.5 y=200.3 z=50.0
        stats health=250 mana=180 stamina=200
        inventory {
            item id="sword_01" quantity=1
            item id="potion_health" quantity=5
            item id="gold" quantity=1250
        }
    }

    world {
        current-area "forest_02"
        completed-quests "quest_001" "quest_005" "quest_012"
    }
}
```

### Dialogue Trees

```kdl
dialogue id="npc_merchant_01" {
    greeting "Welcome to my shop!"

    choice text="What are you selling?" {
        response "I have the finest weapons and armor!"
        action show-shop
    }

    choice text="Tell me about the town" {
        response "This town has been here for centuries..."
        action show-info
    }

    choice text="Goodbye" {
        response "Come back soon!"
        action end-dialogue
    }
}
```

## Implementation Details

The parser consists of:

- **KDLLexer** - Tokenizes KDL text into tokens
- **KDLParser** - Parses tokens into a node tree
- **KDLWriter** - Serializes nodes back to KDL text
- **KDLNode** - Data structure representing a KDL node
- **KDL** - Main API class with convenience methods

## Compliance

This implementation follows the **KDL 2.0.0 specification** (released December 21, 2024).

Supported features:
- ✅ All data types (strings, numbers, booleans, null)
- ✅ Type annotations
- ✅ Arguments and properties
- ✅ Children blocks
- ✅ Comments (single-line, multi-line, slashdash)
- ✅ Escape sequences in strings
- ✅ Raw strings
- ✅ Multiline strings with dedenting
- ✅ Line continuations
- ✅ All number formats (decimal, hex, octal, binary)
- ✅ Special number values (inf, -inf, nan)

## License

MIT License - Feel free to use in your Godot projects!

## Contributing

Contributions are welcome! Please ensure your code:
- Follows GDScript style conventions
- Maintains compatibility with Godot 4.x
- Includes tests for new features

## Links

- KDL Specification: https://kdl.dev/
- KDL GitHub: https://github.com/kdl-org/kdl
- Godot Engine: https://godotengine.org/
