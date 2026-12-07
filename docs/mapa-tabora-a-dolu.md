# Ticho pod Kelmarem: mapa věznice a dolů

Stav: návrh v0.1 (5. 12. 2026). Zadal uživatel: mapu tábora a dolů popsat tak, aby se Claude Code mělo od čeho odpíchnout. Rozložení, rozměry, souřadnice a rozmístění rozhodl Claude, lze změnit. Co bylo dřív rozhodnuto (kdo kde stojí, tři oblasti, počty ložisek a skupin), zůstává. Souřadnice jsou v dlaždicích (x doprava, y dolů, počátek vlevo nahoře). Tento dokument je podrobná verze, sekce Mapa v pribeh-kapitola-1 je jen přehled a při rozporu platí tento dokument.

## Měřítko a pravidla všech map

- **Dlaždice 16 x 16 px, obrazovka 320 x 180 px**, tedy 20 x 11,25 dlaždice. Hra ukazuje 20 x 11 dlaždic a zbytek je kamera. Malé interiéry se vejdou na jednu obrazovku (kamera stojí, mapa je vystředěná na černém pozadí). Nádvoří a doly jsou větší než obrazovka a kamera sleduje hrdinu a u okraje mapy se zastaví.
- **Pohyb po mřížce** (viz roadmapa M1), rychlost asi **5 dlaždic za sekundu** (krok po 0,2 s). Nádvořím projde hrdina za asi 8 sekund, kruh po všech šesti ložiscích v oblasti 1 trvá asi minutu chůze. Čas v dolech tedy určují údery a boje, ne chůze.
- **Vrstvy:** podlaha, stěny a překážky (kolize), předměty (ložiska, postele, stoly), postavy a nepřátelé, spouštěče (přechody, události). Každá mapa je jedna scéna a při přechodu se obrazovka krátce ztmaví.
- **Šířka chodeb:** všechny chodby jsou nejméně 2 dlaždice široké (hlavní 4), aby se dalo obejít nepřítele.
- **Ložisko je překážka na jedné dlaždici.** Hrdina k němu přijde z libovolné sousední volné dlaždice a spustí minihru. Vytěžené ložisko zmizí a obnoví se při dalším vstupu do oblasti.
- **Nepřátelé na mapě:** skupina stojí na svém místě (strážní bod) a nehoní hrdinu. Když se hrdina přiblíží na 3 dlaždice, skupina se otočí a nad ní se ukáže vykřičník. **Boj začne až dotykem** (hrdina nebo skupina na sousední dlaždici). Hráč má tak čas obejít ji, což zapadá do Jirkovy rady krysám se vyhýbat. Po útěku skupina zmizí do dalšího vstupu do oblasti. Do Blesku (úkol Š2) je ve skupině nejvýš 1 nepřítel (viz design-dokument).
- **Osvětlení** (návrh): nádvoří je ráno světlé a večer s modrým nádechem (hráč tak vidí, že je večer). Oblast 1 je světlá, oblast 2 tmavší, oblast 3 a dungeon tmavé s kruhem světla kolem hrdiny.
- **Hudba** (viz design-dokument, Grafika a zvuk): nádvoří a budovy Melancholia, doly The Cave, dungeon Dungeon, boj Fight, Krysí matka Tension.
- **Názvy scén** (soubory bez diakritiky): nadvori, kancelar, ubikace, jidelna, dilna, kout_goblina, doly_1, doly_2, doly_3, dungeon.

## Přehled map

| Scéna | Rozměr (dlaždic) | Obrazovek | Co v ní je |
|---|---|---|---|
| nadvori | 40 x 25 | 2 x 2,2 | střed věznice, studna, vchody do budov, brána do dolů, mříž tunelu |
| kancelar | 12 x 9 | 1 | Valek, lavice, kde se hrdina probudí, stůl |
| ubikace | 22 x 12 | 1 | postel (spánek a ukládání), podložka na meditaci, ohniště (vaření), Hanuš |
| jidelna | 18 x 10 | 1 | výdejní okénko (jídlo zdarma), stoly, Jirka |
| dilna | 16 x 10 | 1 | Lubor, šicí stůl, výheň, kovadlina, káď na kůži, pracovní stůl |
| kout_goblina | 10 x 8 | 1 | Pištík, černý trh |
| (sklad) | bez interiéru | | Grim obsluhuje u okénka venku, viz nádvoří |
| doly_1 Horní štoly | 48 x 28 | 2,4 x 2,5 | 6 ložisek, 2 skupiny krys, Šeptající žíla, Hřmotný kámen |
| doly_2 Střední štoly | 56 x 32 | 2,8 x 2,9 | 6 ložisek, 3 skupiny, Tichý kámen, bylinka |
| doly_3 Hluboké chodby | 60 x 34 | 3 x 3,1 | 6 ložisek, 4 skupiny, skrýš za sesuvem |
| dungeon | 72 x 28 | 3,6 x 2,5 | tři místnosti, hnízdo Krysí matky, průvan |

