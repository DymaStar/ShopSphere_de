# ShopSphere – Finaler Analysebericht

**Projekt:** Business Analysis of a Global Marketplace  
**Autor:** Dmytro Starodub  
**Datenzeitraum:** 1. Januar 2022 bis 31. Dezember 2024  
**Werkzeuge:** SQL (SQLite) · Tableau · Python · Business Analytics · statistisches Denken  
**Stand:** 28. Juli 2026  
**Sprache:** Deutsch; international übliche KPI- und Tool-Bezeichnungen bleiben teilweise auf Englisch.

---

**Interaktive Präsentation:**  
https://dymastar.github.io/shopsphere_final_project_DS/

**GitHub Repository:**  
https://github.com/DymaStar/ShopSphere_de

**Tableau Public:**  
https://public.tableau.com/views/ShopSphere_de/CEO-Dashboard?:showVizHome=no

**SQL-Ergebnisse:**  
https://github.com/DymaStar/ShopSphere_de/tree/main/SQL/results

## 1. Executive Summary und Geschäftsproblem

ShopSphere ist ein globaler Online-Marktplatz mit sieben Produktkategorien und fünf Regionen. Die Analyse beantwortet nicht nur die Frage, ob das Unternehmen wächst, sondern vor allem, ob dieses Wachstum **effizient, profitabel und steuerbar** ist.

### Zentrale Managementfragen und Antworten

| Geschäftsfrage | Kurze Antwort |
|---|---|
| Wächst das Unternehmen? | Ja. Der gesamte Nettoumsatz 2022–2024 beträgt **$3,474,016.03**. Der höchste Monatswert wurde im Dezember 2024 mit **$759,389.93** erreicht. |
| Welche Regionen sind besonders relevant? | **North America** ist 2024 mit rund **$718.7K** der größte Markt. **Southeast Asia** verzeichnet gegenüber 2023 den stärksten absoluten Zuwachs von etwa **+$506.9K**, teilweise aufgrund einer niedrigen Ausgangsbasis. |
| Ist das Marketingbudget effizient verteilt? | Nicht vollständig. **Paid Search** erhält **45,95 %** des Budgets und erreicht nur **1,33x ROAS**; **Organic** erzielt **8,02x**. |
| Welche Kanäle gewinnen die wertvollsten Kunden? | **Influencer** erreicht den höchsten Average Customer Spend von **$1,985.73**, gefolgt von **Referral** mit **$1,791.82**. |
| Welche Kategorien erzeugen qualitativ gutes Wachstum? | **Electronics** dominiert beim Umsatz, weist aber eine niedrige Marge und hohe Retourenquote auf. **Toys** ist der ausgewogenste Kandidat für kontrolliertes Wachstum; **Beauty** hat die höchste Marge. |
| Wie stark ist die Umsatzkonzentration? | Die Top 5 % der Kunden erzeugen **35,07 %** des Nettoumsatzes. Die klassische 80/20-Regel gilt nicht. |
| Sollte Variante B vollständig ausgerollt werden? | Nein. Der Gesamteffekt ist statistisch nicht signifikant. Für Neukunden ist der Effekt positiv und signifikant; für Bestandskunden nicht. |

**Kernaussage:** ShopSphere sollte von reinem Größenwachstum zu **steuerbarem und profitablem Wachstum** übergehen – mit einem besseren Marketing-Mix, Schutz wertvoller Kunden, Kontrolle der Kategorieökonomie und segmentierten Experimenten.

---

## 2. Daten, Methodik und Qualitätssicherung

### 2.1 Datengrundlage

| Tabelle | Analytische Rolle | Zeilen |
|---|---|---:|
| `shopsphere_customers` | Kunden, Regionen, Länder, Akquisekanal, Registrierungsdatum | 3.000 |
| `shopsphere_orders` | Bestellungen, Nettoumsatz, Rabatt, Retouren, Gerät, A/B-Variante | 12.274 |
| `shopsphere_order_items` | Bestellpositionen | 26.068 |
| `shopsphere_products` | Kategorien, Preis, Kosten und Marge | 250 |
| `shopsphere_marketing` | Budget, Impressions, Klicks, Conversions, attribuierter Umsatz | 216 |

