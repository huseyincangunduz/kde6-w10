import QtQuick
import QtQuick.Templates as T
import org.kde.kirigami as Kirigami

// A thin handle without a background, like the start menu of Windows 10.
// It gets wider under the mouse. It lies on top of the content, so set
// rightPadding: 0 in the ScrollView to not reserve any space for it.
T.ScrollBar {
	id: scrollBar

	required property Item scrollView

	parent: scrollView
	z: 1
	x: scrollView.width - width
	height: scrollView.height
	implicitWidth: 9 * Screen.devicePixelRatio
	orientation: Qt.Vertical
	minimumSize: 0.08
	hoverEnabled: true
	visible: size > 0 && size < 1

	readonly property bool expanded: hovered || pressed

	contentItem: Item {
		Rectangle {
			anchors.right: parent.right
			height: parent.height
			width: (scrollBar.expanded ? 8 : 3) * Screen.devicePixelRatio
			color: Kirigami.Theme.textColor
			opacity: scrollBar.pressed ? 0.8 : scrollBar.expanded ? 0.6 : 0.4
			Behavior on width { NumberAnimation { duration: 100 } }
		}
	}
}
