## Parses KDL tokens into a tree of KDLNode objects
class_name KDLParser
extends RefCounted

var tokens: Array
var pos: int = 0


func _init(token_array: Array) -> void:
	tokens = token_array


func current_token() -> KDLLexer.Token:
	if pos >= tokens.size():
		return tokens[-1] # Return EOF
	return tokens[pos]


func peek_token(offset: int = 1) -> KDLLexer.Token:
	var peek_pos := pos + offset
	if peek_pos >= tokens.size():
		return tokens[-1] # Return EOF
	return tokens[peek_pos]


func advance() -> void:
	if pos < tokens.size() - 1:
		pos += 1


func skip_whitespace_tokens() -> void:
	while current_token().type in [
		KDLLexer.TokenType.NEWLINE,
		KDLLexer.TokenType.SEMICOLON,
		KDLLexer.TokenType.LINE_CONTINUATION
	]:
		advance()


func expect_token(token_type: KDLLexer.TokenType) -> bool:
	if current_token().type == token_type:
		advance()
		return true
	return false


func parse_type_annotation() -> String:
	# Type annotation: (type_name)
	if current_token().type != KDLLexer.TokenType.LPAREN:
		return ""

	advance() # skip (

	if current_token().type != KDLLexer.TokenType.IDENTIFIER:
		push_error("Expected type name after '('")
		return ""

	var type_name: String = current_token().value
	advance()

	if not expect_token(KDLLexer.TokenType.RPAREN):
		push_error("Expected ')' after type name")

	return type_name


func parse_value() -> Dictionary:
	# Returns {"value": ..., "type": "..."}
	var result := {"value": null, "type": ""}

	# Check for type annotation
	if current_token().type == KDLLexer.TokenType.LPAREN:
		result["type"] = parse_type_annotation()

	# Parse the actual value
	var token := current_token()

	match token.type:
		KDLLexer.TokenType.STRING:
			result["value"] = token.value
			advance()

		KDLLexer.TokenType.NUMBER:
			result["value"] = token.value
			advance()

		KDLLexer.TokenType.BOOLEAN:
			result["value"] = token.value
			advance()

		KDLLexer.TokenType.NULL:
			result["value"] = null
			advance()

		KDLLexer.TokenType.IDENTIFIER:
			result["value"] = token.value
			advance()

		_:
			push_error("Unexpected token type for value: %s" % token)

	return result


func parse_node() -> KDLNode:
	skip_whitespace_tokens()

	# Handle slashdash comment on node
	if current_token().type == KDLLexer.TokenType.SLASHDASH:
		advance()
		# Parse and discard the entire node
		var discarded := parse_node()
		return null # Return null to indicate commented-out node

	# Parse optional type annotation for the node name
	var node_type := ""
	if current_token().type == KDLLexer.TokenType.LPAREN:
		node_type = parse_type_annotation()

	# Parse node name
	if current_token().type not in [
		KDLLexer.TokenType.IDENTIFIER,
		KDLLexer.TokenType.STRING
	]:
		push_error("Expected node name, got: %s" % current_token())
		return null

	var node_name: String = current_token().value
	advance()

	var node := KDLNode.new(node_name, node_type)

	# Parse arguments and properties
	while true:
		skip_whitespace_tokens()

		var token := current_token()

		# End of node (newline, semicolon, or brace)
		if token.type in [
			KDLLexer.TokenType.NEWLINE,
			KDLLexer.TokenType.SEMICOLON,
			KDLLexer.TokenType.LBRACE,
			KDLLexer.TokenType.EOF
		]:
			break

		# Slashdash on property or argument
		if token.type == KDLLexer.TokenType.SLASHDASH:
			advance()
			# Parse and discard the next value
			parse_value()
			continue

		# Check if it's a property (key=value)
		if token.type == KDLLexer.TokenType.IDENTIFIER:
			var next_token := peek_token()
			if next_token.type == KDLLexer.TokenType.EQUALS:
				# It's a property
				var key: String = token.value
				advance() # skip identifier
				advance() # skip =

				var value_data := parse_value()
				node.properties[key] = value_data["value"]
				continue

		# Otherwise it's an argument
		var value_data := parse_value()
		node.arguments.append(value_data["value"])

	# Parse optional children block
	skip_whitespace_tokens()
	if current_token().type == KDLLexer.TokenType.LBRACE:
		advance() # skip {
		skip_whitespace_tokens()

		# Parse children until }
		while current_token().type != KDLLexer.TokenType.RBRACE:
			if current_token().type == KDLLexer.TokenType.EOF:
				push_error("Unexpected EOF while parsing children block")
				break

			var child := parse_node()
			if child != null: # Skip null nodes (commented out)
				node.children.append(child)

			skip_whitespace_tokens()

		if not expect_token(KDLLexer.TokenType.RBRACE):
			push_error("Expected '}' to close children block")

	return node


func parse() -> Array[KDLNode]:
	var nodes: Array[KDLNode] = []

	skip_whitespace_tokens()

	while current_token().type != KDLLexer.TokenType.EOF:
		var node := parse_node()
		if node != null: # Skip null nodes (commented out)
			nodes.append(node)

		skip_whitespace_tokens()

	return nodes
