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

## Naměřeno robotem (26. 12. 2026): kdy hráč úkol dostane a splní

Čtyři průběhy každé kapitoly (seedy 0 až 3, `BOT_LOG=1`). Rozpětí je od nejrychlejšího po nejpomalejší průběh, jedno číslo znamená, že se průběhy shodly. Robot je odhad, ne člověk: ve vesnici obchází zadavatele a dílny hlavně každý třetí den, hráč mezery pozná menší.

### Kapitola 1 (21 až 23 dní)

| Úkol | Kategorie | Náplň | Přijat | Splněn |
|---|---|---|---|---|
| Ztracený krumpáč | hlavní | hledání | 2 | 3 |
| První steh | Lubor | výroba | 2 | 3–4 |
| Šeptající střep | Valek | příběh | 3 | 3 |
| Rozepře dvou vězňů | hlavní | rozhovor, volba | 4 | 5 |
| Cihla do žáru | Lubor | výroba | 5–7 | 6–8 |
| Hlas ducha blesků | Valek | příběh | 5–6 | 6–9 |
| Nemocný spoluvězeň | hlavní | hledání, volba | 6–8 | 7–9 |
| Lepší polévka | vedlejší | donáška | 7–11 | 8–12 |
| Oprava není hanba | Lubor | výroba | 7–9 | 8–12 |
| Balík pro pašeráka | hlavní | hledání, volba | 9–11 | 10–12 |
| Podpěry pro štolu | vedlejší | donáška | 8–13 | 10–14 |
| Večer ticha | Valek | příběh | 10–16 | 11–17 |
| Kožená zkouška | Lubor | výroba | 11–13 | 12–15 |
| Hlášení o škůdcích | vedlejší | boj | 12–16 | 13–17 |
| Prsten z drátu | Lubor | výroba | 13–16 | 14–18 |
| Kámen pro ducha | Valek | hledání | 14–18 | 15–19 |
| Zkouška bouře | Valek | boj | 17–20 | 19–21 |
| Stopa po předchozím vězni | vedlejší | hledání, volba | 16–19 | 17–20 |
| Krysí hnízdo v tunelu | hlavní | boj | 20–22 | 20–22 |

Hluchá místa: žádná. Bez nového nebo splněného úkolu jsou jen 2 až 3 dny z kapitoly a nikdy dva po sobě.

### Kapitola 2 (30 až 36 dní, počítáno od příchodu do vesnice)

Stav po rozložení úkolů 26. 12. 2026 (nejvýš 3 nové denně, Dorganův případ před Divočáky). Před ním přišlo 6 nových úkolů hned první den a mezi 8. a 12. dnem skoro nic.

| Úkol | Kategorie | Náplň | Přijat | Splněn |
|---|---|---|---|---|
| Hlas vody | Valek | příběh | 1 | 1 |
| Střecha hájovny | radnice | donáška | 1 | 1 |
| Rumpál na návsi | radnice | donáška | 2 | 2 |
| Houby do kuchyně | obchodníci | donáška | 2 | 4 |
| Hřebíky pro tesaře | výrobci | donáška | 3 | 7 |
| Krysy v sýpce | zemědělci | boj | 4 | 4 |
| Hlas země | Valek | výroba, příběh | 4 | 4–7 |
| Lavice na návsi | radnice | donáška | 4 | 7–13 |
| Kožené zástěry | obchodníci | donáška | 6 | 7–10 |
| Šamanská zkouška | Valek | boj | 7–10 | 7–10 |
| Plot kolem pole | zemědělci | donáška | 7 | 16–25 |
| Brusný kámen | výrobci | donáška | 8 | 10–19 |
| Dorganův případ: spis | Dorgan | pátrání | 7–13 | 7–13 |
| Dorganův případ: svědek | Dorgan | pátrání | 7–13 | 8–14 |
| Dorganův případ: výdřeva | Dorgan | donáška | 8–14 | 10–19 |
| Divočáci v zelí | radnice | boj, donáška | 10–19 | 15–20 |
| Lucerny u brány | radnice | donáška | 15–20 | 19–25 |
| Prokleté kameny | finále | výprava, výroba | 19–25 | 20–26 |
| Talismany do palisády | finále | výprava, výroba | 21–27 | 23–29 |
| Odhalení | finále | boj | 24–30 | 28–31 |
| Útěk z Dolního Brodu | finále | rozhovory, boj | 28–31 | 28–35 |

**Hluchá místa:** dny 11 až 12, 16 až 18 a před finále 25 až 28 (v nejpomalejším průběhu i 20 až 24). Sem míří čtyři navržené úkoly (pribeh-kapitola-2, Vyptávání a čtyři nové úkoly).

- **Jednotvárnost:** ze 14 úkolů radnice, skupin a Dorgana je 10 čistá donáška. Eliška, kameník Hynek, bylinkářka Liduše a správce Kubát nemají žádný vlastní úkol.
- **Zachránění při útěku:** 4, 5, 7 a 2. Výrobci skončili dvakrát na 16 a jednou na 19, tedy těsně pod prahem 20.
- **Chudý hrdina:** bez 3 zlaťáků na jídlo se hrdina budí s polovinou energie a dluh roste. Vyjde se z toho těžbou, robot v tom ale dvakrát uvízl, než dostal lepší rozhodování.
- **Nesrovnalost:** Odhalení jde hrát bez Šamanské zkoušky, ve vizi přesto mluví o drakovi, kterého hrdina ještě nemá.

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
