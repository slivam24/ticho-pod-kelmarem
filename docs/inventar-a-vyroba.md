# Ticho pod Kelmarem: UI, inventář, vybavení a výroba

Stav: zkráceno 7. 12. 2026 na platný stav hry. Čísla jsou první odhad k ladění hraním. Historie změn je v denik-rozhodnuti, položky [OTEVŘENÉ] čekají na rozhodnutí.

## HUD a nápověda

- **HUD:** život, energie a mana s čísly, zlaťáky, den a část dne, ruda vytěženo / norma, stavy (Hladový). Při energii pod 3 pruh bliká. V dialogu a v menu se schová.
- **Nápověda pravidel** (záložka Nápověda, i z pauzy): obecná pravidla všech mechanik po tématech, čísla z konstant (šablona HB_<téma> v texts.csv a args() v help_book.gd). Čísla pro konkrétního hrdinu zůstávají v popiscích níže, nápověda na ně odkazuje. Písmo seznamu a nadpisu 8, textu 7. Lišta záložek má kvůli sedmé záložce jen krátké „Q / E“.
- **Hráč nic nepočítá z hlavy** (uživatel): hra ukazuje konkrétní čísla pro aktuální postavu.
  - Vlastnosti (Postava, Staty, nová úroveň): co ovlivňují a o kolik, při výběru bodu změna čísel („Moudrost 3 → 4: mana 7 → 8“).
  - Vybavení a předměty: jednotná forma (uživatel 20. 12. 2026). První řádek říká, k čemu věc je (bez čísel, texts.csv). Pod ním body z dat: účinky, u surovin „Na výrobu“ z receptů, u úkolových věcí, že nejdou prodat, u kusu kvalita a výdrž s tím, co ji ubírá. Na konci „Po nasazení“ s dopadem („Obrana 0 » 2“). Jídla mají společný první řádek, prsteny vlastností taky.
  - Recept ve výrobě: stejná forma pro výrobek, pak suroviny a dávka. Kusy a krysí steak ukazují „Kvalita podle přesnosti v minihře“ s prahy (od 80 % Normální, od 55 % Slabá, od 30 % Špatná, méně Zmetek) a co kvalita dá (výdrž, u steaku energie). U zpracování platí „od 80 % celá dávka, méně jen část“. Každá šance bonusu má vysvětlení („Mistrovské dílo 10 %: kvalita Dobrá, jen při přesnosti od 95 %“). Nad úrovní se prahy posunou a text řekne o kolik.
  - Schopnosti: název a zdroj, věta co dělá, pak body: cena (jen co opravdu stojí, pauza v tazích), šance zásahu nebo ubránění na jednotlivé nepřátele, poškození a průměr, trvání štítu a kůže, „Roste s“. V boji krátký popis na řádek.
  - Písmo: popisy v batohu, obchodě, dílně a na Postavě velikostí 7, názvy, seznamy a nadpisy 8. Dialog, volby, zprávy HUD, zlaťáky a den v HUD, boj (tlačítka a záznam) a nápověda miniher 8 (dřív 10), čísla poškození v boji 8, kritický zásah 10.
  - Valek v Š1 vysvětlí vlastnosti jednou větou na každou.

## Inventář a sloty

