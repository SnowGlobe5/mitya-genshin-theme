import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

Kirigami.FormLayout {
    id: page

    property alias cfg_AnimationEnabled: animationEnabled.checked
    property alias cfg_PauseWhenCovered: pauseWhenCovered.checked
    property alias cfg_MaxFps: maxFps.currentValue
    property alias cfg_AdaptiveFps: adaptiveFps.checked
    property alias cfg_VisibleThreshold: visibleThreshold.value
    //
    property alias cfg_Pulse: pulse.value
    property alias cfg_Wave: wave.value
    property alias cfg_Halo: halo.value
    property alias cfg_BorderSegments: borderSegments.value
    

    QQC2.CheckBox {
        id: animationEnabled
        Kirigami.FormData.label: "Animated wallpaper enabled:"
    }

    QQC2.CheckBox {
        id: pauseWhenCovered
        Kirigami.FormData.label: "Pause animation if wallpaper is covered:"
    }

    QQC2.SpinBox {
        id: visibleThreshold
        Kirigami.FormData.label: "Threshold visible of animated part (upper 2/3) to pause the animation (0-100%)"
        from: 0
        to: 100
        stepSize: 1
        editable: true
    }

    QQC2.ComboBox {
        id: maxFps
        Kirigami.FormData.label: "Max wallpaper FPS:"
        model: [15, 20, 30, 60]
    }

    QQC2.CheckBox {
        id: adaptiveFps
        Kirigami.FormData.label: "Adaptive FPS enabled:"
    }

    QQC2.SpinBox {
        id: pulse
        Kirigami.FormData.label: "Planet pulse (0-200):"
        from: 0
        to: 200
        stepSize: 10
        editable: true
    }

    QQC2.SpinBox {
        id: borderSegments
        Kirigami.FormData.label: "Segments on planets border (24-72):"
        from: 24
        to: 72
        stepSize: 1
        editable: true
    }

    QQC2.SpinBox {
        id: wave
        Kirigami.FormData.label: "Line motion (0-200):"
        from: 0
        to: 200
        stepSize: 10
        editable: true
    }

    QQC2.SpinBox {
        id: halo
        Kirigami.FormData.label: "Halo intensity (0-100%):"
        from: 0
        to: 100
        stepSize: 5
        editable: true
    }
}