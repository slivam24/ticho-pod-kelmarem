# Ticho pod Kelmarem: design dokument

Stav: koncept v0.1 (3. 12. 2026), srovnáno se stavem hry 6. 12. 2026. Živý dokument, vyplňujeme postupně. Položky označené [OTEVŘENÉ] čekají na rozhodnutí.

## Vize

Příběhové RPG v pixel artu, pohled shora, vizuálně blízké původním Pokémonům a Stardew Valley. Hra se vydává po kapitolách, první kapitola se odehrává v dolech.

## Pilíře

1. Příběh a svět vedou hráče, ne grind.
2. Rozvoj postavy je cítit (staty, schopnosti, předměty).
3. Malé, srozumitelné systémy. Raději málo mechanik dobře než mnoho napůl.
4. Každá kapitola je hratelná a uzavřená sama o sobě.

## Právní rámec

Rozhodnutí: hra používá vlastní svět, jména, postavy, texty a grafiku. Nic se nepřebírá z chráněných děl.

## Herní smyčka (návrh)

Prozkoumat oblast, mluvit s postavami, přijmout úkol, bojovat nebo těžit, získat zkušenosti a předměty, vylepšit postavu, posunout příběh.

## Kapitola 1: doly

Rozsah vertical slice kapitoly: jedna výchozí vesnice, doly (bez hlubších pater), 3 až 5 úkolů, základní boj, sběr a těžba, dungeon s bossem na konci.

Výchozí premisa (rozhodnuto 3. 12. 2026): hlavní postava zemřela v reálném světě a objevila se jako vězeň ve fantasy světě (žánr isekai). Pracuje v dolech a každý den musí odevzdat určité množství rudy, které závisí na její úrovni těžby.

Cíl kapitoly (rozhodnuto 3. 12. 2026): hrdina získá dostatečnou reputaci, projde dungeon a je podmíněně propuštěn z vězení. Musí strávit zkušební dobu v okolí vedlejší vesnice a nesmí dělat problémy, tím začíná druhá kapitola. Chce zjistit, jak se do vězení dostal. Útěk z vězení nebude, propuštění je příběhový postup. Podrobný příběh: soubor pribeh-kapitola-1.

Dungeon: hrdina ho nesmí najít příliš brzy. O dungeonu hrdinu informuje spoluvězeň nebo předák věznice poté, co hrdina dosáhne potřebné reputace (rozhodnuto 3. 12. 2026). Tím se odemkne úkol k jeho objevení. Práh reputace: +50 u zaměstnanců (předák) nebo +40 u spoluvězňů (starý trpaslík), rozhodnuto 3. 12. 2026.

Podrobná dějová linka, postavy, názvy a mapa dolů: viz soubor pribeh-kapitola-1.

## Svět

Vlastní fantasy svět (rozhodnuto 3. 12. 2026), ne hra ve hře. Země Kelmar. Věznice a důlní tábor Kamenná brána, doly Doly Zlomené žíly, vedlejší vesnice Dolní Brod (rozhodnuto 3. 12. 2026). Mapa dolů a jména postav: soubor pribeh-kapitola-1.

## Hlavní postava

- Třída: šaman (rozhodnuto 3. 12. 2026)
- Na začátku: **žádní duchové** a žádné šamanské schopnosti, jen Úder krumpáčem (zvrat, zadal uživatel 5. 12. 2026). Šamanem ho udělá předák Valek: Léčení a Meditace ve dni 3, Blesk ve dni 5, Bouře od úrovně 5 (viz pribeh-kapitola-1, sekce Zvrat)
- Později: totem a elementálové
- Jméno: Tomáš Varn (rozhodnuto 3. 12. 2026). Jiné jméno z "reálného světa" nebude.

## Mechaniky (základ)

- Pohyb po mřížce, pohled shora
- Dialogy a úkoly
- Boj: tahový, jako Pokémoni (viz sekce Boj)
- Postava: základní staty, úroveň, schopnosti
- Inventář, vybavení a opotřebení, výroba, vaření a zakázky (UI, itemy a minihry viz soubor inventar-a-vyroba), těžba surovin (minihra, viz sekce Těžba)
- Ukládání: automaticky každý den, ruční ukládání v ubikacích. V nastavení obtížnosti půjde povolit ukládání kdykoli. Úvodní menu, pozice a pauza viz denik-rozhodnuti (Úvodní menu a ukládání).
- Ovládání: klávesnice i gamepad (rozložení gamepadu viz denik-rozhodnuti, Vylepšení hratelnosti)
- **Menu hrdiny má šest záložek** (stav 6. 12. 2026): Batoh, Postava, Staty, Schopnosti, Úkoly, Deník. Přepínají se Q / E (gamepad LB / RB).
  - **Staty** (rozhodl uživatel 6. 12. 2026): všechny hodnoty hrdiny na jednom místě, tedy tělo (život, energie, mana, obrana, dovednost), šest vlastností, práce (těžba, zóna těžby, výroba) a reputace. Po najetí na hodnotu hra ukáže, z čeho se skládá (základ, vlastnost, úrovně, body, vybavení, jídlo) a co dělá.
  - **Úkoly** mají sledovaný úkol se šipkou k cíli. **Deník** drží posledních 80 řádků rozhovorů.
  - **Mapa místa** je na M (gamepad Back), rychlé lektvary na 1, 2 a 3.
- **Popis předmětu má jednotnou šablonu** (rozhodl uživatel 6. 12. 2026). Nahoře je „Účinek“, tedy co předmět dělá se statistikami (obrana, zóna, těžba, energie, mana, vlastnosti, léčení, nasycení). U kusu v batohu následuje porovnání s nasazeným, potom kvalita a odolnost a nakonec krátký popis bez čísel. Čísla se v textu popisu neopakují, hra je skládá z dat předmětu.
- **Texty se musí vejít** (rozhodl uživatel 6. 12. 2026): automatický test (test_text_fit) projde všechny obrazovky a texty a v pixelech hlídá, že se každý vejde na své místo. Pouští se po každé změně textů nebo rozhraní.

## Boj

- Tahový, jako Pokémoni (rozhodnuto 3. 12. 2026).
- Menu tahu: Schopnost, Předmět, Útěk. Útok i schopnosti ducha jsou jedna volba "Schopnost".
- Hráč se učí schopnosti postupně a může jich znát třeba 10. Do boje si před bitvou vybere 4 (jako 4 útoky u Pokémonů). Stejné omezení na 4 schopnosti platí i pro nepřátele. V kapitole 1 má hráč na začátku jen Úder, pět schopností má až po úkolu Š5 (od úrovně 5) a do boje bere čtyři (viz Duchové a schopnosti).
- Každá schopnost má tři ceny: energie, mana a cooldown. Nekouzelná schopnost má cenu many 0. Cooldown mají všechny schopnosti. Ceny jednotlivých schopností: viz Duchové a schopnosti. Obnova zdrojů: viz sekce Energie a mana.
- **Energie za schopnost: každá schopnost stojí 1 energii**, kouzla k tomu manu (rozhodnuto 3. 12. 2026, původně podle stupně schopnosti, od 5. 12. 2026 viz Duchové a schopnosti). Důvod: každý tah stojí stejně energie, počítání je jednoduché a platí, že při 0 energii hrdina usne. Zvažovali jsme kouzla jen za manu (šlo by kouzlit i s 0 energií) a energii rovnou stupni (dvě rostoucí ceny najednou). Od 5. 12. 2026 je výjimkou Úder krumpáčem za 2 energie a Meditace za 0 (viz Duchové a schopnosti).
- **Útěk z boje: d20 + Obratnost ≥ obtížnost podle nepřítele**, neúspěch stojí tah (základ rozhodnuto 3. 12. 2026, obtížnost podle nepřítele zadal uživatel 5. 12. 2026, čísla Claude). Obtížnost je podle nejsilnějšího nepřítele ve skupině: **krysa 5, velká krysa 10, Krysí strážce 12, Krysí matka 14**. Hrdina s Obratností +2 uteče před krysou v **90 %**, před velkou krysou v 65 %, před strážcem v 55 % a před Krysí matkou v 45 %. Po úspěšném útěku boj končí bez zkušeností a kořisti a skupina zmizí z mapy do dalšího vstupu do oblasti. Důvod: v prvních dnech má hráč jen Úder (viz Duchové a schopnosti, Boj bez ducha), takže útěk před krysami je správná volba a musí být spolehlivý. Zvažovali jsme jednotných 10 (před krysou jen 65 %, útěk by první dny selhával) a automatický útěk před krysami (hráč by o boj nikdy nepřišel).
- **Pořadí tahů: iniciativa d20 + Obratnost**, hodí se jednou na začátku boje a platí celý boj (rozhodnuto 3. 12. 2026, podle SRD). Důvod: trocha napětí, krysa může občas začít. Zvažovali jsme pořadí jen podle Obratnosti bez hodu (předvídatelné) a hrdinu vždy prvního (Obratnost by ztratila účel).
- **Zásah:** d20 + modifikátor + bonus dovednosti ≥ Obrana cíle. Hod 20 je kritický zásah (kostky poškození dvakrát), hod 1 vždy mine (podle SRD).
- **Prohra (0 životů nebo 0 energie):** hrdina usne jako při kolapsu a krysa mu ukradne polovinu nesené rudy (viz Průběh dne). Z dolů a tunelu ho stráže odnesou do ubikace.
- V kapitole 1 hrdina bojuje sám. Systém se ale od začátku staví pro skupiny (v budoucnu totem, elementálové a spojenci), tedy s více bojovníky na obou stranách.
- Setkání: nepřátelé jsou někde vidět na mapě. Když k nepříteli (krysa) hrdina dojde, spustí se boj. Boj může začít i znenadání při těžbě.
- Těžba je minihra. Po jejím dokončení může na hrdinu zaútočit krysa a spustí se boj.
- Nepřátelé v dolech: zatím jen krysy. Hlubší patra nebudou. Před koncem kapitoly hrdina objeví dungeon s velkými krysami a bossem (později lze přidat další tvory).
- Ostatní vězni jsou v dolech neutrální. Boj mezi vězni v dolech je zakázán a jeho porušení by stálo velkou ztrátu reputace (u koho, [OTEVŘENÉ]).