**Postup věznicí ve dni 1** (viz pribeh-kapitola-1, Úvod): kancelář, nádvoří, ubikace, jídelna, sklad, dílna, brána do dolů, doly_1.

## Nádvoří (scéna nadvori, 40 x 25)

Nádvoří je střed věznice. Hra začíná v kanceláři (úvod), nádvoří je první místo pod širým nebem. Budovy jsou kolem dokola, brána do dolů na severu, mříž tunelu do dungeonu na východní zdi. Hrdina z něj vyráží ráno do dolů a večer se sem vrací.

```
##################BBBB##################
#.KKKKKKKKKK................SSSSSSSSSS.#
#.KKKKKKKKKK................SSSSSSSSSS.#
#.KKKKKKKKKK................SSSSSSSSSS.#
#.KKKKKKKKKK................SSSSSSSSSS.#
#.KKKK+KKKKK................SSSS+SSSSS.#
#......................................#
#......................................#
#......................................#
#......................................#
#......................................#
#..................WW..................T
#..................WW..................T
#......................................#
#......................................#
#......................................#
#......................................#
#......................................#
#.UUUU+UUUUU.JJJ+JJJ.DDD+DDDD..GGGGGGGG#
#.UUUUUUUUUU.JJJJJJJ.DDDDDDDD..GGGGGGGG#
#.UUUUUUUUUU.JJJJJJJ.DDDDDDDD..GGGGGGGG#
#.UUUUUUUUUU.JJJJJJJ.DDDDDDDD..+GGGGGGG#
#.UUUUUUUUUU.JJJJJJJ.DDDDDDDD..GGGGGGGG#
#.UUUUUUUUUU.JJJJJJJ.DDDDDDDD..GGGGGGGG#
########################################
```

Legenda: `#` zeď, `.` dlažba, `K` kancelář předáka, `S` sklad vedoucího směny, `U` ubikace, `J` jídelna, `D` dílna, `G` skrytý kout goblina, `W` studna, `B` brána do dolů (průchod 4 dlaždice), `T` mříž tunelu do dungeonu, `+` dveře.

**Důležité body (x, y):**

| Bod | Souřadnice | Poznámka |
|---|---|---|
| Dveře kanceláře | (6, 5) | zamčené jen v úvodu, než hrdina položí tři otázky |
| Okénko skladu | (32, 5) | Grim stojí před ním na (32, 6), sklad nemá interiér |
| Dveře ubikace | (6, 18) | vchod z nádvoří o řadu výš na (6, 17) |
| Dveře jídelny | (16, 18) | |
| Dveře dílny | (24, 18) | od dne 2 otevřené celý den; den 1 zavřené (výjimka: úvodní prohlídka, Jirka tam hrdinu zavede) |
| Průchod do kouta goblina | (31, 21) | ulička x 29 až 30 vede z nádvoří, průchod je zablokovaný bednami, dokud Pištík neotevře černý trh (po úkolu 4) |
| Brána do dolů | x 18 až 21, y 0 | po obou stranách stojí stráž na (17, 1) a (22, 1) |
| Mříž tunelu | (39, 11) a (39, 12) | zavřená, otevře se při aktivním úkolu 5 |
| Studna | (19 až 20, 11 až 12) | orientační bod uprostřed, Jirka tu večer stává |
| Lavička Dorgana | (4, 12) | Dorgan tu sedí |

**Zóny nádvoří:** sever (y 6 až 8) je ke skladu a bráně (fronta na odevzdání normy), střed je volný prostor pro setkání (Jirka, Dorgan), jih je k ubytování a dílně, východ (x 30 až 38) patří Hrubošovi a mříži tunelu. Hruboš tu postává a ráno může ukrást rudu (viz design-dokument, Reputace).

