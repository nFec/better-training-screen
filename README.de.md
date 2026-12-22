# Better Training Screen

Ein Connect-IQ-Datenfeld für strukturierte Lauftrainings auf Garmin-Uhren. Ein Bildschirm mit den Zahlen, die im Intervall zählen, groß genug, dass man sie auch bei Schwellentempo lesen kann.

![Better Training Screen auf einer Forerunner 965](store/screenshots/de-fr965-standard.png)

English, mit Details zu Build und Code: [README.md](README.md)

## Warum es das gibt

Ich laufe strukturierte Einheiten aus TrainingPeaks auf einer Forerunner 965. Die eingebauten Trainingsseiten passten für mich nicht:

- unklar, ob ein Wert der Schnitt oder der aktuelle Wert ist
- nichts einstellbar
- der Zielbereich war schwer zu erkennen
- keine Sicht auf die vorige oder nächste Stufe

Dieses Feld zeigt im Intervall genau das, was ich brauche, und sonst nichts:

- die aktuelle Stufe: Name, Ziel, verbleibende Zeit oder Strecke, mein Schnitt in dieser Stufe
- den Live-Wert, grün oder rot, mit Pfeil für schneller oder langsamer
- je eine Zeile für die vorige Stufe (mit meinem Schnitt) und die nächste

Es ist für mein eigenes Training gebaut. Ein bewusst schlichter Bildschirm, keine allgemeine Trainings-App. Wenn es zu deinem Training passt, umso besser.

## Stand und Transparenz

- **Version 1.1.0, erste öffentliche Version.** Es ist meine erste Garmin-App. Ich nutze sie im eigenen Training auf einer Forerunner 965. Alle anderen Uhren sind nur im Connect-IQ-Simulator getestet.
- **Mit KI gebaut.** Ich habe das zusammen mit Claude (dem KI-Modell von Anthropic) in Claude Code geschrieben. Ich habe die Anforderungen gesetzt, auf der Uhr getestet und entschieden, was reinkommt; den Code hat die KI geschrieben. Ich bin kein erfahrener Monkey-C-Entwickler, lies den Code mit diesem Wissen.
- **Getestet mit TrainingPeaks-Plänen.** Ziele aus Garmin Connect, Runna, Final Surge und anderen sollten funktionieren, weil sie als dieselben FIT-Werte ankommen. Ausprobiert habe ich das nicht.

## Funktionen

- Pace-, Puls- und Leistungsziele, als Bereich oder Einzelwert
- Bereiche gelten exakt. Einzelwerte bekommen eine kleine Toleranz: ±2 s/km, ±2 Schläge, ±2 % Leistung.
- **Exakte Ziele erkennen:** TrainingPeaks exportiert eine Einzel-Pace wie 3:27 /km als ±5-%-Bereich, also etwa 3:17 bis 3:38. Das Feld erkennt dieses Muster und rechnet mit dem exakten Wert. Die Funktion lässt sich in den Einstellungen abschalten.
- Der Stufenschnitt bleibt in den ersten 10 Sekunden einer Stufe neutral.
- Leistung live als 1-, 3-, 5- oder 10-s-Schnitt (Standard 5 s)
- Metrisch oder imperial, 12- oder 24-Stunden-Uhr, je nach Einstellung der Uhr
- Farbschemata: Standard, Hoher Kontrast, Hell, Blau/Orange (für Rot-Grün-Schwäche)
- Drei Schriftgrößen
- Deutsch und Englisch

Was es nicht kann:

- keinen Trainingsnamen anzeigen, weil die Connect-IQ-Schnittstelle ihn nicht liefert
- keine Runden- oder Gesamtzeit
- keine Diagramme
- kein eigenes Layout fürs Radfahren

## Unterstützte Uhren

54 runde Garmin-Uhren mit skalierbaren Schriften, AMOLED und MIP, 240 bis 466 px, darunter:

- Forerunner 165, 170, 265, 570, 955, 965, 970 und 70
- fēnix 7, 8, 9 und E
- epix 2
- Enduro 3 und 4
- Venu 4 und vívoactive 6
- MARQ 2 und 3
- D2 Mach
- Descent Mk3
- Approach S70 und S72

Die vollständige Liste steht in [manifest.xml](manifest.xml).

## Installation

**Connect IQ Store:** Der Link folgt nach der Freigabe.

**Sideload:** Bau und Installation stehen in [README.md](README.md#install). Danach das Feld auf der Uhr im Laufprofil als Datenseite mit einem Feld hinzufügen.

## Einstellungen

In der Connect-IQ-App auf dem Handy:

| Einstellung | Standard |
| --- | --- |
| Farbschema | Standard |
| Schriftgröße | Groß |
| Leistungsschnitt | 5 s |
| FTP (nur für Ziele in % FTP) | nicht gesetzt |
| Exakte Pace-Ziele erkennen | an |

## Lizenz

Copyright (C) 2026 trailwerk. Lizenziert unter der [GPL-3.0](LICENSE).