- **Batoh:** 24 míst a +1 za každé 2 body Síly (uživatel 7. 12. 2026), suroviny po 99, vybavení po kuse. Úkolové věci nejdou prodat ani zahodit a nezabírají místo. Když úkol skončí, úkolové věci, které měl spotřebovat, z batohu zmizí, i když se vyřešil jinak (uživatel 10. 12. 2026: bylinka zůstávala po alternativě) (proč: při plném batohu by se ztratily a úkol by nešel odevzdat). Výroba nezačne, když se výrobek nevejde. Co hra dává sama (kořist, nález, vytěžená ruda, odměna za úkol nebo událost), se vejde vždy a batoh přeplní; nakoupit ani vyrobit pak nic nejde, dokud hráč neuvolní místo (audit 9. 12. 2026: dřív se tiše ztratilo). V obchodě a dílně jsou věci seskupené podle druhu.
- **Sloty:** Hlava, Tělo, Nohy, Ruce, Nástroj (krumpáč), Talisman, Plášť a 5 prstenů. Zbraň ve vězení není, „zbraní“ je krumpáč (Úder).
- **Obrana** = jen vybavení, každý bod ubere 1 poškození zásahu, nejvýš polovinu, i u kouzel. Rozbitý kus nedává nic.
- **Začátek:** Vězeňská košile, kalhoty, Dřevěné cokle a Věznický krumpáč, vše nezničitelné. Proč: hráč se nikdy nezasekne bez krumpáče.

## Materiály a řetězce

- **Ruda je měď** (uživatel): 3 rudy → měděná cihla (tavení) → 2 dráty (tažení), 4 dráty → prsten (navíjení). **Krumpáče se nevyrábějí, jen kupují a jsou drahé** (uživatel).
- **Kůže** (uživatel: musí se upravit): syrový kožich → vyčiněná kůže (1 : 1) → šití zbroje. Proč 1 : 1: při 2 : 1 by přilba chtěla asi 20 krys. Hadry jdou na látkové kusy.
- **Z krys:** ocas (Grim, reputace), kožich (kůže), maso (vaření). Nic z toho se neprodává. **Houby** z dolů na jídlo a lektvary.
- **Výroba stojí 1 energii za krok** (uživatel). Proč: energie nahrazuje čas a hráč nemá stihnout všechno. Nezačne se na poslední bod energie (u stolu se neusíná). Oprava a lekce u Lubora se platí zlaťáky.

## Vybavení kapitoly 1

Výdrž platí pro kvalitu Normální.

| Slot | Kus | Efekt | Jak získat | Výdrž |
|---|---|---|---|---|
| Hlava | Látková čapka | Obrana +1 | šití z hadrů, Výroba 1 | 20 |
| Hlava | Kožená přilba | Obrana +2 | 3 kůže, Výroba 3 | 30 |
| Hlava | Důlní přilba | Obrana +2 | koupit 60 zl | 50 |
| Tělo | Kožená vesta | Obrana +2 | 5 kůží, Výroba 4 | 40 |
| Tělo | Pevná vesta | Obrana +3, Síla +1 | 6 kůží, 2 dráty, Výroba 7 | 50 |
| Nohy | Kožené boty | Obrana +1 | 3 kůže, Výroba 2 | 30 |
| Ruce | Hadrové rukavice | zóna těžby +2 % | hadry, Výroba 1 | 20 |
| Ruce | Kožené rukavice | zóna +3 %, Obrana +1 | 2 kůže, Výroba 4 | 30 |
| Nástroj | Pevný krumpáč | zóna +5 %, těžba +1, Síla při Úderu +1 | koupit 100 zl, nebo úkol 8 | nemá |
| Nástroj | Mistrovský krumpáč | zóna +8 %, těžba +3, Síla při Úderu +2 | koupit 300 zl | nemá |
| Talisman | Kamenný amulet | Moudrost +1 | úkol 3 | nemá |
| Talisman | Zub velké krysy | Obrana +1 | dungeon | nemá |
| Plášť | Šamanský plášť | mana +3, Moudrost +1 | Š3, nezničitelný | nemá |
| Prsten | Měděný prsten (6 druhů) | +1 k vlastnosti | Výroba 3 až 8 podle vlastnosti | 30 |
| Prsten | Prsten vytrvalosti | +1 maximum energie, nejvýš 2 | Výroba 5 | 30 |
| Prsten | Havířský / ochrany / many | zóna +3 % / Obrana +1 / mana +2 | Výroba 4 / 6 / 7 | 30 |

