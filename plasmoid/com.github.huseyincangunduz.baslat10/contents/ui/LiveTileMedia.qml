import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.plasma.private.mpris as Mpris

Item {
	id: mediaTile

	readonly property int unit: cellSize
	readonly property bool small: modelData.w == 1 || modelData.h == 1
	// Wide tiles have the cover on the left, the others have it in the background.
	readonly property bool wide: !small && modelData.w >= modelData.h * 2

	readonly property var player: mpris2Model.currentPlayer
	readonly property bool hasTrack: !!player && !!player.track
	readonly property bool playing: !!player && player.playbackStatus === Mpris.PlaybackStatus.Playing
	readonly property bool hasCover: hasTrack && cover.status === Image.Ready
	readonly property bool textOverCover: hasCover && !wide
	readonly property color foreground: textOverCover ? "white" : tileItemView.textColor

	readonly property string title: hasTrack ? player.track : i18n("Nothing is playing")
	readonly property string artist: hasTrack ? player.artist : ""
	readonly property string toolTipText: artist ? title + " – " + artist : title

	// Without a chosen app, clicking shows the app that is playing.
	function activate() {
		if (modelData.url) {
			appsModel.tileGridModel.runApp(modelData.url)
		} else if (player && player.canRaise) {
			player.Raise()
			widget.expanded = false
		}
	}

	Mpris.Mpris2Model {
		id: mpris2Model
	}

	Image {
		id: cover
		height: parent.height
		width: mediaTile.wide ? height : parent.width
		source: mediaTile.hasTrack ? mediaTile.player.artUrl : ""
		sourceSize.width: 512
		sourceSize.height: 512
		fillMode: Image.PreserveAspectCrop
		clip: true
		asynchronous: true
		visible: mediaTile.hasCover
	}

	Rectangle { // Keeps the text readable on bright covers.
		anchors.fill: parent
		visible: mediaTile.textOverCover && !mediaTile.small
		gradient: Gradient {
			GradientStop { position: 0.0; color: "#30000000" }
			GradientStop { position: 1.0; color: "#c0000000" }
		}
	}

	Kirigami.Icon {
		readonly property bool centered: mediaTile.small || !mediaTile.hasTrack
		visible: !mediaTile.hasCover && (centered || mediaTile.wide)
		source: mediaTile.hasTrack && mediaTile.player.iconName || "emblem-music-symbolic"
		color: mediaTile.foreground
		width: mediaTile.unit * (mediaTile.small ? 0.5 : 0.9)
		height: width
		anchors.verticalCenter: parent.verticalCenter
		x: ((mediaTile.wide ? parent.height : parent.width) - width) / 2
	}

	Item {
		id: content
		visible: !mediaTile.small
		anchors.fill: parent
		anchors.leftMargin: mediaTile.wide ? parent.height + margin : margin
		anchors.rightMargin: margin
		anchors.topMargin: margin
		anchors.bottomMargin: margin
		readonly property int margin: mediaTile.unit * 0.1

		Column {
			id: trackColumn
			width: parent.width
			y: mediaTile.wide ? 0 : parent.height - height

			LiveTileLabel {
				width: parent.width
				text: mediaTile.title
				color: mediaTile.foreground
				style: mediaTile.textOverCover ? Text.Normal : Text.Outline
				wrapMode: mediaTile.wide ? Text.Wrap : Text.NoWrap
				maximumLineCount: mediaTile.wide ? 2 : 1
			}
			LiveTileLabel {
				width: parent.width
				visible: text
				text: mediaTile.artist
				color: mediaTile.foreground
				style: mediaTile.textOverCover ? Text.Normal : Text.Outline
				opacity: 0.8
				font.pixelSize: mediaTile.unit * 0.2
			}
		}

		Row {
			visible: mediaTile.hasTrack
			anchors.horizontalCenter: parent.horizontalCenter
			y: mediaTile.wide ? parent.height - height : (trackColumn.y - height) / 2

			component MediaButton: Item {
				id: mediaButton
				property alias icon: buttonIcon.source
				property bool available: false
				signal clicked()
				width: mediaTile.unit * 0.6
				height: width
				opacity: available ? 1 : 0.4

				Rectangle {
					anchors.fill: parent
					radius: width / 2
					color: mediaTile.foreground
					opacity: buttonArea.pressed && mediaButton.available ? 0.4 : buttonHover.hovered && mediaButton.available ? 0.2 : 0
				}
				Kirigami.Icon {
					id: buttonIcon
					anchors.centerIn: parent
					width: parent.width * 0.6
					height: width
					isMask: true
					color: mediaTile.foreground
				}
				HoverHandler { id: buttonHover }
				MouseArea {
					id: buttonArea
					anchors.fill: parent
					// Not hoverEnabled, so the tile keeps its hover outline.
					// Unavailable buttons take the click too, or it would activate the tile.
					onClicked: {
						if (mediaButton.available) {
							mediaButton.clicked()
						}
					}
				}
			}

			MediaButton {
				icon: "media-skip-backward"
				available: mediaTile.hasTrack && mediaTile.player.canGoPrevious
				onClicked: mediaTile.player.Previous()
			}
			MediaButton {
				icon: mediaTile.playing ? "media-playback-pause" : "media-playback-start"
				available: mediaTile.hasTrack && (mediaTile.playing ? mediaTile.player.canPause : mediaTile.player.canPlay)
				onClicked: mediaTile.player.PlayPause()
			}
			MediaButton {
				icon: "media-skip-forward"
				available: mediaTile.hasTrack && mediaTile.player.canGoNext
				onClicked: mediaTile.player.Next()
			}
		}
	}
}
