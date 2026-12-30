import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents3

// Choose the city of a weather tile.
TileEditorGroupBox {
	id: weatherCity
	title: i18n("City")
	Layout.fillWidth: true
	visible: isWeather
	contentHeight: content.implicitHeight // The Loader is also a child, so set it here.

	readonly property bool isWeather: !!appObj.tile && appObj.tile.tileType == "weather"
	readonly property string place: isWeather && appObj.tile.weatherPlace || ""
	readonly property var search: searchLoader.item

	onIsWeatherChanged: {
		searchField.text = ""
		if (isWeather) {
			Qt.callLater(searchField.forceActiveFocus)
		}
	}

	function choose(place) {
		appObj.tile.weatherPlace = place
		appObj.tileChanged()
		tileGrid.tileModelChanged()
		searchField.text = ""
	}

	Loader {
		id: searchLoader
		active: weatherCity.isWeather
		source: "WeatherSearch.qml"
	}

	Timer { // Do not search for every letter.
		id: searchTimer
		interval: 600
		onTriggered: {
			if (weatherCity.search) {
				weatherCity.search.search(searchField.text)
			}
		}
	}

	ColumnLayout {
		id: content
		anchors.left: parent.left
		anchors.right: parent.right

		PlasmaComponents3.Label {
			Layout.fillWidth: true
			visible: weatherCity.place
			text: weatherCity.place.split("|")[0]
			textFormat: Text.PlainText
			elide: Text.ElideRight
		}
		PlasmaComponents3.TextField {
			id: searchField
			Layout.fillWidth: true
			placeholderText: i18n("Search for a city…")
			onTextChanged: {
				if (text.trim().length >= 2) {
					searchTimer.restart()
				} else {
					searchTimer.stop()
				}
			}
		}
		PlasmaComponents3.Label {
			Layout.fillWidth: true
			visible: text
			opacity: 0.7
			wrapMode: Text.Wrap
			text: {
				if (searchLoader.status == Loader.Error) {
					return i18n("Weather is not available")
				} else if (!weatherCity.search || searchField.text.trim().length < 2) {
					return ""
				} else if (weatherCity.search.busy || searchTimer.running) {
					return i18n("Searching…")
				} else if (weatherCity.search.failed) {
					return i18n("Could not connect to BBC Weather")
				} else {
					return weatherCity.search.results.length == 0 ? i18n("No city found") : ""
				}
			}
		}
		Repeater {
			model: weatherCity.search && searchField.text.trim().length >= 2 && !weatherCity.search.busy ? weatherCity.search.results.slice(0, 8) : []
			PlasmaComponents3.ItemDelegate {
				required property var modelData
				Layout.fillWidth: true
				text: modelData.name
				onClicked: weatherCity.choose(modelData.place)
			}
		}
	}
}
