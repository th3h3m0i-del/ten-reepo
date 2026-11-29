# r2 commands cheatsheet

| Task | Command |
|---|---|
| Auto-analyze | `r2 -A -q file` |
| List functions | `afl` |
| List strings | `iz` / `izz` (whole file) |
| Xrefs to string | `izz~<string>; axt @ <addr>` |
| Disassemble at addr | `s <addr>; pd 20` |
| Find symbol | `is~<name>` |
| Patch bytes | `s <addr>; wx 90 90` |
| Save patch | `wtf!` |
| Script from file | `r2 -q -i script.r2 file` |
