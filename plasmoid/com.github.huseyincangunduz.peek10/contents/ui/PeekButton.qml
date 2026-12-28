// SPDX-FileCopyrightText: 2026 Hüseyin Can Gündüz
// SPDX-License-Identifier: GPL-3.0-or-later

import QtQuick
import QtQuick.Window
import org.kde.kirigami as Kirigami

Item {
    id: button

    property bool vertical: false
    property var windowSystem
    property string label
    // Üzerinde bu kadar bekleyince masaüstüne göz atılır (ms)
    property int peekDelay: 500

    // Masaüstü tıklamayla değil, üzerinde beklemeyle mi gösteriliyor?
    property bool peeking: false
    // Düğme ile ekran kenarı arasında kalan panel payı. Panel düğmeyi sonradan
    // kaydırabildiği için üst öğelerin konumları da okunur, değişince yenilenir.
    readonly property int edgeGap: {
        const win = button.Window.window
        if (!win) {
            return 0
        }
        let end = vertical ? button.height : button.width
        for (let item = button; item; item = item.parent) {
            end += vertical ? item.y : item.x
        }
        const gap = Math.round((vertical ? win.height : win.width) - end)
        // Büyükse düğme panelin ucunda değildir, uzatma
        return gap > 0 && gap <= 12 ? gap : 0
    }

    // Plasma, panelin kenar payındaki fare hareketlerini içeri kaydırıp iletir
    // (PanelView::positionAdjustedForContainment). Kaydırılan nokta temaya göre
    // düğmenin birkaç piksel önüne düşebildiği için orası da dinlenir.
    readonly property int leadIn: edgeGap > 0 ? 4 : 0

    function click() {
        peekTimer.stop()
        if (peeking) {
            // Göz atarken tıklandı: masaüstü açık kalsın
            peeking = false
        } else {
            windowSystem.showingDesktop = !windowSystem.showingDesktop
        }
    }

    function endPeek() {
        peekTimer.stop()
        if (peeking) {
            peeking = false
            windowSystem.showingDesktop = false
        }
    }

    Component.onDestruction: endPeek()

    activeFocusOnTab: true
    Keys.onReturnPressed: click()
    Keys.onSpacePressed: click()

    Accessible.role: Accessible.Button
    Accessible.name: label
    Accessible.onPressAction: click()

    Timer {
        id: peekTimer
        interval: button.peekDelay
        onTriggered: {
            if (mouse.containsMouse && !button.windowSystem.showingDesktop) {
                button.peeking = true
                button.windowSystem.showingDesktop = true
            }
        }
    }

    Connections {
        target: button.windowSystem
        function onShowingDesktopChanged() {
            if (!button.windowSystem.showingDesktop) {
                button.peeking = false
            }
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        anchors.leftMargin: button.vertical ? 0 : -button.leadIn
        anchors.topMargin: button.vertical ? -button.leadIn : 0
        anchors.rightMargin: button.vertical ? 0 : -button.edgeGap
        anchors.bottomMargin: button.vertical ? -button.edgeGap : 0
        hoverEnabled: true

        onEntered: peekTimer.restart()
        onExited: button.endPeek()
        onClicked: button.click()

        Rectangle {
            anchors.fill: parent
            anchors.leftMargin: -mouse.anchors.leftMargin
            anchors.topMargin: -mouse.anchors.topMargin
            color: Kirigami.Theme.textColor
            opacity: mouse.pressed ? 0.3 : mouse.containsMouse || button.activeFocus ? 0.15 : 0
        }
    }

    // İnce ayırıcı çizgi
    Rectangle {
        width: button.vertical ? parent.width : 1
        height: button.vertical ? 1 : parent.height
        color: Kirigami.Theme.textColor
        opacity: 0.35
    }
}
