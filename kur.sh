#!/usr/bin/env bash
# KDE Plasma 6 için Windows 10 görünümü kurulum betiği.
# Kullanım: ./kur.sh [-y] [--klassysiz] [--panelsiz]
set -euo pipefail

KLASSY_REPO="https://github.com/paulmcauley/klassy"
KLASSY_DAL="${KLASSY_DAL:-plasma6.6}" # Klassy'nin kararlı dalı
KLASSY_ONAYAR="Defenestrated 10"
STIL="w10-dark"
RENK="W10Dark"

BURASI="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VERI="${XDG_DATA_HOME:-$HOME/.local/share}"
AYAR="${XDG_CONFIG_HOME:-$HOME/.config}"
ONBELLEK="${XDG_CACHE_HOME:-$HOME/.cache}/kde6-w10"

HEP_EVET=0 KLASSY=1 PANEL=1
for arg in "$@"; do
    case "$arg" in
        -y|--evet) HEP_EVET=1 ;;
        --klassysiz) KLASSY=0 ;;
        --panelsiz) PANEL=0 ;;
        -h|--help|--yardim)
            echo "Kullanım: ./kur.sh [-y] [--klassysiz] [--panelsiz]"
            echo "  -y            Soru sormadan devam et"
            echo "  --klassysiz   Klassy'yi kurma, ayarlarına dokunma"
            echo "  --panelsiz    Panelin düzenini değiştirme"
            exit 0 ;;
        *) echo "Bilinmeyen seçenek: $arg (yardım: --help)" >&2; exit 2 ;;
    esac
done

bilgi() { printf '\n\033[1;34m==>\033[0m %s\n' "$*"; }
uyari() { printf '\033[1;33m!!\033[0m %s\n' "$*" >&2; }
hata()  { printf '\033[1;31mHata:\033[0m %s\n' "$*" >&2; exit 1; }
sor() {
    [ "$HEP_EVET" = 1 ] && return 0
    [ -t 0 ] || return 1
    local cevap
    read -rp "$1 [E/h] " cevap
    [[ -z "$cevap" || "$cevap" =~ ^[EeYy] ]]
}

[ "$(id -u)" != 0 ] || hata "Betiği root olarak çalıştırma. Gereken yerde sudo'yu kendisi sorar."
for k in kpackagetool6 kwriteconfig6 plasma-apply-colorscheme plasma-apply-desktoptheme; do
    command -v "$k" >/dev/null || hata "$k bulunamadı. Bu betik KDE Plasma 6 ister."
done
QDBUS="$(command -v qdbus-qt6 || command -v qdbus6 || command -v qdbus || true)"

# --- Yedek -------------------------------------------------------------------
YEDEK="$VERI/kde6-w10-yedek/$(date +%Y%m%d-%H%M%S)"
mkdir -p "$YEDEK"
for d in kdeglobals kwinrc plasmarc plasma-org.kde.plasma.desktop-appletsrc klassy; do
    if [ -e "$AYAR/$d" ]; then cp -r "$AYAR/$d" "$YEDEK/"; fi
done
bilgi "Ayarların yedeği: $YEDEK"

# --- Klassy ------------------------------------------------------------------
klassy_kur() {
    command -v dnf >/dev/null || {
        uyari "Klassy'yi yalnızca Fedora'da (dnf) otomatik kurabiliyorum."
        uyari "Kendi dağıtımın için: $KLASSY_REPO  Kurduktan sonra bu betiği yeniden çalıştır."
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
        bilgi "Klassy kurulu değil"
        if sor "Resmî deposundan indirip derleyeyim mi? (sudo ister)"; then
            dnf_evet=""; [ "$HEP_EVET" = 1 ] && dnf_evet="-y"
            klassy_kur "$dnf_evet" || uyari "Klassy kurulamadı, onsuz devam ediyorum."
            hash -r
        fi
    fi
    if command -v klassy-settings >/dev/null; then
        bilgi "Klassy ön ayarı: $KLASSY_ONAYAR"
        if klassy-settings -w "$KLASSY_ONAYAR"; then
            kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key library org.kde.klassy
            kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key theme Klassy
            kwriteconfig6 --notify --file kdeglobals --group KDE --key widgetStyle Klassy
            if [ -n "$QDBUS" ]; then "$QDBUS" org.kde.KWin /KWin reconfigure >/dev/null 2>&1 || true; fi
        else
            uyari "Ön ayar yüklenemedi. Klassy ayarlarında Presets > $KLASSY_ONAYAR ile elle seçebilirsin."
        fi
    else
        uyari "Klassy yok: pencere çerçeveleri değişmeyecek."
    fi
fi

# --- Dosyalar ----------------------------------------------------------------
bilgi "Renk şemaları ve Plasma stili"
mkdir -p "$VERI/color-schemes" "$VERI/plasma/desktoptheme/$STIL"
cp "$BURASI"/renk-semasi/*.colors "$VERI/color-schemes/"
cp -r "$BURASI/plasma-stili/$STIL/." "$VERI/plasma/desktoptheme/$STIL/"

bilgi "Plasmoid'ler"
for p in "$BURASI"/plasmoid/*/; do
    id="$(basename "$p")"
    islem=-i; [ -d "$VERI/plasma/plasmoids/$id" ] && islem=-u
    kpackagetool6 -t Plasma/Applet "$islem" "$p"
done

# --- Uygula ------------------------------------------------------------------
bilgi "Görünüm uygulanıyor"
# Özel vurgu rengi şemanın renklerini eziyor. Zaten seçili olan şema yeniden
# uygulanmadığı için araya başka bir şema giriyor.
kwriteconfig6 --file kdeglobals --group General --key AccentColor --delete
plasma-apply-colorscheme BreezeDark >/dev/null || true
plasma-apply-colorscheme "$RENK"
plasma-apply-desktoptheme "$STIL"

if [ "$PANEL" = 1 ]; then
    if [ -z "$QDBUS" ]; then
        uyari "qdbus bulunamadı, plasmoid'leri panele elle ekle."
    elif sor "Panel Windows 10 gibi düzenlensin mi? (başlat menüsü, masaüstünü göster, gizli simgeler)"; then
        bilgi "Panel"
        "$QDBUS" org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript '
var on = "com.github.huseyincangunduz.";
function degistir(p, eskiler, yeni) {
    if (p.widgets(on + yeni).length) { print(yeni + ": zaten var\n"); return; }
    for (var i = 0; i < eskiler.length; i++) {
        var e = p.widgets(eskiler[i]);
        if (!e.length) continue;
        var sira = e[0].index;
        var w = p.addWidget(on + yeni);
        if (!w || !w.id) { print(yeni + ": eklenemedi\n"); return; }
        e[0].remove();
        w.index = sira;
        print(yeni + ": eklendi\n");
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
    if (p.widgets(on + "tepsi10").length) { print("tepsi10: zaten var\n"); continue; }
    var w = p.addWidget(on + "tepsi10");
    if (w && w.id) { w.index = t[0].index; print("tepsi10: eklendi\n"); } else print("tepsi10: eklenemedi\n");
}' || uyari "Panele ulaşılamadı, plasmoid'leri elle ekle."
    fi
fi

bilgi "Bitti"
echo "Plasmoid güncellemelerinin görünmesi için paneli yeniden başlat:"
echo "  systemctl --user restart plasma-plasmashell.service"
echo "Klassy ilk kez kurulduysa oturumu kapatıp aç."
