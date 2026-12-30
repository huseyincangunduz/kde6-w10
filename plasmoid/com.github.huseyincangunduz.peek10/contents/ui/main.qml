// SPDX-FileCopyrightText: 2026 Hüseyin Can Gündüz
// SPDX-License-Identifier: GPL-3.0-or-later

import QtQuick
import QtQuick.Layouts
import org.kde.kwindowsystem
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid

PlasmoidItem {
    id: root

    // Düğmenin kalınlığı (piksel). Ayırıcı çizgi buna dahildir.
    readonly property int thickness: 6
    readonly property bool vertical: Plasmoid.formFactor === PlasmaCore.Types.Vertical

    preferredRepresentation: fullRepresentation
    // Panelin üst ve alt boşluklarını da kapla
    Plasmoid.constraintHints: Plasmoid.CanFillArea
    Plasmoid.onActivated: KWindowSystem.showingDesktop = !KWindowSystem.showingDesktop

    toolTipMainText: i18n("Show desktop")
    toolTipSubText: ""

    fullRepresentation: PeekButton {
        vertical: root.vertical
        windowSystem: KWindowSystem
        label: root.toolTipMainText

        Layout.minimumWidth: root.vertical ? 0 : root.thickness
        Layout.preferredWidth: Layout.minimumWidth
        Layout.maximumWidth: root.vertical ? Infinity : root.thickness
        Layout.minimumHeight: root.vertical ? root.thickness : 0
        Layout.preferredHeight: Layout.minimumHeight
        Layout.maximumHeight: root.vertical ? root.thickness : Infinity

        TaskIconSize {}
    }
}
