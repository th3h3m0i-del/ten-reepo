shopt -s expand_aliases
unset BASH_ENV
if [ -n "${WW_LIVE_ENV:-}" ] && [ -r "$WW_LIVE_ENV" ]; then
	source "$WW_LIVE_ENV"
else
	if [ -f "/data/data/com.termux/files/home/WWW/config/dump/aliases" ]; then source "/data/data/com.termux/files/home/WWW/config/dump/aliases"; elif [ -f "$HOME/.bash_aliases" ]; then source "$HOME/.bash_aliases"; fi
	if [ -f "/data/data/com.termux/files/home/WWW/config/dump/functions" ]; then source "/data/data/com.termux/files/home/WWW/config/dump/functions"; elif [ -f "$HOME/.bash_functions" ]; then source "$HOME/.bash_functions"; fi
fi
ẃ() { WW_ROOT="/data/data/com.termux/files/home/WWW" command "/data/data/com.termux/files/home/WWW/bin/ww-bin" "$@"; }
termux-clipboard-get() {
	if [ -n "${WW_FAKE_CLIP:-}" ] && [ -f "$WW_FAKE_CLIP" ]; then
		cat "$WW_FAKE_CLIP"
	else
		command termux-clipboard-get "$@"
	fi
}
termux-clipboard-set() {
	if [ -n "${WW_FAKE_CLIP:-}" ]; then
		cat > "$WW_FAKE_CLIP"
	else
		command termux-clipboard-set "$@"
	fi
}
# Xtrace (default OFF, WW_XTRACE=1 on)
if [ "${WW_XTRACE:-0}" = "1" ]; then
  exec 10>"$WW_XTRACE_LOG" 2>/dev/null
  export BASH_XTRACEFD=10
  export PS4='__WWXT__ L${LINENO}: '
  set -x
fi
# DEBUG trap (default ON, WW_DEBUG_TRAP=0 off)
if [ "${WW_DEBUG_TRAP:-1}" != "0" ]; then
  __ww_trap() { if [ -n "${__WW_IN_TRAP:-}" ]; then return; fi; __WW_IN_TRAP=1; printf '%s\n' "$BASH_COMMAND" >> "$WW_TRAP_LOG"; unset __WW_IN_TRAP; }
  trap '__ww_trap' DEBUG
fi
# __WW_CONTENT_START__
#!/data/data/com.termux/files/usr/bin/bash
set -Eeuo pipefail
umask 077

# ==================== SETUP ====================
SESSION="$(date +%Y%m%d-%H%M%S)-BUILD-SOURCE-SMOKE-RECONCILE-01"
CLOUD_BASELINE="8614c40eef56b89cd1e4301604be3c18946847f1"

GIT_ROOT="$(realpath -e "$HOME/ten-reepo")"
SOURCE_ROOT="$(realpath -e "$GIT_ROOT/ctrlui")"
PROGRESS="$SOURCE_ROOT/Progress.md"
HISTORY_DIR="$SOURCE_ROOT/artifacts/command-history"
BACKUP_DIR="$HOME/None/backup/ctrlui/$SESSION"
RUN_DIR="$HOME/None/tmp/ctrlui/$SESSION"

HISTORY_MD="$HISTORY_DIR/$SESSION.md"
HISTORY_SH="$HISTORY_DIR/$SESSION.sh"
SCRIPT_SOURCE="$(realpath -e "${BASH_SOURCE[0]}")"
LOCAL_HEAD="$(git -C "$GIT_ROOT" rev-parse HEAD)"

for tool in realpath git date mkdir chmod mktemp mv cp sha256sum python3; do
    command -v "$tool" >/dev/null 2>&1 || {
        printf 'SETUP_FAIL | MISSING_TOOL=%s\n' "$tool"
        exit 2
    }
done

mkdir -p "$BACKUP_DIR" "$RUN_DIR" "$HISTORY_DIR"
chmod 700 "$BACKUP_DIR" "$RUN_DIR"

printf 'SETUP | SESSION=%s\n' "$SESSION"
printf 'SETUP | CLOUD_BASELINE=%s\n' "$CLOUD_BASELINE"
printf 'SETUP | LOCAL_HEAD=%s\n' "$LOCAL_HEAD"
printf 'SETUP | GIT_ROOT=%s\n' "$GIT_ROOT"
printf 'SETUP | SOURCE_ROOT=%s\n' "$SOURCE_ROOT"
printf 'SETUP | BACKUP_DIR=%s\n' "$BACKUP_DIR"
printf 'SETUP | RUN_DIR=%s\n' "$RUN_DIR"

