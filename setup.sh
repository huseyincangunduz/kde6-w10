#!/usr/bin/env bash
# Windows 10 look for KDE Plasma 6: runs kur.sh with English messages.
# Usage: ./setup.sh [-y] [--no-klassy] [--no-panel]
W10_DIL=en exec "$(dirname "${BASH_SOURCE[0]}")/kur.sh" "$@"
