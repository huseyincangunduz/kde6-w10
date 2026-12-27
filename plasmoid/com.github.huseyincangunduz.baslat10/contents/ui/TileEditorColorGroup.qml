import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents3

TileEditorGroupBox {
	id: tileEditorColorField
	title: "Label"
	implicitWidth: parent.implicitWidth
	Layout.fillWidth: true
	property alias placeholderText: colorField.placeholderText
	property string key: ''

	RowLayout {
		anchors.left: parent.left
		anchors.right: parent.right

		TileEditorColorField {
			id: colorField
			enabled: tileEditorColorField.enabled
			showPreviewBg: false
			Layout.fillWidth: true
			text: key && appObj.tile && appObj.tile[key] ? appObj.tile[key] : ''
			property bool updateOnChange: false
			onTextChanged: {
				if (key && updateOnChange) {
					if (text) {
						appObj.tile[key] = text
					} else {
						delete appObj.tile[key]
					}
					appObj.tileChanged()
					tileGrid.tileModelChanged()
				}
			}
		}

		PlasmaComponents3.Button {
			id: accentButton
			text: i18n("Accent Color")
			checkable: true
			checked: colorField.text == 'accent'
			onClicked: {
				colorField.text = checked ? 'accent' : ''
				// Clicking may have replaced the binding.
				checked = Qt.binding(function() { return colorField.text == 'accent' })
			}
		}
	}

	Connections {
		target: appObj

		function onTileChanged() {
			if (key && tile) {
				colorField.updateOnChange = false
				colorField.text = appObj.tile[key] || ''
				colorField.updateOnChange = true
			}
		}
	}
}
