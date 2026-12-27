import QtQuick
import QtQuick.Window
import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore
import "Utils.js" as Utils

Item {
	function setAlpha(c, a) {
		var c2 = Qt.darker(c, 1)
		c2.a = a
		return c2
	}

	//--- Sizes
	// Don't multiply by Screen.devicePixelRatio: Plasma 6 already scales everything.
	readonly property int panelIconSize: 24
	readonly property int flatButtonSize: plasmoid.configuration.sidebarButtonSize
	readonly property int flatButtonIconSize: plasmoid.configuration.sidebarIconSize
	readonly property int sidebarWidth: flatButtonSize
	readonly property int sidebarMinOpenWidth: 200
	readonly property int sidebarRightMargin: 4
	readonly property int sidebarPopupButtonSize: plasmoid.configuration.sidebarPopupButtonSize
	readonly property int appListWidth: plasmoid.configuration.appListWidth
	readonly property int tileEditorMinWidth: 350
	readonly property int minimumHeight: flatButtonSize * 5 // Issue #125

	property bool showSearch: false
	property bool isEditingTile: false
	readonly property int appAreaWidth: {
		if (isEditingTile) {
			return tileEditorMinWidth
		} else if (showSearch) {
			return appListWidth
		} else {
			return 0
		}
	}
	readonly property bool hideSearchField: plasmoid.configuration.hideSearchField
	readonly property int leftSectionWidth: sidebarWidth + sidebarRightMargin + appAreaWidth

	readonly property real tileScale: plasmoid.configuration.tileScale
	readonly property int cellBoxUnits: 80
	readonly property int cellMarginUnits: plasmoid.configuration.tileMargin
	readonly property int cellSizeUnits: cellBoxUnits - cellMarginUnits*2
	readonly property int cellSize: cellSizeUnits * tileScale
	readonly property real cellMargin: cellMarginUnits * tileScale
	readonly property real cellPushedMargin: cellMargin * 2
	readonly property int cellBoxSize: cellMargin + cellSize + cellMargin
	readonly property int tileGridWidth: plasmoid.configuration.favGridCols * cellBoxSize

	readonly property int favCellWidth: 60
	readonly property int favCellPushedMargin: 5
	readonly property int favCellPadding: 3
	readonly property int favColWidth: ((favCellWidth + favCellPadding * 2) * 2) // = 132 (Medium Size)
	readonly property int favViewDefaultWidth: (favColWidth * 3)
	readonly property int favSmallIconSize: 32
	readonly property int favMediumIconSize: 72
	readonly property int favGridWidth: (plasmoid.configuration.favGridCols/2) * favColWidth

	readonly property int searchFieldHeight: plasmoid.configuration.searchFieldHeight

	readonly property int popupWidth: {
		if (plasmoid.configuration.fullscreen) {
			return Screen.desktopAvailableWidth
		} else {
			return leftSectionWidth + tileGridWidth
		}
	}
	readonly property int popupHeight: {
		if (plasmoid.configuration.fullscreen) {
			return Screen.desktopAvailableHeight
		} else {
			return plasmoid.configuration.popupHeight
		}
	}
	
	readonly property int menuItemHeight: plasmoid.configuration.menuItemHeight
	
	readonly property int searchFilterRowHeight: {
		if (plasmoid.configuration.appListWidth >= 310) {
			return flatButtonSize // 60px
		} else if (plasmoid.configuration.appListWidth >= 250) {
			return flatButtonSize*3/4 // 45px
		} else {
			return flatButtonSize/2 // 30px
		}
	}

	//--- Colors
	SystemPalette { id: systemPalette }
	readonly property color themeButtonBgColor: {
		// PlasmaCore.Theme can be undefined on some runtime combinations.
		if (PlasmaCore.Theme && PlasmaCore.Theme.themeName == "oxygen") {
			return "#20FFFFFF"
		} else {
			return Kirigami.Theme.backgroundColor
		}
	}
	readonly property color defaultTileColor: plasmoid.configuration.defaultTileColor == 'accent' ? Utils.accentTileColor(systemPalette.highlight) : plasmoid.configuration.defaultTileColor || themeButtonBgColor
	readonly property bool defaultTileGradient: plasmoid.configuration.defaultTileGradient
	readonly property color sidebarBackgroundColor: plasmoid.configuration.sidebarBackgroundColor || Kirigami.Theme.backgroundColor
	readonly property color menuItemTextColor2: setAlpha(Kirigami.Theme.textColor, 0.6)
	readonly property color favHoverOutlineColor: setAlpha(Kirigami.Theme.textColor, 0.8)
	readonly property color flatButtonBgHoverColor: themeButtonBgColor
	readonly property color flatButtonBgColor: Qt.rgba(flatButtonBgHoverColor.r, flatButtonBgHoverColor.g, flatButtonBgHoverColor.b, 0)
	readonly property color flatButtonBgPressedColor: Kirigami.Theme.highlightColor
	readonly property color flatButtonCheckedColor: Kirigami.Theme.highlightColor

	//--- Style
	// Tiles
	readonly property int tileLabelAlignment: {
		var val = plasmoid.configuration.tileLabelAlignment
		if (val === 'center') {
			return Text.AlignHCenter
		} else if (val === 'right') {
			return Text.AlignRight
		} else { // left
			return Text.AlignLeft
		}
	}
	readonly property int groupLabelAlignment: {
		var val = plasmoid.configuration.groupLabelAlignment
		if (val === 'center') {
			return Text.AlignHCenter
		} else if (val === 'right') {
			return Text.AlignRight
		} else { // left
			return Text.AlignLeft
		}
	}
	
	// App Description Enum (hidden, tooltip, after, below)
	readonly property bool appDescriptionInToolTip: plasmoid.configuration.appDescription == 'tooltip'
	readonly property bool appDescriptionVisible: plasmoid.configuration.appDescription !== 'hidden' && !appDescriptionInToolTip
	readonly property bool appDescriptionBelow: plasmoid.configuration.appDescription == 'below'

	//--- Settings
	// Search
	readonly property bool searchResultsMerged: plasmoid.configuration.searchResultsMerged
	readonly property bool searchResultsCustomSort: plasmoid.configuration.searchResultsCustomSort
	readonly property int searchResultsDirection: plasmoid.configuration.searchResultsReversed ? ListView.BottomToTop : ListView.TopToBottom
	
	//--- Tile Data
	property var tileModel: Base64JsonString {
		configKey: 'tileModel'
		defaultValue: []

		// defaultValue: [
		// 	{
		// 		"x": 0,
		// 		"y": 0,
		// 		"w": 2,
		// 		"h": 2,
		// 		"url": "org.kde.dolphin.desktop",
		// 		"label": "Files",
		// 	},
		// 	{
		// 		"x": 2,
		// 		"y": 1,
		// 		"w": 1,
		// 		"h": 1,
		// 		"url": "virtualbox.desktop",
		// 		"iconFill": true,
		// 	},
		// 	{
		// 		"x": 2,
		// 		"y": 0,
		// 		"w": 1,
		// 		"h": 1,
		// 		"url": "org.kde.ark.desktop",
		// 	},
		// ]
	}
}
