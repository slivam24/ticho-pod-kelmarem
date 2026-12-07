# Ticho pod Kelmarem: postavy, nestvůry, rasy a povolání

Stav: koncept v0.1 (3. 12. 2026). Sbírka nápadů a inspirace pro budoucí vývoj. Co je označeno [NÁVRH], zatím nikdo nerozhodl. Rozhodnutí se zapisují do deníku rozhodnutí a do design dokumentu. Položky [OTEVŘENÉ] čekají na rozhodnutí.

## Zásady

- Vlastní svět, jména a postavy (viz právní rámec v design dokumentu). Z cizích zdrojů bereme jen pravidla, čísla a obecné archetypy, ne jména a popisy chráněných postav a tvorů.
- Čísla držíme malá (viz design dokument). Hodnoty z D&D a podobných systémů vždy zmenšíme.
- Pro každý nový prvek ve hře: název, role v příběhu, mechanika, odkud čerpáme inspiraci a licence zdroje.
- Pokud použijeme konkrétní údaj z D&D SRD, doplníme atribuci do ASSETS.md a do titulků hry (viz design dokument, sekce Reference pro čísla).

## Povolání

Rozhodnuto: hlavní postava je šaman, ale **ne od začátku** (zvrat, zadal uživatel 5. 12. 2026): šamanem ji udělá předák Valek, který je sám tajný šaman. Duch léčení přijde ve dni 3, duch blesků ve dni 5, Bouře od úrovně 5. Později totem a elementálové.

Pevný vzor (rozhodnuto 3. 12. 2026): povolání z D&D SRD 5.2.1. Později je můžeme pozměnit a přejmenovat na vlastní.

1. Barbar
2. Bard
3. Klerik (kněz)
4. Druid
5. Bojovník
6. Mnich
7. Paladin
8. Hraničář (lovec)
9. Tulák (zloděj)
10. Čaroděj (kouzlí z vrozené moci)
11. Černokněžník (kouzlí z moci smlouvy s mocnou bytostí)
12. Mág (kouzlí studiem)

- Šaman je naše vlastní povolání hlavní postavy a v seznamu SRD není.
- Pro spojence a postavy se z tohoto seznamu bere vzor schopností po úrovních.
- [OTEVŘENÉ] Mají být povolání pouze u spojenců, nebo si hráč může povolání měnit?

## Rasy

Pevný vzor (rozhodnuto 3. 12. 2026): druhy z D&D SRD 5.2.1. Později je můžeme pozměnit.

1. Trpaslík
2. Elf
3. Půlčík (malý, mírumilovný lid, hbitý a šťastný)
4. Člověk
5. Drakorozený
6. Gnóm
7. Ork
8. Goliáš (velmi vysoký a silný horský lid)
9. Tiefling (člověk s démonskou krví, rohy a ocas)

- [OTEVŘENÉ] Které rasy budou ve hře v kapitole 1 a zda hlavní hrdina zůstane člověk.
- [NÁVRH] Do kapitoly 1 se hodí trpaslík, člověk a goblin (doly, spoluvězni, nepřátelé).
- Kandidáti mimo SRD (nápady): půlelf, půlork, goblin, skřet, hobgoblin, zvířecí lidé (kočičí, vlčí), ještěři a hadí lidé, víly, satyr, kentaur, troll, ogr, ptačí lidé, nemrtví, golemové. Pro vlastní svět jim dáme vlastní jména a kulturu.

## Schopnosti hrdiny (kapitola 1)

Přepracováno 5. 12. 2026 (zadal uživatel): pět schopností, do boje se berou čtyři. Plná pravidla, ceny a simulace jsou v design-dokumentu, sekce Schopnosti. Čísla vycházejí z D&D SRD 5.2.1 (CC-BY-4.0) jen volně, hodnoty jsme zmenšili a přizpůsobili.

| Schopnost | Zdroj | Energie | Mana | Cooldown | Účinek | Předloha v SRD |
|---|---|---|---|---|---|---|
| Úder | krumpáč (Síla) | 2 | 0 | 0 | zásah d20 + Síla + bonus dovednosti − 5, poškození 2d8 + 2 × Síla | vlastní |
| Léčení | duch léčení (Moudrost) | 1 | 2 | 1 | 2d8 + Moudrost životů, od úrovně 3 ukončí otravu | Cure Wounds |
| Blesk | duch blesků (Moudrost) | 1 | 2 | 0 | jeden nepřítel, 1d8 + Moudrost | Shocking Grasp |
| Meditace | vlastní | 0 | 0 | 4 | +4 many, první použití za den +2 energie | vlastní |
| Bouře | duch blesků (Moudrost) | 1 | 5 | 3 | všichni nepřátelé, 3d8 + Moudrost, test na polovinu | Lightning Bolt, Thunderwave |