## Interiéry budov

Interiér je samostatná scéna a jeho velikost nesouvisí s velikostí budovy na nádvoří. Interiéry mají od 7. 12. 2026 vlastní kreslenou sadu dlaždic (`interior`: prkna, dlažba, hlína, omítka s obkladem, kámen, srub a nábytek), plánky níž odpovídají `data/maps`. Dveře vedou vždy do nádvoří, hrdina se po vstupu objeví o dlaždici před dveřmi.

### Kancelář předáka (kancelar, 12 x 9)

```
############
#ss..V.DDDc#
#.....CDDDp#
#..RRR.....#
#..RRR....k#
#.........j#
#bb.......w#
#.........l#
######+#####
```

`V` Valek (stojí u stolu na (5, 1)), `D` velký psací stůl s papíry a pečetí (7 až 9, 1 až 2), `C` židle, `s` police s knihami, `c` skříň se šuplíky, `p` květina, `R` koberec, `k` kamna, `j` polena, `w` umyvadlo, `l` sud s vodou, `b` lavice, na které se hrdina v úvodu probudí (na (1, 6)), na zdi svícen, okna, mapa dolů a klíče, `+` dveře (6, 8). Valek je tu po celý den a je to jediné místo, kde šamanský výklad probíhá (úkoly Š1 až Š5, kromě obřadů u Hřmotného kamene).

### Ubikace (ubikace, 22 x 12)

```
##########+###########
#t..................k#
#LL.t.ll.t..hh.t.oo.w#
#...................f#
#...........x.x......#
#...........TTT......#
#...........FFF......#
#..RRR......x.x.....b#
#..RRR...............#
#LL..ll..hh..ll...mm.#
#t...t...t...t......s#
######################
```

`L` lůžka (hrdinovo je vlevo nahoře, 1 až 2, 2), `h` a `l` lůžka ostatních vězňů (Hanuš leží od dne 5 na (4, 5)), `t` truhly u lůžek (ozdoba, hrdinovy věci jsou v inventáři), `T` stůl se stoličkami `x`, `R` koberec, `o` ohniště (jen výzdoba, vaří se u pece v dílně), `m` podložka na meditaci (18 až 19, 9, funguje od Š1), `w` umyvadlo, `f` polena, `+` dveře (10, 0). U lůžka se spí (spánek doplní vše, ráno je nový den) a ukládá ručně.

### Jídelna (jidelna, 18 x 10)

```
#########+########
#kwCCCCC....s.fbb#
#................#
#................#
#.BBBBBB..BBBBBB.#
#.TTTTTT..TTTTTT.#
#.FFFFFF..FFFFFF.#
#.BBBBBB..BBBBBB.#
#a.n............w#
##################
```

`C` výdejní pult s hrncem, miskami a chleby (3 až 7, 1, jednou denně ráno jídlo zdarma na (5, 1), nemá postavu), `k` kotel na ohni, `w` sud s vodou, `T` a `F` dva dlouhé stoly s miskami, hrnky, chlebem a svíčkami, `B` lavice, na zdi police, pánve, okna a svícen, `+` dveře (9, 0). Jirka sedí ráno u pultu (7, 3). Jídelna je ráno otevřená a večer prázdná (okénko zavřené).

### Dílna (dilna, 16 x 10)

```
########+#######
#WW.g......FFOO#
#.............x#
#.............l#
#UUv..DDD..KK.e#
#.....DDD......#
#.............b#
#SS...........c#
#o...........cc#
################
```

Kamenná dlažba a kamenné zdi. Pracoviště (viz inventar-a-vyroba, Dílna): `W` pracovní stůl hrdiny (1 až 2, 1, opravy a tabule zakázek, tabule visí na zdi nad ním), `U` rám a `v` káď na vydělávání kůže (1 až 3, 4), `S` šicí stůl (1 až 2, 7), `F` výheň (11 až 12, 1), `O` pec (13 až 14, 1, vaření, společný komín s výhní), `K` kovadlina (11 až 12, 4, tažení drátu a navíjení prstenů). Dál `D` Luborův stůl s knihou zakázek (6 až 8, 4 až 5), Lubor stojí za ním na (7, 3), `g` brus, `x` bedna s rudou, `l` polena, `e` sud s vodou, `o` stolička, na zdi nářadí, okno a svícen, `+` dveře (8, 0). Od dne 2 je dílna otevřená celý den a Lubor je v ní celý den (rozhodl uživatel 7. 12. 2026). Den 1 jsou dveře zavřené, kromě úvodní prohlídky. Enter u pracoviště otevře jeho nabídku.