- Prsteny (uživatel: až 5, bonusy do statistik) se skládají. Recepty vlastností: Odolnost 3, Síla 4, Obratnost 5, Moudrost 6, Inteligence 7, Charisma 8.
- Prsten vytrvalosti stojí 5 energie a vrací 1 denně, vyplatí se po pěti dnech. Proč nejvýš 2: energie má zůstat vzácná.
- Ceny krumpáčů: Pevný je práce na týden, Mistrovský na většinu kapitoly.

## Kvalita

Deset stupňů, aby bylo kam růst v dalších kapitolách (uživatel). V kapitole 1 se vyrobí nejvýš Normální, Dobrá jen z bonusu Mistrovské dílo.

| Stupeň | Výdrž | | Stupeň | Výdrž a efekt |
|---|---|---|---|---|
| Zmetek | 40 % | | Výborná | 150 %, efekt +1 |
| Špatná | 60 % | | Mistrovská | 180 %, +1 |
| Slabá | 80 % | | Vynikající | 210 %, +2 |
| Normální | 100 % | | Legendární | 250 %, +2 |
| Dobrá | 125 % | | Mýtická | 300 %, +3 |

- Špatná kvalita snižuje jen výdrž, efekt zůstává (uživatel: špatná výroba = nízká výdrž). Proč: špatný kus má pořád k něčemu být.
- Kupovaný kus je Normální. Přesnost minihry: do 29 % Zmetek, do 54 % Špatná, do 79 % Slabá, od 80 % Normální.

## Výdrž a oprava

- **Opotřebení:** každý přijatý zásah ubere 1 jednomu náhodnému kusu oděvu, který ještě drží (dřív všem čtyřem; výdrž všech kusů je od 11. 12. 2026 dvojnásobná, uživatel), rukavice −1 za ložisko, prsteny −1 za noc. Krumpáče jsou nezničitelné (uživatel 10. 12. 2026), neopotřebí se ani neopravují. Rozbitý kus nemizí, jde opravit.
- **Vlastní oprava** u pracovního stolu: jedno kolo minihry materiálu, 1 materiál a 1 energie, výdrž podle přesnosti vůči hranici plné opravy: úroveň řemesla kusu (kapitola 2 Šití, Kování; kapitola 1 Výroba) 1 potřebuje 94 %, každá další o 6 bodů méně, úroveň 10 jen 40 % (uživatel 11. 12. 2026), maximum −10 % (po V3 −5 %). Proč: kus nemá žít věčně a hráč má důvod vyrábět nové.
- **Oprava u Lubora:** úplná, 1 zl za bod (po V5 za 2 body), maximum také −10 %. Proč: zlaťáky nahrazují energii pro toho, kdo nechce minihru.

## Rozebírání

Zadal uživatel 7. 12. 2026, pravidla Claude. Hlavní zásada (uživatel): rozebráním se suroviny vždy ztrácejí.

- **Kde:** u pracoviště materiálu, v jeho nabídce pod recepty. Kůže a látka u šicího stolu, kov a prsteny u kovadliny, Pevná vesta u obou. Batoh u kusu napíše, kde se rozebírá.
- **Cena:** 1 energie za krok, bez minihry, bonusů a zkušeností (proč: smyčka vyrobit a rozebrat nesmí nic namnožit). Dávka šipkami ←/→ jako u hotových kusů (1 / 2 / 3 podle Výroby), bere nejhorší kusy první. Rozebírá se jen nenošený kus.
- **Výnos:** polovina surovin skutečně vložených do kusu, dolů, bez minima. Kus si při výrobě pamatuje, co spotřeboval (ušetřená surovina z Bez odpadu = menší výnos). Kus bez záznamu: polovina receptu, nebo pevný výnos: Důlní přilba 1 cihla, Věznický krumpáč 1 cihla, Pevný a Krumpáč z minulosti 2, Mistrovský 4, vězeňská košile 1 hadr, cokle nic (dřevo ve hře není), Šamanský plášť 2 hadry a 1 kůže. Talismany nejdou.
- **Pojistky:** krumpáč a plášť jen náhradní (jeden kus slotu musí zůstat). Dobrý kus, kus, který chce zakázka, a plášť se rozeberou až druhým Enterem po upozornění. Náhled ukáže výnos vedle ceny u Grima.

