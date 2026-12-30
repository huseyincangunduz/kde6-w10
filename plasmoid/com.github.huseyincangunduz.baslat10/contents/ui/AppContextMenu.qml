// Based off kicker's ActionMenu
import QtQuick
import org.kde.plasma.extras as PlasmaExtras

Item {
	id: root

	property QtObject menu
	property Item visualParent
	property bool opened: menu ? (menu.status != PlasmaExtras.Menu.Closed) : false
	property int tileIndex: -1

	signal closed
	signal populateMenu(var menu)

	onOpenedChanged: {
		if (!opened) {
			closed()
		}
	}

	function open(x, y) {
		refreshMenu()

		if (!menu || menu.content.length === 0) {
			return
		}

		if (typeof x === "number" && typeof y === "number") {
			menu.open(x, y)
		} else {
			menu.open()
		}
	}

	function destroyMenu() {
		if (menu) {
			let oldMenu = menu
			menu = null
			oldMenu.destroy()
			logger.debug('AppContextMenu.destroyMenu', oldMenu)
		}
	}

	function refreshMenu() {
		destroyMenu()
		menu = contextMenuComponent.createObject(root)
		populateMenu(menu)
	}

	Component {
		id: contextMenuComponent

		PlasmaExtras.Menu {
			id: contextMenu
			visualParent: root.visualParent || root.parent

			function newSeperator() {
				return Qt.createQmlObject("import org.kde.plasma.extras as PlasmaExtras; PlasmaExtras.MenuItem { separator: true }", contextMenu)
			}
			function newMenuItem() {
				return Qt.createQmlObject("import org.kde.plasma.extras as PlasmaExtras; PlasmaExtras.MenuItem {}", contextMenu)
			}

			function addPinToMenuAction(favoriteId) {
				var menuItem = menu.newMenuItem()
				if (root.tileIndex >= 0 || tileGrid.hasAppTile(favoriteId)) {
					menuItem.text = i18n("Unpin from Menu")
					menuItem.icon = "list-remove"
					menuItem.clicked.connect(function() {
						if (root.tileIndex >= 0) {
							tileGrid.removeIndex(root.tileIndex)
						} else {
							tileGrid.removeApp(favoriteId)
						}
					})
				} else {
					menuItem.text = i18n("Pin to Menu")
					menuItem.icon = "bookmark-new"
					menuItem.clicked.connect(function() {
						tileGrid.addApp(favoriteId)
					})
				}
				menu.addMenuItem(menuItem)
			}

			// Same sizes as the "Resize" menu in Windows 10.
			function addResizeMenu(tile) {
				var resizeItem = menu.newMenuItem()
				resizeItem.text = i18n("Resize")
				resizeItem.icon = "transform-scale"
				menu.addMenuItem(resizeItem)

				var subMenu = subMenuComponent.createObject(menu, { visualParent: resizeItem.action })
				var sizes = [
					{ text: i18n("Small"), w: 1, h: 1 },
					{ text: i18n("Medium"), w: 2, h: 2 },
					{ text: i18n("Wide"), w: 4, h: 2 },
					{ text: i18n("Large"), w: 4, h: 4 },
				]
				sizes.forEach(function(size) {
					var sizeItem = Qt.createQmlObject("import org.kde.plasma.extras as PlasmaExtras; PlasmaExtras.MenuItem {}", subMenu)
					sizeItem.text = size.text
					sizeItem.checkable = true
					sizeItem.checked = tile.w == size.w && tile.h == size.h
					sizeItem.enabled = size.w <= tileGrid.columns
					sizeItem.clicked.connect(function() {
						// Resizing recreates every TileItem, so let this menu finish first.
						Qt.callLater(tileGrid.resizeTile, tile, size.w, size.h)
					})
					subMenu.addMenuItem(sizeItem)
				})
			}

			// Choose what a calendar tile shows besides the date.
			function addCalendarEventsMenu(tile) {
				var showItem = menu.newMenuItem()
				showItem.text = i18n("Show in Calendar")
				showItem.icon = "view-calendar"
				menu.addMenuItem(showItem)

				var subMenu = subMenuComponent.createObject(menu, { visualParent: showItem.action })
				var options = [
					{ key: "showHolidays", text: i18n("Holidays"), shown: tile.showHolidays !== false },
					{ key: "showEvents", text: i18n("KOrganizer Events"), shown: !!tile.showEvents },
				]
				options.forEach(function(option) {
					var optionItem = Qt.createQmlObject("import org.kde.plasma.extras as PlasmaExtras; PlasmaExtras.MenuItem {}", subMenu)
					optionItem.text = option.text
					optionItem.checkable = true
					optionItem.checked = option.shown
					optionItem.clicked.connect(function() {
						Qt.callLater(tileGrid.setTileOption, tile, option.key, !option.shown)
					})
					subMenu.addMenuItem(optionItem)
				})
			}

			// Choose which app a live tile opens.
			function addOpenOnClickMenu(tile) {
				var openItem = menu.newMenuItem()
				openItem.text = i18n("Open on Click")
				openItem.icon = "document-open"
				menu.addMenuItem(openItem)

				var choices = tileGrid.installedApps(tileGrid.liveTileApps[tile.tileType])
				var isListed = choices.some(function(app) { return app.url == tile.url })
				if (tile.url && !isListed) { // Entered in the tile editor
					choices.push({ url: tile.url, name: tile.url })
				}
				choices.unshift({
					url: "",
					name: tile.tileType == "media" ? i18n("The app that is playing")
						: tile.tileType == "weather" ? i18n("BBC Weather website") : i18n("Nothing"),
				})

				var subMenu = subMenuComponent.createObject(menu, { visualParent: openItem.action })
				choices.forEach(function(choice) {
					var choiceItem = Qt.createQmlObject("import org.kde.plasma.extras as PlasmaExtras; PlasmaExtras.MenuItem {}", subMenu)
					choiceItem.text = choice.name
					choiceItem.checkable = true
					choiceItem.checked = (tile.url || "") == choice.url
					choiceItem.clicked.connect(function() {
						Qt.callLater(tileGrid.setTileOption, tile, "url", choice.url)
					})
					subMenu.addMenuItem(choiceItem)
				})
			}

			// https://invent.kde.org/plasma/plasma-desktop/-/blob/Plasma/5.8/applets/taskmanager/package/contents/ui/ContextMenu.qml#L75
			// https://invent.kde.org/plasma/plasma-desktop/-/blob/Plasma/5.27/applets/taskmanager/package/contents/ui/ContextMenu.qml#L75
			// https://invent.kde.org/plasma/plasma-desktop/-/blob/master/applets/taskmanager/package/contents/ui/ContextMenu.qml
			function addActionList(actionList, listModel, index) {
				// .desktop file Exec actions
				// ------
				// Pin to Taskbar / Desktop / Panel
				// ------
				// Recent Documents
				// ------
				// ...
				// ------
				// Edit Application
				actionList.forEach(function(actionItem) {
					// console.log(index, actionItem.actionId, actionItem.actionArgument, actionItem.text)
					var menuItem = menu.newMenuItem()
					menuItem.text = actionItem.text ? actionItem.text : ""
					menuItem.enabled = actionItem.type != "title" && ("enabled" in actionItem ? actionItem.enabled : true)
					menuItem.separator = actionItem.type == "separator"
					menuItem.section = actionItem.type == "title"
					menuItem.icon = actionItem.icon ? actionItem.icon : null
					menuItem.clicked.connect(function() {
						listModel.triggerIndexAction(index, actionItem.actionId, actionItem.actionArgument)
					})

					//--- Overrides
					if (actionItem.actionId == 'addToDesktop') {
						// Remove (user should just drag it)
						menu.removeMenuItem(menuItem)
					} else if (actionItem.actionId == 'addToPanel') {
						// Remove (user should just drag it)
						// User usually means to add it to taskmanager anyways.
						menu.removeMenuItem(menuItem)
					} else if (actionItem.actionId == 'addToTaskManager') {
						menuItem.text = i18n("Pin to Taskbar")
						menuItem.icon = "bookmark-new"
					} else if (actionItem.actionId == 'editApplication') {
						// menuItem.text = i18n("Properties")
					}

				})
			}
		}
	}

	Component {
		id: subMenuComponent

		PlasmaExtras.Menu {}
	}

	Component {
		id: contextMenuItemComponent

		PlasmaExtras.MenuItem {
			property variant actionItem

			text: actionItem.text ? actionItem.text : ""
			enabled: actionItem.type != "title" && ("enabled" in actionItem ? actionItem.enabled : true)
			separator: actionItem.type == "separator"
			section: actionItem.type == "title"
			icon: actionItem.icon ? actionItem.icon : null

			onClicked: {
				actionClicked(actionItem.actionId, actionItem.actionArgument)
			}
		}
	}
}