### Skrytý kout goblina (kout_goblina, 10 x 8)

```
##########
#bb.L.SS.#
#.......c#
+...TT...#
#..xFF...#
#j......a#
#.bb...LL#
##########
```

Udusaná hlína se slámou a stěny ze srubu. `S` Pištíkovo lože ze slámy, `L` hromádky lupu, `T` a `F` stolek se stoličkou `x`, `b` bedny a pytle, `c` svíčky, `j` džbán, `a` jablka, Pištík stojí na (5, 2), `+` dveře (0, 3) vedou do uličky vedle dílny. Kout je zavřený do úkolu 4 (Pištík ho otevře po předání balíku). Od té doby je otevřený a nabízí výkup rudy.

## Pohyb postav podle části dne

Den nemá hodiny, rozlišují se dvě části: **ráno** (od probuzení do vstupu do dolů) a **večer** (od odevzdání normy do spánku). **Přes den** (v dolech) postavy na nádvoří nejsou důležité.

| Postava | Ráno | Večer |
|---|---|---|
| Valek | kancelář (5, 1) | kancelář (5, 1), obřady Š2 a Š5 u Hřmotného kamene v oblasti 1 (44, 12) |
| Grim | před okénkem skladu (32, 6) | tamtéž (přebírá normu a ocasy) |
| Jirka | jídelna (7, 4), po úvodu u studny | nádvoří u studny (17, 12) |
| Dorgan | lavička (4, 12) | lavička (4, 12) |
| Hruboš | východ nádvoří (32, 14) | (32, 14) |
| Lubor | dílna (7, 3) od dne 2, den 1 jen při úvodní prohlídce | dílna (7, 3) |
| Hanuš | ubikace, lůžko (3, 5), od dne 5 | ubikace |
| Pištík | skrytý kout (5, 2), po úkolu 4; při úkolu 4 stojí v zapadlém koutě v oblasti 1 (13, 25) | skrytý kout |
| Stráže | (17, 1) a (22, 1) u brány, jedna u mříže tunelu (38, 10) při úkolu 5 | totéž |

Hrdina večer smí do dolů znovu (obřady Š2 a Š5). Oblast se při vstupu obnoví jako vždy.

## Doly: pravidla společná pro všechny oblasti

- **Tři oblasti jdou za sebou** (viz design-dokument, Těžební oblasti). Z nádvoří se vchází do oblasti 1, z oblasti 1 hlídanou štolou do oblasti 2 a z ní hlídanou štolou do oblasti 3. Stráž stojí vedle průchodu. Hrdina bez potřebné úrovně těžby (4, pak 7) se vrátí s hláškou a doporučením.
- **Rozmístění ložisek:** 6 v každé oblasti, nejméně 6 dlaždic od vstupu, rozprostřená po různých částech (ne všechna u sebe), každé u stěny s volnou dlaždicí vedle.
- **Skupiny nepřátel na mapě:** 2 v oblasti 1, 3 v oblasti 2, 4 v oblasti 3. Každá stojí v prostoru, ne v úzké chodbě, takže se dá obejít. Složení skupiny se losuje při vstupu podle tabulky (design-dokument). Do Blesku jen 1 nepřítel.
- **Obnova:** při každém vstupu do oblasti se obnoví všechna ložiska a všechny skupiny na výchozích místech.
- **Houby (od 7. 12. 2026):** sběrné Jeskynní hřiby a Svítivky rostou na volné podlaze, každý den jinde, sebraná houba vyroste až další den. Dekorativní houby v dolech nejsou (viz inventar-a-vyroba, Houby).
- **Vstup a výstup:** místo příchodu je označené `@`. Hráč tam stojí hned po vstupu a výstupem je krok na dlaždice `@` zpět.
- **Úkolové body:** vidět jen při aktivním úkolu (tabulka v sekci Úkolové body a přechody).

## Oblast 1: Horní štoly (doly_1, 48 x 28)

Začátečnická oblast hned za branou. Hlavní sál uprostřed, chodby k jeskyním do čtyř stran. Bezpečná a přehledná, hráč se tu naučí těžbu a útěk před krysou.

