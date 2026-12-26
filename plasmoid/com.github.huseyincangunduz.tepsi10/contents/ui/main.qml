// SPDX-FileCopyrightText: 2026 Hüseyin Can Gündüz
// SPDX-License-Identifier: GPL-3.0-or-later

import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid

// KDE'nin sistem tepsisini kopyalamaz: aynı paneldeki tepsiyi bulur ve onun
// gizli simge listesini küçük bir pencerede gösterir. Tepsi bulunamazsa
// (ör. KDE güncellemesinden sonra) tepsinin kendi oku görünür kalır.
PlasmoidItem {
    id: root

    readonly property int cellSize: 40
    readonly property int iconSize: Kirigami.Units.iconSizes.smallMedium

    property Item tray: null
    readonly property Item trayArrow: tray ? findArrow() : null

    function isTray(item) {
        return item.hiddenModel !== undefined && item.systemTrayState !== undefined
            && item.visibleLayout !== undefined && item.plasmoid !== undefined
    }

    function search(item, depth) {
        if (!item || depth < 0) {
            return null
        }
        if (isTray(item)) {
            return item
        }
        for (const child of item.children) {
            const found = search(child, depth - 1)
            if (found) {
                return found
            }
        }
        return null
    }

    function findTray() {
        // Önce en yakın kardeşlere bak, sonra panelin tamamına doğru genişle
        for (let item = root.parent, i = 0; item && i < 8; item = item.parent, ++i) {
            const found = search(item, 4)
            if (found) {
                return found
            }
        }
        return null
    }

    function findArrow() {
        const layout = tray.visibleLayout.parent
        for (const child of layout.children) {
            if (child.arrowAnimationDuration !== undefined) {
                return child
            }
        }
        return null
    }

    function configureTray() {
        root.expanded = false
        tray?.plasmoid.internalAction("configure")?.trigger()
    }

    // Bizim pencere kapanmadan açılırsa odak değişimi yenisini de kapatıyor
    function openWidget(applet, row) {
        root.expanded = false
        widgetTimer.applet = applet
        widgetTimer.row = row
        widgetTimer.restart()
    }

    Timer {
        id: widgetTimer
        property Item applet: null
        property int row: -1
        interval: 100
        onTriggered: {
            if (applet && root.tray) {
                root.tray.systemTrayState.setActiveApplet(applet, row)
            }
            applet = null
        }
    }

    // Tepsi bizden sonra yüklenebilir ya da sonradan eklenebilir
    Timer {
        interval: 1000
        repeat: true
        running: root.tray === null
        triggeredOnStart: true
        onTriggered: root.tray = root.findTray()
    }

    // Tepsinin kendi okunu gizle; bu plasmoid kaldırılınca geri gelir
    Binding {
        when: root.trayArrow !== null
        target: root.trayArrow
        property: "visible"
        value: false
        restoreMode: Binding.RestoreBindingOrValue
    }

    preferredRepresentation: compactRepresentation
    toolTipMainText: expanded ? i18n("Hide") : i18n("Show hidden icons")
    toolTipSubText: ""

    Plasmoid.contextualActions: [
        PlasmaCore.Action {
            text: i18n("Customize tray icons…")
            icon.name: "configure"
            enabled: root.tray !== null
            onTriggered: root.configureTray()
        }
    ]

    compactRepresentation: MouseArea {
        id: arrow

        property bool wasExpanded: false

        Layout.minimumWidth: Kirigami.Units.iconSizes.smallMedium + Kirigami.Units.smallSpacing
        Layout.maximumWidth: Layout.minimumWidth
        hoverEnabled: true
        activeFocusOnTab: true
        onPressed: wasExpanded = root.expanded
        onClicked: root.expanded = !wasExpanded
        Keys.onReturnPressed: root.expanded = !root.expanded
        Keys.onSpacePressed: root.expanded = !root.expanded

        Accessible.role: Accessible.Button
        Accessible.name: root.toolTipMainText

        Rectangle {
            anchors.fill: parent
            color: Kirigami.Theme.textColor
            opacity: arrow.containsMouse || root.expanded ? 0.1 : 0
        }

        Kirigami.Icon {
            anchors.centerIn: parent
            width: Kirigami.Units.iconSizes.small
            height: width
            source: Plasmoid.location === PlasmaCore.Types.TopEdge ? "arrow-down-symbolic" : "arrow-up-symbolic"
        }
    }

    fullRepresentation: Item {
        id: popup

        readonly property int count: grid.count
        // Windows'taki gibi kareye yakın dursun
        readonly property int columns: Math.max(3, Math.min(6, Math.ceil(Math.sqrt(count))))

        implicitWidth: Math.max(columns * root.cellSize, customize.implicitWidth + Kirigami.Units.largeSpacing * 2)
        implicitHeight: content.implicitHeight
        Layout.minimumWidth: implicitWidth
        Layout.maximumWidth: implicitWidth
        Layout.preferredWidth: implicitWidth
        Layout.minimumHeight: implicitHeight
        Layout.maximumHeight: implicitHeight
        Layout.preferredHeight: implicitHeight

        ColumnLayout {
            id: content
            anchors.fill: parent
            spacing: 0

            GridView {
                id: grid
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredWidth: popup.columns * root.cellSize
                Layout.preferredHeight: Math.max(1, Math.ceil(count / popup.columns)) * root.cellSize
                visible: count > 0
                interactive: false
                cellWidth: root.cellSize
                cellHeight: root.cellSize
                model: root.tray ? root.tray.hiddenModel : null
                delegate: TrayIcon {
                    width: grid.cellWidth
                    height: grid.cellHeight
                    iconSize: root.iconSize
                    tray: root.tray
                    onCloseRequested: root.expanded = false
                    onWidgetRequested: (applet, row) => root.openWidget(applet, row)
                }
            }

            PlasmaComponents.Label {
                Layout.fillWidth: true
                Layout.preferredHeight: root.cellSize
                visible: grid.count === 0
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                text: root.tray ? i18n("No hidden icons") : i18n("System tray not found")
                opacity: 0.7
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 1
                color: Kirigami.Theme.textColor
                opacity: 0.15
            }

            MouseArea {
                id: customize
                implicitWidth: label.implicitWidth
                Layout.fillWidth: true
                Layout.preferredHeight: 32
                enabled: root.tray !== null
                hoverEnabled: true
                activeFocusOnTab: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.configureTray()
                Keys.onReturnPressed: root.configureTray()
                Keys.onSpacePressed: root.configureTray()
                Accessible.role: Accessible.Button
                Accessible.name: label.text

                PlasmaComponents.Label {
                    id: label
                    anchors.centerIn: parent
                    text: i18n("Customize…")
                    color: Kirigami.Theme.linkColor
                    font.underline: customize.containsMouse || customize.activeFocus
                }
            }
        }
    }
}
