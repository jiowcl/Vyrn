-- Lua 5.4 port of tests/vyrn/string_pack_cs.vyrn (no `let`).

local function msg(ok, e)
  if ok then
    return "ok"
  end
  return "err " .. string.gsub(tostring(e), "^.-%d+: ", "")
end

print("psz i4", string.packsize("<i4"))
print("psz i4i4", string.packsize("<i4i4"))
print("psz f d n", string.packsize("f"), string.packsize("d"), string.packsize("n"))
print("psz bBhH", string.packsize("bBhH"))
print("psz !4xi4", string.packsize("<!4xi4"))
print("psz xXi4", string.packsize("xXi4"))
print("psz bang", string.packsize("!"), string.packsize("!8"))
print("psz spaces", string.packsize("< I4 I4"))
print("psz c0 c5", string.packsize("c0"), string.packsize("c5"))
print("psz Xi4i4", string.packsize("Xi4i4"))
print("psz !4c1i4", string.packsize("<!4c1i4"))

print("pack I4", string.pack("<I4", 0x41424344))
print("pack gtI4", string.pack(">I4", 0x41424344))
print("pack c5", string.pack("c5", "hello"))
print("pack B", string.pack("B", 65))
print("pack I2I2", string.pack("<I2I2", 0x4241, 0x4443))
print("pack s1", string.byte(string.pack("s1", "hi"), 1, -1))

local a, p = string.unpack("<I4", "DCBA")
print("unpack I4", a, p)
local b, q = string.unpack(">I4", "ABCD")
print("unpack gtI4", b, q)
local c, r = string.unpack("c5", "hello")
print("unpack c5", c, r)
local d, s = string.unpack("s1", string.pack("s1", "hi"))
print("unpack s1", d, s)
local e, f, t = string.unpack("<I4c3", "DCBAxyz")
print("unpack I4c3", e, f, t)
local g, u = string.unpack("c1", "ABCD", 3)
print("unpack pos", g, u)

print("err var", msg(pcall(function() return string.packsize("s") end)))
print("err zsize", msg(pcall(function() return string.packsize("z") end)))
print("err q", msg(pcall(function() return string.packsize("q") end)))
print("err c", msg(pcall(function() return string.packsize("c") end)))
print("err i0", msg(pcall(function() return string.packsize("i0") end)))
print("err i17", msg(pcall(function() return string.packsize("i17") end)))
print("err X", msg(pcall(function() return string.packsize("X") end)))
print("err align", msg(pcall(function() return string.packsize("!3i4") end)))
print("err uov", msg(pcall(function() return string.pack("<I2", -1) end)))
print("err iov", msg(pcall(function() return string.pack("<i1", 128) end)))
print("err short", msg(pcall(function() return string.unpack("<I4", "AB") end)))
