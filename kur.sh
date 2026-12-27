#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Hüseyin Can Gündüz
# SPDX-License-Identifier: GPL-3.0-or-later
#
# KDE Plasma 6 için Windows 10 görünümü kurulum betiği.
# Kullanım: ./kur.sh [-y] [--koyu|--acik] [--vurgu RENK] [--klassysiz] [--panelsiz]
# English: run ./setup.sh (same installer, English messages)
set -euo pipefail

KLASSY_REPO="https://github.com/paulmcauley/klassy"
KLASSY_DAL="${KLASSY_DAL:-plasma6.6}" # Klassy'nin kararlı dalı
KLASSY_ONAYAR="Defenestrated 10"

BURASI="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VERI="${XDG_DATA_HOME:-$HOME/.local/share}"
AYAR="${XDG_CONFIG_HOME:-$HOME/.config}"
ONBELLEK="${XDG_CACHE_HOME:-$HOME/.cache}/kde6-w10"

# Mesaj dili: setup.sh bunu "en" yapar
DIL="${W10_DIL:-tr}"
m() { if [ "$DIL" = en ]; then printf '%s' "$2"; else printf '%s' "$1"; fi; }

HEP_EVET=0 KLASSY=1 PANEL=1 TEMA="" VURGU=""
while [ $# -gt 0 ]; do
    arg="$1"; shift
    case "$arg" in
        --vurgu|--accent)
            [ $# -gt 0 ] || { echo "$(m "$arg bir renk ister, tırnak içinde: $arg \"#00d3b8\"" "$arg needs a color, in quotes: $arg \"#00d3b8\"")" >&2; exit 2; }
            VURGU="$1"; shift ;;
        --vurgu=*|--accent=*) VURGU="${arg#*=}" ;;
        -y|--evet|--yes) HEP_EVET=1 ;;
        --koyu|--dark) TEMA=koyu ;;
        --acik|--açık|--light) TEMA=acik ;;
        --klassysiz|--no-klassy) KLASSY=0 ;;
        --panelsiz|--no-panel) PANEL=0 ;;
        -h|--help|--yardim)
            m "Kullanım: ./kur.sh [-y] [--koyu|--acik] [--vurgu RENK] [--klassysiz] [--panelsiz]
  -y            Soru sormadan devam et
  --koyu        Koyu temayı uygula
  --acik        Açık temayı uygula
  --vurgu RENK  Windows mavisi yerine bu rengi kullan, örneğin \"#00d3b8\".
                Sonraki kurulumlarda hatırlanır, \"mavi\" yazınca geri döner
  --klassysiz   Klassy'yi kurma, ayarlarına dokunma
  --panelsiz    Panelin düzenini değiştirme
" "Usage: ./setup.sh [-y] [--dark|--light] [--accent COLOR] [--no-klassy] [--no-panel]
  -y            Do not ask questions
  --dark        Apply the dark theme
  --light       Apply the light theme
  --accent COLOR  Use this color instead of Windows blue, for example \"#00d3b8\".
                Remembered by later runs, \"blue\" goes back
  --no-klassy   Do not install Klassy or touch its settings
  --no-panel    Do not change the panel layout
"
            echo
            exit 0 ;;
        *) echo "$(m "Bilinmeyen seçenek: $arg (yardım: --help)" "Unknown option: $arg (see --help)")" >&2; exit 2 ;;
    esac
done

