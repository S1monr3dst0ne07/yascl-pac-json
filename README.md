
# YASCL JSON package
A small yap package which implements JSON parsing and formatting.
Specification can be found here: https://www.json.org/json-en.html
The parser is lenient when it comes to commas. Trailing commas are allowed
or they may be omitted entirely. Definition of `Json::Node` and `Json::Type`
can be found under `json/core.yap`.

### Functions
- `Json::Parse(str) -> Json::Node`
- `Json::Fmt  (Json::Node) -> str`

