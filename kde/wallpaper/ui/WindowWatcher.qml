// Adapted from Smart Video Wallpaper Reborn by Luis Bocanegra (https://github.com/luisbocanegra/plasma-smart-video-wallpaper-reborn), GPL-2.0-or-later
import QtQuick
import org.kde.taskmanager as TaskManager

Item {
    id: root
    property var screenGeometry
    property bool covered: false

    function update() {
        let found = false
        for (let i = 0; i < tasksModel.count; i++) {
            const task = tasksModel.index(i, 0)
            if (!tasksModel.data(task, TaskManager.AbstractTasksModel.IsWindow))
                continue
            if (tasksModel.data(task, TaskManager.AbstractTasksModel.IsMaximized)
                    || tasksModel.data(task, TaskManager.AbstractTasksModel.IsFullScreen)) {
                found = true
                break
            }
        }
        root.covered = found
    }

    TaskManager.VirtualDesktopInfo {
        id: virtualDesktopInfo
    }

    TaskManager.ActivityInfo {
        id: activityInfo
    }

    TaskManager.TasksModel {
        id: tasksModel
        groupMode: TaskManager.TasksModel.GroupDisabled
        activity: activityInfo.currentActivity
        screenGeometry: root.screenGeometry
        filterByScreen: true
        filterByActivity: true
        filterMinimized: true
        onDataChanged: Qt.callLater(root.update)
        onCountChanged: Qt.callLater(root.update)
        Component.onCompleted: {
            // Plasma 6.7+ has per-output virtual desktops
            if (tasksModel.hasOwnProperty("filterByCurrentVirtualDesktop")) {
                tasksModel.filterByCurrentVirtualDesktop = true
            } else {
                tasksModel.virtualDesktop = Qt.binding(() => virtualDesktopInfo.currentDesktop)
                tasksModel.filterByVirtualDesktop = true
            }
            Qt.callLater(root.update)
        }
    }
}
