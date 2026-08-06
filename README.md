# ShopSphere – Business-Analyse eines globalen Online-Marktplatzes

**SQL · Tableau · Python · Business Analytics · statistisches Denken**

ShopSphere ist ein durchgängiges Data-Analytics-Projekt für den Zeitraum 2022–2024. Ziel ist nicht nur die Messung des Unternehmenswachstums, sondern auch die Bewertung seiner **Qualität**: Marketingeffizienz, Kundenwert, Kategorieökonomie, regionales Potenzial, Umsatzkonzentration und das Ergebnis eines Checkout-A/B-Tests.

## Live-Projekt

- [Interaktive ShopSphere-Präsentation](https://dymastar.github.io/shopsphere_final_project_DS/)
- [Tableau Public — CEO Dashboard](https://public.tableau.com/views/ShopSphere_de/CEO-Dashboard?:showVizHome=no)
- [GitHub Repository](https://github.com/DymaStar/ShopSphere_de)
- [SQL-Ergebnisse](SQL/results/)

## Navigation

- [Vollständiger Analysebericht](report.md)
- [Finaler Bericht als DOCX](ShopSphere_Final_Report_DE.docx)
- [Fünf verpflichtende SQL-Abfragen](SQL/01_shopsphere_block1_required.sql)
- [Ergänzende SQL-Abfragen](SQL/02_shopsphere_supporting_queries.sql)
- [Deutsche Tableau-Arbeitsmappe](Tableau/ShopSphere_Tableau_DE.twbx)
- [Statistische Prüfung des ShopSphere-A/B-Tests](Python/ShopSphere_AB_Test/shopsphere_ab_test_statistics.py)
- [Zusatzaufgabe: CoffeeTime-Umsatzprognose](Python/CoffeeTime_Forecast/CoffeeTime_Forecast_Completed_DE.ipynb)
- [Terminologie UA–EN–DE](docs/ShopSphere_Terminology_UA_EN_DE.xlsx)
- [Tableau Public – Deutsche Version](https://public.tableau.com/app/profile/dmytro.starodub8442/viz/ShopSphere_de/DashboardCheckout-AB-Test)
- [Ergebnisse der fünf SQL-Abfragen](SQL/results/)
  
## Dashboard-Vorschau

![ShopSphere CEO Dashboard](assets/dashboards/dashboard-ceo.png)

## Geschäftsaufgabe

Das Management benötigt Antworten auf fünf zentrale Fragen:

- Ist das Wachstum steuerbar, und welche Regionen bieten Potenzial?
- Wird das Marketingbudget effizient eingesetzt?
- Wer sind die wertvollsten Kunden, und über welche Kanäle werden sie gewonnen?
- Welche Produktkategorien erzeugen nicht nur Umsatz, sondern auch wirtschaftliche Qualität?
- Sollte Variante B des Checkout-Experiments vollständig ausgerollt werden?

## Datengrundlage

| Tabelle | Zweck | Zeilen |
|---|---|---:|
| `shopsphere_customers` | Kunden, Regionen, Akquisekanal, Registrierungsdatum | 3.000 |
| `shopsphere_orders` | Bestellungen, Nettoumsatz, Rabatte, Retouren, Gerät, A/B-Variante | 12.274 |
| `shopsphere_order_items` | Bestellpositionen | 26.068 |
| `shopsphere_products` | Kategorien, Preis, Kosten und Marge | 250 |
| `shopsphere_marketing` | Budget, Traffic, Conversions und attribuierter Umsatz | 216 |

## Analyseprozess

**Rohdaten → SQL → analytische Tabellen → Tableau-Visualisierungen → Management-Dashboards → Geschäftsentscheidung**

### SQL

Block 1 enthält fünf verpflichtende Abfragen:

1. Umsatz, Bestellungen und AOV nach Region und Jahr;
2. Top-10-Kunden nach Gesamtausgaben;
3. Umsatz, Marge und Retourenquote nach Produktkategorie;
4. Kunden mit überdurchschnittlichen Gesamtausgaben;
5. Marketingbudget, attribuierter Umsatz und ROI/ROAS nach Kanal.

### Tableau

Das Projekt enthält drei Management-Dashboards:

- **CEO Dashboard** – KPI, Umsatztrend, Regionen, Marketingeffizienz und Kategorien;
- **Rentabilität, Loyalität und wertvolle Kunden** – Pareto-Analyse, Kategorieökonomie, Profil der Top 5 % und Rabattloyalität;
- **Checkout A/B Test Dashboard** – AOV nach Kundensegment, Konfidenzintervalle und Rollout-Entscheidung.

## Zentrale KPI

| KPI | Wert |
|---|---:|
| Total Net Revenue | **$3,474,016.03** |
| Total Orders | **12,274** |
| Average Order Value | **$283.04** |
| Return Rate | **9.77%** |
| Active Customers | **3,000** |

## Wichtigste Ergebnisse

- **Paid Search** erhält 45,95 % des Marketingbudgets, weist aber mit **1,33x** den niedrigsten ROAS auf; Organic erreicht **8,02x**.
- **Influencer** gewinnt Kunden mit dem höchsten durchschnittlichen Kundenumsatz von **$1,985.73**.
- **Electronics** erzeugt 57,17 % des Kategorie-Nettoumsatzes, hat jedoch nur **12 % durchschnittliche Marge** und **15,97 % Retourenquote**.
- Die Top 5 % der Kunden erzeugen **35,07 % des gesamten Nettoumsatzes**; die klassische 80/20-Regel wird nicht bestätigt.
- Variante B sollte nicht für alle Kunden ausgerollt werden. Ein statistisch signifikanter positiver Effekt wurde nur bei Neukunden festgestellt (**+$63.29; p = 0.003**).

## Empfehlungen für das Management

1. Einen neuen Marketing-Mix testen, ohne Paid Search abrupt abzuschalten.
2. Die Top 5 % der Kunden schützen und das Segment 5–20 % gezielt entwickeln.
3. Kategorien gleichzeitig nach Nettoumsatz, Marge und Retourenquote bewerten.
4. Rabatte über 20 % selektiv und testbasiert einsetzen.
5. Kein vollständiger Rollout von Variante B; stattdessen segmentierte Einführung.

## Repository-Struktur

```text
shopsphere_final_project_DE/
├── README.md
├── report.md
├── ShopSphere_Final_Report_DE.docx
├── SQL/
├── Tableau/
│   └── ShopSphere_Tableau_DE.twbx
├── Python/
├── assets/
├── data/
└── docs/
    ├── ShopSphere_Terminology_UA_EN_DE.xlsx
    └── German_Repository_Translation_Report.md
```

## Autor

**Dmytro Starodub**  
Final Data Analytics Project · August 2026