- Bouře se učí od úrovně 5 a po 10 seslaných Blescích.
- Staré schopnosti (Jiskra, Zacelení, Hromový náraz, Výboj) se přejmenovaly nebo spojily. Posila, Slovo uzdravení, Čistá voda a vlastní schopnost 2. stupně odpadly a mohou se vrátit v další kapitole. Pozor při úpravách kódu: názvy ve hře se mění.
- Poznámka k překladu pravidel do našeho boje: D&D "záchranný hod" je u nás test hodem d20 plus modifikátor příslušné vlastnosti.

## Nestvůry

Kapitola 1 (rozhodnuto): krysa, velká krysa (dungeon), boss na konci. Boss je Krysí matka, vzhled viz Vzhled postav (rozhodnuto 4. 12. 2026).

Staty z D&D SRD 5.2.1 (ověřeno), použijeme jako výchozí hodnoty:

| Tvor | Život | Obrana | Útok | CR (XP v D&D) |
|---|---|---|---|---|
| Krysa | 1 (u nás 4, viz níže) | 10 | kousnutí +2, 1 poškození (u nás 1d3) | 0 (10) |
| Velká krysa | 7 | 13 | kousnutí +5, 1d4 + 3 (průměr 5), Pack Tactics: výhoda při útoku, když je u cíle spojenec | 1/8 (25) |
| **Krysí strážce** (vlastní, 5. 12. 2026) | 20 | 13 | kousnutí +5, 1d6 + 3 | vlastní (u nás 6 zkušeností) |

- **Naše krysa je oproti SRD zesílená: 4 životy, Obrana 10, kousnutí +2 za 1d3, 1 bod zkušeností** (rozhodnuto 3. 12. 2026). Důvod: krysa ze SRD (1 život) padne na první zásah, boj by trval jedno kolo a neměl co ukázat. Se 4 životy trvá boj 1 až 2 kola, krysa je otrava a rozhodující je spotřebovaná energie. Zvažovali jsme i 7 životů, ale to je skoro velká krysa a nebylo by kam stupňovat.
- Naše zkušenosti: krysa 1 bod, velká krysa 3 body (úroveň 2 vyžaduje 5 bodů, tabulka viz design dokument). Stát se vyvažuje později.
- Boss: vlastní tvor, předloha pro sílu je Goblin Boss ze SRD 5.2.1. **Krysí matka** (rozhodnuto 4. 12. 2026, rozhodl Claude, lze změnit): 40 životů (do 6. 12. 2026 30, zvýšeno po prvním dohrání), Obrana 14, bonus dovednosti 3, Síla +3, Obratnost +2, Odolnost +2. Drtivé kousnutí 2d6 + Síla (stupeň 1, 2 many, má 6 many = 3×), pak drápy 1d6 + Síla. 15 zkušeností. Doprovod 2 velké krysy.
- **Krysí strážce** (rozhodl Claude 5. 12. 2026, lze změnit): silnější krysa pro oblast 3 dolů. 20 životů, Obrana 13, kousnutí +5 za 1d6 + 3, 6 zkušeností. Kořist: ocas a kožich vždy, maso 80 %. Vzhled zatím jako velká krysa v jiné barvě (MouseBlack zbarvený do tmavě rezavé, vybere Claude). Důvod: velkých krys je v oblasti 3 málo na to, aby byl hrdina po Bouři ohrožený, a strážce vyžaduje víc než jednu Bouři. Skupiny a simulace viz design-dokument, sekce Oblasti dolů a nepřátelé.
- Velká krysa ve hře (rozhodnuto 4. 12. 2026): staty podle tabulky (7 životů, Obrana 13, kousnutí +5 za 1d4 + 3), Pack Tactics zatím není, protože náš boj nemá výhodu.
- [NÁVRH] Struktura záznamu nestvůry: název, výskyt, život, 4 schopnosti (energie, mana, cooldown), chování, kořist, zkušenosti.
- [NÁVRH] Později: hmyz a pavouci z hlubin (v SRD jsou např. obří pavouk, 26 životů), netopýři, kamenní tvorové, duchové zemřelých vězňů.

## Postavy kapitoly 1