## Reputace

- Reputace u zaměstnanců věznice: je potřebná k podmíněnému propuštění z vězení (následuje zkušební doba ve vedlejší vesnici). Ovlivňuje také náhodné události ve věznici a ceny nákupů.
- Reputace u spoluvězňů: když hrdina není oblíbený, dějí se mu příkoří od spoluvězňů.
- Boj mezi vězni by byl zajímavou mechanikou reputací, ale s velkou ztrátou reputace.
- Škála: −100 až +100 (zatím jako maximum). Čísla držíme malá, běžné akce dávají nebo berou +1 či −1.
- Možné zdroje reputace (návrh): odevzdání normy rudy, pomoc spoluvězňům, poslušnost, úplatky, donášení stráží. Donášení by zvedalo reputaci u zaměstnanců a snižovalo ji u spoluvězňů.

Rozhodnuto 3. 12. 2026 (tabulka žebříčku: Sheets artifact "Ticho pod Kelmarem: žebříček reputace"):

- **Akce u zaměstnanců:** splnění normy +1, nesplnění −1, pomoc strážím +1, donášení +2, úplatek −1 (levnější ceny), černý trh přistižený −5. Zakázka na výrobu od stráží (od 5. 12. 2026, viz inventar-a-vyroba): splnění v limitu +2, kus kvality Normální +3, nesplnění −2.
- **Kořist z krys a ocasy pro stráže (rozhodl uživatel 4. 12. 2026):** z krys padají krysí ocasy a kožichy. Ocas odevzdaný strážím zvýší reputaci u zaměstnanců (pomoc strážím +1 za ocas). Z kožichů si hrdina později něco vyrobí, zatím je jen sbírá. Čísla rozhodl Claude na pokyn uživatele, lze změnit: krysa ocas 50 %, kožich 50 %, maso 40 %; velká krysa ocas vždy, kožich vždy, maso 80 %; Krysí matka nic navíc (od 5. 12. 2026 kožich zvýšen z 30 a 50 % a přibylo maso, protože kůže je potřeba na výrobu a zakázky, viz inventar-a-vyroba). Ocasy bere **vedoucí směny Grim Taler** (od 5. 12. 2026, původně předák Valek), bez omezení počtu, spolu s denní normou při večerním odevzdání. Ocasy, kožichy ani maso nejdou prodat.
- **Ranní události u vězňů (zadání uživatel 4. 12. 2026, obsah a čísla rozhodl Claude, lze změnit):** po spánku v posteli přijde se šancí 70 % jedna náhodná událost s volbou. Je to hlavní zdroj reputace u spoluvězňů. Když hrdina na volbu nemá (ruda, mana, energie), nic se nezmění.
  - Vězeň nestihl normu a prosí o 2 rudy: dát (vězni +3), odmítnout (vězni −1).
  - Svalovci šikanují nováčka: zastat se (životy −3, vězni +2), nevšímat si (vězni −1).
  - Zraněný vězeň: ošetřit kouzlem za 2 many (vězni +3; volba je dostupná až po úkolu Š1, před tím jen zavolat stráže), zavolat stráže (stráže +1, vězni −1).
  - Ukradený chleba: vzít vinu (vězni +3, stráže −2), mlčet (nic), prozradit starce (stráže +2, vězni −3).
  - Krysa v ubikaci: chytit za 1 energii (vězni +2, krysí ocas a krysí maso), spát dál (nic).
  - Dopis od dcery: přečíst (vězni +2), nemám čas (nic).
  - Důvod: robot (test_playthrough) bez nich dohrál kapitolu až za 112 dní a +40 u vězňů nešlo vůbec. S ocasy a událostmi ji dohraje za 41 dní, i když se krysám spíš vyhýbá.
- **Akce u spoluvězňů:** pomoc se splněním jejich úkolu +2, donášení −3, boj −20, kradení −5. Zakázka na výrobu od spoluvězně: splnění +2, kus kvality Normální +3, nesplnění −2.
- **Stálý efekt u zaměstnanců (každých 10 bodů):** ceny nákupů a výkup rudy se mění o 5 % (strop ±25 %).
- **Události u zaměstnanců:** −40 a méně přepadové kontroly a zabavení části zásoby, −30 horší úkoly a přísná kontrola normy, −20 častější kontroly a úřední jednání, −10 ignorace; +10 občas bonus k jídlu, +20 lepší jídlo v jídelně, +30 mírnější kontrola normy a tipy, +40 předák naznačí práci navíc, +50 předák nabídne dungeon.
- **Události u spoluvězňů:** −40 obcházejí a nechtějí obchodovat, −30 rival schová krumpáč (energie navíc), −20 rival krade rudu, −10 posměšky; +10 zdraví a radí k těžbě, +20 drby a nové dialogy, +30 goblin dává slevu na černém trhu, +40 starý trpaslík mluví o dungeonu (druhá cesta).
- **Jídlo a spoluvězni:** −40 a méně otrava do rána (stav otrava), −20 pokažené jídlo (−1 k náhodné vlastnosti do rána), +20 někdo hlídá vaše jídlo a zabrání sabotáži, +40 kamarád dá lepší jídlo (+1 k vlastnosti do rána).
- **Propuštění:** potřeba +50 u zaměstnanců a dokončené úkoly 1 až 4 (od 5. 12. 2026 navíc šamanské úkoly Š1 až Š5, viz pribeh-kapitola-1). Reputace u spoluvězňů propuštění neovlivní. Ve hře navíc úkol 5 (projít dungeon), rozhodnuto 4. 12. 2026, viz pribeh-kapitola-1.
- **Dungeon:** informace přijde od předáka při +50 u zaměstnanců, nebo od starého trpaslíka při +40 u spoluvězňů.
- **Charisma zvětšuje kladný zisk reputace (rozhodl uživatel 7. 12. 2026, číslo Claude):** +10 % za bod, zlomky se sčítají (s Charismou +3 dá deset zisků po 1 bodu celkem 13). Ztráty Charisma nemění. Hláška ukazuje skutečný zisk.
- **Černý trh a donášení (rozhodl uživatel 7. 12. 2026):** když hrdina v úkolu 4 odnese balík strážím (vězni −3), Pištík s ním přestane obchodovat, dokud reputace u vězňů nestoupne o 20 nad hodnotu po donesení.

Upřesnění pro hru: rozhodnuto 4. 12. 2026 (rozhodl Claude na pokyn "když chybí rozhodnutí, rozhodni", lze změnit):

