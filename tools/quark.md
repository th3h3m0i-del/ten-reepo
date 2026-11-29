---
name: quark
category: behavior
install: pip install quark-engine
version_tested: "26.11.1"
---
# quark

## Purpose
Score an APK against a rule set of known malicious behaviors (quark-rules).

## Setup (required, one-time)
Quark ships WITHOUT rules. Must clone them first:

```bash
git clone --depth 1 https://github.com/quark-engine/quark-rules.git ~/.quark-engine/quark-rules
```

Without this, `quark` exits with:
`Error: Invalid value for --rule: Path ~/.quark-engine/quark-rules/rules does not exist.`

To refresh rules:
```bash
git -C ~/.quark-engine/quark-rules pull
```

## Tested flags
| Flag | Purpose |
|---|---|
| `-a app.apk` | analyze APK |
| `-s` | summary table only (no detailed report) |

## Example
```bash
timeout 180 env -u BASH_ENV quark -a app.apk -s
```

## Output format (verified, v26.11.1)
`-s` prints a table with columns:

```
| rule_id    | description                                         | confidence | score | weight  |
| 00273.json | Send HTTP POST request and receive response         | 20%        | 1.69  | 0.1056  |
| 00276.json | Invoke method dynamically via reflection            | 100%       | 2.65  | 2.65    |
```

- `confidence`: % of API pattern matched (0-100%).
- `score`: raw risk score (can be negative for benign behaviors).
- `weight`: `score × confidence / 100` — the actual contribution to threat score.

## Threat verdict
Sum the `weight` column. Guidance (community rule of thumb, not official):
- Sum < 5: likely benign.
- 5 ≤ Sum < 15: suspicious, review high-confidence rules.
- Sum ≥ 15: high risk, treat as potentially malicious.

## Known limits on Termux
- If rules directory is missing → hard fail (exit 1, `click` error). Always verify `~/.quark-engine/quark-rules/rules/` exists.
- On **Unity IL2CPP** APKs, quark produces near-empty results: its rules match Java/Kotlin API calls in DEX, and IL2CPP APKs have almost no DEX. Not a bug — expected.
- Generates a daily log `YYYY-MM-DD.quark.log` in CWD; delete when done.

## Notes
- Requires `quark-engine` + `dextrace` + `androguard` + `cryptography` (pkg version, not pip).
