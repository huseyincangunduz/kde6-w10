#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Hüseyin Can Gündüz
# SPDX-License-Identifier: GPL-3.0-or-later
#
# translate/*.po dosyalarını KDE'nin okuduğu contents/locale altına derler.
# Compiles translate/*.po into contents/locale, where KDE reads them.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"
for po in plasmoid/*/translate/*.po; do
    p="${po%/translate/*}"
    hedef="$p/contents/locale/$(basename "$po" .po)/LC_MESSAGES"
    mkdir -p "$hedef"
    msgfmt -o "$hedef/plasma_applet_$(basename "$p").mo" "$po"
done