- **Stupeň = reputace / 10**, zaokrouhleno k nule (−4 až +5 u zaměstnanců, −4 až +4 u spoluvězňů). Události platí od svého stupně dál, například −40 platí i pro −60.
- **Při změně stupně se ukáže hláška**, co nový stupeň znamená. Hráč tak ví, co získal nebo ztratil, i když jde jen o změnu dialogů.
- **„Občas“ znamená 50 %.** Náhodné události se losují ráno po probuzení a u jídla. Důvod: jedna šance pro všechno se snadno pamatuje a je dost častá, aby ji hráč cítil.
- **Ráno:**
  - Zaměstnanci −40: přepadová kontrola zabaví čtvrtinu rudy (nejméně 1 kus, pokud nějakou má).
  - Spoluvězni −20: rival ukradne 2 rudy.
  - Spoluvězni −30: rival schová krumpáč, první žíla dne stojí o 1 energii víc.
- **Norma:** zaměstnanci −30 přísná kontrola (+1 ruda), +30 mírnější kontrola (−1 ruda, nejméně 1).
- **Jídlo:**
  - Zaměstnanci +10: občas +1 energie navíc. Od +20 vždy +2 energie navíc (lepší jídlo).
  - Spoluvězni −40: občas otrava. Jídlo nic nedá a stojí 3 životy (hrdina neklesne pod 1).
  - Spoluvězni −20: občas pokažené jídlo, −1 k náhodné vlastnosti do rána. Od −40 se losuje, jen když nepřišla otrava.
  - Spoluvězni +40: občas kamarád dá lepší jídlo, +1 k náhodné vlastnosti do rána.
  - **Kamarád a hlad (5. 12. 2026, viz inventar-a-vyroba):** od +10 ranní upozornění, že hrdina nejedl, od +20 večerní nabídka krysího steaku za 4 zlaťáky, od +40 steak zdarma. Kamarád je zatím Jirka Smola.
- **Zatím jen hláškou** (obsah přijde s postavami a úkoly): zaměstnanci −20, −10, +40, +50; spoluvězni −40 (černý trh), −10, +10, +20, +20 hlídání jídla (proti sabotáži, která při +20 nehrozí), +30, +40.
- **Akce z tabulky jsou ve hře připravené jako hodnoty.** Použije je obsah (úkoly, postavy), až vznikne.

## Postava a staty

Rozhodnuto 3. 12. 2026: bereme z D&D SRD 5.2.1 vše, co jde, a čísla případně později zmenšíme a předěláme.

- **Šest vlastností:** Síla, Obratnost, Odolnost, Inteligence, Moudrost, Charisma. Hráč vidí jen modifikátor (skóre minus 10, děleno 2 dolů), tedy malá čísla od −1 do +5.
- **Význam vlastností (od 7. 12. 2026 každá dává jiný druh užitku, viz další plány a inventar-a-vyroba):**
  - Síla: zásah a poškození Úderu, zelená zóna těžby, minihra Napětí.
  - Obratnost: Obrana, pořadí tahů, útěk, pomalejší ukazatel těžby (−3 % rychlosti za kladný bod), plížení (krysy si všimnou z 3 dlaždic, od +4 z 2, od +6 z 1), minihra Steh, bonus Bez odpadu.
  - Odolnost: životy, energie, minihra Žár.
  - Moudrost: mana a síla kouzel, minihra Buben, bonus Dar ducha.
  - Inteligence: minihra Kroužek, bonusy Hladký krok a Mistrovské dílo.
  - Charisma: zisk reputace (+10 % za bod), odměny zakázek a výkup vyrobených kusů (+3 % za bod), od +3 tři zakázky najednou.
  - Všechny vlastnosti: kontroly v dialozích (viz níže).
- **Duch blesků:** [NÁVRH] Moudrost (stejně jako Call Lightning u druida a Tempest u kněze v D&D). Čeká na potvrzení.
- **Bonus dovednosti** podle úrovně (jako v D&D): +2 na úrovních 1 až 4, +3 na 5 až 8, +4 od 9.
- **Testy:** zásah v boji, útěk z boje a kontroly v dialozích se rozhodují hodem d20 plus modifikátor proti obtížnosti. Těžba se nehází, je to minihra.
- **Poškození:** malé kostky (d4, d6, d8) plus modifikátor.
- **Život:** na úroveň pevný průměr podle kostky povolání plus modifikátor Odolnosti (bez hodu).
- **Životy: 8 + Odolnost + 7 za každou další úroveň** (rozhodl uživatel 6. 12. 2026 po prvním dohrání). Odolnost se počítá jen jednou, ne za každou úroveň. Hrdina s Odolností +2 má stejně jako dřív (úroveň 1: 10, úroveň 5: 38). Důvod: hráč dával body do Odolnosti kvůli energii a životy mu narostly na asi 130 (úroveň 7). Původní pravidlo níže už neplatí.
- *Platilo do 6. 12. 2026:* **Šaman má kostku života d8** (rozhodnuto 3. 12. 2026): úroveň 1 má 8 + Odolnost (hrdina tedy 10), každá další úroveň +5 + Odolnost. Při zvýšení Odolnosti se životy přepočítají zpětně za všechny úrovně (jako v D&D). Důvod: odpovídá léčivým povoláním z SRD (druid, kněz) a hrdina víc vydrží. Oproti dřívějšímu odhadu "asi 8 životů" je to 10. Zvažovali jsme d6 jako čaroděj (přesně 8, ale křehčí hrdina).
- **Energie: 10 + Odolnost**, s úrovní neroste (rozhodnuto 3. 12. 2026). Hrdina má 12 (od 5. 12. 2026 viz Energie a mana: prsteny vytrvalosti, růst Odolnosti). Důvod: šetření energie má platit po celou kapitolu. Zvažovali jsme 4 + 2 × úroveň + Odolnost (stejný tvar jako mana, ale na vyšších úrovních by energie přestala omezovat) a 20 + Odolnost (skoro bez omezení).
- **Obrana:** 10 + Obratnost (vězeň bez zbroje), hrdina má 12.
- **Zkušenosti:** tvar tabulky z D&D (rostoucí náročnost), ale čísla podělená tak, aby krysa dávala 1 až 2 body a úroveň 2 chtěla asi 5 bodů. Maximální úroveň v kapitole 1: 10.
- **Tabulka zkušeností** (součet bodů pro úroveň 2 až 10): 5, 15, 30, 50, 75, 105, 140, 180, 225 (rozhodnuto 3. 12. 2026). Každá úroveň chce o 5 bodů víc než předchozí. Důvod: rostoucí náročnost jako v D&D a úroveň 10 je dosažitelná s odměnami za úkoly. Tvar z D&D vydělený 60 by pro úroveň 10 chtěl 1067 bodů, v kapitole 1 nedosažitelné. Lineární růst po 5 by pozdní úrovně dával moc snadno.
- **Růst vlastností (rozhodl uživatel 6. 12. 2026):** každou úroveň získá hráč 1 bod do vybrané vlastnosti a ten zvýší modifikátor hned o +1. Stejně tak +1 z vybavení (prsteny, plášť, amulet). Dílčí body (4 = +1) ani strop +5 už neplatí.
- **Počáteční vlastnosti hrdiny: Moudrost +3, Odolnost +2, Obratnost +2, Síla +1, Inteligence 0, Charisma 0** (rozhodnuto 3. 12. 2026, "bojový šaman"). Zatím pevně, obrazovka, kde sadu +3, +2, +2, +1, 0, 0 rozdělí hráč, může přijít později. Důvod: silná kouzla, víc života a energie, dobrý útěk a těžba. Cenou je slabší reputace a ceny (Charisma 0). Zvažovali jsme "společenského šamana" s Charismou +2 (rychlejší reputace, ale horší útěk a těžba).
- **Kontroly vlastností mimo boj (zadal uživatel 7. 12. 2026, čísla Claude):** d20 + modifikátor ≥ obtížnost 11 až 14. Volba v dialogu ukazuje vlastnost, obtížnost a šanci pro aktuální postavu, například „Usmířit je [Charisma 12: 45 %]“. Šance = (21 − obtížnost + modifikátor) × 5 %, od 0 do 100 %. Neúspěch nikdy nezavře hlavní cestu, jen něco stojí (energie, životy) a zkusit to znovu jde až další den. Kontroly mají úkoly 1 až 7 (viz pribeh-kapitola-1) a ranní a denní události.
- **Specializace (rozhodl uživatel 7. 12. 2026):** nemusí být důležitá, kapitola jde dohrát s jakýmkoli rozdělením bodů, ale hráč ji má pocítit. Proto obtížnosti 11 až 14 a bonusy vlastností v těžbě, výrobě a u zakázek.

## Duchové a schopnosti

