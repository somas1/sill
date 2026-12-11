#!/bin/bash
# MonitorViewport (iOSClient/MonitorViewport.swift) on its own: the screen facts and the room a device's viewport
# carries while an external display shows the picture: the monitor's, never a phone's, held inside what a host takes.
#   Tests/checks/monitor-viewport/run.sh             compile and run the check
#   Tests/checks/monitor-viewport/run.sh --mutants   one-line mutants of MonitorViewport.swift; each must fail it
here="$(cd "$(dirname "$0")" && pwd)"
source "$here/../common.sh"
if [ "${1:-}" = "--mutants" ]; then run_mutants python3 "$here/mutants.py"; exit; fi
rm -f "$out/check"
swiftc -O iOSClient/MonitorViewport.swift "$here/main.swift" -o "$out/check"
"$out/check"
