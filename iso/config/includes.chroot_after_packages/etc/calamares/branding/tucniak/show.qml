/* === This file is part of Calamares - <http://github.com/calamares> ===
 *
 *   Copyright 2015, Teo Mrnjavac <teo@kde.org>
 *   Copyright 2018-2019, Jonathan Carter <jcc@debian.org>
 *
 *   Calamares is free software: you can redistribute it and/or modify
 *   it under the terms of the GNU General Public License as published by
 *   the Free Software Foundation, or (at your option) any later version.
 *
 *   Calamares is distributed in the hope that it will be useful,
 *   but WITHOUT ANY WARRANTY; without even the implied warranty of
 *   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
 *   GNU General Public License for more details.
 *
 *   You should have received a copy of the GNU General Public License
 *   along with Calamares. If not, see <http://www.gnu.org/licenses/>.
 */

import QtQuick 2.0;
import calamares.slideshow 1.0;

Presentation
{
    id: presentation
    Rectangle { anchors.fill: parent; color: "#071A2B"; z: -1 }

    Timer {
        interval: 20000
        repeat: true
        onTriggered: presentation.goToNextSlide()
    }

    Slide {
        Rectangle { anchors.fill: parent; color: "#071A2B" }
        Image {
            id: background1
            source: "logo.png"
            width: 467; height: 280
            fillMode: Image.PreserveAspectFit
            anchors.centerIn: parent
        }
        Text {
            anchors.horizontalCenter: background1.horizontalCenter
            anchors.top: background1.bottom
            text: qsTr("Vitaj v tucniaK. 1.6.1.<br/>Zvyšok inštalácie je automatický a potrvá pár minút.<br/>Ak si zvolil LUKS heslo s číslami alebo symbolmi na slovenskej klávesnici, v GRUBe s US rozložením sa nemusí dať napísať. Odporúčané je heslo z písmen bez diakritiky.<br/>Po inštalácii si v Nastaveniach (Súkromie a bezpečnosť) vytvor LUKS recovery kľúč a zálohu hlavičky a skopíruj ich mimo disk. Bez nich znamená zabudnuté heslo stratu dát.")
            wrapMode: Text.WordWrap
            width: 600
            horizontalAlignment: Text.Center
            color: "#EEF5F7"
        }
    }

}
