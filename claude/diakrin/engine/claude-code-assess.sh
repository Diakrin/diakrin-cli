#!/bin/sh
# Claude Code hook of the Diakrin plugin (the public Claude package and the private one, never the directory edition). It passes the hook call on stdin to
# the signed local engine, which maps it to category enums on this computer, checks it with Diakrin and prints Claude Code's answer (nothing for
# "allow"). Without the engine, or with an engine that does not know `hook assess` yet, it prints nothing and never fails the host.
# Usage: claude-code-assess.sh user-prompt|pre-tool|post-tool|session-end [--when-connected] (the last two events keep the session's approvals)
# --when-connected (the public package): do nothing on a computer nobody connected. `diakrin connect` writes device.json after the person approved
# this computer in Diakrin, and `diakrin disconnect` removes it. A connection that Diakrin ended keeps its file, and with it the checks.
engine="$HOME/.diakrin/bin/diakrin"
case "$1" in user-prompt|pre-tool|post-tool|session-end) ;; *) exit 0 ;; esac
case "${2-}" in
  '') ;;
  --when-connected) [ -f "$HOME/.diakrin/device.json" ] || exit 0 ;;
  *) exit 0 ;;
esac
if [ -x "$engine" ]; then
  "$engine" hook assess --event "$1" --host claude-code 2>/dev/null || true
fi
exit 0
