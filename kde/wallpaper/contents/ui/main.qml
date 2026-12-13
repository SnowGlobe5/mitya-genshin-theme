import QtQuick
import QtQuick.Shapes
import org.kde.plasma.plasmoid

WallpaperItem {
    id: wli

    // screen should be covered; get the biggest in width vs height ratio
    readonly property real scl: Math.max(width / 2560, height / 1440)

    readonly property int maxFps: wli.configuration.MaxFps
    readonly property bool adaptiveFps: wli.configuration.AdaptiveFps

    readonly property string cavaCommand: "exec cava -p /dev/stdin <<-EOF\n[general]\nframerate=" + maxFps + "\nbars=16\nautosens=1\nsleep_timer=5\n[output]\nmethod=raw\nraw_target=/dev/stdout\ndata_format=ascii\nascii_max_range=1000\nchannels=mono\nmono_option=average\n[smoothing]\nnoise_reduction=55\nEOF\n"
    property var cava: null

    property var raw: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
    property real lastData: Date.now()
    
    readonly property var curve_points: [-20,444.6,12,417.3,28,402.8,124,312.3,156,283.8,172,270.5,188,257.9,204,246.2,220,235.5,236,226,252,217.6,268,210.6,284,204.8,300,200.4,316,197.3,332,195.7,348,195.5,364,196.8,380,199.7,396,204.1,412,210.2,428,217.9,444,227.3,460,238.4,476,251.3,492,265.8,508,281.8,524,299.1,540,317.7,556,337.4,572,358.1,604,402,652,472.2,700,544.7,780,667.3,796,690.9,812,713.3,828,734.3,844,753.3,860,769.9,876,783.9,892,794.7,908,802.3,924,806.7,940,808.1,956,806.7,972,802.7,988,796.3,1004,787.5,1020,776.6,1036,763.7,1052,749,1068,732.6,1084,714.8,1100,695.7,1116,675.5,1132,654.2,1164,609.6,1244,492.3,1276,444.6,1308,394.8,1324,368.6,1340,341.3,1356,312.6,1372,282.5,1388,250.6,1404,217.2,1420,185,1436,157.5,1452,134.9,1468,114.9,1484,97.3,1500,82.1,1516,69.4,1532,59.1,1548,51.2,1564,45.8,1580,42.9,1596,42.5,1612,44.7,1628,49.6,1644,57.3,1660,67.8,1676,81.2,1692,97.3,1708,115.8,1724,136.4,1740,158.8,1756,182.5,1772,207.3,1804,259,1820,286.1,1852,343.1,1868,370.6,1900,422.1,1916,451.5,1932,482.3,1948,509.7,1980,548.7,1996,569.1,2012,587.7,2028,604.4,2044,619.6,2060,633.5,2076,646.3,2092,657.4,2108,666.7,2124,674,2140,679.4,2156,683.2,2172,685.6,2188,686.8,2204,687.1,2220,686.6,2236,685.4,2252,683.3,2268,679.7,2284,674.3,2300,667,2316,658.1,2332,648.1,2348,637.3,2364,625.9,2396,601.9,2460,551.7,2492,527.3,2508,515.6,2540,493.9,2556,484,2572,475]
    //
    readonly property var mid: {
        var arr = []
        let x
        for (let i=0; i < wli.curve_points.length; i+=2) {
            x = wli.curve_points[i]
            arr.push(346.7 + 0.07242 * x)
        }
        return arr
    }
    //
    readonly property var dev: {
        var arr = []
        let y
        for (let i=0; i < wli.curve_points.length; i+=2) {
            y = wli.curve_points[i+1]
            arr.push(y - mid[i/2])
        }
        return arr
    }

    function initCava() {
        if (wli.cava != null) {
            wli.cava.destroy()
            wli.cava = null
        }
        //
        for (let src of ["CavaPrimary.qml", "CavaFallback.qml"]) {
            let c = Qt.createComponent(src)
            if (c.status === Component.Ready) {
                wli.cava = c.createObject(wli, { command: wli.cavaCommand })
                break
            }
            console.warn(c.errorString())
        }
    }

    onCavaCommandChanged: {
        initCava()
    }

    onAdaptiveFpsChanged: frameAnimation.resetAdaptive()
    onMaxFpsChanged: frameAnimation.resetAdaptive()
    
    Rectangle {
        anchors.fill: parent
        color: "#1E1A36"
    }

    Item {
        width: 2560
        height: 1440
        anchors.centerIn: parent
        scale: wli.scl

        Image {
            anchors.centerIn: parent
            source: "../images/background.jpg"
        }

        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeColor: '#aaa2e5'
                strokeWidth: 10
                fillColor: "transparent"
                joinStyle: ShapePath.RoundJoin
                capStyle: ShapePath.RoundCap
                PathPolyline {
                    path: {
                        let point_array = []
                        let deform, x, y
                        let breathe = 0.24 * Math.sin(2.4*frameAnimation.animationValues.time)
                        for (let i=0; i < wli.curve_points.length; i+=2) {
                            x = wli.curve_points[i]
                            //
                            deform = (wli.configuration.Wave / 100) * frameAnimation.animationValues.low * (breathe + 0.16 * Math.sin(2*Math.PI*x / 1300 - 1.7*frameAnimation.animationValues.time))                            
                            //
                            // only the ys bounce on their most far from mid point
                            point_array.push(Qt.point(x, wli.mid[i/2] + wli.dev[i/2] * (1 + deform)))
                        }
                        return (point_array)
                    }
                }
            }
        }

        ListModel {
            id: planetModel
            ListElement{ p_x: 0;    p_y: 453; p_r: 25.2; p_color: "#7071E5"; p_band: 12; p_seed: 0.0 }
            ListElement{ p_x: 197;  p_y: 452; p_r: 36.8; p_color: "#6465E2"; p_band: 7;  p_seed: 1.7 }
            ListElement{ p_x: 379;  p_y: 452; p_r: 42.0; p_color: "#5F61DD"; p_band: 4;  p_seed: 3.4 }
            ListElement{ p_x: 642;  p_y: 454; p_r: 67.2; p_color: "#595CD3"; p_band: 1;  p_seed: 5.1 }
            ListElement{ p_x: 1927; p_y: 452; p_r: 69.3; p_color: "#4743C2"; p_band: 0;  p_seed: 6.8 }
            ListElement{ p_x: 2186; p_y: 452; p_r: 43.1; p_color: "#5D5FDB"; p_band: 3;  p_seed: 8.5 }
            ListElement{ p_x: 2369; p_y: 453; p_r: 35.7; p_color: "#6666E5"; p_band: 8;  p_seed: 10.2 }
            ListElement{ p_x: 2568; p_y: 452; p_r: 24.2; p_color: "#7478E5"; p_band: 11; p_seed: 11.9 }
        }

        Repeater {
            model: planetModel
            Item {
                id: delegate
                required property color p_color
                required property real p_x
                required property real p_y
                required property real p_r
                required property int p_band
                required property real p_seed

                x: delegate.p_x
                y: delegate.p_y
                scale: 1 + 0.32 * (wli.configuration.Pulse / 100) * Math.pow(frameAnimation.animationValues.bands[delegate.p_band], 0.8)
                
                Image {
                    source: "../images/halo.svg"
                    sourceSize.width: 512
                    sourceSize.height: 512
                    width: delegate.p_r * 4.6
                    height: delegate.p_r * 4.6
                    opacity: (wli.configuration.Halo / 100)
                    anchors.centerIn: parent
                }

                Rectangle {
                    color: delegate.p_color
                    radius: delegate.p_r
                    width: delegate.p_r * 2
                    height: delegate.p_r * 2

                    anchors.centerIn: parent
                }

                Image {
                    source: "../images/stars.svg"
                    sourceSize.width: 256
                    sourceSize.height: 256
                    width: delegate.p_r * 2
                    height: delegate.p_r * 2
                    anchors.centerIn: parent
                }

                Shape {
                    width: delegate.p_r * 2
                    height: delegate.p_r * 2
                    anchors.centerIn: parent
                    ShapePath {
                        strokeColor: "#ECE8F8"
                        strokeWidth: delegate.p_r * 0.16
                        fillColor: "transparent"
                        joinStyle: ShapePath.RoundJoin
                        PathPolyline {
                            path: {
                                let point_array = []
                                let center_x = delegate.p_r
                                let center_y = delegate.p_r
                                let point_x, point_y, angle, def
                                let ints = 0.018 + 0.03 * frameAnimation.animationValues.bands[delegate.p_band]
                                for (let angle_step = 0; angle_step < (wli.configuration.BorderSegments + 1); angle_step++) {
                                    angle = (2 * Math.PI / (wli.configuration.BorderSegments)) * angle_step
                                    def = 1 + ints * (0.6 * Math.sin(5*angle + 0.9*frameAnimation.animationValues.time + delegate.p_seed)
                                            + 0.4 * Math.sin(8*angle - 1.3*frameAnimation.animationValues.time + 2*delegate.p_seed))
                                    point_x = center_x + delegate.p_r * def * Math.cos(angle)
                                    point_y = center_y + delegate.p_r * def * Math.sin(angle)
                                    point_array.push(Qt.point(point_x, point_y))
                                }
                                return (point_array)
                            }
                        }
                    }
                }

            }
        }

        Image {
            anchors.centerIn: parent
            source: "../images/foreground.png"
        }

        WindowWatcher {
            id: windowWatcher
            screenGeometry: wli.parent?.screenGeometry ?? null
            visibleThreshold: (wli.configuration.VisibleThreshold / 100)
        }    

        FrameAnimation {
            id: frameAnimation
            property real clock: 0
            property var animationValues: { 
                "time": 0, 
                "bands": [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0], 
                "low": 0
            }
            property int adaptiveIndex: 0
            property real adaptiveLastClock: Date.now()
            property real maxBandVar: 1
            property real activityEma: 2.25
            readonly property var fpsValues: [60, 30, 20, 15].filter(fps => fps <= wli.maxFps);

            function resetAdaptive () {
                adaptiveIndex = 0
                activityEma = 2.25
            }

            running: wli.configuration.AnimationEnabled && wli.visible && (!wli.configuration.PauseWhenCovered || !windowWatcher.covered) && !(wli.raw.every((currentValue) => currentValue < 0.001) && animationValues.bands.every((currentValue) => currentValue < 0.001))
            onTriggered: {
                clock += frameTime
                if (clock - animationValues.time >= (0.9 / fpsValues[adaptiveIndex])) {
                    const animationValuesTmp = Object.assign({}, animationValues)
                    animationValuesTmp.time = clock   
                    
                    if ((Date.now() - wli.lastData) > 300) {
                        wli.raw = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
                    }

                    let down_mov = 1 - Math.pow((1 - 0.19), (1 / fpsValues[adaptiveIndex]) * 30)
                    let up_mov = 1 - Math.pow((1 - 0.8), (1 / fpsValues[adaptiveIndex]) * 30)
                    
                    maxBandVar = 0
                    for (let i = 0; i < 16; i++) {
                        let target = wli.raw.length > i ? wli.raw[i] : 0
                        let band_var = (target - animationValuesTmp.bands[i]) * (target > animationValuesTmp.bands[i] ? up_mov : down_mov)
                        animationValuesTmp.bands[i] += band_var
                        maxBandVar = wli.configuration.AdaptiveFps ? Math.max(maxBandVar, Math.abs(band_var) / (1 / fpsValues[adaptiveIndex])) : 0
                    }
                    activityEma += (maxBandVar - activityEma) * (1 - Math.pow(Math.E, - (1 / fpsValues[adaptiveIndex]) / 0.5))

                    // console.warn("Ema: " + activityEma + " bandVar: " + maxBandVar + " fps: " + fpsValues[adaptiveIndex])
                    animationValuesTmp.low = (animationValuesTmp.bands[0] + animationValuesTmp.bands[1] + animationValuesTmp.bands[2] + animationValuesTmp.bands[3]) / 4
                    // only one notification here
                    animationValues = animationValuesTmp
                    if (wli.configuration.AdaptiveFps) {
                        if (activityEma > 2.5 || maxBandVar > 10) {
                            adaptiveIndex = 0
                            adaptiveLastClock = Date.now()
                        } else if (adaptiveIndex < (fpsValues.length - 1) && activityEma < 2 && (Date.now() - adaptiveLastClock) > 1000) {
                            adaptiveIndex++
                            adaptiveLastClock = Date.now()
                        } else if (activityEma >= 2 ) {
                            adaptiveLastClock = Date.now()
                        }
                    }
                }
            }
        }
    }

    Component.onCompleted: {
        initCava()
    }

    Connections {
        target: wli.cava
        function onStdoutChanged() {
            let parts = wli.cava.stdout.split(";")
            let values = []
            for (let i = 0; i < parts.length; i++) {
                if (parts[i].length) values.push(Math.min(1, parseInt(parts[i]) / 1000))
            }
            wli.raw = values
            wli.lastData = Date.now()
        }
    }
}