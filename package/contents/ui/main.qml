// SPDX-FileCopyrightText: 2026 ARVV-source
// SPDX-License-Identifier: GPL-3.0-or-later
// Cover art, song and controls for what is playing (MPRIS).
// Hidden when nothing plays. No polling: the player signals each change.
import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PC
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid
import org.kde.plasma.private.mpris as Mpris

PlasmoidItem {
    id: root

    readonly property var player: mpris.currentPlayer
    readonly property bool hasTrack: player !== null && player.track !== "" && player.playbackStatus > Mpris.PlaybackStatus.Stopped
    readonly property bool playing: hasTrack && player.playbackStatus === Mpris.PlaybackStatus.Playing

    Plasmoid.backgroundHints: hasTrack ? PlasmaCore.Types.StandardBackground : PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation

    Mpris.Mpris2Model { id: mpris }

    fullRepresentation: Item {
        Layout.minimumWidth: Kirigami.Units.gridUnit * 14
        Layout.minimumHeight: Kirigami.Units.gridUnit * 4
        Layout.preferredWidth: Kirigami.Units.gridUnit * 20
        Layout.preferredHeight: Kirigami.Units.gridUnit * 5

        RowLayout {
            anchors.fill: parent
            visible: root.hasTrack
            spacing: Kirigami.Units.largeSpacing * 1.5

            Item {
                Layout.fillHeight: true
                Layout.preferredWidth: height

                Rectangle {
                    id: placeholder
                    anchors.fill: parent
                    radius: Kirigami.Units.cornerRadius * 1.5
                    color: Qt.alpha(Kirigami.Theme.textColor, 0.08)
                }
                Kirigami.Icon {
                    anchors.centerIn: parent
                    width: Math.round(parent.width * 0.5)
                    height: width
                    source: "emblem-music-symbolic"
                    opacity: 0.6
                    visible: cover.status !== Image.Ready
                }
                Image {
                    id: cover
                    anchors.fill: parent
                    source: root.hasTrack ? root.player.artUrl : ""
                    sourceSize: Qt.size(256, 256)
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    visible: status === Image.Ready
                    layer.enabled: visible
                    layer.effect: MultiEffect { // rounded corners
                        maskEnabled: true
                        maskSource: coverMask
                        maskThresholdMin: 0.5
                        maskSpreadAtMin: 1
                    }
                }
                Rectangle {
                    id: coverMask
                    anchors.fill: parent
                    radius: placeholder.radius
                    visible: false
                    layer.enabled: true
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0
                PC.Label {
                    Layout.fillWidth: true
                    text: root.hasTrack ? root.player.track : ""
                    textFormat: Text.PlainText
                    font.weight: Font.DemiBold
                    elide: Text.ElideRight
                }
                PC.Label {
                    Layout.fillWidth: true
                    text: root.hasTrack ? root.player.artist : ""
                    textFormat: Text.PlainText
                    opacity: 0.7
                    elide: Text.ElideRight
                    visible: text !== ""
                }
            }

            RowLayout {
                spacing: 0
                PC.ToolButton {
                    icon.name: "media-skip-backward-symbolic"
                    Accessible.name: i18n("Previous")
                    enabled: root.hasTrack && root.player.canGoPrevious
                    onClicked: root.player.Previous()
                }
                PC.ToolButton {
                    icon.name: root.playing ? "media-playback-pause-symbolic" : "media-playback-start-symbolic"
                    Accessible.name: root.playing ? i18n("Pause") : i18n("Play")
                    enabled: root.hasTrack && (root.playing ? root.player.canPause : root.player.canPlay)
                    onClicked: root.player.PlayPause()
                }
                PC.ToolButton {
                    icon.name: "media-skip-forward-symbolic"
                    Accessible.name: i18n("Next")
                    enabled: root.hasTrack && root.player.canGoNext
                    onClicked: root.player.Next()
                }
            }
        }
    }
}