## Okno výsledku

Zadal uživatel 7. 12. 2026, rozvržení Claude. Po výrobě, opravě (u stolu i u Lubora) a rozebrání se místo seznamu ukáže okno a čeká na Enter. Dávka = jedno okno.

- **Výroba:** co a kolik, kvalita a přesnost (u zpracování kolik z dávky se povedlo), účinky kusu a výdrž, spotřebované suroviny a energie, bonusy, zkušenosti Výroby a nová úroveň.
- **Oprava:** kus a kvalita, výdrž před a po, nové maximum, co to stálo (materiál, energie, přesnost, nebo zlaťáky).
- **Rozebrání:** kusy s kvalitou a stavem, vloženo, získáno, ztraceno, energie.
- **Nastavení:** plné okno (výchozí), nebo zkrácené, jen řádek v panelu vpravo bez čekání (uživatel). Proč: dlouhá série dávek by jinak otravovala.

## Dílna a pracoviště

Dílna na jižní zdi nádvoří, vede ji Lubor Šik (stráže). Příběh a stopa V1 až V5 jsou v pribeh-kapitola-1.

- **Od dne 2 otevřená celý den** (uživatel). Den 1 jen při úvodní prohlídce. Hráč volí, jestli energii dá ráno do výroby, nebo do dolů.
- **Každý krok u svého pracoviště** (uživatel zadal, obsah Claude). Proč: dílna má být místo, kde se chodí od stroje ke stroji, ne jedno menu.

| Pracoviště | Co | Minihra (vlastnost) |
|---|---|---|
| Káď a rám | vydělávání kůže | Buben (Moudrost) |
| Šicí stůl | šití oděvů a zbroje | Steh (Obratnost) |
| Výheň | tavení cihel | Žár (Odolnost) |
| Kovadlina | dráty a prsteny | Napětí (Síla), Kroužek (Inteligence) |
| Pec | vaření | Žár s užším pásmem (Odolnost) |
| Pracovní stůl | vlastní opravy, tabule zakázek s odevzdáním | kolo minihry materiálu |
| Lubor | opravy za zlaťáky, lekce, úkoly V | |

- **Šipka** po kroku ukáže pracoviště, kde řetězec pokračuje. Vypíná se v Nastavení.
- Pracoviště se v kapitole 1 nevylepšují (uživatel). Nápad na později: měch, napínák, průvlak u Lubora.
- **Lekce:** od V1 jednou denně 10 zl za 5 bodů Výroby a +1 za každý bod Inteligence (uživatel 7. 12. 2026), bez energie, strop podle stopy V (po V1 do Výroby 3, po V2 do 5, po V4 do 7). Proč: zlaťáky nahrazují energii, ale stropem nejde Výrobu jen koupit.
- **Úkoly V1 až V5** nepovinné: zkušenosti, Pečlivá oprava (V3), sleva oprav na polovinu (V5).

## Výroba

