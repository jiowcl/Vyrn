-- Lua port of tests/vyrn/metatable_cs.vyrn for scripts/lua_crosscheck.ps1 (1.6.143).
-- `let`/`def`/`yield` rewritten so Lua 5.5 can run the same cases.
-- @compile-safe
-- 1.6.138: setmetatable / getmetatable and high-value metamethods.
-- Cases were checked against Lua 5.4 (set/get, __metatable, rawget/rawset,
-- __index table/function, __newindex, __tostring on print/tostring, __add and
-- the rest of the arithmetic family). ValueToString / concat does not use
-- __tostring. getmetatable of a non-table (except strings, 1.6.139) is nil.

-- set / get / clear
local t = {x = 1}
print("no-mt", getmetatable(t) == nil)
local mt = {tag = "mt"}
local r = setmetatable(t, mt)
print("set-ret", rawequal(r, t))
print("get-same", rawequal(getmetatable(t), mt))
setmetatable(t, nil)
print("cleared", getmetatable(t) == nil)
print("nt-num", getmetatable(1) == nil)
print("str-mt", rawequal(getmetatable("hi").__index, string))
print("str-mt-same", rawequal(getmetatable("hi"), getmetatable("")))

-- __metatable protection
local prot = {}
prot.__metatable = "locked"
local p = setmetatable({}, prot)
print("prot-get", getmetatable(p))
function try_prot()
    setmetatable(p, {})
end
local pok, perr = pcall(try_prot)
print("prot-set", pok, not (string.find(perr, "cannot change a protected metatable") == nil))

function try_bad1()
    setmetatable(1, {})
end
local b1, e1 = pcall(try_bad1)
print("bad1", b1, not (string.find(e1, "table expected") == nil))

function try_bad2()
    setmetatable({}, 1)
end
local b2, e2 = pcall(try_bad2)
print("bad2", b2, not (string.find(e2, "nil or table expected") == nil))

-- __index table and function; rawget bypass
local proto = {y = 2}
proto.__index = proto
local o = setmetatable({x = 1}, proto)
print("idx-hit", o.x)
print("idx-miss", o.y)
print("raw-miss", rawget(o, "y") == nil)
rawset(o, "y", 9)
print("raw-set", o.y, rawget(o, "y"))

function idx_fn(obj, k)
    return "I:" .. k
end
local fnmt = {}
fnmt.__index = idx_fn
local f = setmetatable({}, fnmt)
print("idx-fn", f.hello)

-- __index chain
local a = {v = "A"}
local b = setmetatable({}, {__index = a})
local c = setmetatable({}, {__index = b})
print("chain", c.v)

-- __newindex function and table; existing key is raw
local captured = ""
function ni_fn(obj, k, v)
    captured = k .. "=" .. v
end
local ni = {}
ni.__newindex = ni_fn
local n = setmetatable({keep = 1}, ni)
n.keep = 2
print("ni-exist", n.keep, captured == "")
n.z = 3
print("ni-fn", rawget(n, "z") == nil, captured)

local store = {}
local n2 = setmetatable({}, {__newindex = store})
n2.q = 7
print("ni-tab", rawget(n2, "q") == nil, store.q)

-- __tostring: print and tostring honor it; concat does not
function ts_fn(v)
    return "TS:" .. v.name
end
local tsmt = {}
tsmt.__tostring = ts_fn
local ts = setmetatable({name = "vec"}, tsmt)
print("ts", tostring(ts))
print("ts-print", ts)
print("ts-concat", "X" .. 1)

-- __add (and a Vector like test2.lua)
local Vector = {}
Vector.__index = Vector
function Vector.new(x, y)
    return setmetatable({x = x, y = y}, Vector)
end
function Vector.__add(a, b)
    return Vector.new(a.x + b.x, a.y + b.y)
end
function Vector.__tostring(v)
    return "(" .. v.x .. ", " .. v.y .. ")"
end
local v1 = Vector.new(1, 2)
local v2 = Vector.new(3, 4)
local v3 = v1 + v2
print("add", v3.x, v3.y)
print("add-ts", tostring(v3))
print("vec-print", v1)

-- other arithmetic metamethods
function arm_add(a, b) return "add" end
function arm_sub(a, b) return "sub" end
function arm_mul(a, b) return "mul" end
function arm_div(a, b) return "div" end
function arm_mod(a, b) return "mod" end
function arm_pow(a, b) return "pow" end
function arm_idiv(a, b) return "idiv" end
local Arm = {}
Arm.__add = arm_add
Arm.__sub = arm_sub
Arm.__mul = arm_mul
Arm.__div = arm_div
Arm.__mod = arm_mod
Arm.__pow = arm_pow
Arm.__idiv = arm_idiv
local ua = setmetatable({}, Arm)
local ub = setmetatable({}, Arm)
print("arith", ua + ub, ua - ub, ua * ub, ua / ub, ua % ub, ua ^ ub, ua // ub)

-- tables without a metatable keep the old print / tostring
local plain = {1, 2}
print("plain-ts", tostring(plain))
print("plain-miss", plain.missing == nil)

-- __tostring: Lua 5.4 lua_isstring — a number is accepted and formatted; other non-strings error.
function num_ts_fn(v)
    return 1
end
local numts = {}
numts.__tostring = num_ts_fn
function try_numts()
    return tostring(setmetatable({}, numts))
end
local tso, tse = pcall(try_numts)
print("ts-num", tso, tso and tse == "1")

function bad_ts_fn(v)
    return true
end
local badts = {}
badts.__tostring = bad_ts_fn
function try_badts()
    return tostring(setmetatable({}, badts))
end
local tso2, tse2 = pcall(try_badts)
print("bad-ts", tso2, not (string.find(tse2, "must return a string") == nil))
