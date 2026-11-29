# jadx flags cheatsheet

| Use case | Command |
|---|---|
| Basic decompile | `jadx -d out app.apk` |
| Skip resources | `jadx --no-res -d out app.apk` |
| Deobfuscate | `jadx --deobf -d out app.apk` |
| Show broken code | `jadx --show-bad-code -d out app.apk` |
| Export Gradle | `jadx -e -d out app.apk` |
| Single class | `jadx --single-class com.foo.Bar -d out app.apk` |
