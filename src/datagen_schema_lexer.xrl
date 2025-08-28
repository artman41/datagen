Definitions.

TYPE = (integer|string|float|boolean)
ATTRIBUTE = (Key|Reference|AutoIncrement)
IDENTIFIER = [A-Z][a-zA-Z0-9_]*
MEMBER = [a-z][a-zA-Z0-9_]*
WHITESPACE = [\s\t\r\n]+
LBRACE = \{
RBRACE = \}
LBRACKET = \[
RBRACKET = \]
LPAREN = \(
RPAREN = \)
COLON = :
DOT = \.
COMMA = ,

Rules.

{TYPE} : {token, {type, TokenLine, list_to_atom(TokenChars)}}.
{ATTRIBUTE} : {token, {attr, TokenLine, attr_to_atom(TokenChars)}}.
{IDENTIFIER} : {token, {identifier, TokenLine, list_to_atom(TokenChars)}}.
{MEMBER} : {token, {member, TokenLine, list_to_atom(TokenChars)}}.
{LBRACE} : {token, {'{', TokenLine}}.
{RBRACE} : {token, {'}', TokenLine}}.
{LBRACKET} : {token, {'[', TokenLine}}.
{RBRACKET} : {token, {']', TokenLine}}.
{LPAREN} : {token, {'(', TokenLine}}.
{RPAREN} : {token, {')', TokenLine}}.
{COLON} : {token, {':', TokenLine}}.
{DOT} : {token, {'.', TokenLine}}.
{COMMA} : {token, {',', TokenLine}}.
{WHITESPACE} : skip_token.

Erlang code.

attr_to_atom("Key") -> key;
attr_to_atom("Reference") -> reference.