# ==================== MUTATE ====================
cp -p "$PROGRESS" "$BACKUP_DIR/Progress.md.before"

HISTORY_SH_TMP="$(mktemp "$HISTORY_DIR/.$SESSION.sh.XXXXXX")"
cp -p "$SCRIPT_SOURCE" "$HISTORY_SH_TMP"
chmod 600 "$HISTORY_SH_TMP"
mv -f "$HISTORY_SH_TMP" "$HISTORY_SH"

HISTORY_MD_TMP="$(mktemp "$HISTORY_DIR/.$SESSION.md.XXXXXX")"
{
    printf '# CtrlUi Command History — BUILD-SOURCE-SMOKE-RECONCILE\n\n'
    printf -- '- Session: %s\n' "$SESSION"
    printf -- '- Time: %s\n' "$(date '+%Y-%m-%d %H:%M:%S %z')"
    printf -- '- Objective: reconcile Build Source device smoke evidence and Progress.\n'
    printf -- '- Cloud baseline: th3h3m0i-del/ten-reepo main@%s\n' "$CLOUD_BASELINE"
    printf -- '- Local HEAD: %s\n' "$LOCAL_HEAD"
    printf -- '- Continues: 20261228-152400-BUILD-SOURCE-DEVICE-SMOKE-03\n'
    printf -- '- Scope: Progress.md and paired command-history record only.\n'
    printf -- '- Runtime evidence: user supplied exit 0; official build, install, launch and image-selection/preparation/back-navigation smoke PASS.\n'
    printf -- '- Source business mutation: none.\n'
    printf -- '- Backup: %s/Progress.md.before\n' "$BACKUP_DIR"
    printf -- '- Temp/log: %s\n' "$RUN_DIR"
    printf -- '- Status: GENERATED\n\n'
    printf '## History policy\n\n'
    printf '%s\n' '- Previous record remains immutable; its GENERATED status is not rewritten.'
    printf '%s\n' '- This record documents the later runtime evidence supplied by Bosz.'
    printf '%s\n' '- Preparation screen is navigation/UI only; no analysis provider execution is claimed.'
    printf '%s\n' '- This command is stored verbatim in the paired .sh file.'
} > "$HISTORY_MD_TMP"
chmod 600 "$HISTORY_MD_TMP"
mv -f "$HISTORY_MD_TMP" "$HISTORY_MD"

