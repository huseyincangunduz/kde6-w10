import QtQuick
import org.kde.plasma.extras as PlasmaExtras

PlasmaExtras.MenuItem {
	id: liveTileMenuItem
	icon: "list-add-symbolic"
	text: i18n("Add Live Tile")

	readonly property var liveTileSubMenu: PlasmaExtras.Menu {
		visualParent: liveTileMenuItem.action

		PlasmaExtras.MenuItem {
			icon: "view-calendar"
			text: i18n("Calendar")
			onClicked: tileGrid.addLiveTile("calendar", text, cellContextMenu.cellX, cellContextMenu.cellY)
		}
		PlasmaExtras.MenuItem {
			icon: "emblem-music-symbolic"
			text: i18n("Media")
			onClicked: tileGrid.addLiveTile("media", text, cellContextMenu.cellX, cellContextMenu.cellY)
		}
	}
}
