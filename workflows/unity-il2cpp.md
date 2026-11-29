# Workflow: Unity IL2CPP Game

## Detection
- `libunity.so` present
- Large `.so` (often > 50 MB) with IL2CPP metadata; may be renamed (e.g. `libil2cpp.so` -> `libconicess.so`)
- `classes.dex` < 5 MB (UnityPlayer stub only)
- `jadx` produces only `R.java`

Confirm by grepping strings:
```bash
strings lib/arm64-v8a/libconicess.so | grep -E 'il2cpp_|UnityEngine|Assembly-CSharp' | head
```

## Anti-cheat check
```bash
for so in lib/arm64-v8a/*.so; do
    strings "$so" | grep -iE 'xigncode|wellbia|nesec|DexHelper|bangcle' | head -1 && echo "  ^ $so"
done
```
If anti-cheat found -> static only, no Frida/objection.

## Steps
1. Unzip the split containing the native lib.
2. `rabin2 -I -z -i -E -s lib.so > rabin2.log`
3. `r2 -A -q -c "afl" lib.so > r2_funcs.log`
4. Look for interesting strings: URLs, keys, `/proc/self/maps`, `ptrace`, `frida`.
5. For deeper IL2CPP dump use `Il2CppDumper` (requires .NET, not installed) - out of scope.

## Known traps
- `libil2cpp.so` renamed -> check for `il2cpp_` strings, not filename.
- Addressables under `assets/aa/Android/*.bundle` often encrypted; check header.
- Custom encrypted blobs (e.g. `teroleri.hor`, magic `00000000 76d71a6a`) - binwalk -E reveals entropy only.
