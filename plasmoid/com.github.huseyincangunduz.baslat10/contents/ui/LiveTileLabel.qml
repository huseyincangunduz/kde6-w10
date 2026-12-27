import QtQuick
import org.kde.plasma.components as PlasmaComponents3

// Same look as the label of a normal tile.
PlasmaComponents3.Label {
	color: tileItemView.textColor
	textFormat: Text.PlainText // Track titles come from other apps.
	elide: Text.ElideRight
	renderType: Text.QtRendering
	style: Text.Outline
	styleColor: appObj.backgroundColor
}
