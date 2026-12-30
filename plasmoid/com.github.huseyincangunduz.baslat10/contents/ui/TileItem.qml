import QtQuick
import QtQuick.Controls as QQC2
import org.kde.plasma.core as PlasmaCore

Item {
	id: tileItem
	x: modelData.x * cellBoxSize
	y: modelData.y * cellBoxSize
	width: modelData.w * cellBoxSize
	height: modelData.h * cellBoxSize

	function fixCoordinateBindings() {
		x = Qt.binding(function(){ return modelData.x * cellBoxSize })
		y = Qt.binding(function(){ return modelData.y * cellBoxSize })
		z = 0
	}

	AppObject {
		id: appObj
		tile: modelData
	}
	readonly property alias app: appObj.app

	readonly property bool faded: tileGrid.editing || tileMouseArea.isLeftPressed
	readonly property int fadedWidth: width - cellPushedMargin
	opacity: faded ? 0.75 : 1
	scale: faded ? fadedWidth / width : 1
	Behavior on opacity { NumberAnimation { duration: 200 } }
	Behavior on scale { NumberAnimation { duration: 200 } }

	//--- View Start
	TileItemView {
		id: tileItemView
		anchors.fill: parent
		anchors.margins: cellMargin
		width: modelData.w * cellBoxSize
		height: modelData.h * cellBoxSize
		readonly property int minSize: Math.min(width, height)
		readonly property int maxSize: Math.max(width, height)
		hovered: tileMouseArea.containsMouse
	}

	HoverOutlineEffect {
		id: hoverOutlineEffect
		anchors.fill: parent
		anchors.margins: cellMargin
		hoverRadius: {
			if (appObj.isGroup) {
				return tileItemView.maxSize
			} else {
				return tileItemView.minSize
			}
		}
		hoverOutlineSize: tileGrid.hoverOutlineSize
		mouseArea: tileMouseArea
	}
	//--- View End

	MouseArea {
		id: tileMouseArea
		anchors.fill: parent
		hoverEnabled: true
		acceptedButtons: Qt.LeftButton | Qt.RightButton
		cursorShape: editing ? Qt.ClosedHandCursor : Qt.ArrowCursor
		readonly property bool isLeftPressed: pressedButtons & Qt.LeftButton

		property int pressX: -1
		property int pressY: -1
		property bool suppressClickAfterDrag: false
		onPressed: function(mouse) {
			pressX = mouse.x
			pressY = mouse.y
			suppressClickAfterDrag = false
		}

		drag.target: plasmoid.configuration.tilesLocked ? undefined : tileItem
		// drag.onActiveChanged: console.log('drag.active', drag.active)

		// This MouseArea will spam "QQuickItem::ungrabMouse(): Item is not the mouse grabber."
		// but there's no other way of having a clickable drag area.
		onClicked: function(mouse) {
			mouse.accepted = true
			if (suppressClickAfterDrag) {
				suppressClickAfterDrag = false
				return
			}
			tileGrid.resetDrag()
			if (mouse.button == Qt.LeftButton) {
				if (tileEditorView && tileEditorView.tile) {
					openTileEditor()
				} else if (liveTileLoader.item) {
					liveTileLoader.item.activate()
				} else if (modelData.url) {
					appsModel.tileGridModel.runApp(modelData.url)
				}
			} else if (mouse.button == Qt.RightButton) {
				contextMenu.open(mouse.x, mouse.y)
			}
		}
	}

	// Above tileMouseArea, so that the media buttons can be clicked.
	Loader {
		id: liveTileLoader
		anchors.fill: parent
		anchors.margins: cellMargin
		source: appObj.isLive ? tileGrid.liveTileSources[modelData.tileType] : ""
	}

	// The tile follows the mouse (drag.target), so only the internal drag events
	// are needed to tell the grid's DropArea where the tile is.
	Drag.dragType: Drag.Internal
	Drag.proposedAction: Qt.MoveAction
	// Half a cell from the top left corner, so the tile snaps to the nearest cell.
	Drag.hotSpot.x: cellBoxSize / 2
	Drag.hotSpot.y: cellBoxSize / 2

	readonly property bool dragActive: tileMouseArea.drag.active
	onDragActiveChanged: {
		if (dragActive) {
			tileGrid.startDrag(index)
			tileMouseArea.suppressClickAfterDrag = true
			tileItem.z = 1
			Drag.start()
		} else {
			Drag.drop() // Calls tileGrid.onDropped if the tile is over the grid.
			tileGrid.resetDrag()
			// Dragging broke the x/y bindings. Snap to the new cell, or back to the old one.
			Qt.callLater(tileItem.fixCoordinateBindings)
		}
	}

	QQC2.ToolTip {
		id: control
		visible: tileItemView.hovered && !(dragActive || contextMenu.opened) && appObj.tile.w == 1 && appObj.tile.h == 1
		text: liveTileLoader.item ? liveTileLoader.item.toolTipText : appObj.labelText
		delay: 0
		x: parent.width + rightPadding
		y: (parent.height - height) / 2
	}

	Loader {
		id: groupEffectLoader
		visible: tileMouseArea.containsMouse
		active: appObj.isGroup && visible
		sourceComponent: Rectangle {
			id: groupOutline
			color: "transparent"
			border.width: 1
			border.color: "#80ffffff"
			y: modelData.h * cellBoxSize
			z: 100
			width: appObj.groupRect.w * cellBoxSize
			height: appObj.groupRect.h * cellBoxSize
		}
	}

	AppContextMenu {
		id: contextMenu
		tileIndex: index
		onPopulateMenu: function(menu) {
			if (!plasmoid.configuration.tilesLocked) {
				menu.addPinToMenuAction(modelData.url)
				if (modelData.tileType != "group") {
					// modelData is a copy, so pass the real tile.
					menu.addResizeMenu(tileGrid.tileModel[index])
				}
			}

			if (appObj.isLive) {
				if (!plasmoid.configuration.tilesLocked) {
					if (modelData.tileType == "calendar") {
						menu.addCalendarEventsMenu(tileGrid.tileModel[index])
					}
					if (modelData.tileType == "weather") {
						var cityItem = menu.newMenuItem()
						cityItem.text = i18n("Choose City…")
						cityItem.icon = "mark-location"
						cityItem.onClicked.connect(function(){
							tileItem.openTileEditor()
						})
					}
					menu.addOpenOnClickMenu(tileGrid.tileModel[index])
				}
			} else {
				appObj.addActionList(menu)
			}

			if (!plasmoid.configuration.tilesLocked) {
				if (modelData.tileType == "group") {
					var menuItem = menu.newMenuItem()
					menuItem.text = i18n("Sort Tiles")
					menuItem.icon = 'sort-name'
					menuItem.onClicked.connect(function(){
						tileGrid.sortGroupTiles(modelData)
					})
				}
				var menuItem = menu.newMenuItem()
				menuItem.text = i18n("Edit Tile")
				menuItem.icon = 'rectangle-shape'
				menuItem.onClicked.connect(function(){
					tileItem.openTileEditor()
				})
			}
		}
	}

	function openTileEditor() {
		tileGrid.editTile(tileGrid.tileModel[index])
	}
	function closeTileEditor() {

	}
}
