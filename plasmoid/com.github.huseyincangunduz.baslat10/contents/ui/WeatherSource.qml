import QtQuick
import org.kde.plasma.plasma5support as P5Support

// Weather from Plasma's data engine, which gets it from BBC Weather. This is a
// separate file, so that the menu still works if the engine is ever removed.
P5Support.DataSource {
	id: weatherSource

	property string place // "name|id"
	signal received(var data)

	engine: "weather"
	interval: 0 // LiveTileWeather decides when to update.

	function update() {
		// Connecting again makes the engine download the weather again.
		connectedSources = []
		connectedSources = ["bbcukmet|weather|" + place]
	}
	function stop() {
		connectedSources = []
	}

	onNewData: function(sourceName, data) {
		// It is empty until the download finishes, and when there is no network.
		if (typeof data["Temperature"] !== "undefined" || data["Short Forecast Day 0"]) {
			received(data)
		}
	}
}