- Dovednost **Výroba 1 až 10.** Zkušenosti: zpracování 1, hotový kus 3 + úroveň receptu, steak 2, kus Dobrá +1. Součty 15, 45, 90, 150, 225, 315, 420, 540, 675.
- **Minihry** (jedno tlačítko nebo šipky): Buben (stisk, když se kruh zavře, 6×), Žár (držením udržet ukazatel v pásmu 8 s), Napětí (pustit v zelené, 3 tahy), Kroužek (zopakovat 4 šipky z paměti), Steh (držet ukazatel na čáře). Každá má obrázek činnosti. Okno roste o 4 % za úroveň Výroby a o 2 % za bod vlastnosti (záporný zmenšuje, nejméně na polovinu).
- **Dávky** šipkami ←/→: zpracování (cihla, drát, kůže, houby) 1 / 2 / 3 / 5 kusů na Výrobě 1 / 2 / 4 / 7, hotové kusy 1 / 1 / 2 / 3. Zpracování pod 80 % přesnosti dá poměrnou část, hotové kusy: každý další zúží okno o 10 %. Steak po jednom. Proč bez denního stropu: užší okno stačí jako hlídač (uživatel).
- **Bonusy po kroku**, 5 % za bod vlastnosti, strop 30 %: Hladký krok (bez energie, Inteligence), Bez odpadu (vrátí surovinu, Obratnost), Dar ducha (+1 kus u zpracování, Moudrost), Mistrovské dílo (Normální → Dobrá při přesnosti od 95 %, Inteligence, 10 % + 5 % za bod).

## Výroba v kapitole 2 (K2-M3, rozestavěná)

Kapitola 1 se nemění. Od přechodu do vesnice platí:

