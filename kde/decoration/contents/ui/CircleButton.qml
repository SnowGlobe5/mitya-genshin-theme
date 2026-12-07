import QtQuick
import org.kde.kwin.decoration

DecorationButton {
    id: button

    property real scl: 1
    property color iconColor: "#4E40AE"

    readonly property bool isWinMax: decoration.client.maximized

    onIconColorChanged: icon.requestPaint()
    onIsWinMaxChanged: icon.requestPaint()

    Rectangle {
        anchors.fill: parent
        radius: width/2
        color: parent.pressed ? "#C5BEEE" : parent.hovered? "#D3CDF3" : "#E4E0F8"
    }

    Canvas {
        id: icon
        anchors.centerIn: parent
        width: Math.round(16 * button.scl)
        height: Math.round(16 * button.scl)
        onWidthChanged: requestPaint()
        onPaint: {
            let ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)
            ctx.strokeStyle = button.iconColor
            ctx.lineWidth = Math.max(1, 2 * button.scl)
            ctx.lineCap = "round"
            ctx.lineJoin = "round"
            ctx.beginPath()
            if (button.buttonType == DecorationOptions.DecorationButtonMinimize) {
                ctx.moveTo(3.5 * button.scl, 6 * button.scl)
                ctx.lineTo(8 * button.scl, 10.5 * button.scl)
                ctx.lineTo(12.5 * button.scl, 6 * button.scl)
            } else if (button.buttonType == DecorationOptions.DecorationButtonMaximizeRestore) {
                if (!button.isWinMax) {
                    ctx.moveTo(3.5 * button.scl, 10 * button.scl)
                    ctx.lineTo(8 * button.scl, 5.5 * button.scl)
                    ctx.lineTo(12.5 * button.scl, 10 * button.scl)
                } else {
                    ctx.moveTo(2.5 * button.scl, 8 * button.scl)
                    ctx.lineTo(8 * button.scl, 13.5 * button.scl)
                    ctx.lineTo(13.5 * button.scl, 8 * button.scl)
                    ctx.lineTo(8 * button.scl, 2.5 * button.scl)
                    ctx.closePath()
                }
            } else if (button.buttonType == DecorationOptions.DecorationButtonClose) {
                ctx.moveTo(4 * button.scl, 4 * button.scl)
                ctx.lineTo(12 * button.scl, 12 * button.scl)
                ctx.moveTo(12 * button.scl, 4 * button.scl)
                ctx.lineTo(4 * button.scl, 12 * button.scl)
            }
            ctx.stroke()
        }
    }
}