```
################################################
####......######################################
####.Y....######................################
####......######..v.............################
######..####q................v..################
######..####.........R..........##########GG####
######..########................##########..####
######..########................##########..####
######..########................##########..####
######..##############....################..####
###........###########P..P################..####
###........###########....##############.......#
###........###########....##############.....H.#
###........###########....##############.......#
###........###....................######.......#
###..v.....###....................######.......#
###........###..v.................######.......#
###.........................R..................#
###............................................#
###........###.................v..######....v..#
##############....................######.......#
##############....................##############
######################....######################
##########.....#######....######################
##########.....#######....######################
##########.B..............######################
##########................######################
##########.....#######.@@.######################
```

Legenda: `#` skála, `.` podlaha, `v` ložisko, `R` strážní bod skupiny nepřátel, `@` místo příchodu (vstup z nádvoří), `G` hlídaná štola do oblasti 2 (těžba 4), `H` Hřmotný kámen (Š2 a Š5), `Y` Šeptající žíla (Š1), `q` skrytý Dorganův krumpáč (úkol 1), `B` balík pro pašeráka (úkol 4), `P` podpěry (úkol 6).

**Části:**
- **Vstupní chodba** (x 22 až 25, y 22 až 27) vede z nádvoří do **hlavního sálu** (x 14 až 33, y 14 až 21). V sále je ložisko (16, 16) a (31, 19) a první skupina krys (28, 17).
- **Severní jeskyně** (x 16 až 31, y 2 až 8) je přes chodbu (x 22 až 25, y 8 až 13) s podpěrami `P` (22, 10) a (25, 10). Ložiska (18, 3) a (29, 4), druhá skupina (21, 5). Na západě malá nika (x 12 až 15, y 4 až 5) s Dorganovým krumpáčem na (12, 4).
- **Západní jeskyně** (x 3 až 10, y 10 až 19) je přes chodbu (x 6 až 13, y 17 až 18), ložisko (5, 15). Z ní vede **slepá chodba** (x 6 až 7, y 3 až 9) do výklenku (x 4 až 9, y 1 až 3) se **Šeptající žílou** na (5, 2). Žíla se objeví od rána dne 3 (viz pribeh-kapitola-1, Zvrat).
- **Východní jeskyně** (x 40 až 46, y 11 až 20) je přes chodbu (x 34 až 41, y 17 až 18), ložisko (44, 19), **Hřmotný kámen** (45, 12) u východní stěny. Z ní vede chodba (x 42 až 43, y 5 až 10) na hlídanou štolu do oblasti 2 na (42 až 43, 5).
- **Zapadlý kout** (x 10 až 14, y 23 až 27) na jihozápadě je slepý. Stojí tu balík `B` (11, 25) a při úkolu 4 Pištík (13, 25).
- **Šest ložisek:** (16, 16), (31, 19), (18, 3), (29, 4), (5, 15), (44, 19). Nejdál od vstupu je (18, 3), od brány ze vstupní chodby asi 30 dlaždic.

## Oblast 2: Střední štoly (doly_2, 56 x 32)

Od těžby 4. Větší, tmavší, krysy po třech a velké krysy. Je tu Tichý kámen pro úkol Š4 a bylinka pro úkol 3.

```
########################################################
########################################################
########...............#########.....................###
##.....................#########..v..................###
##.T...................#########.......................G
##.....................#########........R..............G
########...............#########..................v..###
########...............#########.....................###
##################..############.....................###
##################..######################....##########
##################..######################....##########
##################..######################....##########
##################..######################....##########
##################..######################....##########
##################..######################....##########
##################..######################....##########
##############...........#################....##########
##############...........#################....##########
##############..v........###########.................###
##############...........###########..v..............###
##############...........###########.................###
##############....R..................................###
##############..............................R......v.###
##############...........###########.................###
##############.........v.###########.................###
##############...........###########.................###
##############...........#########################....##
##################..##############################....##
##################..##############################....##
############.............#########################....##
############....h........#########################....##
############.............#########################.@@.##
```

Legenda: `v` ložisko, `R` strážní bod skupiny, `@` místo příchodu z oblasti 1, `G` hlídaná štola do oblasti 3 (těžba 7), `T` Tichý kámen (Š4), `h` léčivá bylinka (úkol 3).

