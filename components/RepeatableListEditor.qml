import QtQuick
import qs.Common
import qs.DCommon.Widgets
import "../AssistantConfig.js" as AssistantConfig

// [Repeatable Token & URL List Field]
Column {
    id: root

    property string label: ""
    property string description: ""
    property string placeholder: ""
    property var values: []
    property string presetLabel: ""
    property var presetValues: []
    property bool fieldEnabled: true

    signal valuesUpdated(var nextValues)

    spacing: Theme.spacingXS
    opacity: fieldEnabled ? 1.0 : 0.48

    function appendItems(rawList) {
        const current = AssistantConfig.listItems(root.values);
        let changed = false;
        for (let i = 0; i < rawList.length; i++) {
            const clean = String(rawList[i] || "").trim();
            if (clean.length > 0 && current.indexOf(clean) < 0) {
                current.push(clean);
                changed = true;
            }
        }
        if (changed)
            root.valuesUpdated(current);
    }

    function commitPending() {
        const raw = inputField.text.trim();
        if (!raw)
            return;
        const tokens = raw.split(/[\s,]+/).map(s => s.trim()).filter(s => s.length > 0);
        inputField.text = "";
        appendItems(tokens);
    }

    StyledText {
        visible: root.label.length > 0
        width: parent.width
        text: root.label
        color: Theme.surfaceText
        font.pixelSize: Theme.fontSizeSmall
        font.weight: Font.Medium
    }

    StyledText {
        visible: root.description.length > 0
        width: parent.width
        text: root.description
        color: Theme.surfaceVariantText
        font.pixelSize: Theme.fontSizeSmall - 1
        wrapMode: Text.WordWrap
    }

    Row {
        width: parent.width
        spacing: Theme.spacingXS

        DTextField {
            id: inputField
            width: parent.width - addBtn.width - Theme.spacingXS
            enabled: root.fieldEnabled
            placeholderText: root.placeholder
            anchors.verticalCenter: parent.verticalCenter
            onAccepted: root.commitPending()
        }

        DActionButton {
            id: addBtn
            buttonSize: Theme.buttonHeightXS + Theme.spacingXS
            iconSize: Theme.iconSizeSmall
            iconName: "add"
            iconColor: inputField.text.trim().length > 0 ? Theme.onPrimary : Theme.surfaceVariantText
            backgroundColor: inputField.text.trim().length > 0 ? Theme.primary : Theme.ccIconBoxInactiveBg
            enabled: root.fieldEnabled && inputField.text.trim().length > 0
            anchors.verticalCenter: parent.verticalCenter
            onClicked: root.commitPending()
        }
    }

    StyledButton {
        visible: root.presetLabel.length > 0 && AssistantConfig.listItems(root.presetValues).length > 0
        height: Theme.buttonHeightXXS - Theme.spacingXS
        width: presetText.implicitWidth + Theme.spacingL
        radius: Theme.cornerRadiusFull
        color: Theme.secondaryContainer
        enabled: root.fieldEnabled
        onClicked: root.appendItems(root.presetValues)

        StyledText {
            id: presetText
            anchors.centerIn: parent
            text: root.presetLabel
            color: Theme.onSecondaryContainer
            font.pixelSize: Theme.fontSizeSmall - 1
            font.weight: Font.Medium
        }
    }

    Column {
        width: parent.width
        spacing: Theme.spacingXS

        Repeater {
            model: AssistantConfig.listItems(root.values)

            delegate: Rectangle {
                id: entry
                required property string modelData

                width: parent ? parent.width : root.width
                height: Theme.buttonHeightXS
                radius: Theme.cornerRadiusM
                color: Theme.secondaryContainer

                Row {
                    id: entryRow
                    anchors.fill: parent
                    anchors.leftMargin: Theme.spacingM
                    anchors.rightMargin: Theme.spacingXS
                    spacing: Theme.spacingXS

                    StyledText {
                        text: entry.modelData
                        width: Math.max(0, entryRow.width - removeBtn.width - entryRow.spacing)
                        elide: Text.ElideMiddle
                        color: Theme.onSecondaryContainer
                        font.pixelSize: Theme.fontSizeSmall
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    DActionButton {
                        id: removeBtn
                        buttonSize: Theme.buttonHeightXXS
                        iconSize: Theme.iconSizeSmall
                        iconName: "close"
                        iconColor: Theme.onSecondaryContainer
                        backgroundColor: "transparent"
                        enabled: root.fieldEnabled
                        anchors.verticalCenter: parent.verticalCenter
                        onClicked: {
                            const next = AssistantConfig.listItems(root.values).filter(item => item !== entry.modelData);
                            root.valuesUpdated(next);
                        }
                    }
                }
            }
        }
    }
}