- **Řemesla (podkategorie):** Činění (káď a rám), Šití (šicí stůl), Kování (výheň a kovadlina), Vaření (pec), každé s úrovní 1 až 10 a stejnou tabulkou zkušeností. Recept patří řemeslu podle pracoviště. Alchymie, Truhlařství a Kamenictví přibudou u učitelů a začnou od 1. Odvar z hřibů a Svítivkový nálev jsou zatím ve Vaření, do Alchymie se přesunou s bylinkářkou.
- **Převod:** při přechodu dostanou všechna čtyři řemesla úroveň Výroby z kapitoly 1 (zkušenosti od začátku úrovně). Celková Výroba si nechá své zkušenosti.
- **Zkušenosti:** krok dá plné zkušenosti řemeslu a polovinu (nahoru) celkové Výrobě. Proč vlastní zkušenosti, ne průměr: celková neklesne, když hráč odemkne nový obor (uživatel 10. 12. 2026). Zmetek a Špatná dají jen 1 zkušenost, bez denního stropu.
- **Co řídí co:** celková Výroba okno miniher a dávky (později strom voleb), řemeslo seznam receptů, obtížnost a strop kvality.
- **Obtížnost:** recept jde zkusit až 6 úrovní nad řemeslem (víc je „příliš náročné“). Za každou úroveň nad se prahy kvality posunou o 5 % nahoru (Normální od 85 % při 1 nad, od 100 % při 4 nad). Od 4 nad úrovní výsledek Slabá a horší zničí suroviny (okno „Zkaženo“, +1 zkušenost). Recept ukáže řádek Obtížnost: o kolik je nad, nejlepší dosažitelnou kvalitu a hranici Zmetku.
- **Strop kvality:** Dobrá (Mistrovské dílo) až od úrovně řemesla 6. Vyšší stupně až s vylepšenými pracovišti.
- **Záporné efekty kvality:** Špatná −1, Zmetek −2 ke všem číselným statistikám kusu (Obrana, zóna, energie, mana, vlastnosti). Popis a porovnání ukazují výsledné číslo. Platí i pro kusy vyrobené v kapitole 1.
- **Pracoviště ve vesnici:** kovárna (výheň, kovadlina, stůl), koželužna a krejčovství (káď a rám, šicí stůl), pec v hostinci, pracovní stůl v hájovně (opravy, zakázky), krb v hájovně (recepty pece do úrovně 2: steak, polévka, odvary, zdarma). Oprava u stolu dá 1 zkušenost řemeslu kusu (kůže a látka Šití, měď Kování). **Dílny vesnice jsou zdarma** (uživatel 11. 12. 2026), vybavení se platí v denní platbě starostovi: 4 zl (od 12. 12. 2026, dřív 5), o 1 zl míň za každých 10 u výrobců (zvedají je zakázky), od 40 zdarma; Dílenská známost ho ruší. Při záporné reputaci u výrobců jsou dílny zavřené. Dřív denní vstup 4 zl za místo; zrušen, protože robotovi bral výrobní den.
- **Výztuž (druhý slot materiálu):** kožená přilba, vesta, pevná vesta, boty a rukavice jdou vyrobit s 1 kusem výztuže, každá varianta je v dílně zvlášť: měděný drát Obrana +1 a Obratnost −1, **měděný plát** Obrana +2 a Obratnost −2, hadr mana +1 a Obrana −1. Kus si výztuž pamatuje (popis, rozebírání). Měděný plát se kove na kovadlině ze 2 cihel (Kování 3, jen kapitola 2). Ozdoba (třetí slot) přijde s jádry.
- **Dřevo a Kácení (zatím, doladí se):** Kácení je samostatná úroveň (tabulka jako Výroba, ve Statech). Ve vesnici jsou zatím 2 stromy ke kácení (na návsi a u kovárny, les přijde v K2-M5). Potřeba je **měděná sekyra** v batohu (obchod 25 zl nebo kovadlina: 3 cihly a 1 dřevo, Kování 3), nezničitelná. Strom stojí 1 energii, minihra Kácení na Sílu, výnos 1 až 3 dřeva podle přesnosti, zkušenost = dřevo, strom doroste další den. Dřevo se dá i koupit (4 zl).
- **Truhlařství:** učí kovář Bořek (lekce 10 zl, začíná od 1), u pracovního stolu potřebuje **truhlářskou sadu** (30 zl u kováře, +1 u výrobců, drží se u stolu, nezabírá místo). Recepty: **prkna** (2 dřeva → 1 prkno, úroveň 1), **pohodlná postel** do hájovny (6 prken, úroveň 3, staví se jednou, ráno +1 energie i nad maximum), **rám stanu** (4 prkna, úroveň 2). Minihra Řezba na Obratnost.
- **Kančí kůže** (10. 12. 2026): padá z divočáka, Činění od úrovně 2 ji vyčiní na 2 usně.
- **Stan** (K2-M5): Šití úrovně 3 u šicího stolu, rám stanu + 4 vyčiněné kůže + 4 hadry. Hra si pamatuje nejlepší vyrobený stan, spánek v něm doplní 70 % při kvalitě Normální, o 10 % víc nebo méně za každý stupeň, nejvýš 90 % (plných 100 % jen postel).
- **Alchymie:** učí bylinkářka Liduše Mátová (lekce 10 zl), vaří se u jejího kotlíku (zdarma jako jinde). Léčivé byliny prodává Liduše (3 zl). Recepty: **léčivý lektvar** (3 byliny, úroveň 1), **lektvar energie** (4 byliny, úroveň 3), **houbový odvar** a **svítivkový nálev** (v kapitole 2 se přesunuly z Vaření do Alchymie, krb je už neuvaří). Minihra Kapky na Inteligenci.
- **Kamenictví:** učí kameník Hynek (lekce 10 zl), prodává měkký kámen (3 zl) a **kamenickou sadu** (30 zl, drží se u stolu). Recepty u pracovního stolu: **opracovaný kámen** (2 měkké kameny, úroveň 1, prodej 8 zl), **kamenný amulet** (2 měkké kameny a 1 opracovaný, úroveň 3, Moudrost +1, nezničitelný). Minihra Štěpení na Moudrost. Tvrdé kameny a lepší sady (80 a 150 zl) zatím ne. **Sošky z opálu** (K2-M7, 9.12): **opálová soška** (2 Temné opály, úroveň 3, talisman Odolnost +2 a Síla +1, **Prokletý**: nasazení přinese stav Kletba, −2 max. energie, Moudrost −1, ráno −1 energie, i po sundání do očištění) a **posvátná soška** (1 posvěcený opál a 1 opracovaný kámen, úroveň 3, Obrana 1 a Moudrost +1, bez kletby). Obě nezničitelné a neprodejné. Temný opál se prodá za 1 zl, posvěcený za 4 zl.
- **Nové minihry zatím převezmou mechaniku i obrázky stávajících** a mají jen vlastní nápovědu: Kácení jako tažení drátu, Řezba jako šití, Kapky jako navíjení, Štěpení jako vydělávání. Vlastní obrázky a pravidla až po hraní.
- **Strom voleb Výroby:** na celkové Výrobě 3, 5, 7 a 9 nabídne dílna dvě schopnosti, vybraná platí napořád (Staty ji ukazují). 3: **Pevná ruka** (okno miniher +10 %) nebo **Rychlé ruce** (dávka +1). 5: **Rychlá práce** (první krok dne bez energie) nebo **Dílenská známost** (za vybavení vesnice se neplatí, jen nájem). 7: **Mistr řemesla** (Mistrovské dílo +10 % a od přesnosti 90 %) nebo **Zkušený učeň** (nad úrovní jen +3 % za úroveň, zkažení až od 5 nad). 9: **Mistr dílny** (Dobrá od úrovně řemesla 4) nebo **Opravář** (oprava nesníží maximum). Proč tyto: nepřekrývají se s bonusy po kroku (Hladký krok, Bez odpadu, Dar ducha) ani s Charismou u prodeje.
- **Truhla v hájovně** (40 míst): materiály z ní platí na všech pracovištích a pro úkoly, nejdřív se bere z batohu. Zatím bez kusů vybavení a bez prodeje z truhly.
- **Statistiky:** obrazovka Staty ukazuje celkovou Výrobu a pod ní řemesla, dílna v nadpisu úroveň řemesla pracoviště.