- Hrdina (šaman): Tomáš Varn (jméno těla, rozhodnuto 3. 12. 2026).
- Předák věznice (Valek Horn, rozhodnuto 3. 12. 2026): přísný, spravedlivý, normu nezadává (papírování a pravidla), později nabídne dungeon. **Od 5. 12. 2026 tajný šaman**, který hrdinu zaučí (úkoly Š1 až Š5, viz pribeh-kapitola-1). Důvod skrývání vyjde najevo v kapitole 2.
- Vedoucí směny (Grim Taler, rozhodnuto 3. 12. 2026): také strážný, přebírá normu a krysí ocasy (od 5. 12. 2026, původně je bral Valek), vykupuje přebytky a prodává vybavení (obchodník). Reputace u zaměstnanců.
- Starý spoluvězeň, trpaslík Dorgan Kremen (rozhodnuto 3. 12. 2026): může prozradit dungeon, radí s těžbou a učí práci s mědí.
- Rival Hruboš Rank (rozhodnuto 3. 12. 2026): hrubý vězeň, příkoří při nízké reputaci u spoluvězňů.
- Goblin pašerák Pištík (rozhodnuto 3. 12. 2026): černý trh vedle vedoucího směny. Kdo mu odnese balík strážím, s tím neobchoduje, dokud reputace u vězňů nestoupne o 20 (od 7. 12. 2026).
- Dílenský mistr Lubor Šik (zadal uživatel 5. 12. 2026): zaměstnanec věznice, vede dílnu na jižní zdi nádvoří, opravuje vybavení za zlaťáky (nahradil Grima) a zaučuje hrdinu ve Výrobě (stopa V1 až V5 a lekce). Suchý, trpělivý řemeslník, bez tajemství. Viz pribeh-kapitola-1, sekce Mistr Lubor Šik.
- Podrobnosti: soubor pribeh-kapitola-1.
- Boss dungeonu: Krysí matka (rozhodnuto 4. 12. 2026).

## Zdroje inspirace

Volně použitelné:

- D&D SRD 5.2.1 a 5.1 (CC-BY-4.0, atribuce nutná): pravidla, povolání, druhy, stat bloky tvorů, ceny předmětů.
- Pathfinder 2e Remaster (ORC): pravidla a čísla, bez značek a světa Paizo.
- Lidová slovesnost a pověsti (české a slovanské, volné): důlní skřítek, hejkal, vodník, polednice, Krakonoš, Baba Jaga a podobné archetypy. Pro hru v dolech je zajímavý zejména světový folklor o důlních skřítcích.
- Mytologie a antické příběhy (volné).

Pouze jako atmosféra, nikdy ne kopírovat:

- Knihy, filmy a další chráněná díla.
- Chráněná jména a tvory z D&D mimo SRD a z jiných her.

## Vzhled postav (rozhodl uživatel 6. 12. 2026)

Základ jsou postavy z balíčku Ninja Adventure (CC0, název v závorce), překreslené vlastními skripty `tools/own_*.gd` do `assets/own/`. Proč rasy: balíček má kromě lidí i další lid a postavy se tak od sebe dobře rozliší.

- **Hrdina Tomáš Varn** (Villager): člověk, hnědé střapaté vlasy. S Koženou přilbou má helmu z krysí kůže, po Š3 zelený šamanský plášť s kožešinovým límcem (čtyři varianty). Důlní přilba helmu neukazuje. V dalších kapitolách se změní na drakorozeného nebo polovičního draka ([OTEVŘENÉ]).
- **Valek Horn** (Master): ork (jediná zelená schválená rasa), starý šaman v přestrojení předáka. Šedé vlasy, knír a vousy, hnědý kabát, ne plášť, aby se neprozradil. Obyčejná dřevěná hůl, že je šamanská, se ukáže později. V dalších kapitolách hrdinův učitel.
- **Dorgan Kremen** (OldMan2): starý trpaslík, hnědé triko, šedý vlnitý plnovous. Nápad: později tank na výpravách.
- **Grim Taler** (OldMan3): trpaslík, kulatá železná přilba s nýty, dlouhé hnědé vousy, modrá tunika jako stráže.
- **Lubor Šik** (Monk): trpaslík kovář, kožená čepice, zástěra, tmavý plnovous.
- **Hruboš Rank** (Caveman): skřet, žlutozelená kůže, špičaté uši.
- **Pištík** (NinjaDark): goblin v hnědé kukle s rouškou, šedozelená kůže (tmavší než Hruboš, aby se nepletli).
- **Jirka Smola** (Boy): člověk, zrzavé vlasy, bez úprav.
- **Hanuš Brt** (Villager2): půlčík, bledá nazelenalá kůže (otrava), fialovošedý oděv.
- **Stráže** (Knight): přebarvená ocelově modrá zbroj.
- **Krysa** (Mouse), **velká krysa** (MouseBlack), **Krysí strážce** (MouseBlack v tmavě rezavé), **Krysí matka** (GiantRacoon odbarvený do šedohnědé).
