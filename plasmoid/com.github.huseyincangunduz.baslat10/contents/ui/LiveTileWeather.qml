import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

Item {
	id: weatherTile

	readonly property int unit: cellSize
	readonly property bool tiny: modelData.w == 1
	readonly property bool flat: !tiny && modelData.h == 1
	readonly property bool wide: modelData.w >= 3 && modelData.h >= 2
	readonly property bool large: wide && modelData.h >= 4

	readonly property string place: modelData.weatherPlace || ""
	readonly property string city: place.split("|")[0].split(",")[0]

	// Kept in the grid, because the tiles are created again after every change.
	property var weather: null
	readonly property int maxAge: 30 * 60 * 1000

	readonly property var days: {
		var list = []
		for (var i = 0; weather && i < (weather["Total Weather Days"] || 0); i++) {
			// Name|icon|condition|high|low|chance of rain
			var parts = (weather["Short Forecast Day " + i] || "").split("|")
			if (parts.length >= 5) {
				list.push({ name: parts[0], icon: parts[1], condition: parts[2], high: parts[3], low: parts[4], rain: parts[5] || "" })
			}
		}
		return list
	}
	// The observation often has no icon and no condition, only the forecast does.
	readonly property string iconName: {
		var icon = weather && weather["Condition Icon"] || ""
		return icon && icon != "weather-none-available" ? icon : days.length > 0 ? days[0].icon : "weather-clouds"
	}
	readonly property string condition: weather && weather["Current Conditions"] || (days.length > 0 ? days[0].condition : "")
	readonly property string temperature: {
		if (weather && typeof weather["Temperature"] !== "undefined") {
			return degrees(weather["Temperature"])
		}
		return days.length > 0 ? degrees(days[0].high || days[0].low) : "–"
	}

	readonly property string message: {
		if (sourceLoader.status == Loader.Error) {
			return i18n("Weather is not available")
		}
		return place ? "" : i18n("Choose a city")
	}
	readonly property string toolTipText: message || [city + " " + temperature, condition, "BBC Weather"].filter(Boolean).join("\n")

	function degrees(celsius) {
		if (celsius === "") {
			return "–"
		}
		var fahrenheit = Qt.locale().measurementSystem == Locale.ImperialUSSystem
		return i18nc("temperature without unit", "%1°", Math.round(fahrenheit ? celsius * 1.8 + 32 : Number(celsius)))
	}

	function activate() {
		if (!place) {
			tileItem.openTileEditor()
		} else if (modelData.url) {
			appsModel.tileGridModel.runApp(modelData.url)
		} else {
			Qt.openUrlExternally("https://www.bbc.com/weather/" + place.split("|")[1])
			widget.expanded = false
		}
	}

	function updateIfOld() {
		var cached = tileGrid.weatherCache[place]
		weather = cached ? cached.data : null
		if (place && sourceLoader.item && (!cached || Date.now() - cached.time >= maxAge)) {
			sourceLoader.item.update()
		}
	}

	Loader {
		id: sourceLoader
		source: "WeatherSource.qml"
		onLoaded: item.place = Qt.binding(function() { return weatherTile.place })
	}
	Connections {
		target: sourceLoader.item
		function onReceived(data) {
			tileGrid.weatherCache[weatherTile.place] = { time: Date.now(), data: data }
			weatherTile.weather = data
		}
	}
	Timer {
		// Nothing is downloaded while the menu is closed.
		running: widget.expanded
		interval: 60000
		repeat: true
		triggeredOnStart: true
		onTriggered: weatherTile.updateIfOld()
		onRunningChanged: {
			if (!running && sourceLoader.item) {
				sourceLoader.item.stop()
			}
		}
	}

	component WeatherLabel: LiveTileLabel {
		property real size: 0.2
		font.pixelSize: weatherTile.unit * size
	}
	component Credit: WeatherLabel {
		size: 0.16
		opacity: 0.7
		text: "BBC Weather"
	}

	Loader {
		anchors.fill: parent
		anchors.margins: weatherTile.unit * 0.1
		sourceComponent: weatherTile.message ? messageView
			: weatherTile.tiny ? tinyView
			: weatherTile.flat ? flatView
			: weatherTile.wide ? wideView : mediumView
	}

	Component {
		id: messageView
		Item {
			Kirigami.Icon {
				anchors.horizontalCenter: parent.horizontalCenter
				y: messageLabel.visible ? (messageLabel.y - height) / 2 : (parent.height - height) / 2
				width: weatherTile.unit * (messageLabel.visible ? 0.8 : 0.5)
				height: width
				source: "weather-clouds"
			}
			WeatherLabel {
				id: messageLabel
				visible: !weatherTile.tiny && !weatherTile.flat
				width: parent.width
				anchors.bottom: parent.bottom
				wrapMode: Text.Wrap
				size: 0.22
				text: weatherTile.message
			}
		}
	}

	Component {
		id: tinyView
		Column {
			topPadding: (height - childrenRect.height) / 2
			Kirigami.Icon {
				anchors.horizontalCenter: parent.horizontalCenter
				width: weatherTile.unit * 0.45
				height: width
				source: weatherTile.iconName
			}
			WeatherLabel {
				width: parent.width
				horizontalAlignment: Text.AlignHCenter
				size: 0.28
				text: weatherTile.temperature
			}
		}
	}

	Component {
		id: flatView
		RowLayout {
			spacing: weatherTile.unit * 0.1
			Kirigami.Icon {
				Layout.preferredWidth: weatherTile.unit * 0.6
				Layout.preferredHeight: weatherTile.unit * 0.6
				source: weatherTile.iconName
			}
			ColumnLayout {
				spacing: 0
				WeatherLabel { Layout.fillWidth: true; size: 0.3; text: weatherTile.temperature }
				WeatherLabel { Layout.fillWidth: true; size: 0.18; opacity: 0.8; text: weatherTile.city }
			}
		}
	}

	Component {
		id: mediumView
		ColumnLayout {
			spacing: 0
			WeatherLabel { Layout.fillWidth: true; size: 0.24; text: weatherTile.city }
			RowLayout {
				Layout.fillHeight: true
				spacing: weatherTile.unit * 0.1
				Kirigami.Icon {
					Layout.preferredWidth: weatherTile.unit * 0.75
					Layout.preferredHeight: weatherTile.unit * 0.75
					source: weatherTile.iconName
				}
				WeatherLabel { Layout.fillWidth: true; size: 0.55; font.weight: Font.Light; text: weatherTile.temperature }
			}
			WeatherLabel { Layout.fillWidth: true; text: weatherTile.condition }
			Credit { Layout.fillWidth: true }
		}
	}

	Component {
		id: wideView
		ColumnLayout {
			spacing: weatherTile.unit * 0.08

			RowLayout {
				spacing: weatherTile.unit * 0.12
				Kirigami.Icon {
					Layout.preferredWidth: weatherTile.unit * 0.75
					Layout.preferredHeight: weatherTile.unit * 0.75
					source: weatherTile.iconName
				}
				WeatherLabel { size: 0.55; font.weight: Font.Light; text: weatherTile.temperature }
				ColumnLayout {
					spacing: 0
					WeatherLabel { Layout.fillWidth: true; size: 0.22; text: weatherTile.city }
					WeatherLabel { Layout.fillWidth: true; opacity: 0.8; text: weatherTile.condition }
					Credit { Layout.fillWidth: true }
				}
			}

			RowLayout { // The next days, side by side
				visible: !weatherTile.large
				Layout.fillHeight: true
				spacing: 0
				Repeater {
					model: weatherTile.large ? [] : weatherTile.days.slice(1, modelData.w >= 4 ? 6 : 4)
					ColumnLayout {
						id: dayColumn
						required property var modelData
						Layout.fillWidth: true
						Layout.preferredWidth: 1
						spacing: 0
						WeatherLabel { Layout.fillWidth: true; horizontalAlignment: Text.AlignHCenter; text: dayColumn.modelData.name }
						Kirigami.Icon {
							Layout.alignment: Qt.AlignHCenter
							Layout.preferredWidth: weatherTile.unit * 0.4
							Layout.preferredHeight: weatherTile.unit * 0.4
							source: dayColumn.modelData.icon
						}
						WeatherLabel {
							Layout.fillWidth: true
							horizontalAlignment: Text.AlignHCenter
							size: 0.18
							text: weatherTile.degrees(dayColumn.modelData.high) + " " + weatherTile.degrees(dayColumn.modelData.low)
						}
					}
				}
			}

			Repeater { // All days, below each other
				model: weatherTile.large ? weatherTile.days : []
				RowLayout {
					id: dayRow
					required property var modelData
					Layout.fillHeight: true
					spacing: weatherTile.unit * 0.1
					WeatherLabel { Layout.preferredWidth: weatherTile.unit * 0.75; text: dayRow.modelData.name }
					Kirigami.Icon {
						Layout.preferredWidth: weatherTile.unit * 0.38
						Layout.preferredHeight: weatherTile.unit * 0.38
						source: dayRow.modelData.icon
					}
					WeatherLabel { Layout.fillWidth: true; size: 0.18; opacity: 0.8; text: dayRow.modelData.condition }
					WeatherLabel {
						Layout.preferredWidth: weatherTile.unit * 0.45
						horizontalAlignment: Text.AlignRight
						size: 0.18
						opacity: 0.8
						text: dayRow.modelData.rain !== "" ? i18nc("percentage", "%1%", dayRow.modelData.rain) : ""
					}
					WeatherLabel { Layout.preferredWidth: weatherTile.unit * 0.4; horizontalAlignment: Text.AlignRight; text: weatherTile.degrees(dayRow.modelData.high) }
					WeatherLabel { Layout.preferredWidth: weatherTile.unit * 0.4; horizontalAlignment: Text.AlignRight; opacity: 0.8; text: weatherTile.degrees(dayRow.modelData.low) }
				}
			}
		}
	}
}
