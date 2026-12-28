-- Lua port of tests/vyrn/metamethods_cs.vyrn for scripts/lua_crosscheck.ps1 (1.6.143).
-- `let`/`def`/`yield` rewritten so Lua 5.5 can run the same cases.
-- @compile-safe
-- 1.6.139: __eq / __lt / __le / __len / __call / __concat / __unm and the
-- string type metatable. Cases follow Lua 5.4 (rawequal first for __eq;
-- __eq only when both operands are tables; __le falls back to not (b < a);
-- #t / t() / concat / unm after the primitive path fails; getmetatable("").__index
-- is the string library). --strict does not type-check metamethod dispatch.

-- __eq: identity first, no call
local eq_hits = 0
function eq_fn(a, b)
    eq_hits = eq_hits + 1
    return a.n == b.n
end
local Eq = {}
Eq.__eq = eq_fn
local e1 = setmetatable({n = 1}, Eq)
print("eq-same", rawequal(e1, e1), e1 == e1, eq_hits == 0)
local e2 = setmetatable({n = 1}, Eq)
local e3 = setmetatable({n = 2}, Eq)
print("eq-val", e1 == e2, eq_hits == 1)
print("eq-ne", e1 == e3, eq_hits == 2)
print("eq-raw", rawequal(e1, e2) == false)
print("eq-num", e1 == 1, eq_hits == 2)

-- __eq from the second operand only (Lua 5.4 luaV_equalobj)
local eq2_hits = 0
function eq2_fn(a, b)
    eq2_hits = eq2_hits + 1
    return true
end
local only2mt = {}
only2mt.__eq = eq2_fn
local only2 = setmetatable({}, only2mt)
print("eq-second", ({}) == only2, eq2_hits == 1)

-- truthy result (0 is truthy in Lua)
function eq_zero(a, b)
    return 0
end
local Z = {}
Z.__eq = eq_zero
print("eq-truthy", setmetatable({}, Z) == setmetatable({}, Z))

-- no mt: identity only
print("eq-plain", {} == {}, ({x=1}) == ({x=1}))

-- __lt / __le
function lt_fn(a, b)
    return a.n < b.n
end
local Ord = {}
Ord.__lt = lt_fn
local o1 = setmetatable({n = 1}, Ord)
local o2 = setmetatable({n = 2}, Ord)
print("lt", o1 < o2, o2 < o1)
print("le-fb", o1 <= o2, o2 <= o1, o1 <= o1)

function le_fn(a, b)
    return a.n <= b.n
end
local Ord2 = {}
Ord2.__le = le_fn
local p1 = setmetatable({n = 1}, Ord2)
local p2 = setmetatable({n = 2}, Ord2)
print("le", p1 <= p2, p2 <= p1, p1 <= p1)

function try_cmp()
    return {} < {}
end
local cok, cerr = pcall(try_cmp)
print("lt-err", cok, not (string.find(cerr, "attempt to compare") == nil))

print("lt-num", 1 < 2, 2 <= 2)
print("lt-str", "a" < "b")

-- __len
function len_fn(t)
    return t.n
end
local L = {}
L.__len = len_fn
local lt = setmetatable({n = 7, 1, 2}, L)
print("len", #lt)
print("len-plain", #{10, 20, 30})
print("len-str", #"hi")

function len_s(t)
    return "LEN"
end
local Ls = {}
Ls.__len = len_s
print("len-any", #(setmetatable({}, Ls)))

-- __call
function call_fn(self, a, b)
    return self.tag .. a .. b, 99
end
local C = {}
C.__call = call_fn
local ct = setmetatable({tag = "T"}, C)
local cr, cr2 = ct("x", "y")
print("call", cr, cr2)
print("call-one", ct("A", "B"))

function try_call()
    local bare = {}
    return bare()
end
local kk, ke = pcall(try_call)
print("call-err", kk, not (string.find(ke, "attempt to call a table") == nil))

-- __concat
function cat_fn(a, b)
    return "C:" .. tostring(a.n) .. tostring(b)
end
local Cat = {}
Cat.__concat = cat_fn
local cat = setmetatable({n = 3}, Cat)
print("concat", cat .. "z")
print("concat-s", "a" .. "b")

-- __unm
local Unm = {}
function unm_fn(v)
    return setmetatable({n = 0 - v.n}, Unm)
end
Unm.__unm = unm_fn
Unm.__index = Unm
local u = setmetatable({n = 5}, Unm)
local nu = -u
print("unm", nu.n)
print("unm-num", -5)

-- string metatable / methods
print("smt-idx", rawequal(getmetatable("").__index, string))
print("smt-up", ("Hello"):upper())
print("smt-sub", ("Hello"):sub(2, 4))
print("smt-fmt", ("n=%s"):format(3))
print("nt-num", getmetatable(1) == nil)
print("nt-bool", getmetatable(true) == nil)
