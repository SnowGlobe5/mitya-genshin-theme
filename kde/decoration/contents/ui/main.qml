import QtQuick
import org.kde.kwin.decoration

Decoration {
    id: deco

    property real shimmer: 0.25
    property real scl: 0.7


    readonly property bool isWinAct: decoration.client.active
    //
    readonly property bool isWinMax: decoration.client.maximized

    readonly property color mityaTeal: isWinAct ? "#B8F9F8" : "#5F8E96"
    readonly property color mityaPurple: isWinAct ? "#7C6CD7" : "#463F7A"
    readonly property color inBorder: isWinAct ? "#BABBF3" : "#6C6DA3"
    readonly property color icon: isWinAct ? "#4E40AE" : "#3A3268"
    readonly property color obj: "#E4E0F8"
    //
    readonly property real objOpacity: isWinAct ? 1 : 0.50

    property var bigChain: makeChain(4)
    property var smallChain: makeChain(2)

    onSclChanged: mityaPatternCanvas.requestPaint()

    DecorationOptions {
        id: opts
        deco: decoration
    }

    // mitya pattern random

    // 0 small, 1 big, 2 ring
    function getNode(previous, border) {
        if ( border && (previous == -1 || previous == 1)) {
            let prob = previous == -1 ? 0.1 : 0.2
            if (Math.random() < prob) {
                return 0
            }
        }
        if (previous != 0 && Math.random() < 0.50) {
            return 2
        }
        return 1
    }

    // 0 single, 1 double
    function getLink(src, dst) {
        if (src < 2 && dst < 2) {
            return 0
        }

        if (Math.random() < 0.50) {
            return 0
        }
        return 1
    }

    // position false = low, position true = up
    function makeChain(n) {
        let positions = []
        let nodes = []
        let links = []

        let border
        let previous = -1
        let position = Math.random() < 0.50

        for (let i = 0; i < n; i++) {
            if (i == 0 || i == (n-1)){
                border = true
            }
            positions.push(position)
            position = !position
            nodes.push(getNode(previous, border))
            if (previous >= 0)
                links.push(getLink(previous, nodes[i]))
            border = false
            previous = nodes[i]
        }

        return {"positions": positions, "nodes":  nodes, "links": links}
    }

    Rectangle {
        id: bg
        anchors.fill: parent
        border.width: 3 * deco.scl
        border.color: deco.mityaTeal
        gradient: Gradient {
            GradientStop {
                position: 0
                color: deco.mityaPurple
            }
            GradientStop {
                position: 0.68
                color: deco.mityaPurple
            }
            GradientStop {
                position: 1
                color: deco.mityaTeal
            }
        }

        Image {
            anchors.fill: parent
            source: "../images/shimmer.svg"
            anchors.margins: 3 * deco.scl
            sourceSize.width: 40
            sourceSize.height: 40
            fillMode: Image.Tile
            smooth: false
            opacity: deco.shimmer * deco.objOpacity
        }

    }

    Rectangle {
        anchors.fill: bg
        color: "transparent"
        border.width: 3* deco.scl
        border.color: deco.inBorder
        anchors.topMargin: 43 * deco.scl
        anchors.leftMargin: deco.isWinMax ? 0 : 7*deco.scl
        anchors.rightMargin: deco.isWinMax ? 0 : 7*deco.scl
        anchors.bottomMargin: deco.isWinMax ? 0 : 7*deco.scl
    }

    Item {
        id: titleBar
        readonly property bool isLarge: width >= 760 * deco.scl
        readonly property bool isMid: width >= 420 * deco.scl
        //
        anchors.top: bg.top
        anchors.left: bg.left
        anchors.right: bg.right
        anchors.margins: 3 * deco.scl
        height:40 * deco.scl

        Canvas {
            id: mityaPatternCanvas
            anchors.fill: parent
            opacity: deco.objOpacity
            onWidthChanged: requestPaint()
            onPaint: {
                let nodeSize = [3.5*deco.scl, 5.5*deco.scl, 6.5*deco.scl]
                let ctx = getContext("2d")
                ctx.clearRect(0, 0, width, height)
                //
                ctx.fillStyle = deco.obj
                ctx.strokeStyle = deco.obj
                ctx.lineWidth = 3.6 * deco.scl
                ctx.lineCap = "round"
                //
                if (titleBar.isMid) {
                    for (let i=0; i<4; i++) {
                       drawNode(i, deco.bigChain, 25)
                    }
                }

                if (titleBar.isLarge) {
                    for (let i=0; i<2; i++) {
                       drawNode(i, deco.smallChain, (width / deco.scl) - 224 )
                    }
                }

                function drawNode (i, chain, start) {
                    let y, x, size
                    ctx.beginPath()
                    y = (chain.positions[i] ? 14 : 25) * deco.scl
                    x = (start + (i*38)) * deco.scl
                    size = nodeSize[chain.nodes[i]]
                    ctx.arc(x, y, size, 0, 2 * Math.PI) // make circle 
                    
                    if (chain.nodes[i] < 2) {
                        ctx.fill()
                    } else {
                        ctx.lineWidth = 3.6 * deco.scl
                        ctx.stroke()
                    }

                    if (i>0){
                        let prev_x, prev_y, len, deltaX, deltaY, shift, prevShift
                        prev_y = (chain.positions[i-1] ? 14 : 25) * deco.scl
                        prev_x = (start + ((i-1)*38)) * deco.scl

                        // shorten line by node radius so it doesn't poke into the ring
                        // the amount of overlap depends on the direction
                        //
                        prevShift = nodeSize[chain.nodes[i-1]] - 0.5 * deco.scl
                        shift = nodeSize[chain.nodes[i]] - 0.5 * deco.scl
                        //
                        if (chain.nodes[i-1] == 2) {
                            prevShift += 1.8 * deco.scl
                        }
                        //
                        if (chain.nodes[i] == 2) {
                            shift += 1.8 * deco.scl
                        }
                        //
                        deltaX = x - prev_x // 38
                        deltaY = y - prev_y // 11
                        len = Math.sqrt(deltaX ** 2 + deltaY ** 2)
                        prev_x += prevShift * (deltaX/len)
                        prev_y += prevShift * (deltaY/len)
                        //
                        x -= shift * (deltaX/len)
                        y -= shift * (deltaY/len)
                        
                        // if double add line shift
                        let doubleShift = 2.4 * deco.scl * chain.links[i-1]
                        ctx.lineWidth = 2.8 * deco.scl
                        ctx.beginPath()
                        ctx.moveTo(prev_x + doubleShift * (-deltaY/len), prev_y + doubleShift * (deltaX/len))
                        ctx.lineTo(x + doubleShift * (-deltaY/len), y + doubleShift * (deltaX/len))
                        ctx.stroke()

                        if (doubleShift > 0) {
                            doubleShift = - doubleShift
                            ctx.beginPath()
                            ctx.moveTo(prev_x + doubleShift * (-deltaY/len), prev_y + doubleShift * (deltaX/len))
                            ctx.lineTo(x + doubleShift * (-deltaY/len), y + doubleShift * (deltaX/len))
                            ctx.stroke()
                        }
                    }
                }
            }
        }

        Text {
            text: decoration.client.caption
            elide: Text.ElideRight
            anchors.fill: parent
            anchors.leftMargin: titleBar.isLarge ? 260*deco.scl : 170*deco.scl
            anchors.rightMargin: titleBar.isLarge ? 260*deco.scl : 170*deco.scl
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter 
            color: deco.obj
            font: opts.titleFont
            renderType: Text.NativeRendering
            textFormat: Text.PlainText
        }

        CircleButton {
            anchors.right: titleBar.right
            anchors.top: titleBar.top
            anchors.topMargin: 5 * deco.scl
            anchors.rightMargin: 12 * deco.scl

            buttonType: DecorationOptions.DecorationButtonClose
            iconColor: deco.icon
            height: 30 * deco.scl
            width: 30 * deco.scl
            opacity: deco.objOpacity
            scl: deco.scl

        }

        CircleButton {
            anchors.right: titleBar.right
            anchors.top: titleBar.top
            anchors.topMargin: 5 * deco.scl
            anchors.rightMargin: 54 * deco.scl

            buttonType: DecorationOptions.DecorationButtonMaximizeRestore
            iconColor: deco.icon
            height: 30 * deco.scl
            width: 30 * deco.scl
            opacity: deco.objOpacity
            objectName: "maximizeButton"
            scl: deco.scl
        }

        CircleButton {
            anchors.right: titleBar.right
            anchors.top: titleBar.top
            anchors.topMargin: 5 * deco.scl
            anchors.rightMargin: 96 * deco.scl

            buttonType: DecorationOptions.DecorationButtonMinimize
            iconColor: deco.icon
            height: 30 * deco.scl
            width: 30 * deco.scl
            opacity: deco.objOpacity
            scl: deco.scl
        }
    }

    Component.onCompleted: {
        //borders.setBorders(10 * deco.scl)
        //borders.setTitle(46 * deco.scl)
        ////
        //maximizedBorders.setBorders(0)
        //maximizedBorders.setTitle(46 * deco.scl)

        decoration.installTitleItem(titleBar)
        setup()
    }

    function setup () {
        deco.scl = decoration.readConfig("scaling", 7)
        deco.scl = deco.scl != 0 ? deco.scl : 7
        deco.scl /= 10
        //
        deco.shimmer = decoration.readConfig("shimmer", 25)
        deco.shimmer /= 100

        // console.log("scl:", deco.scl, "shimmer:", deco.shimmer)

        borders.setBorders(Math.round(10 * deco.scl))
        borders.setTitle(Math.round(46 * deco.scl))
        //
        maximizedBorders.setBorders(0)
        maximizedBorders.setTitle(Math.round(46 * deco.scl))
        //
        extendedBorders.setBorders(Math.round(4 * deco.scl))
        extendedBorders.setTitle(Math.round(46 * deco.scl))
        
        padding.setBorders(0)
    }

    Connections {
        target: decoration
        function onConfigChanged () {setup()}
    }
}