**Části:**
- **Vstupní chodba** (x 50 až 53, y 26 až 31) v jihovýchodním rohu vede do **jihovýchodního sálu** (x 36 až 52, y 18 až 25), ložiska (38, 19) a (51, 22), skupina (44, 22).
- **Západní chodba** (x 24 až 35, y 21 až 22) vede do **jihozápadní jeskyně** (x 14 až 24, y 16 až 26), ložiska (16, 18) a (23, 24), skupina (18, 21). Odtud chodba na jih (x 18 až 19, y 27 až 29) do **vlhké jeskyně** (x 12 až 24, y 29 až 31) s bylinkou na (16, 30).
- **Severní chodba** (x 42 až 45, y 9 až 17) vede do **severní jeskyně** (x 32 až 52, y 2 až 8), ložiska (34, 3) a (50, 6), skupina (40, 5). Z východního konce hlídaná štola do oblasti 3 na (55, 4 až 5).
- **Severozápadní větev:** z jihozápadní jeskyně chodba (x 18 až 19, y 8 až 15) do **severozápadní jeskyně** (x 8 až 22, y 2 až 7) a dál nika (x 2 až 7, y 3 až 5) s **Tichým kamenem** na (3, 4). Kámen je ložisko, které nedá rudu a dá se vytěžit jen jednou (Š4).
- **Šest ložisek:** (38, 19), (51, 22), (16, 18), (23, 24), (34, 3), (50, 6).

## Oblast 3: Hluboké chodby (doly_3, 60 x 34)

Od těžby 7, doporučená úroveň postavy 5 s Bouří. Velké sály, krysí strážci, nejlepší ruda. Je tu skrýš pro úkol 8.

```
############################################################
############################################################
##########.................###########....................##
##########..v..............###########..v...........R.....##
##@........................###########....................##
##@........................###########....................##
##########........R........#####################....########
##########.................#####################....########
##########.................#####################....########
##########.................#####################....########
##########.................#####################....########
#################....###########################....########
#################....###########################....########
#################....###########################....########
#################....####################................###
#################....####################................###
#################....####################..............v.###
########.......................##########................###
########.....................v.##########................###
#....###.......................##########................###
#.S..Z.........................##########.......R........###
#....Z...................................................###
#....###............R....................................###
########.......................##########................###
########.......................##########................###
########.v.....................##########................###
########.......................##########................###
#########################################..v.............###
#########################################................###
############################################################
############################################################
############################################################
############################################################
############################################################
```

Legenda: `v` ložisko, `R` strážní bod skupiny, `@` místo příchodu z oblasti 2 (vlevo nahoře), `S` skrýš (úkol 8), `Z` sesuv, který skrýš zavaluje a otevře se při aktivním úkolu 8.

**Části:**
- **Vstup** (x 2 až 9, y 4 až 5) vede do **severozápadní jeskyně** (x 10 až 26, y 2 až 10), ložisko (12, 3), skupina (18, 6).
- **Jižní chodba** (x 17 až 20, y 11 až 16) vede do **velkého sálu** (x 8 až 30, y 17 až 26), ložiska (9, 25) a (29, 18), skupina (20, 22). Ze západního konce sálu vede chodba (x 5 až 7, y 20 až 21) k **sesuvu** `Z` na (5, 20 až 21) a dál do skrýše (x 1 až 4, y 19 až 22) se **skrýší** na (2, 20), kde je Pevný krumpáč a zlomek pečeti.
- **Východní chodba** (x 31 až 40, y 21 až 22) vede do **východního sálu** (x 41 až 56, y 14 až 28), ložiska (43, 27) a (55, 16), skupina (48, 20). Odtud chodba na sever (x 48 až 51, y 6 až 13) do **dlouhé galerie** (x 38 až 57, y 2 až 5), ložisko (40, 3), skupina (52, 3).
- **Šest ložisek:** (12, 3), (9, 25), (29, 18), (43, 27), (55, 16), (40, 3).

## Dungeon (scéna dungeon, 72 x 28)

Dungeon se otevře tunelem na východní zdi nádvoří při aktivním úkolu 5. Jedna dlouhá trasa zleva doprava, bez odboček, aby hráč nezabloudil. Je to závěrečná zkouška: tři místnosti velkých krys (jedna se dvojicí) a na konci hnízdo Krysí matky.

