# Claude Code hook: animate `git push` commands that the agent runs.
import json, os, re, subprocess, sys
d = json.load(sys.stdin)
cmd = d.get("tool_input", {}).get("command", "")
if re.search(r"(^|[;&|]\s*)git(\s+-[Cc]\s+\S+)*\s+push\b", cmd) and "--dry-run" not in cmd:
    action = {"PreToolUse": "start", "PostToolUse": "done", "PostToolUseFailure": "fail"}[d["hook_event_name"]]
    hop = os.path.expanduser("~/Applications/Hop.app/Contents/MacOS/Hop")
    subprocess.run([hop, action, "push", d.get("tool_use_id", "agent")], capture_output=True)
