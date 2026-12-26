import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

Item {
	id: calendarTile

	readonly property int unit: cellSize
	readonly property bool small: modelData.w == 1
	readonly property bool flat: modelData.w >= 2 && modelData.h == 1
	readonly property bool showMonth: modelData.w >= 4 && modelData.h >= 2
	readonly property bool large: showMonth && modelData.h >= 4

	property date today: new Date()
	readonly property var dateLocale: Qt.locale()

	// Events are loaded separately, so the date still works without the plugins.
	readonly property var eventPlugins: {
		var plugins = []
		if (modelData.showHolidays !== false) {
			plugins.push("holidaysevents")
		}
		if (modelData.showEvents) { // KOrganizer
			plugins.push("pimevents")
		}
		return plugins
	}
	readonly property var eventsByDay: eventsLoader.item ? eventsLoader.item.eventsByDay : ({})
	readonly property var upcoming: eventsLoader.item ? eventsLoader.item.upcoming : []
	readonly property string todayEvent: (eventsByDay[today.getDate()] || []).join(", ")

	readonly property string toolTipText: today.toLocaleDateString(dateLocale, Locale.LongFormat)

	function activate() {
		if (modelData.url) {
			appsModel.tileGridModel.runApp(modelData.url)
		}
	}

	Loader {
		id: eventsLoader
		active: !calendarTile.small && !calendarTile.flat && calendarTile.eventPlugins.length > 0
		source: "CalendarEvents.qml"
		onLoaded: {
			item.plugins = calendarTile.eventPlugins
			item.today = Qt.binding(function() { return calendarTile.today })
		}
	}

	Timer {
		// Only needed while the menu is open.
		running: widget.expanded
		interval: 10000
		repeat: true
		triggeredOnStart: true
		onTriggered: {
			var now = new Date()
			if (now.toDateString() != calendarTile.today.toDateString()) {
				calendarTile.today = now
			}
		}
	}

	GridLayout {
		anchors.fill: parent
		anchors.margins: calendarTile.unit * 0.1
		columns: calendarTile.large ? 1 : 2
		columnSpacing: calendarTile.unit * 0.1
		rowSpacing: calendarTile.unit * 0.1

		Item {
			Layout.fillWidth: true
			Layout.fillHeight: !calendarTile.large
			Layout.preferredWidth: 1
			Layout.preferredHeight: dateColumn.implicitHeight

			Column {
				id: dateColumn
				anchors.verticalCenter: parent.verticalCenter
				width: parent.width

				LiveTileLabel {
					visible: !calendarTile.small && !calendarTile.flat
					width: parent.width
					horizontalAlignment: Text.AlignHCenter
					font.pixelSize: calendarTile.unit * 0.24
					text: calendarTile.dateLocale.dayName(calendarTile.today.getDay(), Locale.LongFormat)
				}
				LiveTileLabel {
					width: parent.width
					horizontalAlignment: Text.AlignHCenter
					font.pixelSize: calendarTile.unit * (calendarTile.small ? 0.5 : calendarTile.flat ? 0.3 : 0.85)
					font.weight: Font.Light
					text: calendarTile.flat
						? calendarTile.today.getDate() + " " + calendarTile.dateLocale.dayName(calendarTile.today.getDay(), Locale.LongFormat)
						: calendarTile.today.getDate()
				}
				LiveTileLabel {
					visible: !calendarTile.small && !calendarTile.flat
					width: parent.width
					horizontalAlignment: Text.AlignHCenter
					font.pixelSize: calendarTile.unit * 0.2
					text: calendarTile.dateLocale.standaloneMonthName(calendarTile.today.getMonth(), Locale.LongFormat)
						+ (calendarTile.large ? " " + calendarTile.today.getFullYear() : "")
				}
				LiveTileLabel { // The large tile has a list instead.
					visible: !calendarTile.small && !calendarTile.flat && !calendarTile.large && text
					width: parent.width
					horizontalAlignment: Text.AlignHCenter
					font.pixelSize: calendarTile.unit * 0.18
					opacity: 0.8
					text: calendarTile.todayEvent
				}
			}
		}

		Grid {
			id: monthGrid
			visible: calendarTile.showMonth
			Layout.fillWidth: true
			Layout.fillHeight: true
			Layout.preferredWidth: 1
			columns: 7

			readonly property int firstDayOfWeek: calendarTile.dateLocale.firstDayOfWeek % 7
			readonly property int year: calendarTile.today.getFullYear()
			readonly property int month: calendarTile.today.getMonth()
			// Empty cells before the 1st.
			readonly property int leading: (new Date(year, month, 1).getDay() - firstDayOfWeek + 7) % 7
			readonly property int dayCount: new Date(year, month + 1, 0).getDate()
			readonly property real cellHeight: height / 7 // Day names + up to 6 weeks

			Repeater {
				model: calendarTile.showMonth ? 7 + monthGrid.leading + monthGrid.dayCount : 0

				Item {
					id: dayCell
					required property int index
					readonly property bool isHeader: index < 7
					readonly property int day: index - 7 - monthGrid.leading + 1
					readonly property bool isToday: !isHeader && day == calendarTile.today.getDate()
					width: monthGrid.width / 7
					height: monthGrid.cellHeight

					Rectangle {
						anchors.fill: parent
						visible: dayCell.isToday
						color: Kirigami.Theme.textColor // Visible on any tile color.
						opacity: 0.25
					}
					Rectangle { // This day has a holiday or an event.
						visible: !dayCell.isHeader && dayCell.day in calendarTile.eventsByDay
						anchors.horizontalCenter: parent.horizontalCenter
						anchors.bottom: parent.bottom
						width: parent.width * 0.5
						height: Math.max(2, Math.round(calendarTile.unit * 0.03))
						color: Kirigami.Theme.textColor
						opacity: 0.8
					}
					LiveTileLabel {
						anchors.fill: parent
						horizontalAlignment: Text.AlignHCenter
						verticalAlignment: Text.AlignVCenter
						elide: Text.ElideNone
						opacity: dayCell.isHeader ? 0.7 : 1
						font.pixelSize: Math.max(8, Math.min(monthGrid.cellHeight * 0.7, calendarTile.unit * 0.24))
						text: dayCell.isHeader
							? calendarTile.dateLocale.standaloneDayName((monthGrid.firstDayOfWeek + dayCell.index) % 7, Locale.NarrowFormat)
							: dayCell.day > 0 ? dayCell.day : ""
					}
				}
			}
		}

		Column {
			visible: calendarTile.large && calendarTile.upcoming.length > 0
			Layout.fillWidth: true

			Repeater {
				model: calendarTile.large ? calendarTile.upcoming.slice(0, 2) : []

				LiveTileLabel {
					required property var modelData
					width: parent.width
					font.pixelSize: calendarTile.unit * 0.2
					text: modelData.date.toLocaleDateString(calendarTile.dateLocale, "d MMM") + "  " + modelData.title
				}
			}
		}
	}
}
