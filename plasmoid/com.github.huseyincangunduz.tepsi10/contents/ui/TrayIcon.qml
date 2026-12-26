// SPDX-FileCopyrightText: 2026 Hüseyin Can Gündüz
// SPDX-License-Identifier: GPL-3.0-or-later

import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore

PlasmaCore.ToolTipArea {
    id: item

    required property int index
    required property var model
    property Item tray
    property int iconSize: 22
    signal closeRequested()
    signal widgetRequested(Item applet, int row)

    readonly property bool isApp: model.itemType === "StatusNotifier"
    readonly property bool isWidget: model.itemType === "Plasmoid"
    readonly property string title: (isApp ? model.Title || model.ToolTipTitle : isWidget ? model.applet?.plasmoid.title || model.display : model.name) || model.display || ""

    mainText: isApp && model.ToolTipTitle ? model.ToolTipTitle : title
    subText: (isApp ? model.ToolTipSubTitle : isWidget ? model.applet?.toolTipSubText : model.message) || ""

    function trigger(mouse) {
        const pos = tray.plasmoid.popupPosition(item, mouse.x, mouse.y)
        if (isApp) {
            if (mouse.button === Qt.MiddleButton) {
                tray.plasmoid.secondaryActivate(model.DataEngineSource, pos)
            } else if (mouse.button === Qt.RightButton || model.ItemIsMenu) {
                tray.plasmoid.openContextMenu(model.DataEngineSource, pos, item)
            } else {
                tray.plasmoid.activate(model.DataEngineSource, pos, item)
            }
        } else if (isWidget) {
            // KDE bileşeninin penceresini tepsi kendisi açar; sağ tık da sol tık gibidir
            if (mouse.button !== Qt.MiddleButton && model.applet) {
                item.widgetRequested(model.applet, index)
            }
        } else if (mouse.button === Qt.LeftButton) {
            let idx = GridView.view.model.index(index, 0)
            while (typeof idx.model.mapToSource === "function") {
                idx = idx.model.mapToSource(idx)
            }
            idx.model.openBackgroundApp(idx)
            item.closeRequested()
        }
    }

    Accessible.role: Accessible.Button
    Accessible.name: title

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        onClicked: mouse => {
            item.hideImmediately()
            item.trigger(mouse)
        }
        onWheel: wheel => {
            if (item.isApp && wheel.angleDelta.y !== 0) {
                item.tray.plasmoid.scroll(item.model.DataEngineSource, wheel.angleDelta.y, "vertical")
            }
        }
    }

    Rectangle {
        anchors.fill: parent
        color: Kirigami.Theme.textColor
        opacity: mouseArea.pressed ? 0.2 : mouseArea.containsMouse ? 0.1 : 0
    }

    Kirigami.Icon {
        anchors.centerIn: parent
        width: item.iconSize
        height: width
        source: (item.isApp ? item.model.Icon || item.model.IconName
            : item.isWidget ? item.model.applet?.plasmoid.icon || item.model.decoration
            : item.model.icon) || item.model.decoration || "application-x-executable"
    }
}