Přepracováno 5. 12. 2026 (zadal uživatel, čísla a pravidla odemykání rozhodl Claude, lze změnit). **Kapitola 1 má pět schopností** a do boje se berou čtyři. Původních osm (4 od každého ducha, stupně 1 až 3) se ruší. Co se se starými stalo: Jiskra je teď **Blesk**, Zacelení je **Léčení**, Hromový náraz a Výboj se spojily do **Bouře**. Posila, Slovo uzdravení, Čistá voda a vlastní schopnost 2. stupně odpadají, mohou se vrátit v další kapitole. Stupně schopností (základní, 1. až 3.) ve hře nejsou.

**Zvrat 5. 12. 2026 (zadal uživatel):** hrdina na začátku není šaman. První dny má jen **Úder**, šamanské schopnosti dostává od Valeka v úkolech Š1 až Š5 (viz pribeh-kapitola-1, sekce Zvrat). Sloupec „Kdy se hráč naučí“ v tabulce už počítá s tímto pořadím.

**Boj bez ducha (dny 2 až 4):** simulace 5000 pokusů, úroveň 1, jen Úder (45 % zásah, zabije krysu jednou ranou), bez Blesku a Léčení, Obrana 12, Věznický krumpáč. Jedna krysa: výhra 97 % při energii 12 (spotřeba asi 4 energie, zbude 8,9 životů), 91 % při 8, 84 % při 6. Dvě krysy: výhra 79 % při 12 (spotřeba asi 7 energie), 61 % při 8, 42 % při 6. Hráč do dne 5 nemá Blesk a boj ho stojí 4 až 7 energie místo 1 až 2, takže se krysám vyplatí **vyhnout** (útok 5 %) nebo bojovat ráno s plnou energií. **Útěk před krysou je proto spolehlivý (90 %, viz Boj)** a Jirka hráči před vchodem do dolů doporučí, aby se krysám vyhýbal a utíkal před nimi (viz pribeh-kapitola-1, Úvod). Prohra znamená kolaps (probuzení v ubikaci jako po nulové energii). Výsledek je orientační.

**Nejvýš 1 nepřítel do Blesku (zadal uživatel 5. 12. 2026, lze změnit):** dokud se hrdina nenaučí **Blesk** (úkol Š2, den 5), nezaútočí na něj ani nečeká na mapě víc než **1 nepřítel**. Skupina z tabulky s víc nepřáteli se nahradí jedním z nich (v oblasti 1 se z „2 krysy“ stane 1 krysa, tedy 1 krysa se 100 % váhou). Platí pro útoky po ložisku i pro skupiny na mapě. Důvod: s jediným Úderem stojí dvě krysy asi 7 energie a hráč je prohraje v 21 % případů (viz výše). Podmínku jsme vázali na Blesk, ne na Léčení z Š1 (den 3), protože Léčení nezabíjí a dvě krysy by zůstaly stejně drahé. Posunout ji na Š1 je změna jedné podmínky. Po Blesku platí tabulka skupin beze změny.

| Schopnost | Zdroj | Energie | Mana | Cooldown | Účinek | Kdy se hráč naučí |
|---|---|---|---|---|---|---|
| **Úder** | krumpáč (Síla) | 2 | 0 | 0 | silný úder jednoho nepřítele, nízká šance trefit | od začátku, tutoriál těžby |
| **Léčení** | duch léčení (Moudrost) | 1 | 2 | 1 | vyléčí hrdinovi 2d8 + Moudrost životů, od úrovně 3 ukončí i otravu | od Š1, den 3, naučí Valek |
| **Blesk** | duch blesků (Moudrost) | 1 | 2 | 0 | útok na jednoho nepřítele, 1d8 + Moudrost | od Š2, den 5, úroveň 2, naučí Valek |
| **Meditace** | vlastní | 0 | 0 | 4 | +4 many, při prvním použití za den navíc +2 energie | od Š1, den 3, naučí Valek, pak u podložky v ubikaci |
| **Bouře** | duch blesků (Moudrost) | 1 | 5 | 3 | 3d8 + Moudrost všem nepřátelům, test na polovinu | od Š5: úroveň 5, 10 seslaných Blesků, obřad u Valeka |

**Úder (rozhodl uživatel: silný, stojí energii, nízká šance na zásah):**
- Zásah: d20 + Síla (s bonusem krumpáče) + bonus dovednosti **− 5** ≥ Obrana cíle. Hrdina úrovně 1 (Síla +1) tak trefí krysu (Obrana 10) v 45 %, velkou krysu (13) ve 30 % a Krysí matku (14) ve 25 %. Hod 20 je kritický zásah (kostky dvakrát).
- Poškození: **2d8 + 2 × Síla** (průměr 11 se Sílou +1). Krysu (4 životy) zabije vždy, když zasáhne, velkou krysu (7) skoro vždy.
- Stojí **2 energie**. Je to nejdražší schopnost a nejhůř trefuje, dává ale jedinou útočnou volbu bez many.
- **Krumpáč se Úderem opotřebovává:** −1 odolnost za každé použití, i při minutí. Věznický krumpáč se nikdy nerozbije. Rozbitý krumpáč Úder nedovolí. **Krumpáč přidá Sílu při Úderu (rozhodl uživatel 7. 12. 2026):** Pevný a Krumpáč z minulosti +1, Mistrovský +2. Platí pro zásah i poškození (2 × Síla), takže Pevný krumpáč dá +1 k zásahu a +2 k poškození. Rozbitý krumpáč nic nedává. Rukavice a prsteny na Úder nepůsobí, zato Síla ano, a tak se zvedá spolu s těžbou.
- Důvod: spojuje těžbu a boj. Síla je teď vidět na liště těžby i na Úderu, krumpáč má smysl i v boji a hráč zvažuje, jestli kvůli boji riskuje drahý krumpáč.

**Blesk, Léčení:** Blesk trefí v 80 % krysu, v 65 % velkou krysu a v 60 % Krysí matku (d20 + Moudrost + bonus dovednosti, hrdina úrovně 1 má +5, úrovně 5 má +7). Na energii je mnohem výhodnější než Úder, ale limituje ho mana. Léčení se sesílá i mimo boj a stojí energii a manu, takže po boji si hráč musí vybrat, jestli se vyléčí, nebo šetří energii na těžbu.

**Meditace:** v boji stojí tah (nic jiného neudělá) a nemá cenu energie. Mimo boj jde jen u podložky v ubikaci. **Energii dá jen při prvním použití za den** (boj a podložka sdílejí limit), další použití dají jen manu. Důvod: bez limitu by hráč v boji s krysami meditoval a energii farmil.

**Bouře (větší duch blesků, rozhodl uživatel: ne od začátku, nutnost volby):**
- **Kdy a jak se ji hráč naučí:** potřebuje **úroveň 5**, musí v boji **seslat Blesk aspoň 10×** a mít hotový úkol **Š4** (Tichý kámen). Pak ji Valek naučí při obřadu v úkolu **Š5 Zkouška bouře** (od dne 13, večer u Hřmotného kamene). Do té doby menu ukazuje postup, například „Bouře: Blesk 6 z 10, úroveň 3 z 5“. Hláška při dosažení úrovně 5 připomene, kolik Blesků ještě chybí a že má jít za Valekem. Důvod: je to odměna za používání ducha blesků a vyšší úroveň, přijde těsně před dungeonem. Hráč, který Blesk nepoužívá, Bouři nedostane (a dungeon pro něj bude těžký, viz níže).
- **Volba:** hráč má pět schopností a čtyři sloty. Do dungeonu (Krysí matka s 2 velkými krysami) potřebuje Bouři a Blesk, o zbylé dva sloty se dělí Úder, Léčení a Meditace. Každá volba je životaschopná, jen jinak: Úder bez many, Léčení bezpečí, Meditace dlouhý boj.
- Výběr čtyř schopností se mění v menu Schopnosti mimo boj, v boji ne.
- **Test na polovinu:** nepřítel hodí d20 + svou Obratnost proti obtížnosti 8 + Moudrost + bonus dovednosti (hrdina úrovně 5 má 15), při úspěchu dostane polovinu.

**Maximální mana:** 2 + 2 × úroveň + modifikátor Moudrosti (úroveň 1: 7, úroveň 5: 16).

**Krysí matka po prvním dohrání (6. 12. 2026):** má 40 životů místo 30 a cesta k ní vede přes dvě skupiny po dvou Krysích strážcích (viz postavy-a-nestvury, pribeh-kapitola-1). Simulace se 40 životy: hrdina úrovně 5 bez bodů vyhraje asi v 31 %, úrovně 7 s body do Moudrosti a Odolnosti asi v 99 %. Starší simulace níže počítá s 30 životy.