## Prodej a zakázky

- **Prodej** (uživatel: ano, ale levně): Grim vykoupí hotové kusy za 50 % hodnoty × kvalita (Zmetek 25 %, Špatná 50 %, Slabá 75 %, Normální 100 %, Dobrá 125 %) × stav odolnosti, Charisma +3 % za bod. Polotovary a kořist ne. Hodnota kusu = 2 × hodnota surovin z receptu (uživatel 9. 12. 2026): hadr 1, vyčiněná kůže 4, drát 1,5 (cihla = 3 rudy po 1 zl, 2 dráty). Vychází: čapka 8, hadrové rukavice 6, boty 24, kožené rukavice 16, přilba 24, vesta 40, Pevná vesta 54, každý prsten 12. Proč kůže 4: tak už sedí přilba a Pevná vesta (Claude). Proč levně: prodej je nouzová cesta, vydělává se na zakázkách.
- **Zakázky** (uživatel zadal, obsah Claude): v rozhovoru, nejvýš 2 aktivní (od Charismy +3 tři), limit ve dnech, nový nenošený kus. Normální platí plnou hodnotu, Slabá 75 %, Dobrá +25 % a +1 reputace, Charisma +3 % za bod. Splnění +2 (Normální +3), nesplnění −2. Proč stejná ztráta jako zisk: limit má mít váhu a výroba nemá být farma reputace.
- **Kapitola 2 (uživatel 11. 12. 2026):** výkup hotových kusů za **celou hodnotu**, ale každý prodaný kus stejného druhu srazí cenu o 20 % (nasycení trhu), za noc se vrátí o krok. Smyčku nákup surovin → výroba → prodej hlídá cena surovin v obchodě (kupované suroviny stojí aspoň celou hodnotu kusu, test_orders). Zakázky kapitoly 2 jen z kůže a mědi, žádné hadry (kovář: prsten Odolnosti, prsten Síly; Strnad: boty, kožené rukavice). Po nich **opakované zakázky**: kovář prsteny (Odolnost, Síla, Horník), Strnad boty, přilba, rukavice; kvalita aspoň Normální, 3 až 4 dny, platí **dvojnásobek hodnoty**, zadavatel nabídne další 2 dny po vyřízení (čísla Claude).

