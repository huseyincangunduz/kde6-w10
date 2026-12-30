import QtQuick
import org.kde.plasma.plasma5support as P5Support

// Searches for a city in BBC Weather. The engine mixes up searches that run at
// the same time, so the next one waits for the current one.
Item {
	id: weatherSearch

	property var results: [] // [{ name, place }]
	property bool failed: false
	readonly property bool busy: current !== "" || next !== ""
	property string current: ""
	property string next: ""

	function search(text) {
		// These characters have a meaning in the source name or in the URL.
		next = text.replace(/[|&#?%=+]/g, " ").trim()
		if (current === "") {
			start()
		}
	}

	function start() {
		dataSource.connectedSources = []
		current = next
		next = ""
		if (current !== "") {
			dataSource.connectedSources = ["bbcukmet|validate|" + current]
			timeout.restart()
		}
	}

	function finish(places, hasFailed) {
		timeout.stop()
		if (next === "") { // Otherwise the text has changed since.
			results = places
			failed = hasFailed
		}
		Qt.callLater(start)
	}

	// "bbcukmet|valid|multiple|place|London, Greater London, GB|extra|2643743|place|..."
	function parse(reply) {
		var parts = reply.split("|")
		var places = []
		for (var i = 3; parts[1] === "valid" && i + 3 < parts.length; i += 4) {
			if (parts[i] === "place" && parts[i + 2] === "extra") {
				places.push({ name: parts[i + 1], place: parts[i + 1] + "|" + parts[i + 3] })
			}
		}
		return places
	}

	P5Support.DataSource {
		id: dataSource
		engine: "weather"
		interval: 0
		onNewData: function(sourceName, data) {
			if (data.validate && sourceName === "bbcukmet|validate|" + weatherSearch.current) {
				weatherSearch.finish(weatherSearch.parse(data.validate), data.validate.endsWith("|timeout"))
			}
		}
	}
	Timer {
		id: timeout
		interval: 15000
		onTriggered: weatherSearch.finish([], true)
	}
}