**Simulace Krysí matky** (hrdina úrovně 5, 38 životů, 16 many, Moudrost +4, plná energie 12, žádné lektvary, 4000 pokusů):
- bez Bouře, s Úderem, Léčením, Bleskem a Meditací: asi 20 % výher,
- Léčení + Blesk + Bouře + Meditace: asi 80 %,
- Úder + Léčení + Blesk + Bouře: asi 82 %,
- Úder + Blesk + Bouře + Meditace: asi 84 %.
Bouře je tedy pro bosse nutná a rozhoduje trojice Blesk, Bouře a jedna volba ze zbývajících tří. S energií 8 na začátku boje klesají výhry na 73 až 84 %, s 5 na 56 až 79 %. Doladí se po testu hraní.

- **Stavy v kapitole 1:** otrava (menší šance zasáhnout), omráčení (propuštění tahu), krvácení (malé poškození za kolo). Hráčovy schopnosti je zatím nevyvolávají, mohou je používat nepřátelé.
- **Nepřátelé:** používají stejný systém (4 schopnosti, ceny, cooldowny).
- Staty nepřátel: viz soubor postavy-a-nestvury.

## Energie a mana

- Energii spotřebovává boj i těžba (sdílený zdroj), takže s ní hráč musí šetřit (rozhodnuto 3. 12. 2026).
- **Energie je hlavní zdroj hry a nahrazuje čas (rozhodl uživatel 5. 12. 2026).** Den nemá hodiny, takže hráč za den stihne jen tolik, na kolik mu stačí energie. Proto stojí energii **všechno, co hráč dělá rukama**:
  - těžba: 1 za úder,
  - boj: Úder 2, Léčení, Blesk a Bouře po 1, Meditace 0 (viz Duchové a schopnosti),
  - výroba: 1 za každý krok (zpracování, hotový kus, vaření, oprava u stolu, viz inventar-a-vyroba).
  - **Zdarma** jsou chůze, rozhovory, nákup a prodej, jídlo, spánek, oprava u mistra Lubora za zlaťáky a lekce u něj za zlaťáky (viz inventar-a-vyroba, Dílna). Peníze tu nahrazují energii.
  - Při 0 energii hrdina v dolech nebo v boji usne (kolaps). **Výroba se nezačne, pokud by energie klesla na 0**, protože u stolu hrdina neusíná.
  - Zdroje energie: spánek, jídlo, lektvary a Meditace (+2 jednou za den).
- Energie a mana se obnovují spánkem, předměty, meditací a jídlem.
- **Co určuje velikost energie (rozhodl uživatel 5. 12. 2026, čísla Claude):** základ **10 + modifikátor Odolnosti** (hrdina 12), s úrovní neroste. Zvednout ji jde dvěma cestami: Odolnost (od 6. 12. 2026 každý bod z úrovně +1 modifikátor, tedy +1 energie) a **Prsten vytrvalosti**, který dá **+1 maximum energie** (nejvýš 2 prsteny na sobě, viz inventar-a-vyroba). Těžký žaludek (špatný krysí steak) maximum nesnižuje, od 6. 12. 2026 jen ubere energii ráno. Hrdina tak mohl mít na konci kapitoly nejvýš asi 16 energie; s celými body (od 6. 12. 2026) až asi 23, když všechny body dá do Odolnosti. Záměr uživatele: vězeň prochází rutinou a neumí za 10 dní vyrobit všechno, takže energie zůstává vzácná. Prsten vytrvalosti se vyplatí asi po pěti dnech (stojí 5 energie na výrobu, vrací 1 každý den), jinak by bylo zbytečné ho nosit.
- Nulová energie: hrdina usne tam, kde je. Ráno se probudí s postihem za to, že nespal ve své posteli: život i energie se mu doplní nejvýše do poloviny (rozhodnuto 3. 12. 2026). Postih platí na další den.
- Nulová energie uprostřed boje: hrdina usne a boj prohraje, krysa ho okrade a zraní (rozhodnuto 3. 12. 2026). Krysa ukradne polovinu nesené rudy a hrdina se probudí jako po kolapsu (rozhodnuto 4. 12. 2026, viz Průběh dne).
- **Hladový (rozhodl Claude 5. 12. 2026, lze změnit):** když hrdina za den vůbec nejedl, spánek mu doplní život a manu, ale energii jen na polovinu a stav drží do prvního jídla. Důvod: spánek doplňuje všechno, takže jídlo jinak ztrácelo smysl. Podrobnosti, jídla a ceny viz inventar-a-vyroba. Krysí steak (z masa z krys) nasytí a podle kvality dá energii, špatný steak ráno energii ubere (Těžký žaludek, viz inventar-a-vyroba).

Následující body jsou zatím návrhy a upraví se později:

- Návrh: normální spánek ve vlastní posteli doplní život, energii i manu úplně.
- Návrh: jídlo doplňuje hlavně energii (a trochu života). Základní jídlo z jídelny věznice je zdarma a slabé, lepší jídlo se kupuje a jeho cena závisí na reputaci u zaměstnanců.
- Meditace je od 5. 12. 2026 schopnost (viz Duchové a schopnosti): +4 many a při prvním použití za den +2 energie. Mimo boj jde jen u podložky v ubikaci.
- Návrh: předměty (lektvary) doplňují život, energii nebo manu podle typu.
- Návrh: nejlevnější schopnost stojí 1 energii, protože při 0 energii hrdina usne.
- Návrh: nesplnění denní normy rudy (třeba po kolapsu) stojí 1 bod reputace u zaměstnanců věznice a nic víc.
- Hodnoty obnovy: rozhodnuto 4. 12. 2026 (rozhodl Claude na pokyn "když chybí rozhodnutí, rozhodni", lze změnit). Spánek, jídlo a kolaps viz Průběh dne.
  - **Meditace (platilo do 5. 12. 2026, nahrazeno schopností Meditace):** v ubikaci u podložky, jednou denně, polovina many a +1 energie.
  - **Lektvar energie: +4 energie** (stejně jako jídlo). **Lektvar many: +4 many** (skoro celá mana na úrovni 1).
  - **Oba stojí 15 zlaťáků**, výkup 7. Jsou levnější než léčivý lektvar (20), protože nezachrání život v boji. Prodává je Grim Taler.
  - V boji stojí použití lektvaru tah, ale ne energii, stejně jako léčivý lektvar.

## Denní cyklus a ekonomika

Rozhodnuto 3. 12. 2026:

- Den má pevné části: ráno, jídlo, těžba, večer, spánek.
- Denní norma rudy = úroveň těžby × 2 (pracovní hodnota od 5. 12. 2026, před tím × 1, doladí se při hraní).
- Hrdina může vytěžit víc než normu. Přebytek může prodat, nebo si nechat jako zásobu na další dny.
- Průběh dne: rozhodnuto 4. 12. 2026 (rozhodl Claude na pokyn "když chybí rozhodnutí, rozhodni", lze změnit):
  - **Den nemá hodiny, posouvají ho činy hrdiny.**
    - Ráno: od probuzení.
    - Těžba: od prvního vstupu do dolů.
    - Večer: od odevzdání normy.
    - Spánek v posteli: kdykoli, začne nový den.
    - Důvod: žádný spěch, limit dne dává energie. Hodiny by přidaly tlak, který hra nepotřebuje.
  - **Spánek v posteli doplní život, energii i manu úplně** (potvrzení návrhu ze sekce Energie a mana).
  - **Snídaně v jídelně: jednou denně, jen ráno, +2 energie i nad maximum a +2 životy** (změna 6. 12. 2026, viz inventar-a-vyroba, Jídlo a hlad). Vyplatí se hlavně po špatné noci (kolaps) nebo když hrdina ráno bojoval.
  - **Kolaps (energie 0 mimo boj):** hrdina usne tam, kde je, a probudí se tam další den. Život, energie i mana se mu doplní nejvýše do poloviny.
  - **Prohra v boji** (život 0 nebo usnutí při energii 0): jako kolaps a krysa navíc ukradne polovinu rudy, kterou hrdina nese (zaokrouhleno dolů). Důvod: citelná ztráta, ale ne zničující. Zlaťáky a předměty krysy neberou.
  - **Ložiska i nepřátelé se obnoví při každém vstupu do oblasti** (rozhodl uživatel 5. 12. 2026: stačí doly opustit a vrátit se, nemusí se čekat na nový den). Dřív se ložiska obnovovala až další den.
