# apktool flags cheatsheet

| Use case | Command |
|---|---|
| Decode full | `apktool d -f -q -o out app.apk` |
| Decode manifest only | `apktool d -f -s -r -q -o out app.apk` |
| Rebuild | `apktool b out -o app_new.apk` |
| List frameworks | `apktool if --frame-path` |
| Strip signature before rebuild | delete `out/original/META-INF/` |
