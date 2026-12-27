#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Hüseyin Can Gündüz
# SPDX-License-Identifier: GPL-3.0-or-later
#
# Windows 10 look for KDE Plasma 6: runs kur.sh with English messages.
# Usage: ./setup.sh [-y] [--dark|--light] [--accent COLOR] [--no-klassy] [--no-panel]
W10_DIL=en exec "$(dirname "${BASH_SOURCE[0]}")/kur.sh" "$@"
