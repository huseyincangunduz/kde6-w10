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
		PlasmaExtras.MenuItem {
			icon: "weather-clouds"
			text: i18n("Weather")
			onClicked: tileGrid.addLiveTile("weather", text, cellContextMenu.cellX, cellContextMenu.cellY)
		}
		PlasmaExtras.MenuItem {
			icon: "utilities-system-monitor"
			text: i18n("System")
			onClicked: tileGrid.addLiveTile("system", text, cellContextMenu.cellX, cellContextMenu.cellY)
		}
		PlasmaExtras.MenuItem {
			icon: "cpu"
			text: i18n("CPU")
			onClicked: tileGrid.addLiveTile("cpu", text, cellContextMenu.cellX, cellContextMenu.cellY)
		}
		PlasmaExtras.MenuItem {
			icon: "video-display-symbolic"
			text: i18n("GPU")
			onClicked: tileGrid.addLiveTile("gpu", text, cellContextMenu.cellX, cellContextMenu.cellY)
		}
		PlasmaExtras.MenuItem {
			icon: "memory"
			text: i18n("RAM")
			onClicked: tileGrid.addLiveTile("ram", text, cellContextMenu.cellX, cellContextMenu.cellY)
		}
	}
}
