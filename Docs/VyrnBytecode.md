# VyrnBytecode  

Since 1.6.72 Vyrn can compile a .vyrn (or .lua) script into an opaque bytecode file and run it directly.  

Since 1.6.73 the extension is .vyrnc (the 1.6.72 name .vbc is still accepted as a deprecated alias), and the same file runs on both runtimes: the PB VM (CLI, require, IDE, Standalone host) and libvyrnrt (Compile / C stub path).  

The file contains no source text: only the compiled program (instructions, constants, function table, struct metadata and a per-instruction line table).  

Obfuscation, not encryption. The optional XOR layer only hides strings and opcodes from casual inspection (strings, a hex editor). The key stream is derived from data stored in the file itself, so anyone with the Vyrn VM, or who reads this document, can recover the program. Do not put secrets (passwords, API keys) in scripts you ship as .vyrnc.  

## CLI  

| Command | Effect |
|---|---|
| `vyrn --compile-vyrnc app.vyrn -o app.vyrnc` | Compile to an XOR-obfuscated `.vyrnc`. Without `-o`, writes `app.vyrnc` next to the input. It refuses to overwrite the source file. |
| `vyrn --compile-vyrnc app.vyrn -o app.vyrnc --no-obfuscate` | Same container without the XOR layer (flags bit0 = 0). Constants are readable in a hex dump; useful for debugging. |
| `vyrn app.vyrnc` | Run a `.vyrnc` (selected by the extension; `.vbc` also works). |
| `vyrn --run-vyrnc file` | Run a file as bytecode whatever its extension. |
| `vyrn compile app.vyrn -o outdir` | Compile (C stub) ship path; writes `outdir/app.vyrnc` (same VYBX container) for libvyrnrt. |
| `vyrn standalone app.vyrn -o outdir --build-exe` | Standalone package; ships `app.vyrnc` by default (dependencies bundled into `package.preload`). `--ship-source` ships the readable `app.bundle.vyrn` instead. |

Output is deterministic: compiling the same source twice gives identical bytes.  
Header options (`-- vyrn: N strict`, `@bench`, `@unlimited`, timeout, dialect), compile warnings and struct metadata are stored in the file, so a `.vyrnc` run behaves like the source run (warnings are printed again on run).

## File format  

All integers are little-endian.

| Offset | Size | Field |
|---|---|---|
| 0 | 4 | Magic `VYBX` |
| 4 | 2 | Container version (currently 1) |
| 6 | 2 | Flags: bit0 = XOR obfuscation; any other bit is rejected |
| 8 | 4 | XOR seed (0 when not obfuscated) |
| 12 | 4 | Payload length |
| 16 | 4 | FNV-1a-32 checksum of the plain (un-XORed) payload |
| 20 | 4 | Reserved (0) |
| 24 | n | Payload, XORed with a xorshift32 key stream when bit0 is set |

The payload is a normal `VYBC` program (v2, v3, v4, v5 or v6; see below) followed by a `VXT1` extension: extension
version, chunk name, script meta bits (bench, unlimited, timing, opcode histogram,
strict, prefer-vyrn), dialect, timeout, compile warnings and struct metadata
(including struct field names). libvyrnrt unwraps the container, checks the checksum
and the opcode subset it supports, and reads the `VXT1` tail it needs.

`VXT1` versions: **v1** base; **v2** (1.6.78) appends the module line map (written for
bundled programs); **v3** (1.6.81) appends the line-map section (count may be 0) and
then struct field types: `U32 structCount` (equals the struct metadata count), then per
struct `U32 fieldCount` and `fieldCount × U32` type codes (`0` = unchecked; same codes as
`OP_CHECK_TYPE`). v3 is written only when the program has a struct compiled under
strict mode, so other files keep v1/v2. Both runtimes load v1/v2 without field store
checks; runtimes older than 1.6.81 reject v3.  

`VYBC` versions (1.6.90): **v2** stores each upvalue descriptor as two bytes
`(enc_frame, enc_slot)`; **v3** adds a third byte `parent_idx` per descriptor. `parent_idx`
`255` means "capture from a frame" (v2 behaviour: `enc_frame` 1 is the enclosing frame's local
`enc_slot`); `0..254` means "pass-through": copy upvalue `parent_idx` of the running (parent)
closure, sharing its cell (Lua's `instack = false`). The compiler writes v3 only when some
function has a pass-through upvalue (a function nested two or more levels deep that reads an
ancestor's local), so other programs stay byte-identical v2. Both runtimes load v2 with the
old frame-counting behaviour.  

Upvalue limits and validation (1.6.91): a function has at most **255** upvalues (the count and
`parent_idx` are one byte each, and `parent_idx` 255 is the "capture from a frame" marker), and
pass-through upvalues count toward the limit. The format did not change, so 1.6.90 files load
unchanged. Both loaders (PB VM and libvyrnrt) reject, with the same messages:  

- a descriptor cut short (`corrupt bytecode: truncated upvalue descriptor in function N`);  
- a pass-through descriptor with `enc_frame` < 2
  (`corrupt bytecode: bad pass-through upvalue K in function N (enclosing frame E, must be >= 2)`);  
- a pass-through `parent_idx` not below the real upvalue count of every function whose
  `OP_CLOSURE` creates this function
  (`... (parent upvalue X, but function P has only M)`), checked per `OP_CLOSURE` site;  
- a pass-through upvalue in a function created by a function with no upvalues
  (`... (function P creates it but has no upvalues to pass through)`);  
- an `OP_CLOSURE` naming a function id that does not exist
  (`corrupt bytecode: bad function id in function N (line L)`).  
