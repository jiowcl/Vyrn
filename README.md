# Vyrn  

**A small, fast scripting language with Lua 5.4 semantics, optional typing, a sandboxed embeddable VM, and native packaging.**  

**Vyrn** is a concise, lightweight language for everyday scripting, standalone tools, and applications that need a scripting layer. It keeps Lua's clean ergonomics and adds modern syntax (`def` / `let` / `struct` / `enum` / `match`), optional static typing, a capability-gated standard library, `.vyrnc` bytecode, one-step packaging, and a dedicated IDE.  

![GitHub](https://img.shields.io/github/license/jiowcl/Vyrn.svg)
![PureBasic](https://img.shields.io/badge/language-PureBasic-blue.svg)
![C](https://img.shields.io/badge/language-c-blue.svg)
![Platforms](https://img.shields.io/badge/platform-Windows%20%7C%20Linux-lightgrey.svg)  

## Features  

- **Lua 5.4 semantics, modern syntax.** int64 / float subtypes, bitwise operators, `//`, floored `%`, compound and multiple assignment, full metatables, `utf8`, and a tracing garbage collector. Existing Lua code runs as `.lua`; new code uses `.vyrn`.  
- **Built for embedding.** A C ABI (`vyrn.h`, `vyrn.pbi`), a C# binding, and `VyrnHost`. The host controls what a script may do (network, listening sockets, process spawning, loop and instruction limits, wall-clock timeout, cooperative cancel).  
- **Safe by default.** Network, HTTP server, and process access are off until the host or the CLI turns them on.  
- **Two ways to ship.** A bundled script with the full VM (**Standalone**), or bytecode plus a generated C project that builds into a single native executable with no DLL (**Compile**).
- **Batteries included.** `json`, `crypto`, `zlib`, `http` (client and server), `ws` (WebSocket), `io`, `os`, `path`, `process`, `utf8`, and more.  
- **Tooling.** REPL, `--dump`, `--strict`, `--timing`, `--bench`, `build`, `bundle` (tree-shake and source map), `serve`, and an official IDE with syntax highlighting.  

## Environment  

- Windows 10/11 above (recommend)  
- PureBasic 6.41/6.5 above (recommend)  
- CMake 4.4.3 bove  
- Visual Studio Build Tools or MinGW  

## How to Build  

Building requires PureBasic Compiler and test under Windows 11.  
Module features require PureBasic 5.20 and above.  

## Example  

Vyrn supports both Lua and Vyrn's own syntax.  

```vyrn
-- vyrn: 12
-- Vyrn (Optional Typing)
@doc("Receive a name and return a personalized greeting.")
def greet(name: string) -> string
    return "Hello, " .. name .. "!"
end

@doc("Calculate and return the weighted bonus.")
def calculate_bonus(score: number) -> number
    return score * 1.1
end

print(greet("Vyrn"))
print("Calculate = {calculate_bonus(100)}")

-- Output:
-- Hello, Vyrn!
-- Calculate = 110.0
```

```lua
-- Lua
-- Receive a name and return a personalized greeting.
function greet(name)
    return "Hello, " .. name .. "!"
end

-- Calculate and return the weighted bonus.
function calculate_bonus(score)
    return score * 1.1
end

print(greet("Vyrn"))
print("Calculate = " .. calculate_bonus(100))

-- Output:
-- Hello, Vyrn!
-- Calculate = 110.0
```

The first line, `-- vyrn: 12`, is the **dialect header**. It selects which language features are enabled (for example `@doc` and explicit enum types need dialect 12). A `.vyrn` file without a header defaults to dialect 1, so new scripts should always declare one. See [VyrnSpec.md](./Docs/VyrnSpec.md).  

More examples are in `examples/vyrn/`.  
For a full typing demonstration see `examples/vyrn/typed_tour.vyrn` (uses -- vyrn: 12 strict).  

## Language Snapshot  

| Feature | Notes |
| --- | --- |
| `def` / `let` / `elif` / `const` / `continue` | Modern keywords. Legacy `func` / `function` / `local` / `elseif` are still accepted; in `.vyrn` files `func`, `local` and `elseif` print a non-fatal `[warn]` (`.lua` files are not warned) |
| Optional types | `def f(x: number) -> string`, multi-return, typed destructuring. Annotations are **not enforced** by default; `--strict` or `-- vyrn: N strict` adds compile-time checks and runtime `CHECK_TYPE` / `CHECK_RET` |
| `struct` / `enum` | Typed constructors (fields validated at construction), methods, default and optional fields, field docs, `enum Name: number` |
| `match` | Pattern matching on literals (desugars to `if` / `elif`) |
| String interpolation | `"Hello, {name}!"` |
| Default parameters | `def f(a, b = 1)` |
| Modules | `import x from "m"`, `import { a as b } from "m"`, `import * as m from "m"`, plus `require` |
| Attributes | `@doc("...")`, `[doc: "..."]`, `[deprecated: "..."]` |
| Closures and upvalues | Lexical capture with shared upvalues |
| Varargs | `def f(a, ...)`, `select`, `table.pack` / `unpack` |
| Protected calls | `pcall`, `xpcall`, `error`, `assert` |
| Coroutines | `create` / `resume` / `yield` / `wrap` / `status` / `running` / `isyieldable` / `close`, plus a `yield` statement |
| Operators | `+ - * / // % ^`, `& \| ~ << >>`, `..`, compound assignment (`+= -= *= /= //= %= ..= &= \|= <<= >>=`), multiple assignment |
| Metatables | `__index`, `__newindex`, `__call`, `__tostring`, arithmetic, `__eq`, `__lt`, `__le`, `__len`, `__concat`, `__unm`, `__pairs`, `__metatable` |
| Memory | Tracing GC on both runtimes; `collectgarbage("collect" / "count")` |

### Lua 5.4 Compatibility  

| Area | Status |
| --- | --- |
| Numbers | int64 and double subtypes, Lua 5.4 numerals (hex, hex floats), wrapping integer arithmetic |
| Strings | Lua 5.4 escapes (`\xXX`, `\ddd`, `\u{...}`, `\z`), full `string.format` (except `%p`) |
| Libraries | `string`, `table`, `math`, `utf8`, `io`, `os`, `coroutine` implemented; `io.lines` returns an eager table, not an iterator |
| Not supported | `goto` and labels (use `break` / `continue`), `debug.*`, `string.pack` / `unpack`, weak tables, `__gc` finalizers, NUL bytes in strings, `os.setlocale` / `os.tmpname`, `debug.setmetatable` |
| Known differences | `coroutine.close` on a coroutine that died with an error returns `true`; error messages do not name variables; `1..2` is accepted |

Hosts that need an unsupported feature can register it through the embedding API instead of growing the core.  

## Standard Library  

| Library | Highlights |
| --- | --- |
| `math`, `string`, `table`, `utf8` | Lua 5.4 behavior; UTF-8 byte lengths and positions |
| `json` | `encode`, `decode`, `null` (no capability needed) |
| `crypto` | `md5`, `sha1`, `sha256`, `hmac`, `tobase64` / `frombase64`, `tohex` / `fromhex`, `crc32`, `random` |
| `zlib` | zlib, raw deflate, and gzip; byte-identical output on both runtimes (vendored miniz 3.0.2) |
| `http` | `get`, `post`, `request`, `stream` with headers, timeouts, multipart, streaming, TLS; **`http.serve`** for a single-threaded HTTP/1.1 server |
| `ws` | WebSocket server through `vyrn serve`: `on_ws_connect` / `on_ws_message` / `on_ws_binary` / `on_ws_close` / `on_tick`, `ws.send`, `ws.broadcast` |
| `process` | `process.run(argv)` argv-based spawn (no shell) |
| `io`, `os`, `path` | Files, environment, time, directory and path helpers |
| `coroutine` | See the language snapshot |

Full reference: [VyrnBuiltins.md](./Docs/VyrnBuiltins.md).  

## Security and Sandboxing  

Scripts cannot reach the network, listen on a port, or start processes unless you allow it.

| Capability | CLI | Notes |
| --- | --- | --- |
| Outbound HTTP(S) | `--allow-net` or `--allow-net=host1,host2` | Prefer a host allowlist. A bare `--allow-net` permits requests to any reachable URL, including cloud metadata endpoints |
| HTTP server | `--allow-listen[=hosts]` | Loopback binds only unless an allowlist is given |
| Process spawn | `--allow-process` | argv only, no shell |

Resource limits: `--timeout SEC`, `--max-loops N`, `--max-ins N`, default call depth 256 (`--unlimited` lifts it for trusted scripts), and `vyrn_request_cancel` for hosts. Embedders set the same capabilities through the C API (`vyrn_set_capabilities`, `vyrn_set_net_allowlist`, `vyrn_set_listen_allowlist`).  

## Shipping & Deployment  

| Path | Product | What it produces |
|------|---------|------------------|
| **Standalone** | Vyrn.Standalone | Bundled script (as `.vyrnc` by default, `--ship-source` for readable source) + `Vyrn.dll` + launcher, as a distributable folder or EXE. Full language and stdlib. Windows |
| **Compile** | Vyrn.Compile | `.vyrnc` bytecode (VYBX) + generated C + `libvyrnrt` CMake project, built into a single native EXE with no DLL. Windows x64 and Linux x64 |

```powershell
# Standalone (full VM via DLL), on Windows
vyrn standalone app.vyrn -o dist\app --build-exe --batch

# Compile to a native Windows EXE (run on Windows)
vyrn compile app.vyrn -o build\app --exe --batch
```

```bash
# Compile to a native Linux EXE (run on Linux)
vyrn compile app.vyrn -o out --target linux-x64 --batch
```

Each native target must be built on its own OS; there is no cross-compilation and no macOS target.  

### Bytecode (`.vyrnc`)  

```text
vyrn --compile-vyrnc app.vyrn -o app.vyrnc    # compile
vyrn app.vyrnc                                # run
```

One `.vyrnc` file runs on both the PureBasic VM and `libvyrnrt`, and compiling the same source twice gives identical bytes. It contains no source text, but **the optional XOR layer is obfuscation, not encryption**. Anyone with the VM or the format description can recover the program, so never put passwords or API keys in a script you ship as `.vyrnc`. See [VyrnBytecode.md](./Docs/VyrnBytecode.md).  

## Platform Support

| Component | Windows | Linux | macOS |
|---|---|---|---|
| PureBasic VM (`Vyrn.exe`, official CLI) | **Official** (PureBasic 6.41) | No official build | Not supported |
| `libvyrnrt` (C99) and `.vyrnc` runner | **Official** (MSVC) | **Official** (CI on `debian:bookworm-slim`) | Untested, no CI |
| `Vyrn.dll` + C# binding | **Official** (win-x64) | Absent | Absent |
| IDE | **Official** | Absent | Absent |
| Native EXE (`--exe`) | `windows-x64`, built on Windows | `linux-x64`, built on Linux | No target |

`--compile-vyrnc` plus `libvyrnrt` is the supported way to run Vyrn on Linux. See [PlatformSupport.md](./Docs/PlatformSupport.md).  

## Known Limits

Some limits are hard caps. The important ones:

| Limit | Value |
| --- | --- |
| Functions per program (including nested functions and every loaded module) | **64**. Exceeding it is not a clean compile error today and can crash the compiler or VM, so split large programs with `require` |
| Instructions / constants per function | 8192 / 512 |
| Parameters per function / upvalues per function | 32 / 255 |
| Function nesting depth | 16 |
| Call depth | 256 by default (hard ceiling 200000 with `--unlimited`) |
| Multi-values (returns, `...`, `unpack`) | 4096 |

The full table is in the Limits section of [VyrnSpec.md](./Docs/VyrnSpec.md).  

## Developer Tools

| Command / flag | Purpose |
| --- | --- |
| `--repl`, `-e` / `--eval` | Interactive loop; evaluate source |
| `--dump` | Print bytecode (compile only) |
| `--strict` | Compile-time literal type checks and runtime type checks |
| `--timing`, `--bench`, `--opcode-hist` | Timing, long-benchmark limits, opcode histogram |
| `--timeout`, `--max-loops`, `--max-ins`, `--unlimited` | Resource limits |
| `--deps` | List `require` / `import` paths without running |
| `build` | Run declarative `build.vyrn` targets |
| `bundle` | Merge entry and dependencies; `--tree-shake`, `--source-map` |
| `serve` | WebSocket and static-file server driven by script handlers |
| `--batch` | No "Press Enter" pause (CI) |

## History  

- 2016: Vyrn (LuaLiteVM) was initially written in `PowerBasic 10.04`.  
- 2018: Rewritten in `FreeBasic 1.05` using `FBEdit`.  
- 2024: Rewritten in the latest version of `PureBasic` and renamed to `Vyrn`.  
- 2025: Added optional `typing`, `structs/enums`, `coroutines`, `strict mode`, `build/bundle/serve`, native `C ABI`, extensive stdlib and performance work.  
- 2026: Added packaging paths — Vyrn.Standalone (bundled script + Vyrn.dll to distributable EXE) and Vyrn.Compile (.vyrnc bytecode + generated C + libvyrnrt to single native executable, cross-platform) and released the official standalone Vyrn IDE (syntax highlighting, code editing, run/debug integration).

## Credits  

- Eros Olmi (BINT32)  
- TJ (luna)  
- airtrack (luna)  
- [miniz](https://github.com/richgel999/miniz) 3.0.2 (MIT), vendored for `zlib`  

## License  

Copyright (c) 2016-2026 Ji-Feng Tsai.  
Code released under the MIT license.  

Applications and compiled outputs built with Vyrn belong solely to their authors and may be distributed commercially or under any license. See [VyrnOutputLicense.md](./Docs/VyrnOutputLicense.md) for full details.  

## Donation  

If this application help you reduce time to coding, you can give me a cup of coffee :)  

[![paypal](https://www.paypalobjects.com/en_US/TW/i/btn/btn_donateCC_LG.gif)](https://www.paypal.com/cgi-bin/webscr?cmd=_s-xclick&hosted_button_id=3RNMD6Q3B495N&source=url)  

[Paypal Me](https://paypal.me/jiowcl?locale.x=zh_TW)  
