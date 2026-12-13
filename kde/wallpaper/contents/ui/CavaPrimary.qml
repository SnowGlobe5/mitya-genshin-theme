// Adapted from Plasma Audio Visualizer by Luis Bocanegra (https://github.com/luisbocanegra/plasma-audio-visualizer), GPL-3.0
import QtQuick
import com.github.luisbocanegra.audiovisualizer.process

Item {
    id: root
    property string command: ""
    readonly property string stdout: process.stdout

    Process {
        id: process
    }

    function start() {
        if (root.command !== "") process.command = ["sh", "-c", root.command]
    }

    onCommandChanged: start()
    Component.onCompleted: start()
    Component.onDestruction: process.stop()
}