# VyrnShip  

| Path | Product name | What it produces |
|------|--------------|------------------|
| **Standalone** | Vyrn.Standalone | Bundled script + `Vyrn.dll` + launcher template |
| **Compile** | Vyrn.Compile | `.vyrnc` bytecode (VYBX container) + generated C + `libvyrnrt` CMake project |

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