```
########################################################################
########################################################################
########################################################################
########################################################################
########################################################################
########################################################################
#############################...........################################
#############################...........##################............##
##############..........#####...........####..........####............##
##############..........#####...........####..........####............##
##############..........#####.....r.....####..........####............##
##############..........#####.........................####.r..........##
##############..........#####.......r............r.....................P
#@.................r....................####................M..........P
#@......................................####..........####............##
##############..........#####...........####..........####.r..........##
##############..........#####...........####..........####............##
##############..........#####...........####..........####............##
##############..........##################################............##
##############..........################################################
########################################################################
########################################################################
########################################################################
########################################################################
########################################################################
########################################################################
########################################################################
########################################################################
```

Legenda: `@` příchod z nádvoří (vlevo), `r` velká krysa (samostatný strážní bod), `M` Krysí matka (ASCII plánek je bez strážců, ti jsou popsaní níže), `P` průvan (stará chodba ven za hnízdem).

**Části:**
- **Vstupní chodba** (x 1 až 13, y 13 až 14).
- **Místnost 1** (x 14 až 23, y 8 až 19): 1 velká krysa na (19, 13).
- **Místnost 2** (x 29 až 39, y 6 až 17): **dvojice** velkých krys na (34, 10) a (36, 12), spojí se do jednoho boje.
- **Průchod mezi místnostmi 2 a 3:** dva Krysí strážci na (41, 11), jeden boj (od 6. 12. 2026, rozhodl uživatel).
- **Místnost 3** (x 44 až 53, y 8 až 17): 1 velká krysa na (49, 12).
- **Průchod před hnízdem:** dva Krysí strážci na (55, 12), jeden boj (od 6. 12. 2026).
- **Hnízdo** (x 58 až 69, y 7 až 18): Krysí matka na (60, 13) a její dvě velké krysy (59, 11) a (59, 15), jeden boj s tvorem 1 + 2 (viz postavy-a-nestvury).
- **Průvan** (x 70 až 71, y 12 až 13) za hnízdem je stará chodba ven. Po porážce Krysí matky je průchod volný, ale hrdina jím neodchází. Valek ho při propuštění zmíní (viz pribeh-kapitola-1, Konec kapitoly) a hrdina odchází hlavní branou.
- Velké krysy i strážci se obnoví při každém vstupu. Krysí matka se po porážce už neobjeví. Kolaps nebo prohra: stráže hrdinu vynesou do ubikace (stejně jako v dolech).

## Úkolové body a předměty

Všechny úkolové body se ukážou jen při aktivním úkolu a nejdou prodat ani zahodit (viz pribeh-kapitola-1, Úkoly).

| Úkol | Kde | Souřadnice | Poznámka |
|---|---|---|---|
| Š1 Šeptající střep | doly_1, Šeptající žíla | (5, 2) | od rána dne 3, jednou, nedá rudu |
| Š2 Hlas ducha blesků | doly_1, Hřmotný kámen | (45, 12) | večer, 3 energie nasloucháním, Valek (44, 12) |
| Š4 Kámen pro ducha | doly_2, Tichý kámen | (3, 4) | ložisko bez rudy, jednou |
| Š5 Zkouška bouře | doly_1, Hřmotný kámen | (45, 12) | večer, Valek poblíž (44, 12) |
| 1 Ztracený krumpáč | doly_1, nika | (12, 4) | Dorganův krumpáč, leží jen při aktivním úkolu |
| 3 Nemocný spoluvězeň | doly_2, vlhká jeskyně | (16, 30) | léčivá bylinka |
| 4 Balík pro pašeráka | doly_1, zapadlý kout | (11, 25) | balík, Pištík osloví hrdinu na (13, 25) |
| 6 Podpěry pro štolu | doly_1, chodba | (22, 10) a (25, 10) | podpěry jsou jen vizuálně popraskané, cihly se odevzdávají Valekovi, po splnění jsou nové |
| 7 Hlášení o škůdcích | doly_2, skupiny | | ocasy velkých krys se nosí Grimovi |
| 8 Stopa po předchozím vězni | doly_3, skrýš | (2, 20) | sesuv (5, 20 až 21) zmizí při aktivním úkolu, v kapse Pevný krumpáč a zlomek pečeti |
| 5 Krysí hnízdo v tunelu | nadvori, mříž; dungeon | (39, 11 až 12) | mříž se otevře při aktivním úkolu |

## Přechody mezi mapami

