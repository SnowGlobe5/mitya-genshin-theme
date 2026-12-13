// Adapted from Plasma Audio Visualizer by Luis Bocanegra (https://github.com/luisbocanegra/plasma-audio-visualizer), GPL-3.0
import QtQuick
import QtWebSockets
import org.kde.plasma.plasma5support as P5Support

Item {
    id: root
    property string command: ""
    property string stdout: ""
    property string pid: ""
    property bool started: false
    readonly property string tool: Qt.resolvedUrl("../tools/commandMonitor").toString().substring(7)

    WebSocketServer {
        id: server
        listen: true
        onUrlChanged: root.start()
        onClientConnected: function (webSocket) {
            webSocket.onTextMessageReceived.connect(function (message) {
                if (message.startsWith("PID:")) {
                    root.pid = message.split(" ")[1]
                    return
                }
                if (message.startsWith("ERROR:")) {
                    console.warn(message)
                    return
                }
                root.stdout = message.trim()
            })
        }
    }

    P5Support.DataSource {
        id: runner
        engine: "executable"
        connectedSources: []
        onNewData: function (source, data) {
            disconnectSource(source)
        }
    }

    function start() {
        if (root.started || server.url.toString() === "" || root.command === "") return
        root.started = true
        runner.connectSource("python3 '" + root.tool + "' " + server.url + " \"" + root.command + "\"")
    }

    onCommandChanged: start()
    Component.onDestruction: {
        if (root.pid !== "") runner.connectSource("kill -TERM " + root.pid)
    }
}