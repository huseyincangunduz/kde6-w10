.pragma library

function parseDropUrl(url) {
	var startsWithAppsScheme = url.indexOf('applications:') === 0 // Search Results add this prefix
	if (startsWithAppsScheme) {
		// console.log('parseDropUrl', 'startsWithAppsScheme', url)
		url = url.substr('applications:'.length)
	}

	var workingDir = Qt.resolvedUrl('.')
	var endsWithDesktop = url.indexOf('.desktop') === url.length - '.desktop'.length
	var isRelativeDesktopUrl = endsWithDesktop && (
		url.indexOf(workingDir) === 0
		// || url.indexOf('file:///usr/share/applications/') === 0
		// || url.indexOf('/.local/share/applications/') >= 0
		|| url.indexOf('/share/applications/') >= 0 // 99% certain this desktop file should be accessed relatively.
	)
	// console.log('parseDropUrl', workingDir, endsWithDesktop, isRelativeDesktopUrl)
	// console.log('onUrlDropped', 'url', url)
	if (isRelativeDesktopUrl) {
		// Remove the path because .favoriteId is just the file name.
		// However passing the favoriteId in mimeData.url will prefix the current QML path because it's a QUrl.
		var tokens = url.toString().split('/')
		var favoriteId = tokens[tokens.length-1]
		// console.log('isRelativeDesktopUrl', tokens, favoriteId)
		return favoriteId
	} else {
		return url
	}
}

// Tiles in the accent color have white text, like in Windows 10. KDE mixes the accent
// with the background, so it can be too bright for that: darken it to a contrast of 3.
function accentTileColor(accent) {
	function linear(c) {
		return c <= 0.04045 ? c / 12.92 : Math.pow((c + 0.055) / 1.055, 2.4)
	}
	function contrast(c) {
		return 1.05 / (0.2126 * linear(c.r) + 0.7152 * linear(c.g) + 0.0722 * linear(c.b) + 0.05)
	}
	var color = accent
	for (var f = 0.98; contrast(color) < 3 && f > 0; f -= 0.02) {
		color = Qt.rgba(accent.r * f, accent.g * f, accent.b * f, accent.a)
	}
	return color
}