case "${VURGU,,}" in
    ""|mavi|blue) VURGU="${VURGU:+mavi}" ;;
    *)
        VURGU="${VURGU#\#}"; VURGU="${VURGU,,}"
        [[ "$VURGU" =~ ^[0-9a-f]{6}$ ]] || { echo "$(m "Renk #RRGGBB biçiminde olmalı, örneğin \"#00d3b8\"" "The color must look like #RRGGBB, for example \"#00d3b8\"")" >&2; exit 2; } ;;
esac

bilgi() { printf '\n\033[1;34m==>\033[0m %s\n' "$*"; }
uyari() { printf '\033[1;33m!!\033[0m %s\n' "$*" >&2; }
hata()  { printf '\033[1;31m%s\033[0m %s\n' "$(m Hata: Error:)" "$*" >&2; exit 1; }
sor() {
    [ "$HEP_EVET" = 1 ] && return 0
    [ -t 0 ] || return 1
    local cevap
    read -rp "$1 $(m "[E/h]" "[Y/n]") " cevap
    [[ -z "$cevap" || "$cevap" =~ ^[EeYy] ]]
}

[ "$(id -u)" != 0 ] || hata "$(m "Betiği root olarak çalıştırma. Gereken yerde sudo'yu kendisi sorar." "Do not run this as root. It asks for sudo when needed.")"
for k in kpackagetool6 kwriteconfig6 plasma-apply-colorscheme plasma-apply-desktoptheme; do
    command -v "$k" >/dev/null || hata "$(m "$k bulunamadı. Bu betik KDE Plasma 6 ister." "$k not found. This script needs KDE Plasma 6.")"
done
QDBUS="$(command -v qdbus-qt6 || command -v qdbus6 || command -v qdbus || true)"

# --- Tema --------------------------------------------------------------------
# Seçim yapılmadıysa kullanılan tema korunur, ilk kurulumda koyu seçilir
if [ -z "$TEMA" ]; then
    TEMA=koyu
    if grep -qs '^name=w10-light$' "$AYAR/plasmarc"; then TEMA=acik; fi
    if [ "$HEP_EVET" = 0 ] && [ -t 0 ]; then
        if [ "$TEMA" = koyu ]; then secenek="$(m "[K/a]" "[D/l]")"; else secenek="$(m "[k/A]" "[d/L]")"; fi
        read -rp "$(m "Koyu tema mı, açık tema mı?" "Dark or light theme?") $secenek " cevap
        case "$cevap" in
            [KkDd]*) TEMA=koyu ;;
            [AaLl]*) TEMA=acik ;;
        esac
    fi
fi
if [ "$TEMA" = acik ]; then STIL=w10-light RENK=W10Light; else STIL=w10-dark RENK=W10Dark; fi

# --- Yedek -------------------------------------------------------------------
YEDEK="$VERI/kde6-w10-yedek/$(date +%Y%m%d-%H%M%S)"
mkdir -p "$YEDEK"
for d in kdeglobals kwinrc plasmarc kde6-w10rc plasma-org.kde.plasma.desktop-appletsrc klassy; do
    if [ -e "$AYAR/$d" ]; then cp -r "$AYAR/$d" "$YEDEK/"; fi
done
bilgi "$(m "Ayarların yedeği: $YEDEK" "Backup of your settings: $YEDEK")"

# --- Vurgu rengi -------------------------------------------------------------
# Verilmediyse önceki kurulumda seçilen renk korunur
if [ -z "$VURGU" ]; then
    VURGU="$(sed -n 's/^Vurgu=\([0-9a-f]\{6\}\)$/\1/p' "$AYAR/kde6-w10rc" 2>/dev/null || true)"
elif [ "$VURGU" = mavi ]; then
    VURGU=""
    rm -f "$AYAR/kde6-w10rc"
else
    mkdir -p "$AYAR"
    printf '[General]\nVurgu=%s\n' "$VURGU" >"$AYAR/kde6-w10rc"
fi

