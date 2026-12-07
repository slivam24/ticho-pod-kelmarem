# Ticho pod Kelmarem: rozpis dnů

Stav: zkráceno 7. 12. 2026. Původní rozpis (5. 12. 2026) byl odhad výpočtem, než existovala hra. Přesná čísla teď dává robot `tests/test_playthrough.gd`. Zůstává záměr (v jakém pořadí a kdy nejdřív se věci objeví), co se kvůli výpočtu rozhodlo a proč, a co zůstalo otevřené.

## Záměr: nejdřívější dny

Den je jen nejdřívější podmínka. Další úkol řetězu se nabídne až po dokončení předchozího a po splnění podmínek (viz Spouštěče úkolů v pribeh-kapitola-1). Š je šamanská stopa u Valeka, V výrobní stopa u Lubora, čísla jsou hlavní úkoly.

| Den | Hlavní úkoly | Š | V | Co přibude |
|---|---|---|---|---|
| 1 | První směna (tutorial) | | | Úvod, těžba v oblasti 1, Úder |
| 2 | 1 Ztracený krumpáč | | V1 První steh | První ranní událost, první krysa, dílna otevřená |
| 3 | | Š1 Šeptající střep | | Léčení a Meditace |
| 4 | 2 Rozepře vězňů | | V2 Cihla do žáru | První tavení |
| 5 | | Š2 Hlas ducha blesků | | Blesk, skupiny s víc nepřáteli |
| 6 | 3 Nemocný spoluvězeň | | | |
| 7 | 4 Balík pro pašeráka | | V3 Oprava není hanba | Černý trh |
| 8 | 6 Podpěry pro štolu | | | |
| 9 | 7 Hlášení o škůdcích | | V4 Kožená zkouška | |
| 10 | | Š3 Večer příběhu | | |
| 11 | | Š4 Kámen pro ducha | | Oblast 2 |
| 12 | 8 Stopa po předchozím vězni | | V5 Prsten z drátu | Oblast 3, Prsten vytrvalosti |
| 13 | | Š5 Zkouška bouře | | Bouře, všech pět schopností |
| 14 | 5 Krysí hnízdo v tunelu | | | Mříž tunelu, dungeon |
| 15 a dál | | | | Dungeon, Krysí matka, propuštění |

Zásada: dny 1 až 5 učí rytmus dne, 6 až 14 jsou střed (reputace, výroba, další oblasti, Bouře), pak dungeon a konec. Každý den nejvýš jedna novinka od Valeka nebo Lubora a nejvýš jeden nový hlavní úkol.

## Co se rozhodlo kvůli výpočtu (5. 12. 2026)

- **Zkušenosti těžby na polovinu** (součty 10, 30, 60, 100, 150, 210, 280, 360, 450 pro těžbu 2 až 10). Proč: s původní křivkou přišla těžba 4 až kolem dne 10 a těžba 7 kolem dne 23, takže úkoly 3, 7, Š4 a 8 čekaly na těžbu a oblast 3 s úkolem 8 by hráč v kapitole skoro neviděl.
- **Š3 je jeden večer** (příběh o šamanech a meditace), dřív tři večery. Proč: tři večery posouvaly Š4, Š5 a úkol 5 o 2 dny proti tabulce, změnit řetěz bylo levnější než přepisovat dny.
- **Délka kapitoly** 18 až 22 dní, klidně i 30, není cíl ji zkracovat (uživatel).
- **Reputace +50 u stráží** pro úkol 5 a propuštění zůstává. Proč: odměňuje boje (ocasy) a zakázky. Bez bojů trvá výrazně déle.
- **Ranní jídlo** po dobrém spánku energii nepřidá, je hlavně ochrana proti hladu. Ponecháno (později nahrazeno dvěma jídly denně, viz deník 6. 12. 2026).
- **Dny V4 a V5** se mohou posunout podle Výroby, stopa je nepovinná.

## Otevřené

1. Kdy se má hráč poprvé dostat do oblasti 3? Odhad vycházel den 15 až 19, těsně před dungeonem. Záměr, nebo dřív?
2. Přebytek mědi u hráče, který jen těží (odhad 195 kusů za 20 dní proti 57 u typického hráče): snížit výnos ložisek, zvednout normu, nebo nechat?
3. Mají dny od 8 výš zůstat jen nápovědou, nebo přidat společný práh uvolnění úkolů?
