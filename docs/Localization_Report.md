# ShopSphere Tableau – Lokalisierungsbericht

## 1. Ergebnis

Es wurde eine deutsche, lokalisierte Kopie der Tableau-Arbeitsmappe erstellt:

`Tableau/ShopSphere_Tableau_DE.twbx`

Die Paketstruktur, Hyper-Extrakte, Dashboard-Layouts, Farben, Formatierungen, Formeln und die interne Geschäftslogik wurden beibehalten.

## 2. Übersetzte Elemente

Professionell lokalisiert wurden unter anderem:

- Namen von 3 Dashboards;
- Namen von 21 Worksheets;
- Titel und Untertitel;
- Erläuterungstexte und analytische Schlussfolgerungen;
- KPI-Beschriftungen;
- Achsen-, Filter- und Legendentitel, soweit sie als sichtbare Captions gespeichert waren;
- Tooltip-Beschriftungen bei unveränderten Feld-Tokens;
- sichtbare Namen von Kennzahlen und Dimensionen;
- Entscheidungstext zum Checkout-A/B-Test;
- deutsches Zahlenformat in erläuternden Texten, unter anderem Dezimalkomma, Leerzeichen vor `%`, `Tsd.` und `Mio.`.

## 3. Bewusst auf Englisch belassene Begriffe

Einige internationale Fachbegriffe bleiben auf Englisch, da sie in der deutschen BI-Praxis üblich oder standardisierte Methodenbezeichnungen sind:

- **Dashboard**;
- **KPI**;
- **AOV**;
- **ROI / ROAS**;
- **SQL, Python, Tableau**;
- **MAE, RMSE, R²**;
- **Customer LTV**;
- Werte aus den Quelldaten wie **Organic, Paid Search, Influencer, Electronics, Beauty, Toys, North America** und **Southeast Asia**;
- technische Worksheet-Präfixe wie **SUPPORT** und **TEST**.

Die Werte der Kategorien und Segmente wurden nicht verändert, damit Filter und Datenverbindungen unverändert bleiben.

## 4. Nicht veränderte technische Elemente

Zur Sicherung der Funktionsfähigkeit wurden nicht geändert:

- SQL und berechnete Formeln;
- interne Feldnamen und IDs;
- Relationships und Joins;
- Datenverbindungen;
- Parameterlogik;
- Dashboard-, Filter- und Navigationsaktionen;
- Layout, Container, Schriftarten, Farben, Formen und Bilder;
- Kategorienwerte in den Datenquellen.

In der XML können lokale Windows-Pfade mit kyrillischen Ordnernamen vorkommen. Dies sind interne Connection-Metadaten und kein sichtbarer Dashboard-Text. Sie wurden zum Schutz der Verbindungen nicht geändert. Die gepackte Arbeitsmappe enthält die erforderlichen Hyper-Extrakte.

## 5. Automatische Qualitätsprüfung

Durchgeführt wurden folgende Prüfungen:

- XML lässt sich nach der Lokalisierung erfolgreich parsen;
- TWBX lässt sich ohne Archivfehler entpacken;
- Anzahl der berechneten Formeln vor und nach der Änderung: **76 / 76**;
- Formelinhalte sind identisch geblieben;
- Anzahl der Tableau-Feld-Tokens in Tooltips vor und nach der Änderung: **99 / 99**;
- alle 21 Worksheets sind vorhanden;
- alle 3 Dashboards sind vorhanden;
- kein sichtbarer kyrillischer Text in formatierten Dashboard- und Worksheet-Texten;
- Hyper-Extrakte sind im Paket erhalten.

## 6. Einschränkung der Prüfung

Da Tableau Desktop in der Bearbeitungsumgebung nicht verfügbar ist, kann das Laufzeitverhalten nicht durch tatsächliches Öffnen und Anklicken jedes Filters und jeder Aktion bestätigt werden.

Vor der Veröffentlichung ist daher ein kurzer manueller Smoke-Test in Tableau Desktop erforderlich:

1. `ShopSphere_Tableau_DE.twbx` öffnen.
2. Alle 3 Dashboards kontrollieren.
3. Die wichtigsten Filter und Parameter ändern.
4. Tooltips durch Bewegen des Mauszeigers über Marks prüfen.
5. Navigation und Dashboard Actions testen.
6. Prüfen, ob längere deutsche Titel vollständig angezeigt werden.
7. Die Datei über **File → Save As** unter der finalen Bezeichnung speichern.

## 7. Mögliche manuelle Nacharbeit

Falls Text abgeschnitten wird, genügt es normalerweise, den betreffenden Titel- oder Text-Container zu vergrößern oder die Schrift geringfügig zu verkleinern. Berechnungen und Geschäftslogik müssen nicht geändert werden.

Interne Calculated Fields sollten nicht ohne gesonderte Abhängigkeitsprüfung umbenannt werden. Für die Präsentation sind deutsche Captions und sichtbare Beschriftungen ausreichend.
