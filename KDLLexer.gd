## Tokenizes KDL text into tokens for parsing
class_name KDLLexer
extends RefCounted

enum TokenType {
	EOF,
	NEWLINE,
	SEMICOLON,
	EQUALS,
	LBRACE,
	RBRACE,
	LPAREN,
	RPAREN,
	SLASHDASH,
	IDENTIFIER,
	STRING,
	NUMBER,
	BOOLEAN,
	NULL,
	LINE_CONTINUATION,
}

class Token:
	var type: TokenType
	var value: Variant
	var line: int
	var column: int

	func _init(t: TokenType, v: Variant = null, l: int = 0, c: int = 0) -> void:
		type = t
		value = v
		line = l
		column = c

	func _to_string() -> String:
		return "Token(%s, %s, %d:%d)" % [TokenType.keys()[type], value, line, column]


var text: String = ""
var pos: int = 0
var line: int = 1
var column: int = 1


func _init(input_text: String) -> void:
	text = input_text


func current_char() -> String:
	if pos >= text.length():
		return ""
	return text[pos]


func peek_char(offset: int = 1) -> String:
	var peek_pos := pos + offset
	if peek_pos >= text.length():
		return ""
	return text[peek_pos]


func advance() -> void:
	if pos < text.length():
		if text[pos] == "\n":
			line += 1
			column = 1
		else:
			column += 1
		pos += 1


func skip_whitespace_except_newline() -> void:
	while current_char() in [" ", "\t", "\r"]:
		advance()


func skip_single_line_comment() -> void:
	# Skip //
	advance()
	advance()
	# Skip until newline
	while current_char() != "" and current_char() != "\n":
		advance()


func skip_multi_line_comment() -> void:
	# Skip /*
	advance()
	advance()

	var depth := 1
	while depth > 0 and current_char() != "":
		if current_char() == "/" and peek_char() == "*":
			depth += 1
			advance()
			advance()
		elif current_char() == "*" and peek_char() == "/":
			depth -= 1
			advance()
			advance()
		else:
			advance()


func skip_whitespace_and_comments() -> void:
	while true:
		skip_whitespace_except_newline()

		if current_char() == "/" and peek_char() == "/":
			skip_single_line_comment()
		elif current_char() == "/" and peek_char() == "*":
			skip_multi_line_comment()
		else:
			break


func read_identifier() -> String:
	var start := pos
	var result := ""

	# Read identifier characters
	while current_char() != "":
		var c := current_char()
		# Identifier can contain letters, digits, and various symbols
		if c.is_valid_identifier() or c in "+-._":
			result += c
			advance()
		else:
			break

	return result


func read_quoted_string() -> String:
	# Skip opening quote
	advance()

	var result := ""
	while current_char() != "" and current_char() != '"':
		if current_char() == "\\":
			advance()
			var escape_char := current_char()

			match escape_char:
				"n":
					result += "\n"
					advance()
				"r":
					result += "\r"
					advance()
				"t":
					result += "\t"
					advance()
				"\\":
					result += "\\"
					advance()
				'"':
					result += '"'
					advance()
				"b":
					result += "\b"
					advance()
				"f":
					result += "\f"
					advance()
				"s":
					result += " "
					advance()
				"u":
					# Unicode escape \u{XXXXXX}
					advance()
					if current_char() == "{":
						advance()
						var hex_str := ""
						while current_char() != "}" and current_char() != "":
							hex_str += current_char()
							advance()
						if current_char() == "}":
							advance()
						var code_point := hex_str.hex_to_int()
						result += char(code_point)
				" ", "\t", "\n", "\r":
					# Whitespace escape - collapse to nothing
					while current_char() in [" ", "\t", "\n", "\r"]:
						advance()
				_:
					# Unknown escape, just include the character
					result += escape_char
					advance()
		else:
			result += current_char()
			advance()

	# Skip closing quote
	if current_char() == '"':
		advance()

	return result