### 2.2 Analyseprozess

**Rohdaten → SQL → analytische Tabellen → Tableau-Visualisierungen → Management-Dashboards → Geschäftsentscheidung**

### 2.3 Kontroll-KPI

| KPI | Verifizierter Wert |
|---|---:|
| Total Net Revenue | **$3,474,016.03** |
| Total Orders | **12,274** |
| Average Order Value | **$283.04** |
| Return Rate | **9.77%** |
| Active Customers | **3,000** |

### 2.4 Granularität und JOIN-Risiko

Ein direkter JOIN von `orders` mit `order_items` erhöht die Zeilenanzahl von **12.274 auf 26.068**. Ein naiver `SUM(net_amount)` nach diesem JOIN würde **$10,041,594.67** statt **$3,474,016.03** ergeben, weil der Bestellwert für jede Position wiederholt wird.

Daher gelten drei Regeln:

- Gesamt-KPI werden aus `orders` berechnet;
- Bestellungen nach einem JOIN werden mit `COUNT(DISTINCT order_id)` gezählt;
- der Kategorie-Nettoumsatz verteilt `orders.net_amount` proportional nach `line_total` auf die Positionen.

---

## 3. SQL-Analyse

Die fünf Pflichtabfragen decken die Kernfragen des Projekts ab. Die SQL-Logik wurde unverändert übernommen; nur Kommentare und Dokumentation wurden für das deutsche Repository lokalisiert.

### 3.1 Nettoumsatz, Bestellungen und AOV nach Region und Jahr

Die Abfrage verbindet Kunden und Bestellungen, gruppiert nach Region und Jahr und berechnet Umsatz, Bestellanzahl und durchschnittlichen Bestellwert.

**Ergebnis:** North America ist 2024 der größte Markt. Southeast Asia zeigt die höchste relative und absolute Wachstumsdynamik gegenüber 2023.

### 3.2 Top-10-Kunden nach Gesamtausgaben

Die Abfrage aggregiert den Nettoumsatz je Kunde und ordnet die Kunden absteigend. Diese Kunden sind besonders relevant für Retention-Maßnahmen.

### 3.3 Umsatz, Marge und Retourenquote nach Kategorie

Die Abfrage verbindet Produkte, Bestellpositionen und Bestellungen. `COUNT(DISTINCT order_id)` verhindert Doppelzählungen.

**Ergebnis:** Electronics liefert den höchsten Umsatz, aber eine niedrige Marge und eine hohe Retourenquote.

### 3.4 Kunden über dem durchschnittlichen Gesamtumsatz

Zuerst wird der Gesamtumsatz je Kunde berechnet. Danach wird der Durchschnitt über alle Kunden bestimmt. So wird nicht der durchschnittliche Bestellwert, sondern der durchschnittliche Kundenumsatz verglichen.

### 3.5 Marketingbudget, attribuierter Umsatz und ROI/ROAS

Die Aufgabenformel `Attributed Revenue / Marketing Budget` entspricht technisch eher ROAS als klassischem ROI. Im Projekt wird die Bezeichnung aus der Aufgabenstellung beibehalten und methodisch erklärt.

---

## 4. Tableau-Visualisierungen

Die Visualisierungen dienen als Beleg für konkrete Geschäftsentscheidungen.

### 4.1 Monatlicher Nettoumsatz

Der Nettoumsatz steigt von 2022 bis 2024 und erreicht im Dezember 2024 rund **$759.4K**. Wiederkehrende Dezember-Spitzen sind sichtbar, müssen aber zusammen mit dem starken Wachstumstrend interpretiert werden.

![Monatlicher Nettoumsatz](assets/tableau/monthly-net-revenue.png)

