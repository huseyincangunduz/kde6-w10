import QtQuick

// Live values of the CPU, GPU or RAM, and the usage of the last minute.
//
// Tiles share these through tileGrid.systemMetrics instead of having their own.
// ksystemstats keeps one subscription per sensor for all of plasmashell, so a
// second Sensor with the same id stops the first one when it is destroyed.
Item {
	id: metric

	property string kind // "cpu", "gpu" or "ram"
	property bool active: false // Sensors only exist while this is true.

	readonly property var sensors: sensorLoader.item
	readonly property string name: kind == "cpu" ? i18n("CPU") : kind == "gpu" ? i18n("GPU") : i18n("RAM")
	readonly property bool available: !!sensors && sensors.available
	readonly property real usage: sensors ? sensors.usage : 0
	readonly property string usageText: available ? i18nc("percentage", "%1%", Math.round(usage)) : "–"
	readonly property string temperatureText: sensors && sensors.temperature > 0 ? i18nc("temperature", "%1 °C", Math.round(sensors.temperature)) : ""
	readonly property string memoryText: sensors ? sensors.memoryText : ""
	readonly property string detailText: kind == "ram" ? memoryText : temperatureText
	readonly property string summary: name + " " + usageText + (detailText ? " · " + detailText : "")

	readonly property int historyLength: 60
	property var history: []

	// There are no readings from while the menu was closed.
	onActiveChanged: {
		history = []
		if (active) {
			sensorLoader.setSource("SystemSensors.qml", { kind: kind })
		} else {
			sensorLoader.source = ""
		}
	}

	Loader {
		id: sensorLoader
	}

	Timer {
		running: metric.active
		interval: 1000
		repeat: true
		onTriggered: {
			if (metric.available) {
				metric.history = metric.history.concat(metric.usage).slice(-metric.historyLength)
			}
		}
	}
}
