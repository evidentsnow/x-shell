import QtQuick
import Quickshell.Hyprland
import "../../config"
import "../../services"
import "../../ui"

// What this monitor just did in the grid. A move within an activity shows
// the 5x5 map with an L path from the previous cell, and moves made while
// the map is still up keep extending that path; a change of activity
// sends an ink band across the screen with the new letter. Silent while the
// overview is up (it draws the same thing much bigger).
Item {
    id: root

    required property HyprlandMonitor monitor

    readonly property string wsName: onScreen.name
    property var cell: null
    // the cells passed through while the map has been up
    property var path: []
    property var occupancy: ({})
    property bool ready: false
    readonly property int cellSize: 32
    readonly property int gap: 9
    readonly property int reveal: 240
    readonly property int bandReveal: 260
    readonly property int actIndex: Math.max(0, KGrid.activities.findIndex(a => a.id === cell?.activity))

    MonitorWorkspace {
        id: onScreen

        monitor: root.monitor
    }

    function p2(n: int): string {
        return String(n).padStart(2, "0");
    }
    function name(id: string): string {
        return id === "main" ? "MAIN" : KGrid.labelFor(id).toUpperCase();
    }
    function glyph(id: string): string {
        return id === "main" ? "M" : id.charAt(0).toUpperCase();
    }
    function centre(x: int, y: int): point {
        return Qt.point((x - 1) * (cellSize + gap) + cellSize / 2, (y - 1) * (cellSize + gap) + cellSize / 2);
    }

    anchors.fill: parent

    onWsNameChanged: {
        const c = KGrid.parse(wsName);
        const before = cell;
        cell = c;
        if (!c || !ready || !Config.kgrid.osd || Overview.open)
            return;
        occupancy = KGrid.occupancy(c.activity);
        if (before && before.activity !== c.activity)
            sweep.run(before.activity);
        else
            hud.run(before);
    }

    function walk(before: var): void {
        const last = path[path.length - 1];
        if (!hud.shown || !before || !last || last.x !== before.x || last.y !== before.y) {
            legs.clear();
            path = before ? [before] : [];
        }
        if (path.length)
            legs.append({ ax: before.x, ay: before.y, bx: cell.x, by: cell.y });
        path = path.concat([cell]);
    }

    Timer {
        interval: 1000
        running: true
        onTriggered: root.ready = true
    }

    // ── cell map ──
    Wipe {
        id: hud

        function run(before: var): void {
            sweep.stop();
            root.walk(before);
            if (!shown || hiding)
                show(root.reveal);
            hold.restart();
        }

        dir: "down"
        progress: 0
        anchors.centerIn: parent
        width: 256
        height: 300

        // the linger counts from the moment it is fully in
        Timer {
            id: hold

            interval: Tokens.ms(root.reveal) + Config.kgrid.hideDelay
            onTriggered: hud.hide(200)
        }

        Rectangle {
            anchors.fill: parent
            color: Tokens.surface
            border.width: 1
            border.color: Tokens.line2

            Corners {}
        }

        Row {
            x: 14
            y: 12
            spacing: 10

            Tag {
                text: root.cell ? root.name(root.cell.activity) : ""
            }
            Lbl {
                anchors.verticalCenter: parent.verticalCenter
                text: "KGRID"
            }
        }
        Lbl {
            anchors.right: parent.right
            anchors.rightMargin: 14
            y: 16
            text: `${root.p2(root.actIndex + 1)} / ${root.p2(KGrid.activities.length || 10)}`
        }
        Rectangle {
            x: 14
            y: 41
            width: parent.width - 28
            height: 1
            color: Tokens.line2

            Rectangle {
                width: 28
                height: 1
                color: Tokens.accent
            }
        }

        Item {
            id: map

            x: (parent.width - width) / 2
            y: 54
            width: KGrid.columns * root.cellSize + (KGrid.columns - 1) * root.gap
            height: KGrid.rows * root.cellSize + (KGrid.rows - 1) * root.gap

            Repeater {
                model: KGrid.columns * KGrid.rows

                Rectangle {
                    required property int index
                    readonly property int gx: index % KGrid.columns + 1
                    readonly property int gy: Math.floor(index / KGrid.columns) + 1
                    readonly property bool here: root.cell && root.cell.x === gx && root.cell.y === gy
                    readonly property bool was: root.path.some(c => c.x === gx && c.y === gy)
                    readonly property bool occupied: (root.occupancy[gx + "," + gy] ?? 0) > 0

                    x: (gx - 1) * (root.cellSize + root.gap)
                    y: (gy - 1) * (root.cellSize + root.gap)
                    width: root.cellSize
                    height: root.cellSize
                    color: here ? Tokens.inv : "transparent"
                    border.width: here ? 0 : 1
                    border.color: was ? Tokens.line3 : Tokens.line2

                    Rectangle {
                        visible: parent.occupied
                        anchors.centerIn: parent
                        width: 4
                        height: 4
                        color: parent.here ? Tokens.invFg : Tokens.fg2
                    }
                    Rectangle {
                        visible: parent.here
                        width: 8
                        height: 8
                        color: Tokens.accent
                    }
                }
            }

            // one L per move, across first, then down; only the newest draws in
            Repeater {
                model: ListModel {
                    id: legs
                }

                Item {
                    id: leg

                    required property int ax
                    required property int ay
                    required property int bx
                    required property int by
                    readonly property point a: root.centre(ax, ay)
                    readonly property point b: root.centre(bx, by)

                    Component.onCompleted: {
                        across.play(140);
                        if (across.visible)
                            later.start();
                        else
                            down.play(140);
                    }

                    Timer {
                        id: later

                        interval: Tokens.ms(110)
                        onTriggered: down.play(140)
                    }
                    Grow {
                        id: across

                        visible: leg.a.x !== leg.b.x
                        progress: 0
                        from: leg.b.x >= leg.a.x ? "left" : "right"
                        x: Math.min(leg.a.x, leg.b.x)
                        y: leg.a.y - 1
                        width: Math.abs(leg.b.x - leg.a.x)
                        height: 2
                        color: Tokens.accent
                    }
                    Grow {
                        id: down

                        visible: leg.a.y !== leg.b.y
                        progress: 0
                        from: leg.b.y >= leg.a.y ? "top" : "bottom"
                        x: leg.b.x - 1
                        y: Math.min(leg.a.y, leg.b.y)
                        width: 2
                        height: Math.abs(leg.b.y - leg.a.y)
                        color: Tokens.accent
                    }
                }
            }
        }

        Row {
            x: 18
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 14

            Txt {
                text: "X-"
                font.family: Tokens.display
                font.weight: Tokens.bold
                font.pixelSize: 20
            }
            Roll {
                value: root.p2(root.cell?.x ?? 1)
                family: Tokens.display
                weight: Tokens.bold
                pixelSize: 20
            }
            Txt {
                text: " · Y-"
                font.family: Tokens.display
                font.weight: Tokens.bold
                font.pixelSize: 20
            }
            Roll {
                value: root.p2(root.cell?.y ?? 1)
                family: Tokens.display
                weight: Tokens.bold
                pixelSize: 20
            }
        }
        Lbl {
            anchors.right: parent.right
            anchors.rightMargin: 18
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 17
            text: `WS ${String(Math.max(0, onScreen.id)).padStart(3, "0")}`
        }
    }

    // ── activity band ──
    Wipe {
        id: sweep

        property string from: ""

        function run(before: string): void {
            hud.progress = 0;
            from = before;
            toName.play(root.name(root.cell.activity));
            drift.restart();
            show(root.bandReveal);
            out.restart();
        }
        function stop(): void {
            out.stop();
            progress = 0;
        }

        dir: "right"
        progress: 0
        barColor: Tokens.accent
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
        height: 260

        Timer {
            id: out

            interval: Tokens.ms(root.bandReveal) + Config.kgrid.hideDelay
            onTriggered: sweep.hide(220)
        }

        Rectangle {
            anchors.fill: parent
            color: Tokens.inv
            clip: true

            Txt {
                id: letter

                property real shift: 0
                x: 140 + shift
                anchors.verticalCenter: parent.verticalCenter
                text: root.cell ? root.glyph(root.cell.activity) : ""
                color: Tokens.invFg
                font.family: Tokens.display
                font.weight: Tokens.heavy
                font.pixelSize: 560
                renderType: Text.QtRendering

                NumberAnimation on shift {
                    id: drift

                    running: false
                    from: 60
                    to: 0
                    duration: Tokens.ms(700)
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Tokens.ease
                }
            }

            Rectangle { y: 12; width: parent.width; height: 1; color: Tokens.alpha(Tokens.invFg, 0.22) }
            Rectangle { y: parent.height - 13; width: parent.width; height: 1; color: Tokens.alpha(Tokens.invFg, 0.22) }

            Column {
                x: 760
                y: 58
                spacing: 12

                Lbl {
                    text: Tokens.bi("ACTIVITY", "切換活動")
                    color: Tokens.invMute
                }
                Row {
                    spacing: 24

                    Txt {
                        text: root.name(sweep.from)
                        color: Tokens.alpha(Tokens.invFg, 0.35)
                        font.family: Tokens.display
                        font.weight: Tokens.thin
                        font.pixelSize: 64
                    }
                    Txt {
                        y: 24
                        text: "→"
                        color: Tokens.invMute
                        font.family: Tokens.mono
                        font.pixelSize: 28
                    }
                    Decode {
                        id: toName

                        color: Tokens.invFg
                        font.family: Tokens.display
                        font.weight: Tokens.heavy
                        font.pixelSize: 64
                        duration: 260
                    }
                }
                Row {
                    topPadding: 14
                    spacing: 12

                    Repeater {
                        model: KGrid.activities

                        Column {
                            required property var modelData
                            required property int index
                            readonly property bool cur: index === root.actIndex

                            spacing: 6

                            Rectangle {
                                anchors.horizontalCenter: parent.horizontalCenter
                                width: 20
                                height: 20
                                color: parent.cur ? Tokens.accent : "transparent"
                                border.width: parent.cur ? 0 : 1
                                border.color: Tokens.alpha(Tokens.invFg, 0.35)
                            }
                            Lbl {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: root.glyph(parent.modelData.id)
                                color: parent.cur ? Tokens.invFg : Tokens.invMute
                            }
                        }
                    }
                }
            }

            Column {
                anchors.right: parent.right
                anchors.rightMargin: 140
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8

                Lbl {
                    anchors.right: parent.right
                    text: "INDEX"
                    color: Tokens.invMute
                }
                Txt {
                    anchors.right: parent.right
                    text: root.p2(root.actIndex + 1)
                    color: Tokens.invFg
                    font.family: Tokens.display
                    font.weight: Tokens.heavy
                    font.pixelSize: 120
                }
                Lbl {
                    anchors.right: parent.right
                    text: `/ ${root.p2(KGrid.activities.length || 10)} · ${root.cell ? root.cell.activity.toUpperCase() : ""}`
                    color: Tokens.invMute
                }
            }
        }
    }
}
