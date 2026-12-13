// Adapted from Smart Video Wallpaper Reborn by Luis Bocanegra (https://github.com/luisbocanegra/plasma-smart-video-wallpaper-reborn), GPL-2.0-or-later
// Modified by SnowGlobe5 - 2026: check if not maximized windows cover the animation area, check if peek at desktop is true
import QtQuick
import org.kde.taskmanager as TaskManager
import org.kde.kwindowsystem

Item {
    id: root
    property var screenGeometry
    property bool covered: false

    property real visibleThreshold: 0.1
    property real animationArea: 2/3 // only the upper part is animated

    onScreenGeometryChanged: updateTimer.start()

    Timer {
        id: updateTimer
        interval: 100
        onTriggered: root.update()
    }

    function isAnimationAreaCovered (windows) {
        // striped sweep line
        let yLimit = screenGeometry.y + screenGeometry.height * animationArea
        let xLimit = screenGeometry.x + screenGeometry.width
        // 
        let totalArea = (screenGeometry.height * animationArea) * screenGeometry.width
        let coveredArea = 0
        //
        let clippedWindows = []
        let xs = []

        // remove ones not in the area
        for (let i = 0; i < windows.length; i++) {
            if (windows[i].y > yLimit || windows[i].x > xLimit || 
            (windows[i].y + windows[i].height) < screenGeometry.y || (windows[i].x + windows[i].width) < screenGeometry.x) {
                continue
            }
            let x = Math.max(screenGeometry.x, windows[i].x)
            let y = Math.max(screenGeometry.y, windows[i].y)
            let width = Math.min(windows[i].x + windows[i].width, xLimit) - x
            let height = Math.min(windows[i].y + windows[i].height, yLimit) - y
            //
            xs.push(x)
            xs.push(x + width)
            clippedWindows.push(Qt.rect(x, y, width, height))
        }

        xs.sort((a, b) => a - b)
        clippedWindows.sort((a, b) => a.x - b.x)

        for (let i = 0; i < xs.length - 1; i++) { 
            if (xs[i] == xs[i+1]) continue

            let segmentWindows = []
            for(let j = 0; j < clippedWindows.length && clippedWindows[j].x <= xs[i]; j++) {
                if ((clippedWindows[j].x + clippedWindows[j].width) >= xs[i+1]) segmentWindows.push(clippedWindows[j])
            }
            //
            if (segmentWindows.length == 0) continue
            segmentWindows.sort((a, b) => a.y - b.y)

            let len = 0, current = Qt.rect(segmentWindows[0].x, segmentWindows[0].y, segmentWindows[0].width, segmentWindows[0].height)
            for(let j = 1; j < segmentWindows.length; j++) {
                if (segmentWindows[j].y <= current.y + current.height) {
                    current.height = Math.max((segmentWindows[j].y + segmentWindows[j].height), (current.y + current.height)) - current.y
                } else {
                    len += current.height
                    current = Qt.rect(segmentWindows[j].x, segmentWindows[j].y, segmentWindows[j].width, segmentWindows[j].height)
                }
            }
            len += current.height
            coveredArea += (xs[i+1] - xs[i]) * len
        }

        return (totalArea - coveredArea) <= totalArea * visibleThreshold
    }

    function update() {
        if (KWindowSystem.showingDesktop || !screenGeometry) {
            root.covered = false
            return
        }

        let windows = []
        
        for (let i = 0; i < tasksModel.count; i++) {
            const task = tasksModel.index(i, 0)
            if (!tasksModel.data(task, TaskManager.AbstractTasksModel.IsWindow))
                continue
            if (tasksModel.data(task, TaskManager.AbstractTasksModel.IsMaximized)
                    || tasksModel.data(task, TaskManager.AbstractTasksModel.IsFullScreen)) {
                root.covered = true
                return
            }
            windows.push(tasksModel.data(task, TaskManager.AbstractTasksModel.Geometry))
        }

        // check not maximized windows
        root.covered = isAnimationAreaCovered(windows)
    }

    TaskManager.VirtualDesktopInfo {
        id: virtualDesktopInfo
    }

    TaskManager.ActivityInfo {
        id: activityInfo
    }

    Connections {
        target: KWindowSystem
        function onShowingDesktopChanged() {
            updateTimer.start()
        }
    }

    TaskManager.TasksModel {
        id: tasksModel
        groupMode: TaskManager.TasksModel.GroupDisabled
        activity: activityInfo.currentActivity
        screenGeometry: root.screenGeometry
        filterByScreen: true
        filterByActivity: true
        filterMinimized: true
        onDataChanged: updateTimer.start()
        onCountChanged: updateTimer.start()
        Component.onCompleted: {
            // Plasma 6.7+ has per-output virtual desktops
            if (tasksModel.hasOwnProperty("filterByCurrentVirtualDesktop")) {
                tasksModel.filterByCurrentVirtualDesktop = true
            } else {
                tasksModel.virtualDesktop = Qt.binding(() => virtualDesktopInfo.currentDesktop)
                tasksModel.filterByVirtualDesktop = true
            }
            updateTimer.start()
        }
    }
}