# Kurulu bir renk dosyasındaki Windows mavisini ve tonlarını vurgu rengine çevirir.
# KDE'nin kendi vurgu ayarı rengi arka planla karıştırıp yazıyı siyah yapabiliyor.
boya() {
    [ -n "$VURGU" ] || return 0
    local gecici
    gecici="$(mktemp)"
    awk -v r=$((16#${VURGU:0:2})) -v g=$((16#${VURGU:2:2})) -v b=$((16#${VURGU:4:2})) '
        function dogrusal(c) { c /= 255; return c <= 0.04045 ? c / 12.92 : ((c + 0.055) / 1.055) ^ 2.4 }
        function karsitlik(k) { return 1.05 / (0.2126 * dogrusal(r * k) + 0.7152 * dogrusal(g * k) + 0.0722 * dogrusal(b * k) + 0.05) }
        function koyu(k) { return sprintf("%d,%d,%d", r * k + 0.5, g * k + 0.5, b * k + 0.5) }
        function acik(k) { return sprintf("%d,%d,%d", r + (255 - r) * k + 0.5, g + (255 - g) * k + 0.5, b + (255 - b) * k + 0.5) }
        BEGIN {
            FS = OFS = "="
            # Üstündeki beyaz yazı okunsun
            for (k = 1; karsitlik(k) < 3; k -= 0.01);
            r *= k; g *= k; b *= k
            yeni["0,120,215"] = koyu(1)
            yeni["0,102,204"] = yeni["0,90,158"] = koyu(0.75)
            yeni["0,62,112"] = koyu(0.52)
            yeni["118,185,237"] = acik(0.5)
            yeni["204,228,247"] = acik(0.8)
            yeni["225,240,252"] = acik(0.88)
        }
        $2 in yeni { $2 = yeni[$2] }
        { print }' "$1" >"$gecici" && cat "$gecici" >"$1"
    rm -f "$gecici"
}

# --- Klassy ------------------------------------------------------------------
klassy_kur() {
    command -v dnf >/dev/null || {
        uyari "$(m "Klassy'yi yalnızca Fedora'da (dnf) otomatik kurabiliyorum." "Klassy can only be installed automatically on Fedora (dnf).")"
        uyari "$(m "Kendi dağıtımın için: $KLASSY_REPO  Kurduktan sonra bu betiği yeniden çalıştır." "For your distribution see $KLASSY_REPO and run this script again afterwards.")"
        return 1
    }
    # Liste Klassy'nin README dosyasından
    sudo dnf install ${1:+"$1"} git cmake gcc-c++ extra-cmake-modules gettext \
        "cmake(KF5Config)" "cmake(KF5CoreAddons)" "cmake(KF5FrameworkIntegration)" \
        "cmake(KF5GuiAddons)" "cmake(KF5WindowSystem)" "cmake(KF5I18n)" \
        "cmake(Qt5DBus)" "cmake(Qt5Quick)" "cmake(Qt5Widgets)" "cmake(Qt5X11Extras)" \
        "cmake(KDecoration3)" "cmake(KF6ColorScheme)" "cmake(KF6Config)" \
        "cmake(KF6CoreAddons)" "cmake(KF6FrameworkIntegration)" "cmake(KF6GuiAddons)" \
        "cmake(KF6I18n)" "cmake(KF6KCMUtils)" "cmake(KF6WindowSystem)" "cmake(Qt6Core)" \
        "cmake(Qt6DBus)" "cmake(Qt6Quick)" "cmake(Qt6Svg)" "cmake(Qt6Widgets)" "cmake(Qt6Xml)" || return 1

    local kaynak="$ONBELLEK/klassy"
    mkdir -p "$ONBELLEK"
    if [ -d "$kaynak/.git" ]; then
        git -C "$kaynak" fetch --depth 1 origin "$KLASSY_DAL" &&
            git -C "$kaynak" checkout -q --detach FETCH_HEAD || return 1
    else
        git clone --depth 1 -b "$KLASSY_DAL" "$KLASSY_REPO" "$kaynak" || return 1
    fi
    cmake -S "$kaynak" -B "$kaynak/build" -DCMAKE_INSTALL_PREFIX=/usr -DCMAKE_BUILD_TYPE=Release \
        -DBUILD_TESTING=OFF -DKDE_INSTALL_USE_QT_SYS_PATHS=ON &&
        cmake --build "$kaynak/build" -j "$(nproc)" &&
        sudo cmake --install "$kaynak/build" || return 1
}

if [ "$KLASSY" = 1 ]; then
    if ! command -v klassy-settings >/dev/null; then
        bilgi "$(m "Klassy kurulu değil" "Klassy is not installed")"
        if sor "$(m "Resmî deposundan indirip derleyeyim mi? (sudo ister)" "Download and build it from the official repository? (needs sudo)")"; then
            dnf_evet=""; [ "$HEP_EVET" = 1 ] && dnf_evet="-y"
            klassy_kur "$dnf_evet" || uyari "$(m "Klassy kurulamadı, onsuz devam ediyorum." "Klassy could not be installed, continuing without it.")"
            hash -r
        fi
    fi
    if command -v klassy-settings >/dev/null; then
        bilgi "$(m "Klassy ön ayarı: $KLASSY_ONAYAR" "Klassy preset: $KLASSY_ONAYAR")"
        if klassy-settings -w "$KLASSY_ONAYAR"; then
            # Ön ayar pencerelerin etrafına çizgi çekiyor. Onu kaldır, gölge yeterli.
            for durum in Active Inactive; do
                kwriteconfig6 --file klassy/klassyrc --group WindowOutlineStyle --key "WindowOutlineStyle$durum" WindowOutlineNone
            done
            kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key library org.kde.klassy
            kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key theme Klassy
            kwriteconfig6 --notify --file kdeglobals --group KDE --key widgetStyle Klassy
            if [ -n "$QDBUS" ]; then "$QDBUS" org.kde.KWin /KWin reconfigure >/dev/null 2>&1 || true; fi
        else
            uyari "$(m "Ön ayar yüklenemedi. Klassy ayarlarında Presets > $KLASSY_ONAYAR ile elle seçebilirsin." "Could not load the preset. Pick it by hand in Klassy settings: Presets > $KLASSY_ONAYAR.")"
        fi
    else
        uyari "$(m "Klassy yok: pencere çerçeveleri değişmeyecek." "No Klassy: window decorations will not change.")"
    fi
fi

# --- Dosyalar ----------------------------------------------------------------
bilgi "$(m "Renk şemaları ve Plasma stilleri" "Color schemes and Plasma styles")"
mkdir -p "$VERI/color-schemes" "$VERI/plasma/desktoptheme"
cp "$BURASI"/renk-semasi/*.colors "$VERI/color-schemes/"
for s in W10Dark W10Light; do boya "$VERI/color-schemes/$s.colors"; done
for s in w10-dark w10-light; do
    mkdir -p "$VERI/plasma/desktoptheme/$s"
    cp -r "$BURASI/plasma-stili/$s/." "$VERI/plasma/desktoptheme/$s/"
    boya "$VERI/plasma/desktoptheme/$s/colors"
done

bilgi "$(m "Plasmoid'ler" "Widgets")"
for p in "$BURASI"/plasmoid/*/; do
    id="$(basename "$p")"
    islem=-i; [ -d "$VERI/plasma/plasmoids/$id" ] && islem=-u
    kpackagetool6 -t Plasma/Applet "$islem" "$p"
done

# --- Uygula ------------------------------------------------------------------
bilgi "$(m "Görünüm uygulanıyor" "Applying the look")"
# Özel vurgu rengi şemanın renklerini eziyor. Zaten seçili olan şema yeniden
# uygulanmadığı için araya başka bir şema giriyor.
kwriteconfig6 --file kdeglobals --group General --key AccentColor --delete
plasma-apply-colorscheme BreezeDark >/dev/null || true
plasma-apply-colorscheme "$RENK"
plasma-apply-desktoptheme "$STIL"

if [ "$PANEL" = 1 ]; then
    if [ -z "$QDBUS" ]; then
        uyari "$(m "qdbus bulunamadı, plasmoid'leri panele elle ekle." "qdbus not found, add the widgets to the panel by hand.")"
    elif sor "$(m "Panel Windows 10 gibi düzenlensin mi? (başlat menüsü, masaüstünü göster, gizli simgeler)" "Arrange the panel like Windows 10? (start menu, show desktop, hidden icons)")"; then
        bilgi "Panel"
        "$QDBUS" org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "var en = $([ "$DIL" = en ] && echo true || echo false);"'
var on = "com.github.huseyincangunduz.";
function degistir(p, eskiler, yeni) {
    if (p.widgets(on + yeni).length) { print(yeni + (en ? ": already there" : ": zaten var") + "\n"); return; }
    for (var i = 0; i < eskiler.length; i++) {
        var e = p.widgets(eskiler[i]);
        if (!e.length) continue;
        var sira = e[0].index;
        var w = p.addWidget(on + yeni);
        if (!w || !w.id) { print(yeni + (en ? ": could not be added" : ": eklenemedi") + "\n"); return; }
        e[0].remove();
        w.index = sira;
        print(yeni + (en ? ": added" : ": eklendi") + "\n");
        return;
    }
}
var ps = panels();
for (var i = 0; i < ps.length; i++) {
    var p = ps[i];
    degistir(p, ["org.kde.plasma.kickoff", "org.kde.plasma.kicker", "org.kde.plasma.kickerdash"], "baslat10");
    degistir(p, ["org.kde.plasma.showdesktop", "org.kde.plasma.minimizeall"], "peek10");
    var t = p.widgets("org.kde.plasma.systemtray");
    if (!t.length) continue;
    p.floating = false; // Windows 10 gibi kenara yapışık
    if (p.widgets(on + "tepsi10").length) { print("tepsi10" + (en ? ": already there" : ": zaten var") + "\n"); continue; }
    var w = p.addWidget(on + "tepsi10");
    if (w && w.id) { w.index = t[0].index; print("tepsi10" + (en ? ": added" : ": eklendi") + "\n"); } else print("tepsi10" + (en ? ": could not be added" : ": eklenemedi") + "\n");
}' || uyari "$(m "Panele ulaşılamadı, plasmoid'leri elle ekle." "Could not reach the panel, add the widgets by hand.")"
    fi
fi

bilgi "$(m "Bitti" "Done")"
echo "$(m "Plasmoid güncellemelerinin görünmesi için paneli yeniden başlat:" "Restart the panel to load widget updates:")"
echo "  systemctl --user restart plasma-plasmashell.service"
echo "$(m "Klassy ilk kez kurulduysa oturumu kapatıp aç." "If Klassy was just installed, log out and back in.")"
