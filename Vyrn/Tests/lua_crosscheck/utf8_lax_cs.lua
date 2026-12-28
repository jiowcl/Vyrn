-- Lua port of tests/vyrn/utf8_lax_cs.vyrn for scripts/lua_crosscheck.ps1 (1.7.4).
-- @compile-safe

local s = "héllo"
print("len", utf8.len(s), utf8.len(s, 1, -1, true), utf8.len(s, 1, -1, false), utf8.len(s, 1, -1, 0))
print("cp2", utf8.codepoint(s, 2, 2), utf8.codepoint(s, 2, 2, true), utf8.codepoint(s, 2, 2, false))

local n1, p1 = utf8.len(s, 3)
local n2, p2 = utf8.len(s, 3, -1, true)
print("cont_strict", n1, p1)
print("cont_lax", n2, p2)
print("cont_cp_strict", (pcall(utf8.codepoint, s, 3)))
print("cont_cp_lax", (pcall(utf8.codepoint, s, 3, 3, true)))

local acc = ""
for pos, c in utf8.codes(s, true) do
  acc = acc .. tostring(pos) .. ":" .. tostring(c) .. ","
end
print("codes_lax", acc)
print("false_is_strict", utf8.len(s, 1, -1, false) == utf8.len(s))
print("utf8_lax_ok")