### 4.2 Regionales Nettoumsatzwachstum

North America ist 2024 der größte Markt. Southeast Asia zeigt den stärksten absoluten Zuwachs gegenüber 2023.

![Regionales Nettoumsatzwachstum](assets/tableau/regional-net-revenue-growth.png)

---

## 5. CEO Dashboard

Das Dashboard folgt der Managementlogik: Gesamtleistung → Zeittrend → Regionen → Marketingeffizienz → Kategoriequalität.

![ShopSphere CEO Dashboard](assets/dashboards/dashboard-ceo.png)

Die vier zentralen KPI sind **12.274 Bestellungen**, **$3.474M Nettoumsatz**, **$283.04 AOV** und **9,77 % Retourenquote**.

Innerhalb der ersten 30 Sekunden sollte das Management drei Punkte erkennen:

1. Das Unternehmen wächst deutlich.
2. Hoher Umsatz bedeutet nicht automatisch hohe wirtschaftliche Qualität.
3. Marketingbudget und relative Kanaleffizienz sind nicht optimal aufeinander abgestimmt.

---

## 6. Strategische Business Cases

### 6.1 Marketingeffizienz

| Kanal | Budget | Attribuierter Umsatz | ROAS |
|---|---:|---:|---:|
| Organic | $20,364 | $163,398 | 8.02x |
| Email | $37,468 | $243,610 | 6.50x |
| Influencer | $112,337 | $519,453 | 4.62x |
| Referral | $73,766 | $263,536 | 3.57x |
| Social Ads | $286,488 | $589,544 | 2.06x |
| Paid Search | $450,959 | $598,703 | 1.33x |

![Marketingkanal-Effizienz](assets/tableau/marketing-channel-efficiency.png)

**Fakt:** Paid Search bindet den größten Budgetanteil, erzielt aber den niedrigsten ROAS.  
**Interpretation:** Der Kanal liefert dennoch den höchsten absoluten attribuierten Umsatz; ein sofortiges Abschalten wäre riskant.  
**Empfehlung:** Kampagnen und Segmente optimieren und Budget schrittweise testen.

### 6.2 Kundenwert nach Akquisekanal

| Akquisekanal | ROAS | Average Customer Spend | Durchschnittliche Bestellungen |
|---|---:|---:|---:|
| Influencer | 4.62x | $1,985.73 | 6.59 |
| Referral | 3.57x | $1,791.82 | 5.84 |
| Organic | 8.02x | $1,316.13 | 4.74 |
| Email | 6.50x | $1,074.46 | 4.05 |
| Social Ads | 2.06x | $822.09 | 3.07 |
| Paid Search | 1.33x | $648.10 | 2.32 |

![Kundenwert nach Akquisekanal](assets/tableau/customer-value-by-channel.png)

ROAS und langfristiger Kundenwert ergeben nicht dieselbe Rangfolge. Influencer und Referral gewinnen historisch wertvollere Kunden. Average Customer Spend ist dabei ein LTV-Proxy und kein prognostizierter Customer Lifetime Value.

### 6.3 Vorschlag zur Budgetumschichtung

Ein Testszenario reduziert Paid Search um 15 % und Social Ads um 10 %. Dadurch werden **$96,292.65** für kontrollierte Tests in Influencer, Referral, Email und Organic frei. Der Gesamtetat bleibt unverändert.

**Risiko:** Historischer ROAS bleibt bei Skalierung nicht automatisch stabil. Deshalb sollten marginaler ROAS, CAC, attribuierter Umsatz und Kundenwert überwacht werden.

### 6.4 Kategorieökonomie

![Kategorie-Rentabilität und Retourenrisiko](assets/tableau/category-profitability.png)

- **Electronics:** $1,986,033.63 Kategorie-Nettoumsatz, 12 % Marge, 15,97 % Retourenquote.
- **Toys:** $132,623.76 Umsatz, 40 % Marge, 8,98 % Retourenquote.
- **Beauty:** höchste Marge mit 55 %, aber kleinerer aktueller Umfang.

