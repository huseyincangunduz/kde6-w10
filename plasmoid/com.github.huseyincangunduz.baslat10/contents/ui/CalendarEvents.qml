import QtQuick
import org.kde.plasma.workspace.calendar as PlasmaCalendar

// Reads holidays and events from the same plugins as the calendar of Plasma's clock.
// Which regions and calendars they show is chosen in the settings of that clock.
Item {
	id: calendarEvents

	property date today: new Date()
	property var plugins: []

	// { day of this month: [titles] }
	property var eventsByDay: ({})
	// Events from today on: [{ date, title }]
	property var upcoming: []

	function eventsOn(date) {
		// The plugins answer every calendar in Plasma at once, so events can be repeated.
		var seen = {}
		return Array.from(calendar.daysModel.eventsForDate(date)).filter(function(event) {
			var key = event.title + event.startDateTime
			var isNew = !seen[key]
			seen[key] = true
			return isNew
		})
	}

	function refresh() {
		var year = today.getFullYear()
		var month = today.getMonth()
		var date = today.getDate()

		var byDay = {}
		var dayCount = new Date(year, month + 1, 0).getDate()
		for (var day = 1; day <= dayCount; day++) {
			var titles = eventsOn(new Date(year, month, day)).map(function(event) { return event.title })
			if (titles.length > 0) {
				byDay[day] = titles
			}
		}

		var list = []
		var seen = {}
		// The plugins only load the 6 weeks around this month.
		for (var i = 0; i < 42 && list.length < 5; i++) {
			var eventDate = new Date(year, month, date + i)
			eventsOn(eventDate).forEach(function(event) {
				// List an event that lasts several days only once.
				var key = event.title + event.startDateTime
				if (!seen[key]) {
					seen[key] = true
					list.push({ date: eventDate, title: event.title })
				}
			})
		}

		eventsByDay = byDay
		upcoming = list
	}

	function showMonth() {
		// Not resetToToday(): calendar.today might not be updated yet.
		calendar.goToYearAndMonth(today.getFullYear(), today.getMonth() + 1)
		refreshTimer.restart()
	}

	onTodayChanged: showMonth()

	Timer { // The plugins report their events one after another.
		id: refreshTimer
		interval: 100
		onTriggered: calendarEvents.refresh()
	}

	PlasmaCalendar.EventPluginsManager {
		id: pluginsManager
		enabledPlugins: calendarEvents.plugins
	}

	PlasmaCalendar.Calendar {
		id: calendar
		days: 7
		weeks: 6
		firstDayOfWeek: Qt.locale().firstDayOfWeek
		today: calendarEvents.today
		Component.onCompleted: {
			daysModel.setPluginsManager(pluginsManager)
			calendarEvents.showMonth()
		}
	}

	Connections {
		target: calendar.daysModel
		function onAgendaUpdated() {
			refreshTimer.restart()
		}
	}
}