- Pravidla normy: rozhodnuto 4. 12. 2026 (rozhodl Claude na pokyn "když chybí rozhodnutí, rozhodni", lze změnit):
  - **Normu převezme vedoucí směny Grim Taler, a to celou najednou.** Částečné odevzdání není. Důvod: jedno jasné rozhodnutí za den, žádné počítání zbytku.
  - **Norma se určí ráno podle úrovně těžby** a během dne se nemění. Důvod: když hrdina během dne postoupí, cíl mu neuteče.
  - **Dokud norma není odevzdaná, obchodník nevykoupí rudu potřebnou na normu.** Prodat jde jen to, co je navíc. Důvod: hráč si omylem neprodá normu.
  - **Za odevzdání se neplatí**, je to práce vězně. Dává +1 reputace u zaměstnanců. Nesplněná norma při novém dni stojí −1 (potvrzení návrhu ze sekce Energie a mana).
  - **Zásoba rudy nemá limit.** Těžbu omezuje energie, další limit by jen přidal počítání.
- Měna se jmenuje zlaťáky. Nekomplikujeme to, žádné další měny.
- Odemykání obsahu (úkoly, postavy, obchod): rozhovory s postavami a náhodné události.
- Prodej rudy, ceny a obchodník: rozhodnuto 4. 12. 2026 (rozhodl Claude na pokyn "když chybí rozhodnutí, rozhodni", lze změnit):
  - **Výkup rudy 2 zlaťáky za kus.** (Odhad dole platil do 5. 12. 2026. Po přepracování těžby a snížení odolnosti je příjem na úrovni 1 asi 10 kusů za den a roste na asi 30 na úrovni 9 a 10, viz Těžba.) Za den asi 8 žil po 3 až 4 kusech, tedy 25 až 30 kusů, po odečtení normy zbude asi 20 kusů, to je asi 40 zlaťáků. Zvažovali jsme 1 zlaťák (prodej by byl skoro bez smyslu) a 5 zlaťáků (peníze by brzy přestaly něco znamenat).
  - **Léčivý lektvar stojí 20 zlaťáků**, tedy asi půl dne přebytku. Je to vzácná pomoc, ne běžná věc. Obchodník ho vykoupí za polovinu (10), jako je obvyklé v D&D.
  - **Na začátku 0 zlaťáků.** Hrdina je vězeň a nic nemá.
  - **Obchodník je vedoucí směny Grim Taler**, zásoby má neomezené. Prodává léčivý lektvar a od 4. 12. 2026 i lektvary energie a many (viz Energie a mana).
  - **Reputace u zaměstnanců mění ceny podle pravidla ze sekce Reputace** (±5 % za 10 bodů, nejvýš ±25 %). Nákupní cena se zaokrouhluje nahoru, výkupní dolů, vždy aspoň 1 zlaťák. Dokud reputace není ve hře, počítá se s 0.
  - Prodat jde jen přebytek nad neodevzdanou normu (viz Pravidla normy).

## Reference pro čísla

Abychom nevymýšleli vše od nuly, můžeme se inspirovat otevřenými pravidly (hodnoty vždy zmenšíme na naši škálu malých čísel):

- D&D SRD 5.2.1 a 5.1 jsou pod licencí CC-BY-4.0. Při použití je nutné uvést: "The SRD 5.2.1 is licensed under the Creative Commons Attribution 4.0 International License, available at https://creativecommons.org/licenses/by/4.0/legalcode". Uvedení patří do ASSETS.md a do titulků hry.
- Pathfinder 2e Remaster je pod licencí ORC (pravidla ano, značky a svět Paizo ne; ORC vyžaduje otevřít všechna pravidla hry).
- Vhodné k převzetí jako vodítko: růst zkušeností po úrovních, bojové hodnoty a odolnost slabých tvorů (krysa, velká krysa, boss), poměr cen předmětů.

## Těžba (minihra)

Rozhodnuto 3. 12. 2026: minihra "úder na správném místě".

- Po liště běží ukazatel a v liště je zelená zóna. Hráč jedním tlačítkem (klávesnice i gamepad) udeří ve chvíli, kdy je ukazatel v zelené.
- Ložisko mědi má odolnost a hráč do něj udeří víckrát, dokud neklesne na 0 (rozhodl uživatel 5. 12. 2026, viz Přepracování těžby níže). Minihra trvá podle úrovně těžby.
- Výsledek úderu: zásah do zelené, těsně vedle, nebo mimo. Co úder udělá, viz Přepracování těžby.
- Úroveň těžby zvětšuje zelenou zónu a zpomaluje ukazatel. Hodnoty držíme malé.
- Špatný úder dělá hluk. Čím víc chyb, tím vyšší šance, že po dokončení žíly přiběhne krysa a spustí se boj.
- Denní norma rudy se plní součtem z žil, takže růst úrovně těžby je vidět.
- Těžba spotřebovává energii (stejný zdroj jako boj), 1 za úder.

Čísla minihry (rozhodnuto 4. 12. 2026, u každého důvod a zvažované varianty):

- **Zóna a rychlost:** zelená zóna 10 % lišty na úrovni těžby 1 až 25 % na úrovni 10 (lineárně), ukazatel přejede lištu za 1,0 s na úrovni 1 až 1,6 s na úrovni 10 a běhá tam a zpět. "Těsně vedle" je pásmo široké jako polovina zóny po obou stranách. Důvod: návrh z docs, začátek chce trochu cviku a růst je vidět. Zvažovali jsme lehčí 15 → 30 % a 1,5 → 2,0 s (růst méně cítit) a těžší 8 → 20 % a 0,8 → 1,2 s (frustrující pro denní činnost).
- **Obratnost: ukazatel je o 3 % pomalejší za každý kladný bod** (od 7. 12. 2026, číslo Claude). Síla dává zónu, Obratnost rychlost, každá dělá něco jiného.
- **Síla: +2 % zóny za každý bod modifikátoru Síly** (hrdina se Sílou +1 má na úrovni 1 zónu 12 %). Důvod: vlastnost je vidět hned na liště. Na úrovni 10 tak může zóna přesáhnout 25 % (se Sílou +5 až 35 %). Zvažovali jsme bonus kusů rudy za Sílu (na liště nevidět) a Sílu bez vlivu.
- **Krysa po žíle: 5 % + 20 % za každou chybu** (úder mimo, úder těsně vedle chybou není). Žíla bez chyby 5 %, po 3 chybách 65 %. Důvod: dobrá těžba je skoro bezpečná a boj může přijít i znenadání. Zvažovali jsme 0 % + 25 % za chybu (žádné překvapení) a 10 % + 10 % (hluk má malý vliv).
- **Úroveň těžby roste zkušenostmi těžby:** každý vytěžený kus dá 1 bod. Úroveň 2 chce 10 bodů a každá další o 10 víc než předchozí, tedy součty 10, 30, 60, 100, 150, 210, 280, 360, 450 pro úroveň 2 až 10 (rozhodl uživatel 5. 12. 2026: dvojnásobná rychlost růstu oproti původním součtům 20, 60, 120, 200, 300, 420, 560, 720, 900). Důvod: samostatný růst, který odměňuje dobrou těžbu, a rychlejší odemykání oblastí (těžba 4 po 60 kusech, těžba 7 po 210). Zvažovali jsme +1 úroveň za každých 10 žil (kvalita úderů nehraje roli) a úroveň těžby rovnou úrovni postavy (těžba by rostla bojem).
- **Žíly: 6 v těžební oblasti**, vytěžená zmizí a obnoví se při dalším vstupu do oblasti (rozhodl uživatel 5. 12. 2026, dřív až další den). Limit dává hlavně energie. Zvažovali jsme neomezené žíly (mapa ztratí smysl) a jen 4 žíly (limit by dávala mapa, ne energie).
- **Tři těžební oblasti**: rozhodnuto 4. 12. 2026 (rozhodl Claude na pokyn "když chybí rozhodnutí, rozhodni", lze změnit). Oblasti podle úrovně těžby jsou z příběhu kapitoly 1.
  - **Vstup:** oblasti jdou za sebou (začátečnická → střední → nejlepší). Do střední štoly pustí stráž od úrovně těžby 4, do nejlepší od 7. Bez úrovně se hrdina vrátí s hláškou.
  - **„Lepší ruda“ = víc kusů mědi z ložiska** (od 5. 12. 2026 viz Přepracování těžby). Ve hře je jen jeden druh rudy.
    - Začátečnická oblast: ložisko 3 kusy (dříve zásah 2, těsně vedle 1).
    - Střední: ložisko 4 kusy.
    - Nejlepší: ložisko 5 kusů.
    - Důvod: postup do další oblasti se hned pozná na výnosu a na rychlejším růstu těžby. Druhá ruda s jinou cenou by přidala položku bez nového rozhodování.
  - **Krysy:**
    - Počet na mapě je 2, 3 a 4.
    - Základní šance na krysu ze žíly je 5, 10 a 15 % (k tomu +20 % za každé minutí jako dřív).
  - **Žíly: 6 v každé oblasti**, minihra je všude stejná.