| # | Zadavatel | Zakázka | Min. kvalita | Limit | Odemkne se |
|---|---|---|---|---|---|
| 1 | Grim | 2× Látková čapka | Slabá | 4 dny | Výroba 1, den 3 |
| 2 | Jirka | Kožené boty | Slabá | 6 dní | Výroba 2 |
| 3 | Dorgan | Prsten Odolnosti | Normální | 6 dní | Výroba 3, po úkolu 1 |
| 4 | Grim | 2× Hadrové rukavice | Slabá | 5 dní | po zakázce 1 |
| 5 | Dorgan | Kožené rukavice | Slabá | 6 dní | Výroba 4, po zakázce 3 |
| 6 | Valek | Kožená vesta | Slabá | 8 dní | Výroba 4, stráže +10 |
| 7 | Valek | Pevná vesta | Normální | 9 dní | Výroba 7, po zakázce 6 |

Všechny zakázky chtějí asi 31 energie a 16 kůží, hráč musí vybírat. Riskantní zakázky od Pištíka [OTEVŘENÉ].

## Jídlo, vaření a houby

- **Dvě jídla denně** (uživatel): snídaně v jídelně ráno zdarma (+2 energie i nad maximum, +2 životy, po Lepší polévce +3) a nejvýš jedno další jídlo z batohu kdykoli mimo boj. Kdo za den nejí, je **Hladový**: ráno jen polovina energie, dokud se nenají. Proč: spánek doplňuje vše, jídlo by jinak nemělo smysl, a jídlo nejde kupovat jako levná energie.
- **Druhé jídlo:** Chléb se sýrem 3 zl (+3 energie), Dušené maso 8 zl (+2 energie, +1 Síla), Houbová polévka (+2 energie, +4 životy), krysí steak podle kvality, Houbový steak (+3 energie).
- **Krysí steak** (uživatel): 1 maso → 1 steak u pece, Výroba 2. Zmetek ráno −3 energie (Těžký žaludek), Špatná −1, Slabá jen nasytí, Normální +3. Vaření je krok Výroby, ne vlastní dovednost (proč: malé systémy). Maso nehnije (hlídat stáří kusů by bylo složité).
- **Houbový steak** (uživatel 7. 12. 2026): jakýkoli krysí steak (spotřebuje se nejhorší) a 1 hřib u pece, Výroba 4. Vždy +3 energie a Těžký žaludek po něm nenastane. Proč: spálený steak jde zachránit hřibem.
- **Houby** (uživatel): Jeskynní hřib (oblast 1: 4, oblast 2: 3) a Svítivka (oblast 2: 2, oblast 3: 4) rostou na volné podlaze každý den jinde, sebraná až další den. Sběr je zdarma. Recepty u pece (Výroba 2): polévka (3 hřiby), odvar (2 hřiby, léčí 1d4 + 1, vyléčí Hanuše), Svítivkový nálev (3 svítivky, +4 many). Svítivka z batohu zvětší světlo v dolech. Grim je vykupuje za 1 a 2 zl, Pištík dráž za 2 a 3 zl (uživatel 7. 12. 2026).
- **Kamarád Jirka** (uživatel zadal, podrobnosti Claude) podle reputace u vězňů: od +10 ráno připomene, že hrdina nejedl, od +20 večer prodá steak Slabá za 4 zl, od +40 dá Normální zdarma. Proč: hlad se projeví až po spánku a hráč na něj snadno zapomene.

## Otevřené otázky

1. Vystačí kůže na vlastní vybavení i zakázky? Ověřit hraním.
2. Ceny krumpáčů po zrychlení těžby (Pevný asi za 6 dní, Mistrovský za 12).
3. Nenutí energie hráče k jediné činnosti za den?
4. Lekce u Lubora: nevyplatí se moc, nebo vůbec?
5. Pištík jako zadavatel riskantních zakázek.
