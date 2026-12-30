// SPDX-FileCopyrightText: 2026 Hüseyin Can Gündüz
// SPDX-License-Identifier: GPL-3.0-or-later

import QtQuick
import QtQuick.Window

// Plasma görev çubuğu simgelerini 16, 22, 32... boyutlarına yuvarlıyor. Burada
// aynı paneldeki görev yöneticisinin yuvarlaması kapatılır, simge temanın
// bıraktığı alanı tam doldurur: 46 piksellik panelde 30, 40 piksellikte 24.
// Plasma'nın iç yapısı değişirse hiçbir şey bulunmaz, yuvarlanmış boyut kalır.
Item {
    id: sizer

    // Görev düğmelerinin bulunduğu TaskList
    property Item taskList: null

    function findTaskList(item) {
        for (const child of item.children) {
            // Task.qml'e özgü özellikler
            if (child.tasksRoot !== undefined && child.smartLauncherItem !== undefined) {
                return item
            }
            const found = findTaskList(child)
            if (found) {
                return found
            }
        }
        return null
    }

    function apply() {
        if (!taskList) {
            const win = sizer.Window.window
            taskList = win ? findTaskList(win.contentItem) : null
        }
        if (!taskList) {
            return
        }
        for (const task of taskList.children) {
            if (task.tasksRoot === undefined) {
                continue
            }
            // Task > iconBox > Kirigami.Icon. Ses simgesi gibi daha derindekilere dokunma
            for (const box of task.children) {
                for (const icon of box.children) {
                    if (icon.roundToIconSize === true) {
                        icon.roundToIconSize = false
                    }
                }
            }
        }
    }

    // Yeni pencere ya da başlatıcı eklendi
    Connections {
        target: sizer.taskList
        function onChildrenChanged() {
            Qt.callLater(sizer.apply)
        }
    }

    // Görev yöneticisi peek10'dan sonra yüklenebilir ya da panele sonradan eklenebilir
    Timer {
        interval: 1000
        repeat: true
        triggeredOnStart: true
        running: !sizer.taskList
        onTriggered: sizer.apply()
    }
}