- **Přepracování těžby (rozhodl uživatel 5. 12. 2026, čísla rozhodl Claude, lze změnit):** Ruda je **měď**, krumpáč se z ní nedá vyrobit, jen koupit. Dříve byla těžba příliš rychlá a růst úrovně těžby nebyl vidět. Ložisko (dříve žíla) má **odolnost** náhodně v rozmezí oblasti a úder ji sníží:
  - **Mimo:** těžba / 2 (zaokrouhleno dolů, aspoň 1). **Těsně vedle:** těžba. **Zásah do zelené:** těžba + 2. Těžba = úroveň těžby.
  - **Každý úder stojí 1 energii** (rozhodl uživatel).
  - **Odolnost ložiska podle oblasti:** začátečnická 3 až 8, střední 5 až 10, nejlepší 8 až 13 (rozhodl uživatel 5. 12. 2026: původní 5 až 15, 10 až 20 a 15 až 25 byly příliš vysoké, zhruba poloviční hodnoty uvidíme při testu). Důvod: úroveň těžby udává oblast, s ní roste odolnost, takže vyšší oblast je vidět i na počtu úderů.
  - **Výnos z vytěženého ložiska:** 3 kusy mědi v začátečnické oblasti, 4 ve střední, 5 v nejlepší (nahrazuje dřívější 2, 3 a 4 za zásah).
  - **Odhad energie** (simulace 5. 12. 2026: 20 % mimo, 40 % těsně vedle, 40 % zásah, energie 12, nejlepší dostupná oblast, 6 ložisek): úroveň 1 vytěží ložisko za asi 4 údery a za den asi 10 kusů, úroveň 2 asi 14, úroveň 3 asi 16, úroveň 4 asi 21, úroveň 7 asi 28, od úrovně 9 je to strop kolem 30 (6 ložisek po 5 kusech) a zbyde 1 až 3 energie. Slabina z původního odhadu (strop 6 ložisek) je vyřešená: od 5. 12. 2026 se ložiska obnoví při každém vstupu do oblasti, takže rudu omezuje energie. Odhad úrovně 9 a 10 je asi 35 až 50 kusů za den (model z 5. 12. 2026 s rychlejší křivkou těžby: typický hráč 5 až 21 kusů za den, těžař 9 až 28, viz rozpis-dnu), ověřit hrou (viz otevřená otázka 13).
  - **Krysa po ložisku** se počítá po jeho vytěžení: 5, 10, 15 % podle oblasti + 20 % za každý úder mimo (nejvýš 80 %).
  - **Žíly se jmenují ložiska**, v každé oblasti je jich 6, minihra je stejná. Zkušenosti těžby zůstávají 1 bod za kus rudy.
  - **Výroba z mědi, kůže a vybavení:** viz soubor inventar-a-vyroba.
- **Krumpáče zvyšují těžbu (rozhodl uživatel 6. 12. 2026):** Pevný +1, Mistrovský +3 k úrovni těžby při kopání (silnější údery, širší zóna, pomalejší ukazatel). Na vstup do hlubších oblastí a na normu se nepočítá. Zelená zóna z krumpáče zůstává. Krumpáč z úkolu 8 (Krumpáč z minulosti) má stejné hodnoty jako Pevný.
- **Události přes den (6. 12. 2026):** v dolech po vytěžení ložiska 10 %, na nádvoří při příchodu 15 %, nejvýš jedna denně (podrobnosti viz denik-rozhodnuti, Vylepšení hratelnosti).
- **Úder bez časového limitu:** hráč udeří, až je připravený. Důvod: bez stresu, každý úder je čistá dovednost. Minihra pak může trvat déle než 10 s. Zvažovali jsme limit 3 s na úder (napětí, ale stres a chyby u pomalejších hráčů).

## Těžební oblasti a nepřátelé (rozpracování 5. 12. 2026)

Zadal uživatel: tři oblasti dolů, do první hrdina hned, do druhé a třetí až od vyšší úrovně těžby. Nepřátelé mají být ve vyšších oblastech silnější a útočit ve větším počtu. Čísla rozhodl Claude, lze změnit. Vstup hlídá stráž u štoly, pustí hrdinu od úrovně těžby 4 a 7 (viz Těžba) a řekne, jakou úroveň postavy doporučuje. Doporučení je jen rada, hráč ho může ignorovat.

**Obnova při vstupu (rozhodl uživatel 5. 12. 2026):** ložiska i nepřátelé se obnoví pokaždé, když hrdina doly opustí a vrátí se. Den tedy omezuje jen energie, ne počet ložisek.

| Oblast | Vstup (těžba) | Doporučená úroveň postavy | Ložiska (odolnost, výnos) | Skupin nepřátel na mapě | Základní šance na útok po ložisku |
|---|---|---|---|---|---|
| 1 Horní štoly | hned | 1 | 3 až 8, 3 kusy | 2 | 5 % |
| 2 Střední štoly | těžba 4 | 3 | 5 až 10, 4 kusy | 3 | 10 % |
| 3 Hluboké chodby | těžba 7 | 5 (se Bouří) | 8 až 13, 5 kusů | 4 | 15 % |

Každá skupina na mapě je jeden boj. Po vytěžení ložiska se k šanci na útok přičte +20 % za každý úder mimo, jak je popsáno výše. Když útok přijde, použije se stejná tabulka skupin jako pro skupiny na mapě.

**Nepřátelé podle oblasti (váha = šance, že skupina bude právě tato):**

| Oblast | Skupina | Váha |
|---|---|---|
| 1 | 1 krysa | 80 % |
| 1 | 2 krysy | 20 % |
| 2 | 1 velká krysa | 30 % |
| 2 | 3 krysy | 25 % |
| 2 | velká krysa a 2 krysy | 25 % |
| 2 | 2 velké krysy | 20 % |
| 3 | 3 velké krysy | 30 % |
| 3 | krysí strážce a 2 velké krysy | 30 % |
| 3 | 2 krysí strážci a velká krysa | 25 % |
| 3 | 3 krysí strážci | 15 % |

**Pozor:** dokud hrdina nemá Blesk (úkol Š2, den 5), platí omezení na nejvýš 1 nepřítele ve skupině (viz Duchové a schopnosti, Boj bez ducha). Tabulka výše platí od Blesku.

**Krysí strážce** je nový nepřítel pro oblast 3: 20 životů, Obrana 13, kousnutí +5 za 1d6 + 3, 6 zkušeností, kořist ocas a kožich vždy, maso 80 % (staty viz postavy-a-nestvury).

**Simulace** (hrdina bez zbroje, Obrana 12, plná energie 12, rozumná taktika: Blesk, v nouzi Léčení, bez many Úder nebo Meditace, od úrovně 5 Bouře na dva a víc nepřátel; 3000 pokusů na skupinu). Čísla jsou výhra v %, průměrná energie spotřebovaná v boji a průměrné ztracené životy při výhře:

| Skupina | Úroveň 1 | Úroveň 3 | Úroveň 4 | Úroveň 5 | Energie v boji |
|---|---|---|---|---|---|
| 1 krysa | 100 % | 100 % | 100 % | 100 % | 1 |
| 2 krysy | 98 % | 100 % | 100 % | 100 % | 2,5 až 3 (od úrovně 5 asi 1) |
| 3 krysy | 84 % | 99 % | 100 % | 100 % | 4 až 5 (od úrovně 5 asi 1) |
| 1 velká krysa | 82 % | 98 % | 99 % | 100 % | 2 |
| velká krysa a 2 krysy | 51 % | 88 % | 92 % | 100 % | 5 |
| 2 velké krysy | 30 % | 76 % | 88 % | 100 % | 4 až 4,5 (od úrovně 5 asi 1) |
| 3 velké krysy | 3 % | 31 % | 46 % | 100 % | 6 (od úrovně 5 asi 1) |
| strážce a 2 velké krysy | 0 % | 10 % | 4 % | 99 % | 9 (od úrovně 5 asi 2,6) |
| 2 strážci a velká krysa | 0 % | 0 % | 0 % | 92 % | 10 (od úrovně 5 asi 4) |
| 3 strážci | 0 % | 0 % | 0 % | 70 % | 12 (od úrovně 5 asi 4,7) |