**Empfehlung:** Electronics auf Produktebene nach Marge, Rabatt, Kosten und Retourengründen analysieren. Toys und Beauty kontrolliert skalieren.

### 6.5 Rabatte und Loyalität

| Kundengruppe | Kunden | Ø Bestellungen | Wiederkäuferanteil | Ø Kundenumsatz |
|---|---:|---:|---:|---:|
| Rabattorientiert (>20 %) | 352 | 2.17 | 75.00 % | $383.72 |
| Andere Kunden (≤20 %) | 2,648 | 4.35 | 83.42 % | $1,260.93 |

![Rabattorientierung und Kundenloyalität](assets/tableau/discount-loyalty.png)

Kunden mit überwiegend hohen Rabatten tätigen im Durchschnitt **50,1 % weniger Bestellungen** und geben **69,6 % weniger** aus. Dies ist eine Korrelation und kein Kausalitätsnachweis.

### 6.6 Umsatzkonzentration

Die Top 5 % entsprechen **150 von 3.000 Kunden**. Sie erzeugen **$1,218,211.48** beziehungsweise **35,07 %** des gesamten Nettoumsatzes. Für 80 % des Umsatzes werden **36,87 %** der Kunden benötigt.

![Umsatzkonzentration nach 5%-Kundengruppen](assets/tableau/customer-revenue-concentration.png)

![Profil der Top-5%-Kunden](assets/tableau/top5-customer-heatmap.png)

Die größte einzelne Kombination ist **Europe × Influencer** mit rund **$125.9K**. Die höchsten Beiträge nach Akquisekanal kommen von Influencer und Organic.

**Empfehlung:** Retention-Programm für die Top 5 % und Entwicklung des Segments 5–20 % durch personalisierte Angebote, Early Access und Aktivitätsmonitoring.

![Dashboard: Rentabilität, Loyalität und wertvolle Kunden](assets/dashboards/dashboard-business-cases.png)

---

## 7. Checkout-A/B-Test

### 7.1 Gesamtergebnis

| Variante | Bestellungen | Kunden | Nettoumsatz | AOV |
|---|---:|---:|---:|---:|
| A | 3,681 | 1,857 | $1,037,040.03 | $281.73 |
| B | 3,674 | 1,826 | $1,055,432.12 | $287.27 |

Die Differenz beträgt **+$5.54 (+1.97 %)**, 95%-KI **[−$11.06; $22.15]**, `p = 0.513`. Damit gibt es keinen statistischen Nachweis für einen allgemeinen Vorteil von Variante B.

### 7.2 Segmentanalyse

| Kundentyp | AOV A | AOV B | B − A | p-Wert |
|---|---:|---:|---:|---:|
| Neukunden | $278.18 | $341.47 | +$63.29 (+22.75 %) | 0.003 |
| Bestandskunden | $282.65 | $273.51 | −$9.14 (−3.23 %) | 0.316 |

![AOV nach Kundentyp und Variante](assets/tableau/ab-aov-by-customer-type.png)

![Statistische Signifikanz des A/B-Tests](assets/tableau/ab-statistical-significance.png)

**Fakt:** Variante B wirkt positiv und statistisch signifikant bei Neukunden. Für Bestandskunden gibt es keinen positiven Nachweis.  
**Empfehlung:** Variante B nur schrittweise für Neukunden einführen, Variante A für Bestandskunden beibehalten und AOV, Conversion, Retourenquote sowie technische Fehler weiter beobachten.

![Checkout A/B Test Dashboard](assets/dashboards/dashboard-ab-test.png)

Eine faire Darstellung zeigt immer Overall, Neukunden und Bestandskunden gemeinsam mit Stichprobengröße, Differenz, Konfidenzintervall und p-Wert.

---

## 8. Grenzen der Analyse

### Marketing

