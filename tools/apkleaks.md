---
name: apkleaks
category: secrets
install: pip install apkleaks
version_tested: "2.6.3"
---
# apkleaks

## Purpose
Regex scan an APK for secrets: API keys, tokens, URLs, endpoints.

## Tested flags
| Flag | Purpose |
|---|---|
| `-f app.apk` | input file |
| `-o out.json` | output file |
| `--json` | JSON output format (recommended for parsing) |
| `-p "regex"` | custom pattern |

## Example
```bash
timeout 120 env -u BASH_ENV apkleaks -f app.apk -o leaks.json --json
```

## Output schema (v2.6.3, verified)
JSON is a **dict** with two keys:

```json
{
  "package": "com.example.app",
  "results": [
    {"name": "Firebase", "matches": ["https://foo.firebaseio.com"]},
    {"name": "LinkFinder", "matches": ["/api/v1", "/user/login"]},
    {"name": "Google_API_Key", "matches": ["AIza..."]}
  ]
}
```

- `results` is a **list of dicts** (NOT a dict).
- Each item has `name` (str) and `matches` (list of str).
- Empty `results` list means nothing found.

## Parsing (Python)
```python
import json
with open("leaks.json") as f:
    d = json.load(f)
for item in d.get("results", []):
    print(item["name"], len(item["matches"]))
```

## Notes
- If `BASH_ENV` is set in the environment, the very first line of stdout may be `Auto wake-lock...`; the `--json` output file itself is clean, but wrapper logs to stdout. Wrap with `env -u BASH_ENV` when piping.
- If the APK is not a valid zip (`File is not a zip file`), the tool exits 0 with `** Done with nothing.` and does NOT create the output file. Verify the APK with `file` first.
- `LinkFinder` results are noisy (every path-looking string); filter by prefix (`/api`, `/v1`) before reporting.