| Z | Spouštěč | Do | Příchod | Podmínka |
|---|---|---|---|---|
| nadvori | dveře (6, 5) | kancelar | (6, 7) | |
| kancelar | dveře (6, 8) | nadvori | (6, 6) | v úvodu zamčené |
| nadvori | dveře (6, 18) | ubikace | (10, 1) | |
| ubikace | dveře (10, 0) | nadvori | (6, 17) | |
| nadvori | dveře (16, 18) | jidelna | (9, 1) | |
| jidelna | dveře (9, 0) | nadvori | (16, 17) | |
| nadvori | dveře (24, 18) | dilna | (8, 1) | jen večer po odevzdání normy a při úvodní prohlídce ve dni 1 |
| dilna | dveře (8, 0) | nadvori | (24, 17) | |
| nadvori | průchod (31, 21) | kout_goblina | (1, 3) | po úkolu 4 |
| kout_goblina | dveře (0, 3) | nadvori | (30, 21) | |
| nadvori | brána (18 až 21, 0) | doly_1 | (23 až 24, 27) | |
| doly_1 | spodní okraj (22 až 25, 27) | nadvori | (19 až 20, 1) | |
| doly_1 | štola (42 až 43, 5) | doly_2 | (51 až 52, 31) | těžba 4 |
| doly_2 | spodní okraj (50 až 53, 31) | doly_1 | (42 až 43, 6) | |
| doly_2 | štola (55, 4 až 5) | doly_3 | (2, 4 až 5) | těžba 7 |
| doly_3 | okraj (2, 4 až 5) | doly_2 | (54, 4 až 5) | |
| nadvori | mříž (39, 11 až 12) | dungeon | (1, 13 až 14) | úkol 5 aktivní |
| dungeon | okraj (1, 13 až 14) | nadvori | (38, 11 až 12) | |

## Poznámky pro Claude Code

- **Claude Code už udělal tři oblasti** (viz deník, čtvrté kolo). Tento dokument je cíl, ne příkaz všechno přestavět. Nejdřív porovnat, co v kódu už je (rozměry, počty ložisek a skupin, přechody), a doplnit nebo upravit, co chybí. Závazné jsou **počty** (6 ložisek, 2, 3 a 4 skupiny), **vstupní podmínky** (těžba 4 a 7), **úkolové body a jejich oblasti** a **přechody**. Přesné tvary jeskyní a souřadnice jsou návrh a lze je upravit, když to dobře ladí.
- **Doporučený postup:** ASCII mapy v tomto dokumentu uložit jako textové soubory (například `data/maps/doly_1.txt`) a z nich generovat TileMap a značky (ložiska, skupiny, spouštěče). Mapy se pak dají snadno upravit a testovací robot (test_playthrough) je může číst. Alternativa je malovat scény v editoru Godotu a ASCII brát jako předlohu.
- **Značky v mapě** (strážní body, ložiska, spouštěče) jako `Marker2D` nebo pojmenované objekty, aby šly vypnout (úkolové body) a obnovit (při vstupu).
- **Výška stěn a pohled shora:** balíček Ninja Adventure má tmavou dlažbu jako stěnu a hlínu jako podlahu (viz design-dokument, Grafika). Chybějící dlaždice (podpěry, sesuv, studna, mříž) dokreslí Claude.
- **Kamera:** sleduje hrdinu, na okraji mapy se zastaví, malé interiéry se vystředí. Při přechodu 0,3 s ztmavení.

## Otevřené otázky

1. Přesné tvary jeskyní jsou první návrh a v kódu se mohou změnit. Důležitá je přehlednost: hráč nesmí zabloudit v oblasti 1 a 2 a chce mít jasné, kde je východ.
2. Zda mají ložiska i skupiny nepřátel v oblastech pevná místa (jak tu), nebo se mají losovat z okruhu míst. Návrh: pevná místa jsou jednodušší na testování a úkoly, losuje se jen složení skupiny.
3. Sklad vedoucího směny nemá interiér. Pokud bude později potřeba (Grim uvnitř, regály), je to nová scéna `sklad`.
4. Hřmotný kámen je v oblasti 1 a večerní obřady se tu dělají po odevzdání normy. Hráč tedy večer znovu vstupuje do dolů a oblast se obnoví. Je to v pořádku (nic se tím neztratí), ale je to výjimka z rytmu dne.