Die in der Aufgabe als ROI bezeichnete Kennzahl ist `Attributed Revenue / Marketing Budget` und entspricht eher ROAS. Der attribuierte Umsatz hängt vom Attributionsmodell ab. Historische Effizienz garantiert keine identische Skalierbarkeit.

### Kundenwert

Average Customer Spend ist ein historischer LTV-Proxy. CAC, Kundenprofitabilität und prognostizierte Lebensdauer fehlen.

### Produktrentabilität

Die Kategoriemarge enthält keine Logistik-, Lager-, Marketing- und Retourenbearbeitungskosten. Sie ist daher nicht mit Nettogewinn gleichzusetzen.

### Rabattanalyse

Der Zusammenhang zwischen hohen Rabatten und geringerer Loyalität ist deskriptiv. Weitere Merkmale können beide Größen beeinflussen.

### A/B-Test

Die Analyse fokussiert AOV. Für eine vollständige Rollout-Entscheidung sollten zusätzlich Conversion Rate, Abbruchquote, technische Fehler und Profitabilität geprüft werden.

---

## 9. Abschließende Empfehlungen

1. Paid Search nicht abrupt abschalten, sondern auf Kampagnen- und Segmentebene optimieren.
2. Budgetumschichtungen als kontrollierte Tests durchführen.
3. ROAS gemeinsam mit Kundenwert und Skalierungspotenzial bewerten.
4. Electronics nicht nur nach Umsatz, sondern nach Marge und Retourenrisiko steuern.
5. Toys und Beauty als Kandidaten für kontrollierte Skalierung prüfen.
6. Rabatte über 20 % gezielt und nicht dauerhaft einsetzen.
7. Retention für die Top 5 % stärken und das Segment 5–20 % entwickeln.
8. Variante B nur für Neukunden einsetzen und weiter überwachen.

---

## 10. Projektmaterialien

- `SQL/01_shopsphere_block1_required.sql` – fünf Pflichtabfragen.
- `SQL/02_shopsphere_supporting_queries.sql` – Datenqualität, Tableau-Exporte und Zusatzanalysen.
- `Tableau/ShopSphere_Tableau_DE.twbx` – deutsche Tableau-Arbeitsmappe.
- `Python/ShopSphere_AB_Test/` – statistische Prüfung des A/B-Tests.
- `Python/CoffeeTime_Forecast/` – separate Python-Lernaufgabe.
- `docs/ShopSphere_Terminology_UA_EN_DE.xlsx` – Terminologie für Dashboard, Bericht und Verteidigung.

---

## 11. Schlussfolgerung

ShopSphere wächst deutlich, aber die Qualität dieses Wachstums unterscheidet sich stark nach Kanal, Kategorie, Region und Kundensegment. Die wichtigste Managementaufgabe besteht darin, Umsatzwachstum mit Profitabilität, Kundenwert und kontrollierten Experimenten zu verbinden.

---

## 12. Zusatzaufgabe: CoffeeTime Revenue Forecast

### Ziel und Methode

Auf Basis von 36 monatlichen Beobachtungen 2022–2024 wird mit `LinearRegression` eine einfache Basisprognose für Januar bis Juni 2025 erstellt.

### Hauptergebnisse

- geschätzter durchschnittlicher Anstieg: **459,31 UAH pro Monat**;
- Prognose Januar 2025: **29.242 UAH**;
- Prognose Juni 2025: **31.539 UAH**;
- Gesamtprognose für das erste Halbjahr: **182.341 UAH**.

![CoffeeTime-Prognose](Python/CoffeeTime_Forecast/assets/03_forecast_2025_h1.png)

Die Prognose dient als Basisszenario. Sie berücksichtigt keine separate Saisonalität, Preisänderungen, Werbung, Wetter oder Wettbewerb.

---

## Erklärung des Autors

Die Analyse, SQL-Abfragen, Python-Auswertung, Tableau-Dashboards und Schlussfolgerungen wurden für dieses Projekt erstellt und anhand der bereitgestellten ShopSphere-Daten geprüft.