func read_raw_string() -> String:
	var hash_count := 0

	# Count opening hashes
	while current_char() == "#":
		hash_count += 1
		advance()

	# Skip opening quote
	if current_char() == '"':
		advance()

	var result := ""
	while current_char() != "":
		if current_char() == '"':
			# Check if we have matching closing hashes
			var closing_hashes := 0
			var peek_offset := 1
			while peek_char(peek_offset) == "#":
				closing_hashes += 1
				peek_offset += 1

			if closing_hashes == hash_count:
				# Found closing delimiter
				advance() # skip "
				for i in range(hash_count):
					advance() # skip #
				break

		result += current_char()
		advance()

	return result


func read_multiline_string() -> String:
	# Skip opening """
	advance()
	advance()
	advance()

	# First character must be newline
	if current_char() == "\n":
		advance()

	var lines: Array[String] = []
	var current_line := ""

	while current_char() != "":
		if current_char() == '"' and peek_char() == '"' and peek_char(2) == '"':
			# Found closing """
			lines.append(current_line)
			advance()
			advance()
			advance()
			break

		if current_char() == "\n":
			lines.append(current_line)
			current_line = ""
			advance()
		else:
			current_line += current_char()
			advance()

	# Dedent based on last line (which should be whitespace only)
	if lines.size() > 0:
		var last_line := lines[-1]
		var dedent_count := 0
		for c in last_line:
			if c in [" ", "\t"]:
				dedent_count += 1
			else:
				break

		# Remove last line (it's the indent reference)
		lines.remove_at(lines.size() - 1)

		# Dedent all lines
		var result_lines: Array[String] = []
		for line_text in lines:
			var dedented := line_text
			if dedented.length() >= dedent_count:
				dedented = dedented.substr(dedent_count)
			result_lines.append(dedented)

		return "\n".join(result_lines)

	return ""


func read_number() -> Variant:
	var start := pos
	var is_negative := false

	# Handle sign
	if current_char() == "-":
		is_negative = true
		advance()
	elif current_char() == "+":
		advance()

	# Check for hex, octal, binary
	if current_char() == "0":
		var next := peek_char()

		if next == "x" or next == "X":
			# Hexadecimal
			advance()
			advance()
			var hex_str := ""
			while current_char() in "0123456789abcdefABCDEF_":
				if current_char() != "_":
					hex_str += current_char()
				advance()
			var value := hex_str.hex_to_int()
			return -value if is_negative else value

		elif next == "o" or next == "O":
			# Octal
			advance()
			advance()
			var octal_str := ""
			while current_char() in "01234567_":
				if current_char() != "_":
					octal_str += current_char()
				advance()
			# GDScript doesn't have octal parsing, convert manually
			var value := 0
			for c in octal_str:
				value = value * 8 + (c.unicode_at(0) - 48)
			return -value if is_negative else value

		elif next == "b" or next == "B":
			# Binary
			advance()
			advance()
			var binary_str := ""
			while current_char() in "01_":
				if current_char() != "_":
					binary_str += current_char()
				advance()
			# GDScript doesn't have binary parsing, convert manually
			var value := 0
			for c in binary_str:
				value = value * 2 + (c.unicode_at(0) - 48)
			return -value if is_negative else value

	# Decimal number
	var num_str := "-" if is_negative else ""
	var has_decimal := false
	var has_exponent := false

	while current_char() != "":
		var c := current_char()

		if c.is_valid_int() or c == "_":
			if c != "_":
				num_str += c
			advance()
		elif c == "." and not has_decimal and not has_exponent:
			has_decimal = true
			num_str += c
			advance()
		elif c in ["e", "E"] and not has_exponent:
			has_exponent = true
			num_str += c
			advance()
			# Handle exponent sign
			if current_char() in ["+", "-"]:
				num_str += current_char()
				advance()
		else:
			break

	if has_decimal or has_exponent:
		return num_str.to_float()
	else:
		return num_str.to_int()


