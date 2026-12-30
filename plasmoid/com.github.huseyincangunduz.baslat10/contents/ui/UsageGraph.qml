import QtQuick
import QtQuick.Shapes

// Usage of the last minute, the newest value is on the right.
Item {
	id: graph

	property SystemMetric metric
	property color color: "white"

	readonly property var line: {
		var values = metric ? metric.history : []
		if (values.length < 2) {
			return []
		}
		var step = width / (metric.historyLength - 1)
		return values.map(function(value, i) {
			return Qt.point(width - (values.length - 1 - i) * step, height * (1 - value / 100))
		})
	}

	Rectangle {
		anchors.fill: parent
		color: graph.color
		opacity: 0.12
	}

	Shape {
		anchors.fill: parent
		visible: graph.line.length > 0
		preferredRendererType: Shape.CurveRenderer

		ShapePath {
			strokeWidth: -1
			fillColor: Qt.alpha(graph.color, 0.3)
			PathPolyline {
				path: graph.line.length > 0 ? [Qt.point(graph.line[0].x, graph.height)].concat(graph.line, [Qt.point(graph.width, graph.height)]) : []
			}
		}
		ShapePath {
			strokeWidth: Math.max(1, graph.height * 0.02)
			strokeColor: graph.color
			fillColor: "transparent"
			PathPolyline { path: graph.line }
		}
	}
}