python3 -c 'import base64,os,sys,tempfile; p=sys.argv[1]; data=base64.b64decode(sys.argv[2]); fd,t=tempfile.mkstemp(prefix=".Progress.md.",dir=os.path.dirname(p)); f=os.fdopen(fd,"wb"); f.write(data); f.flush(); os.fsync(f.fileno()); f.close(); os.chmod(t,0o600); os.replace(t,p)' \
"$PROGRESS" \
"IyBDdHJsVWkg4oCUIFByb2dyZXNzCgojIyBIaeG7h24gdHLhuqFuZwoKLSBLaeG6v24gdHLDumM6IFN0YWJsZSBDb3JlIOKAkyBSZXBsYWNlYWJsZSBQcm92aWRlcnMvQWRhcHRlcnMg4oCTIEluZGVwZW5kZW50IE9yY2hlc3RyYXRpb24uCi0gUGjhuqFtIHZpOiBsb2NhbC1maXJzdCwgb2ZmbGluZSwgQW5kcm9pZCBuYXRpdmUuCi0gR3JhZGxlIGhp4buHbiBjaOG7iSBjw7MgbW9kdWxlIGA6YXBwYDsgcGFja2FnZSBib3VuZGFyeSBraMO0bmcgxJHhu5NuZyBuZ2jEqWEgR3JhZGxlIG1vZHVsZS4KLSBCdWlsZCBiYXNlbGluZTogQUdQIDkuNi4wLXJjMDEsIEdyYWRsZSA5LjkuNCwgS290bGluIDIuNS4wLCBKREsgMjEsIEtTUCAyLjMuMTYsIENvbXBvc2UgQk9NIDIwMjYuMTIuMDAsIFJvb20zIDMuMC4zLCBBUEkgMzcgKyBtaW5vciAxLCBtaW5TZGsgMjYsIHRhcmdldFNkayAzNywgQnVpbGQgVG9vbHMgMzcuMC4wLgotIERlYnVnIEJ1aWxkLCBVbml0IFRlc3QsIFJlbGVhc2UgQVBLIFJlbGVhc2UgQUFCIHbDoCBGcmVzaCBSODogcGlwZWxpbmUgYWxsIC0tZnJlc2ggxJHDoyBQQVNTIHRoZW8gaOG7kyBzxqEgdHLGsOG7m2MuCi0gUmVsZWFzZSBBUEsgdW5zaWduZWQ7IFJlbGVhc2UgQUFCIMSRw6MgeMOhYyBtaW5oIGNo4buvIGvDvSB0aGVvIGjhu5Mgc8ahIHRyxrDhu5tjLgotIEJ1aWxkIFNvdXJjZTogRGVidWcgQnVpbGQsIFVuaXQgVGVzdCwgY8OgaSDEkeG6t3QgRGVidWcgQVBLLCBt4bufIE1haW5BY3Rpdml0eSB2w6Agc21va2UgdGVzdCBjaOG7jW4g4bqjbmgg4oaSIGNodeG6qW4gYuG7iyDihpIgcXVheSBs4bqhaTogUEFTUyB0aGVvIHJ1bnRpbWUgb3V0cHV0IHNlc3Npb24gYDIwMjYxMjI4LTE1MjQwMC1CVUlMRC1TT1VSQ0UtREVWSUNFLVNNT0tFLTAzYC4KLSBDaMawYSBjw7MgRmVhdHVyZSBuw6BvIMSRxrDhu6NjIG5naGnhu4dtIHRodSDEkeG7pyBuxINtIHRpw6p1IGNow60gdOG6oWkgU+G7lSBuZW8uCgojIyDEkMOjIGhvw6BuIHThuqV0CgotIER1eeG7h3Qga2nhur9uIHRyw7pjIGxvZ2ljIHbDoCBjw6J5IHRyw6FjaCBuaGnhu4dtIHbhuq10IGzDvS4KLSBEdXnhu4d0IGJ1aWxkIGJhc2VsaW5lIHF1YSBwcm9qZWN0IHRo4butIG5naGnhu4dtIGPDtCBs4bqtcC4KLSBEdXnhu4d0IEFwcCBTaGVsbCwgTmF2aWdhdGlvbiBTdGF0ZSwgQmFjayBTdGFjayB2w6Agbmd1ecOqbiB04bqvYyBwaOG7pWMgaOG7k2kgTGl2ZS4KLSBU4bqhbyBBcHAgU2hlbGwsIE5hdmlnYXRpb24sIERlc2lnbiBTeXN0ZW0gdsOgIG3DoG4gaMOsbmggY2jhu41uIGxv4bqhaSBMaXZlLgotIFThuqFvIGAuaWdpdGlnbm9yZWAgdsOgIG3DoG4gaMOsbmggY+G6rXAgbmjhuq10IG5nw7RpIGdpdCBjaOG7iSBz4bqjbi4KLSBCdWlsZCBEZWJ1ZywgVW5pdCBUZXN0LCBSZWxlYXNlIEFQSywgUmVsZWFzZSBBQUIgdsOgIEZyZXNoIFI4IMSRw6MgY8OzIGvhur90IFBBU1MgdHJvbmcgaOG7kyBzxqEgdHLGsOG7m2MuCi0gU3RhcnR1cCBzbW9rZSB2w6Aga2nhu4NtIHRo4butIHRo4bunIGPDtG5nIEFwcCBTaGVsbCAvIE5hdmlnYXRpb24gxJHDoyBjw7Mga+G6v3QgcXXhuqMgUEFTUyB0cm9uZyBo4buTIHPGoSB0csaw4bubYy4KLSBEdXnhu4d0IEJ1aWxkIFNvdXJjZToKICAtIEJ1aWxkIHRoxrDhu51uZyB0w6FjaCBiaeG7h3QgQnVpbGQgTGl2ZS4KICAtIEhhaSBuZ3Xhu5NuOiDhuqNuaCBjaOG7pXAgbcOgbiBow6xuaCB2w6AgVGVtcGxhdGUgbG9jYWwuCiAgLSBI4buneSBQaG90byBQaWNrZXIga2jDtG5nIHThuqFvIG5ndeG7k24gbeG7m2kuCiAgLSDhuqJuaCBs4buXaSBraMO0bmcgbMOgbSBt4bqldCBuZ3Xhu5NuIGjhu6NwIGzhu4cgdHLGsOG7m2MgxJHDsy4KICAtIEtobyBt4bqrdSBy4buXbmcgY2jhu4kgxJHGsOG7o2MgYsOhbyBy4buXbmcga2hpIFJlcG9zaXRvcnkgdGjhu7FjIHPhu7EgdHLhuqMgZGFuaCBzw6FjaCBy4buXbmcuCiAgLSBDaOG7iSBDb250aW51ZSBraGkgY8OzIMSR4bqndSB2w6BvIGjhu6NwIGzhu4c7IENvbnRpbnVlIGtow7RuZyB04buxIGNo4bqheSBwaMOibiB0w61jaC4KLSBUcmnhu4NuIGtoYWkgU291cmNlIGzhuqduIMSR4bqndSBjaG8gQnVpbGQgU291cmNlOgogIC0gVUkgU3RhdGUsIEV2ZW50IHbDoCByZWR1Y2VyIMSR4buZYyBs4bqtcCDEkeG7gyBraeG7g20gdGjhu60uCiAgLSBBbmRyb2lkIFBob3RvIFBpY2tlciDEkcaw4bujYyBjw7QgbOG6rXAgdHJvbmcgUGxhdGZvcm0gYWRhcHRlci4KICAtIEltYWdlIHZhbGlkYXRvciBraeG7g20gdHJhIE1JTUUgdsOgIGto4bqjIG7Eg25nIG3hu58vxJHhu41jIG7hu5lpIGR1bmcuCiAgLSBUZW1wbGF0ZSBDYXRhbG9nIGFwcGxpY2F0aW9uIGNvbnRyYWN0OyBt4bq3YyDEkeG7i25oIE5vdENvbmZpZ3VyZWQsIGtow7RuZyBnaeG6oSBs4G0ga2hvIG3huqt1IHLhu5duZy4KICAtIEJ1aWxkIFNvdXJjZSBzZXNzaW9uIHN0YXRlIGdp4buvIHRyb25nIGLhu5kgbmjhu5sga2hpIHByb2Nlc3MgY8OybiBz4buRbmc7IGtow7RuZyBsxrB1IFVSSSB2w6BvIGRhdGFiYXNlLgogIC0gQ29udGludWUgbeG7nyBixrDhu5tjIGNodeG6qW4gYuG7izsgY2jGsGEgZ+G7jWkgcHJvdmlkZXIgcGjDom4gdMOtY2guCiAgLSBVbml0IFRlc3QgY2hvIHJlZHVjZXI6IFBBU1MgdHJvbmcgc2Vzc2lvbiBgMjAyNjEyMjgtMDI1NjIzLUJVSUxELVNPVVJDRS1WRVJJRlktMDFgLgotIERldmljZSBzbW9rZSBCdWlsZCBTb3VyY2U6CiAgLSBPZmZpY2lhbCBidWlsZCBvcmNoZXN0cmF0b3IgYGN0cmx1aS1idWlsZC5zaCBkZWJ1Z2A6IFBBU1MuCiAgLSBgYWRiIGluc3RhbGwgLXJgOiBQQVNTLgogIC0gTeG7nyBgZGV2LmJvc3ouY3RybHVpLy5hcHAuTWFpbkFjdGl2aXR5YDogUEFTUy4KICAtIENo4buNbiDhuqNuaCwgdsOgbyBtw6BuIGjDrG5oIGNodeG6qW4gYuG7iyB2w6AgcXVheSBs4bqhaSBtw6BuIGjDrG5oIHRyxrDhu5tjOiBQQVNTHoG7oW8geMOhYyBuaOG6rW4gY+G7p2EgQm9zei4KICAtIENoxrBhIGtp4buDbSB0aOG7rSBo4buneSBQaG90byBQaWNrZXIsIOG6o25oIGtow7RuZyDEkeG7jWMgxJHGsOG7o2MgaG/hurdjIGx14buTbmcgVGVtcGxhdGUuCgojIyDEkGFuZyBsw6BtCgotIEJ1aWxkIFNvdXJjZTogc21va2UgdGVzdCBjaOG7jW4g4bqjbmggdsOgIMSRaeG7gXUgaMaw4bubbmcgY2jhuqVwIGjhuqFuIHRyxrDhu5tjOyBjaMawYSBjaOG7qWEgxJF1xJHhuqF0IHRoxrDhu5tjIHRoZW8gxJHhu6cgbsSDbSB0acOqdSBjaMOtIHRyb25nIFPhu5UgbmVvLgotIFRlbXBsYXRlIENhdGFsb2cgY2jGsGEgbmjhu5FpIFJlcG9zaXRvcnkgbG9jYWw7IGNhbm9uaWNhbCBUZW1wbGF0ZSBtb2RlbCB2w6AgcGVyc2lzdGVuY2UgY2jGsGEgxJHGsOG7o2MgdOG7sSBzdXkgZGnhu4VuLgotIELGsOG7m2MgY2h14bqpbiBi4buLIGhp4buHbiBjaOG7iSBsw6AgxJFp4buBdSBoxrDhu5tuZy9VSTsgY2jGsGEgY8OzIHjhu60gbMO9IHBow6JuIHTDrWNoIHRo4buxYyB04bq/LgoKIyMgVGnhur9wIHRoZW8KCjEuIFRoaeG6v3Qga+G6vyBo4bujcCDEkeG7k25nIGNodeG6qW4gYuG7iy9waMOibiB0w61jaCB2w6AgdHLhuqFuZyB0aMOhaSDEkeG6p3UgdsOgby/EkeG6p3UgcmEgdHLGsOG7m2Mga2hpIHTDrWNoIGjhu6NwIER1bXAsIFZpc2lvbiBob+G6t2MgSHlicmlkLgoyLiBYw6FjIMSR4buLbmggcmFuaCBnaeG7m2kgbOG7l2ksIGxvYWRpbmcsIGjhu6d5IHbDoCByZXRyeSBjaG8gYsaw4bubYyBwaMOibiB0w61jaDsgY2jGsGEgdOG7sSBjaOG7jW4gcHJvdmlkZXIuCjMuIFRoaeG6v3Qga+G6vyBjYW5vbmljYWwgVGVtcGxhdGUgbW9kZWwsIFJlcG9zaXRvcnkgdsOgIHBlcnNpc3RlbmNlIHRyxrDhu5tjIGtoaSBu4buRaSBUZW1wbGF0ZSBDYXRhbG9nLgo0LiBC4buVIHN1bmcgc21va2UgdGVzdCBQaG90byBQaWNrZXI6IGjhu6d5IGNo4buNbiwg4bqjbmgga2jDtG5nIMSR4buNYyDEkcaw4bujYywgY2h1eeG7g24gcXVhIGzhuqFpIGdp4buvYSBuZ3Xhu5NuIOG6o25oIHbDoCBt4bqrdS4KNS4gTmdoaeG7h20gdGh1IEJ1aWxkIHRoZW8gxJHhu6cgbsSDbSB0acOqdSBjaMOtIHRyb25nIFPhu5UgbmVvOyBjaOG7iSBQQVNTIGtoaSBj4bqjIG7Eg20gY8O5bmcgxJHhuqF0LgoKIyMgSOG7kyBzxqEgbGnDqm4gcXVhbgoKLSBDb21tYW5kIGhpc3Rvcnk6IGBjdHJsdWkvYXJ0aWZhY3RzL2NvbW1hbmQtaGlzdG9yeS8yMDI2MTIyOC0wMjUzMjMtQlVJTEQtU09VUkNFLUlNUEwtMDIubWRgIHbDoCBgLnNoYC4KLSBDb21tYW5kIGhpc3Rvcnk6IGBjdHJsdWkvYXJ0aWZhY3RzL2NvbW1hbmQtaGlzdG9yeS8yMDI2MTIyOC0xNDIyMDAtQlVJTEQtU09VUkNFLVJFQ09OQ0lMRS0wMS5tZGAgdsOgIGAuc2hgLgotIENvbW1hbmQgaGlzdG9yeTogYGN0cmx1aS9hcnRpZmFjdHMvY29tbWFuZC1oaXN0b3J5LzIwMjYxMjI4LTE1MjQwMC1CVUlMRC1TT1VSQ0UtREVWSUNFLVNNT0tFLTAzLm1kYCB2w6AgYC5zaGAgKGJhuqNuIGdoaSBjxakgYuG6pXQgYmnhur9uOyB0cuG6oW5nIHRo4bqjaSBs4buLY2ggc+G7oSBnaeG7rSkgLgotIENvbW1hbmQgaGlzdG9yeTogYGN0cmx1aS9hcnRpZmFjdHMvY29tbWFuZC1oaXN0b3J5L2AgKHTDqm4gc2Vzc2lvbiBjw6FwIG5o4bqtdCkuCi0gQnVpbGQgU291cmNlIHZlcmlmaWNhdGlvbjogRGVidWcgQnVpbGQ9UEFTUzsgVW5pdCBUZXN0PVBBU1MuCi0gRGV2aWNlIHNtb2tlIGV2aWRlbmNlOiBgMjAyNjEyMjgtMTUyNDAwLUJVSUxELVNPVVJDRS1ERVZJQ0UtU01PS0UtMDNgOyDEkeG7m2kgc+G7oWF0IGLhurFuZyBi4bqjbiBnaGkgdGnhur9wIG7hu5FpIGPhu6dhIHBoaWVuIGPhu6dhIEJvc3ouCi0gQmFja3VwIFByb2dyZXNzIHRyxrDhu5tjIGPhuq1wIG5o4bqtdDogZ2hpIHThuqFpIGLhuqNuIGdoaSBjb21tYW5kLWhpc3RvcnkgY+G7p2EgcGhpw6puIGPhuq1wIG5o4bqtdC4KCiMjIEZpbGUgdsOgIGJhY2t1cAoKLSBTb3VyY2U6IGBjdHJsdWkvYXBwL3NyYy9tYWluL2phdmEvZGV2L2Jvc3ovY3RybHVpL2NvcmUvYXBwbGljYXRpb24vYnVpbGQvYC4KLSBTb3VyY2U6IGBjdHJsdWkvYXBwL3NyYy9tYWluL2phdmEvZGV2L2Jvc3ovY3RybHVpL3BsYXRmb3JtL2FuZHJvaWQvbWVkaWEvYC4KLSBTb3VyY2U6IGBjdHJsdWkvYXBwL3NyYy9tYWluL2phdmEvZGV2L2Jvc3ovY3RybHVpL2ZlYXR1cmVzL2J1aWxkL2AuCi0gU291cmNlIGPhuq1wIG5o4bqtdDogYGN0cmx1aS9hcHAvc3JjL21haW4vamF2YS9kZXYvYm9zei9jdHJsdWkvYXBwL0FwcEdyYXBoLmt0YC4KLSBTb3VyY2UgY+G6rXAgbmjhuq10OiBgY3RybHVpL2FwcC9zcmMvbWFpbi9qYXZhL2Rldi9ib3N6L2N0cmx1aS9hcHAvQ3RybFVpQXBwLmt0YC4KLSBTb3VyY2UgY+G6rXAgbmjhuq10OiBgY3RybHVpL2FwcC9zcmMvbWFpbi9qYXZhL2Rldi9ib3N6L2N0cmx1aS9hcHAvbmF2aWdhdGlvbi9OYXZpZ2F0aW9uSG9zdC5rdGAuCi0gVGVzdDogYGN0cmx1aS9hcHAvc3JjL3Rlc3QvamF2YS9kZXYvYm9zei9jdHJsdWkvZmVhdHVyZXMvYnVpbGQvYC4KLSBI4buTIHPGoTogYGN0cmx1aS9Qcm9ncmVzcy5tZGAuCi0gQ29tbWFuZCBoaXN0b3J5OiBgY3RybHVpL2FydGlmYWN0cy9jb21tYW5kLWhpc3RvcnkvYC4K"