**Co z toho plyne:**
- **Oblast 1 je bezpečná** už na úrovni 1 (2 krysy 98 %). Boj stojí 1 až 3 energie.
- **Oblast 2 je v pořádku od úrovně 3** (76 až 100 %). Na úrovni 1 až 2 je hlavně dvojice velkých krys nebezpečná, a to je správně, stráž hráče varuje.
- **Oblast 3 je bez Bouře nehratelná** (0 až 46 % pro úroveň 4) a **s Bouří dobře průchozí** (70 až 99 % pro úroveň 5). Oblast 3 je tedy zároveň zkouška, jestli si hráč Bouři vzal do čtyř schopností, a jeden boj ji stojí 3 až 5 energie. To je záměr: nejlepší ruda (5 kusů) má svou cenu.
- **Skutečný problém:** od úrovně 5 Bouře skoro zničí skupiny v oblastech 1 a 2 (energie v boji klesne na asi 1). Je to odměna za Bouři a hráč to uvítá, ale boje tam přestanou být výzvou. Řešení: v oblasti 1 a 2 se Bouře neomezuje, jde o odměnu. Energii boje stejně hlídá limit many (5 za Bouři, cooldown 3).
- Při úrovni těžby 7 hrozí, že hrdina bude mít nízkou úroveň postavy (těžba a boj rostou odděleně). Proto stráž vždy vypíše doporučení a hráč se rozhodne sám.

**Odměny za riziko:** oblast 3 dává o 2 kusy rudy víc na ložisko než oblast 1 a strážci dávají jistý ocas, kožich a skoro vždy maso. Kůže na výrobu a ocasy pro stráže jsou tedy nejrychlejší právě tam.

## Technika

- Engine: Godot 4 (zdarma, licence MIT)
- Jazyk: GDScript
- Jazyk hry: čeština, texty od začátku v překladové tabulce (CSV), aby šla později přidat angličtina
- Platforma: Windows, web případně později
- Kód a verze: GitHub (repozitář založíme v milníku M0)
- Velikost dlaždice: 16 x 16 px (rozhodnuto 3. 12. 2026)
- Základní rozlišení: 320 x 180 px, celočíselné zvětšení (6x dá 1920 x 1080, 4x dá 1280 x 720), filtr textur nearest, aby pixely zůstaly ostré

## Grafika a zvuk

- Začínáme s placeholdery (čtverce, jednoduché postavičky).
- Poté jeden stylově jednotný free balíček ve velikosti dlaždice 16 x 16 px, nejlépe licence CC0 (Kenney, OpenGameArt, itch.io).
- U každého assetu si ukládáme zdroj a licenci do souboru ASSETS.md v repozitáři.
- Vlastní grafika až u klíčových postav.
- **Balíček (rozhodnuto 4. 12. 2026 uživatelem):** Ninja Adventure od Pixel-boy (CC0, 16 x 16, pohled shora, s portréty postav, hudbou a zvuky). Další balíčky lze přidat, když něco chybí (rozhodnuto 4. 12. 2026). Doly skládáme z jeho dlaždic (tmavá dlažba jako stěna, hlína jako podlaha), krysy jsou myši, Krysí matka je odbarvený obří mýval.
- **Hudba a zvuky (rozhodl Claude 4. 12. 2026 na pokyn uživatele, lze změnit):** ze stejného balíčku. Každá oblast má svou skladbu (věznice smutná Melancholia, doly The Cave, dungeon Dungeon), boj Fight, Krysí matka Tension, závěr End Theme. Krátké zvuky: úder krumpáče, kouzlo, léčení, zásah nepřítele, nalezení předmětu, mince v obchodě, splněný úkol, nová úroveň, kolaps a přistižení na černém trhu. Od 6. 12. 2026 navíc nový úkol a splněný cíl (vlastní syntéza). Hlasitost hudby a zvuků se nastaví v úvodním menu a v pauze.
- **Chybějící grafika (rozhodl uživatel 4. 12. 2026):** co v balíčcích chybí, Claude buď nakreslí sám (pixel art 16 × 16 v paletě Ninja Adventure, skript tools/own_art.gd, složka assets/own), nebo upraví něco, co už máme. Placené generátory (SpriteCook a podobné) ne, nesplňují „vše zdarma“. Kompletní grafická úprava hry může přijít později.
- **Čitelnost textu (rozhodl Claude 4. 12. 2026 na pokyn uživatele, lze změnit):** hra dál počítá s rozměrem 320 × 180 a zvětšuje ho celým násobkem, ale text a ovládací prvky se vykreslují v plném rozlišení okna (Godot stretch mode canvas_items), takže jsou ostré i ve 1920 × 1080. Pixel art zůstává ostrý, pohyb je přichycený na pixely. F11 přepne celou obrazovku. Přechod celé hry na 1920 × 1080 jsme nedělali: všechny obrazovky by se musely přeskládat a mapy by byly malinké.

## Otevřené otázky

1. Kapitola 1 (doly): vzhled postav a závěrečný souboj (příběh, názvy a mapa jsou v pribeh-kapitola-1).
2. Velikost denní normy: pracovně 2 × úroveň těžby od 5. 12. 2026 (úroveň 1 vytěží asi 10 kusů, norma je 2, úroveň 10 asi 30, norma 20), doladí se při hraní. Pravidla odevzdání, zásoba, ceny rudy a obchodník jsou rozhodnuté 4. 12. 2026 (viz Denní cyklus a ekonomika).
3. Obtížnosti hry a jejich pravidla ukládání.
4. (Uzavřeno 5. 12. 2026: pět schopností, viz Duchové a schopnosti. Zbývá vybalancovat čísla po testu hraní.)
5. (Uzavřeno 4. 12. 2026: těžba stojí 1 energii za žílu, náklady schopností jsou také rozhodnuté.)
6. (Uzavřeno 3. 12. 2026: útěk z boje d20 + Obratnost ≥ 10, viz Boj.)
7. Pravidla reputací jsou rozhodnuta (viz sekce Reputace), zbývá doladit čísla při testování.
8. (Uzavřeno 4. 12. 2026: čísla minihry těžby, viz Těžba.)
9. Boss na konci kapitoly: staty a průběh souboje rozhodnuty 4. 12. 2026 (viz postavy-a-nestvury, pribeh-kapitola-1), vyvážení po testu hraní.
10. (Uzavřeno 4. 12. 2026: hodnoty obnovy, viz Energie a mana a Průběh dne.)
11. (Uzavřeno 4. 12. 2026: krysa ukradne polovinu nesené rudy, probuzení jako po kolapsu, viz Průběh dne.)
12. Staty: potvrdit Moudrost pro ducha blesků (ve hře se zatím počítá s Moudrostí). Obtížnosti testů mimo boj jsou od 7. 12. 2026 rozhodnuté (11 až 14, viz Postava a staty). Počáteční vlastnosti, zkušenosti a životy jsou rozhodnuté (viz Postava a staty).
13. Příjem rudy po obnově ložisek při každém vstupu: od úrovně 7 poroste výnos dál (odhad 35 až 50 kusů za den na úrovni 9 a 10, norma je jen 18 až 20). Ověřit hrou, případně zvednout normu (třeba 2 × úroveň + 2), snížit výkup rudy nebo zvednout ceny krumpáčů.
14. Valek jako tajný šaman (zadal uživatel 5. 12. 2026): proč se skrývá a zda zná tělo, které hrdina zdědil, je otevřené a patří do kapitoly 2 (háček: zlomek pečeti, složka). První krysa zůstává ve dni 2 (uživatel 5. 12. 2026: v pořádku, místo toho vyšší šance na útěk a Jirkova rada).
15. Dílenský mistr Lubor Šik (zadal uživatel 5. 12. 2026): ceny lekcí (10 zlaťáků za 5 bodů Výroby), opravy a stopa V1 až V5 jsou první odhad, viz inventar-a-vyroba a pribeh-kapitola-1. Omezení na 1 nepřítele platí do Blesku (Š2), ne do Léčení (Š1), ověřit, zda to hráči vyhovuje.
