import QtQuick
import org.kde.ksysguard.sensors as Sensors

// The sensors of a SystemMetric. This is a separate file, so that the menu
// still works when libksysguard is not installed.
Item {
	id: systemSensors

	required property string kind

	readonly property bool available: isReady(usageSensor)
	readonly property real usage: available ? Math.max(0, Math.min(100, usageSensor.value)) : 0

	// The first sensor that works. A temperature of 0 means that there is no reading:
	// ksystemstats can list CPU temperatures that it is not able to read.
	readonly property real temperature: {
		for (var i = 0; i < temperatureSensors.count; i++) {
			var sensor = temperatureSensors.objectAt(i)
			if (sensor && isReady(sensor) && sensor.value > 0) {
				return sensor.value
			}
		}
		return 0
	}
	readonly property var temperatureIds: ({
		cpu: ["cpu/all/averageTemperature", "lmsensors/thinkpad-isa-0000/temp1"],
		gpu: ["gpu/gpu0/temperature", "gpu/gpu1/temperature"],
	})[kind] || []

	readonly property string memoryText: {
		var used = memorySensors.count > 0 ? memorySensors.objectAt(0) : null
		var total = memorySensors.count > 1 ? memorySensors.objectAt(1) : null
		return used && total && isReady(used) && isReady(total) && total.value > 0
			? used.formattedValue + " / " + total.formattedValue : ""
	}

	function isReady(sensor) {
		return sensor.status === Sensors.Sensor.Ready && typeof sensor.value === "number"
	}

	Sensors.Sensor {
		id: usageSensor
		sensorId: systemSensors.kind == "ram" ? "memory/physical/usedPercent" : systemSensors.kind + "/all/usage"
		updateRateLimit: 1000
	}
	Instantiator {
		id: temperatureSensors
		model: systemSensors.temperatureIds
		delegate: Sensors.Sensor {
			required property string modelData
			sensorId: modelData
			updateRateLimit: 1000
		}
	}
	Instantiator {
		id: memorySensors
		model: systemSensors.kind == "ram" ? ["memory/physical/used", "memory/physical/total"] : []
		delegate: Sensors.Sensor {
			required property string modelData
			sensorId: modelData
		}
	}
}