printf 'MUTATE | PROGRESS=%s\n' "$PROGRESS"
printf 'MUTATE | HISTORY_MD=%s\n' "$HISTORY_MD"
printf 'MUTATE | HISTORY_SH=%s\n' "$HISTORY_SH"

# ==================== REPORT ====================
printf '\n===== BACKUP AND HASHES =====\n'
printf 'BACKUP=%s\n' "$BACKUP_DIR/Progress.md.before"
sha256sum "$PROGRESS" "$BACKUP_DIR/Progress.md.before" "$HISTORY_MD" "$HISTORY_SH"

printf '\n===== GIT STATUS =====\n'
git -C "$GIT_ROOT" status -s --untracked-files=all

printf '\n===== GIT DIFF STAT =====\n'
git -C "$GIT_ROOT" diff HEAD --stat

printf '\nREPORT | SESSION=%s\n' "$SESSION"
printf 'REPORT | PROGRESS=UPDATED_LOCAL\n'
printf 'REPORT | HISTORY=CREATED_LOCAL\n'
printf 'REPORT | CLOUD_SYNC=NOT_PERFORMED\n'
# Cleanup trace/trap
set +x 2>/dev/null || true
exec 10>&- 2>/dev/null || true
trap - DEBUG 2>/dev/null || true
