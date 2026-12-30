import QtQuick
import QtQuick.Layouts

// CPU, GPU or RAM usage, or all of them ("system").
Item {
	id: systemTile

	readonly property int unit: cellSize
	readonly property bool all: modelData.tileType == "system"
	readonly property bool tiny: modelData.w == 1
	readonly property bool flat: !tiny && modelData.h == 1
	readonly property bool wide: modelData.w >= 4 && modelData.h >= 2
	readonly property bool large: !tiny && modelData.h >= 3

	readonly property SystemMetric cpu: tileGrid.systemMetrics.cpu
	readonly property SystemMetric gpu: tileGrid.systemMetrics.gpu
	readonly property SystemMetric ram: tileGrid.systemMetrics.ram
	readonly property SystemMetric single: all ? cpu : tileGrid.systemMetrics[modelData.tileType]
	readonly property var metrics: all ? [cpu, gpu, ram].filter(function(metric) {
		return metric !== gpu || gpu.available // Not every GPU has sensors.
	}) : [single]
	readonly property string toolTipText: metrics.map(function(metric) { return metric.summary }).join("\n")

	function activate() {
		if (modelData.url) {
			appsModel.tileGridModel.runApp(modelData.url)
		}
	}

	component UsageBar: Rectangle {
		id: bar
		property SystemMetric metric
		implicitHeight: Math.max(3, Math.round(systemTile.unit * 0.07))
		color: Qt.alpha(tileItemView.textColor, 0.25)
		Rectangle {
			height: parent.height
			width: parent.width * bar.metric.usage / 100
			color: tileItemView.textColor
			Behavior on width { NumberAnimation { duration: 300 } }
		}
	}

	Loader {
		anchors.fill: parent
		anchors.margins: systemTile.unit * 0.1
		sourceComponent: systemTile.tiny || systemTile.flat ? compactView : systemTile.all ? listView : singleView
	}

	// Only the names and percentages, for one cell wide or high tiles.
	Component {
		id: compactView
		GridLayout {
			columns: systemTile.tiny ? 1 : systemTile.metrics.length
			rowSpacing: 0
			columnSpacing: systemTile.unit * 0.1

			Repeater {
				model: systemTile.metrics
				ColumnLayout {
					id: compactItem
					required property SystemMetric modelData
					Layout.fillWidth: true
					Layout.preferredWidth: 1
					Layout.alignment: Qt.AlignVCenter
					spacing: 0

					LiveTileLabel {
						visible: !(systemTile.all && systemTile.tiny)
						Layout.fillWidth: true
						horizontalAlignment: Text.AlignHCenter
						font.pixelSize: systemTile.unit * 0.22
						opacity: 0.8
						text: compactItem.modelData.name
					}
					LiveTileLabel {
						Layout.fillWidth: true
						horizontalAlignment: Text.AlignHCenter
						elide: Text.ElideNone
						fontSizeMode: Text.HorizontalFit
						minimumPixelSize: 6
						font.pixelSize: systemTile.unit * (systemTile.all && systemTile.tiny ? 0.2 : 0.34)
						text: systemTile.all && systemTile.tiny
							? compactItem.modelData.name + " " + compactItem.modelData.usageText
							: compactItem.modelData.usageText
					}
				}
			}
		}
	}

	Component {
		id: singleView
		GridLayout {
			columns: systemTile.wide && !systemTile.large ? 2 : 1
			columnSpacing: systemTile.unit * 0.15
			rowSpacing: systemTile.unit * 0.15

			ColumnLayout {
				Layout.fillWidth: true
				Layout.fillHeight: !systemTile.large
				Layout.preferredWidth: 1
				spacing: 0

				LiveTileLabel {
					Layout.fillWidth: true
					font.pixelSize: systemTile.unit * 0.24
					text: systemTile.single.name
				}
				LiveTileLabel {
					Layout.fillWidth: true
					Layout.fillHeight: true
					verticalAlignment: Text.AlignVCenter
					font.pixelSize: systemTile.unit * 0.65
					font.weight: Font.Light
					text: systemTile.single.usageText
				}
				LiveTileLabel {
					Layout.fillWidth: true
					Layout.bottomMargin: systemTile.unit * 0.06
					visible: text
					font.pixelSize: systemTile.unit * 0.2
					fontSizeMode: Text.HorizontalFit
					minimumPixelSize: 8
					opacity: 0.8
					text: systemTile.single.detailText
				}
				UsageBar {
					Layout.fillWidth: true
					metric: systemTile.single
				}
			}

			UsageGraph {
				visible: systemTile.wide || systemTile.large
				Layout.fillWidth: true
				Layout.fillHeight: true
				Layout.preferredWidth: 1
				metric: systemTile.single
				color: tileItemView.textColor
			}
		}
	}

	Component {
		id: listView
		ColumnLayout {
			spacing: systemTile.unit * 0.08

			Repeater {
				model: systemTile.metrics
				RowLayout {
					id: row
					required property SystemMetric modelData
					Layout.fillWidth: true
					Layout.fillHeight: true
					Layout.preferredHeight: 1 // Rows of the same height
					spacing: systemTile.unit * 0.15

					ColumnLayout {
						Layout.fillWidth: true
						Layout.preferredWidth: 1
						spacing: systemTile.unit * 0.03

						RowLayout {
							spacing: systemTile.unit * 0.08
							LiveTileLabel {
								Layout.fillWidth: true
								font.pixelSize: systemTile.unit * 0.2
								text: row.modelData.name
							}
							LiveTileLabel { // The memory text is too long for this.
								visible: text
								font.pixelSize: systemTile.unit * 0.18
								opacity: 0.8
								text: row.modelData.temperatureText
							}
							LiveTileLabel {
								font.pixelSize: systemTile.unit * 0.2
								text: row.modelData.usageText
							}
						}
						UsageBar {
							Layout.fillWidth: true
							metric: row.modelData
						}
						LiveTileLabel {
							Layout.fillWidth: true
							visible: systemTile.large && text
							font.pixelSize: systemTile.unit * 0.18
							opacity: 0.8
							text: row.modelData.memoryText
						}
					}
					UsageGraph {
						visible: systemTile.wide
						Layout.fillWidth: true
						Layout.fillHeight: true
						Layout.preferredWidth: 1
						metric: row.modelData
						color: tileItemView.textColor
					}
				}
			}
		}
	}
}