func tokenize() -> Array[Token]:
	var tokens: Array[Token] = []

	while pos < text.length():
		skip_whitespace_and_comments()

		if pos >= text.length():
			break

		var c := current_char()
		var token_line := line
		var token_column := column

		# Newline
		if c == "\n":
			tokens.append(Token.new(TokenType.NEWLINE, null, token_line, token_column))
			advance()

		# Semicolon
		elif c == ";":
			tokens.append(Token.new(TokenType.SEMICOLON, null, token_line, token_column))
			advance()

		# Equals
		elif c == "=":
			tokens.append(Token.new(TokenType.EQUALS, null, token_line, token_column))
			advance()

		# Left brace
		elif c == "{":
			tokens.append(Token.new(TokenType.LBRACE, null, token_line, token_column))
			advance()

		# Right brace
		elif c == "}":
			tokens.append(Token.new(TokenType.RBRACE, null, token_line, token_column))
			advance()

		# Left paren
		elif c == "(":
			tokens.append(Token.new(TokenType.LPAREN, null, token_line, token_column))
			advance()

		# Right paren
		elif c == ")":
			tokens.append(Token.new(TokenType.RPAREN, null, token_line, token_column))
			advance()

		# Slashdash
		elif c == "/" and peek_char() == "-":
			tokens.append(Token.new(TokenType.SLASHDASH, null, token_line, token_column))
			advance()
			advance()

		# Line continuation
		elif c == "\\":
			var next := peek_char()
			if next == "\n" or next in [" ", "\t", "\r"]:
				tokens.append(Token.new(TokenType.LINE_CONTINUATION, null, token_line, token_column))
				advance()
				# Skip optional whitespace/comments before newline
				skip_whitespace_and_comments()
				if current_char() == "\n":
					advance()

		# Raw string
		elif c == "#" and peek_char() == '"':
			var value := read_raw_string()
			tokens.append(Token.new(TokenType.STRING, value, token_line, token_column))

		# Keywords (#true, #false, #null, #inf, #-inf, #nan)
		elif c == "#":
			advance()
			var keyword := read_identifier()

			if keyword == "true":
				tokens.append(Token.new(TokenType.BOOLEAN, true, token_line, token_column))
			elif keyword == "false":
				tokens.append(Token.new(TokenType.BOOLEAN, false, token_line, token_column))
			elif keyword == "null":
				tokens.append(Token.new(TokenType.NULL, null, token_line, token_column))
			elif keyword == "inf":
				tokens.append(Token.new(TokenType.NUMBER, INF, token_line, token_column))
			elif keyword == "-inf":
				tokens.append(Token.new(TokenType.NUMBER, -INF, token_line, token_column))
			elif keyword == "nan":
				tokens.append(Token.new(TokenType.NUMBER, NAN, token_line, token_column))
			else:
				# Unknown keyword, treat as identifier with # prefix
				tokens.append(Token.new(TokenType.IDENTIFIER, "#" + keyword, token_line, token_column))

		# Multiline string
		elif c == '"' and peek_char() == '"' and peek_char(2) == '"':
			var value := read_multiline_string()
			tokens.append(Token.new(TokenType.STRING, value, token_line, token_column))

		# Quoted string
		elif c == '"':
			var value := read_quoted_string()
			tokens.append(Token.new(TokenType.STRING, value, token_line, token_column))

		# Number
		elif c.is_valid_int() or (c in ["-", "+"] and peek_char().is_valid_int()):
			var value := read_number()
			tokens.append(Token.new(TokenType.NUMBER, value, token_line, token_column))

		# Identifier
		elif c.is_valid_identifier() or c in ["_", "$"]:
			var value := read_identifier()
			tokens.append(Token.new(TokenType.IDENTIFIER, value, token_line, token_column))

		else:
			# Unknown character, skip it
			push_warning("Unknown character at %d:%d: %s" % [line, column, c])
			advance()

	tokens.append(Token.new(TokenType.EOF, null, line, column))
	return tokens
