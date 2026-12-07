# Ticho pod Kelmarem: deník rozhodnutí

Nejnovější nahoře. Zapisujeme, co jsme se rozhodli a proč.

## 2026-12-05

- **UI, inventář a výroba** (zadal uživatel, itemy, čísla a minihry rozhodl Claude, lze změnit, podrobnosti v inventar-a-vyroba):
  - **Uživatel rozhodl:** kožená přilba dává Obranu +2 a hráč si ji vyrobí z kůže. Ruda je měď a krumpáče se nedají vyrobit, jen koupit (drahé). Kůže i měď se před použitím zpracovávají: kůže se vydělá, ruda se taví na cihly, z nich se tahají dráty a z drátů se dělají drátěné prsteny (až 5 na sobě, bonusy do statistik). Zbroj z kůže se šije. Každý krok má minihru. Vybavení se opotřebovává a opravuje, špatně vyrobené má nízkou odolnost. Hlad jako negativní stav. Kvalita o 10 stupních, v kapitole 1 nejvýš Normální.
  - **Claude doplnil:** HUD a menu, 24 míst v inventáři a 6 slotů plus 5 prstenů, seznam vybavení s odolností, prsten dává +1 dílčí bod vlastnosti, šest minihr (Úder, Buben, Žár, Napětí, Kroužek, Steh), stupně kvality (Zmetek, Špatná, Slabá, Normální, Dobrá, Výborná, Mistrovská, Vynikající, Legendární, Mýtická), oprava u stolu s minihrou a u vedoucího směny za zlaťáky (každá oprava sníží maximum o 10 %), Hladový (energie po spánku jen na polovinu), výroba bez energie.
  - **Přepracování těžby:** ložisko má odolnost (původně oblast 1: 5 až 15, 2: 10 až 20, 3: 15 až 25, téhož dne sníženo na polovinu, viz níže), úder ubere těžba / 2, těžba nebo těžba + 2, každý úder stojí 1 energii, výnos ložiska 3, 4 a 5 kusů mědi. Důvod: těžba byla příliš rychlá a růst úrovně nebyl vidět.

- **Druhé kolo úprav výroby a těžby** (uživatel zadal a rozhodl, čísla a obsah doplnil Claude, lze změnit, podrobnosti v inventar-a-vyroba a design-dokumentu):
  - **Uživatel rozhodl:**
    - Odolnost ložisek zhruba na polovinu: 3 až 8, 5 až 10 a 8 až 13.
    - Minihry zatím necháme.
    - Vyrobené kusy jdou prodat, ale levně.
    - Zakázky od stráží a spoluvězňů na výrobu s časovým limitem. Platí lépe než prodej, přidají reputaci a při nestihnutí ji seberou. Roli hraje kvalita kusu.
    - Kamarád upozorní ráno, že se hrdina nenajedl, a večer mu nabídne steak z krysy.
    - Z krys padá maso, přibývá vaření. Steak léčí, ale snižuje energii podle kvality masa.
  - **Claude doplnil:**
    - Prodej: 50 % hodnoty kusu × koeficient kvality (25, 50, 75, 100 %) × stav odolnosti. Polotovary, maso a kořist se neprodávají.
    - Zakázky: nejvýš 2 aktivní, 7 pevných zakázek (Grim, Valek, Dorgan, Jirka), min. kvalita Slabá nebo Normální, Slabá platí 75 %, splnění +2, Normální kvalita +3, nesplnění −2. Důvod: ztráta stejná jako zisk, aby limit měl váhu a výroba nebyla farma reputace.
    - Vaření: krok Výroby (ne samostatná dovednost), minihra Žár, recept od Výroby 2, steak léčí +1 až +4 a **Těžký žaludek** −4 až −1 maxima energie podle kvality. **Stav trvá do příštího odevzdání normy**, aby večerní steak neměl cenu nula (spánek by energii doplnil).
    - Kamarád je zatím Jirka Smola: od +10 u vězňů ranní upozornění, od +20 večerní nabídka steaku za 4 zlaťáky (Slabá), od +40 steak zdarma (Normální).
    - **Norma = 2 × úroveň těžby** (pracovně, návrh z prvního kola, ověří se hrou).
  - **Kritické poznámky, na které Claude upozornil:**
    - Po zpolovinění odolnosti vydělá úroveň 1 asi 10 kusů denně (dřív 5) a od úrovně 7 hráč vytěží všech 6 ložisek, růst těžby se tam pozná jen na energii. Sledovat při testu.
    - Kůže byla příliš vzácná (přilba by chtěla asi 20 krys), proto: vyčinění 1 kožich → 1 kůže, kožich z krysy 50 % (dřív 30 %), z velké krysy vždy (dřív 50 %).
    - Samostatnou dovednost Vaření lze přidat později, třeba v další kapitole.

- **Třetí kolo: energie jako hlavní zdroj a nové schopnosti** (uživatel zadal a rozhodl, čísla a odemykání doplnil Claude, lze změnit, podrobnosti v design-dokumentu, sekce Duchové a schopnosti a Energie a mana):
  - **Uživatel rozhodl:**
    - Těžba zůstává. Energie je nejdůležitější komodita a nahrazuje čas, takže stojí energii vše: boj, výroba i těžba.
    - Schopnosti se předělávají na pět: Úder krumpáčem (silný, stojí energii, nízká šance na zásah), Léčení za manu, Blesk (za trochu many na jednoho nepřítele), Meditace (dodá manu a energii), Bouře (větší blesk za manu a cooldown na všechny nepřátele, nezná se od začátku). Do boje se berou jen čtyři.
  - **Claude doplnil:**
    - **Výroba teď stojí 1 energii za krok** (původně byla zdarma). Výroba se nezačne na poslední bod energie, oprava u vedoucího směny je za zlaťáky bez energie.
    - **Úder:** 2 energie, zásah d20 + Síla + bonus dovednosti − 5 (45 % na krysu, 30 % na velkou, 25 % na Krysí matku), poškození 2d8 + 2 × Síla, krumpáč se při něm opotřebovává (Pevný +1 a Mistrovský +2 k zásahu).
    - **Léčení** 1 energie a 2 many, **Blesk** 1 a 2 (80 % na krysu, 1d8 + Moudrost), **Meditace** 0 a cooldown 4 (+4 many, první použití za den +2 energie), **Bouře** 1 energie a 5 many, cooldown 3, 3d8 + Moudrost všem.
    - **Bouře se učí od úrovně 5 a po 10 seslaných Blescích.** Menu ukazuje postup. Důvod: odměna za používání ducha blesků, přijde těsně před dungeonem a hráč musí vybírat čtyři schopnosti z pěti.
    - **Simulace Krysí matky** (úroveň 5, plná energie): bez Bouře asi 20 % výher, s Bouří, Bleskem a dalšími dvěma schopnostmi 80 až 84 %. Bouře je pro bosse nutná, volba je Úder, Léčení, Meditace.
    - **Úkol 3** už nepotřebuje Čistou vodu: Léčení od úrovně 3 ukončí i otravu. Dorgan neučí Čistou vodu, radí s těžbou a mědí.
    - Schopnosti Posila, Slovo uzdravení, Čistá voda a vlastní schopnost 2. stupně odpadly (mohou přijít v další kapitole). Přejmenování: Jiskra je Blesk, Zacelení je Léčení, Hromový náraz a Výboj jsou Bouře.
  - **Dopad na kód:** Claude Code musí přepsat schopnosti a robota (test_playthrough), drop rate kožichů a masa a energii výroby.

- **Čtvrté kolo: energie, ložiska, spouštěče úkolů, oblasti dolů, úvod** (uživatel zadal, obsah a čísla Claude, lze změnit, podrobnosti v design-dokumentu, pribeh-kapitola-1, inventar-a-vyroba a postavy-a-nestvury):
  - **Uživatel rozhodl:**
    - Velikost energie: základ 10 + Odolnost. Chce prsteny, které energii přidávají. Hráči má zbýt málo energie, aby nemohl mít v 10. dni všechno vyrobeno, protože je ve vězení a prochází rutinou.
    - Ložiska i nepřátelé se obnoví vždy, když hrdina doly opustí a zase se vrátí. Strop 6 ložisek proto nevadí.
    - Jirka Smola jako kamarád je v pořádku.
    - Úkoly se nesmějí dát všechny hned první den. Chce postupné spouštěče a další úkoly.
    - Tři oblasti dolů (první hned, druhá a třetí od vyšší úrovně těžby) rozpracovat, ve vyšších silnější nepřátelé a větší skupiny.
    - Scénář: úvod u předáka (proč tu hrdina je, jak doly fungují), pak ho provede některý vězeň.
  - **Claude doplnil:**
    - **Prsten vytrvalosti:** +1 maximum energie, nejvýš 2 na sobě, Výroba 5, stojí 5 energie na výrobu. Vyplatí se po pěti dnech. Strop energie na konci kapitoly asi 16.
    - **Oblasti dolů:** tabulka skupin podle oblasti (1: 1 až 2 krysy, 2: velké krysy a skupiny po 3, 3: velké krysy a **Krysí strážce** s 20 životy). Simulace: oblast 3 je bez Bouře nehratelná (0 až 46 % na úrovni 4) a s Bouří průchozí (70 až 99 % na úrovni 5). Upozornění: od úrovně 5 Bouře skoro zničí skupiny v oblastech 1 a 2.
    - **Spouštěče:** nejvýš jeden nový úkol za den, podmínky (den, reputace, úroveň), nápověda postav. Úkol 1 od dne 2, úkol 2 od dne 4, úkol 3 od dne 6, úkol 4 od dne 7, úkol 5 od dne 14. Tři nové vedlejší úkoly: Podpěry pro štolu, Hlášení o škůdcích, Stopa po předchozím vězni (fragment pečeti, háček na konec).
    - **Úvod:** hrdina se probudí v kanceláři Valeka (duch léčení se ozve), položí tři otázky (proč tu je, jak to funguje, co má dělat), pak ho Jirka provede po věznici a hráč se naučí Meditaci, jídlo, Úder, Blesk a těžbu. Úvod trvá asi 10 minut.
  - **Dopad na kód:** ložiska a nepřátelé se obnovují při vstupu do oblasti, nový nepřítel Krysí strážce, nová tabulka skupin podle oblasti, Prsten vytrvalosti (maximum energie), spouštěče úkolů (nejdřívější den a podmínky), úvodní scéna a tutorial. Claude Code už udělal tři oblasti, čísla (3 až 8 odolnost, 2, 3 a 4 skupiny) je třeba ověřit proti dokumentaci.
  - **Otevřená otázka:** po obnově ložisek poroste příjem rudy od úrovně 7 (odhad 35 až 50 kusů denně na úrovni 9 a 10 při normě 18 až 20), ověřit hrou.
- **Páté kolo: zvrat se šamanstvím a ocasy u Grima** (uživatel zadal, obsah a čísla Claude, lze změnit, podrobnosti v pribeh-kapitola-1 sekce Zvrat, v design-dokumentu sekce Duchové a schopnosti):
  - **Uživatel rozhodl:** hrdina na začátku není šaman a nemá šamanské schopnosti. Něco ho odemkne, pak jde za předákem, zjistí, že je šaman, a ten ho zaučí. Bouři se naučí od něj ve správnou dobu. Předák mu dává šamanské úkoly za zkušenosti. Krysí ocasy se odevzdávají vedoucímu směny spolu s denní kvótou, ne předákovi.
  - **Claude doplnil:** odemkne ho **Šeptající žíla** v oblasti 1 (od dne 3), z níž padne **Šeptající střep**, který hrdinu zavede k Valekovi. Valek je tajný šaman. Pět šamanských úkolů: Š1 Šeptající střep (den 3, Léčení a Meditace), Š2 Hlas ducha blesků (den 5, úroveň 2, Blesk), Š3 Tři večery ticha (den 10), Š4 Kámen pro ducha (den 11), Š5 Zkouška bouře (den 13, úroveň 5, 10 Blesků, Bouře). Zkušenosti 3, 4, 5, 6, 8. Šamanská stopa má vlastní limit jednoho úkolu a nepočítá se do dvou hlavních. Š1 až Š5 jsou povinné pro propuštění, Š5 je podmínka úkolu 5. Ocasy: Grim je bere večer s normou, úkol 7 se odevzdává u Grima.
  - **Dopad na kód:** hrdina začíná jen s Úderem, odemykání schopností podle úkolů Š1, Š2, Š5, Šeptající žíla (od dne 3), Hřmotný kámen, Tichý kámen ve střední oblasti, střep jako předmět úkolu, odevzdání ocasů v dialogu s Grimem místo Valekem, nový úvod bez ducha, ranní událost se zraněným vězněm bez kouzla před Š1, úkol 3 závisí na Š1, úkol 5 na Š5. Podložka na meditaci funguje od Š1.
  - **Simulace:** do dne 5 jen Úder, krysa stojí 4 až 7 energie místo 1 až 2 (jedna krysa 97 %, dvě 79 % výhra při energii 12), viz design-dokument.
  - **Otevřená otázka:** proč se Valek skrývá a zda zná hrdinovo tělo (kapitola 2).
  - **Dodatek (uživatel schválil zvrat, první krysa zůstává ve dni 2):** místo posunu krysy se zvyšuje šance na útěk. Útěk je d20 + Obratnost proti obtížnosti podle nepřítele: krysa 5 (90 %), velká krysa 10 (65 %), strážce 12 (55 %), Krysí matka 14 (45 %). Po útěku boj končí bez zkušeností a kořisti, skupina zmizí do dalšího vstupu. Jirka hráči před vchodem do dolů poradí, ať se krysám vyhýbá a utíká před nimi. Dopad na kód: obtížnost útěku podle typu nepřítele, zmizení skupiny po útěku, nápověda u Útěku v prvním boji, Jirkova hláška v tutoriálu.
- **Šesté kolo: jedna krysa do Blesku a mistr Lubor Šik** (uživatel zadal, obsah a čísla Claude, lze změnit, podrobnosti v pribeh-kapitola-1 sekce Mistr Lubor Šik, v inventar-a-vyroba sekce Dílna a v design-dokumentu sekce Duchové a schopnosti):
  - **Uživatel rozhodl:** do doby, než se hrdina naučí šamanské schopnosti, na něj nikdy neútočí víc než 1 krysa. Stopa úkolů jako u šamana má být i u výrobce. Jirka při úvodní cestě ukáže dílny vězňů a představí místního výrobce, zaměstnance věznice. Ten hrdinu postupně zaučuje (i za peníze), zadává mu úkoly a opravuje vybavení, a to u něj, ne u vedoucího směny.
  - **Claude doplnil, omezení krys:** platí do **Blesku** (Š2, den 5), ne do Léčení (Š1, den 3). Důvod: Léčení nezabíjí a dvě krysy by zůstaly stejně drahé (79 % výhra, asi 7 energie). Skupiny s víc nepřáteli se do Blesku nahradí jedním nepřítelem. Posun na Š1 je změna jedné podmínky.
  - **Claude doplnil, Lubor:** dílenský mistr **Lubor Šik** (stráže), dílna na jižní zdi nádvoří. Výroba se přesouvá z ubikace do dílny (vaření zůstává u ohniště). Oprava za zlaťáky se přesouvá od Grima k Luborovi (1 zlaťák za bod, maximum −10 %). Lekce: 10 zlaťáků za 5 bodů Výroby, jednou za den, bez energie, strop podle postupu. Stopa V1 až V5 (dny 2, 4, 7, 9, 12, nepovinná): První steh, Cihla do žáru, Oprava není hanba (Pečlivá oprava, vlastní oprava −5 % místo −10 %), Kožená zkouška, Prsten z drátu (sleva oprav na polovinu).
  - **Změna pravidla:** místo „jeden nový úkol za den“ platí jeden nový hlavní a jeden nový mistrovský (Š nebo V), protože dny 2 až 14 už byly obsazené. Nejvýš čtyři aktivní úkoly najednou (dva hlavní, jeden Š, jeden V).
  - **Dopad na kód:** generátor skupin s omezením podle splněného Š2, nová postava a mapa Dílna (na jižní zdi), výroba přesunuta do dílny, nabídka oprav u Lubora (Grim bez oprav), lekce s denním limitem a stropem, úkoly V1 až V5 s podmínkami, Pečlivá oprava (5 %), sleva oprav, kus z V1 až V5 se po kontrole vrací hráči.
  - **Otevřená otázka:** zda lekce nejsou příliš silné nebo slabé, ověřit hrou (inventar-a-vyroba, otevřená otázka 8).
- **Sedmé kolo: nápověda k vlastnostem, vybavení a schopnostem** (uživatel zadal, obsah Claude, lze změnit, podrobnosti v inventar-a-vyroba sekce Nápověda v menu a v pribeh-kapitola-1 sekce Zvrat):
  - **Uživatel rozhodl:** šaman má hráči vysvětlit, které vlastnosti ovlivňují co (silnější kouzla dává Moudrost, Síla má vliv na jiné věci). Menu s vybavením má ukazovat, co nasazený kus zlepšuje a na co působí. Menu výběru schopností má mít větší popis.
  - **Claude doplnil:** Valek v Š1 vysvětlí vlastnosti jednou větou na každou (Jirka při tutoriálu těžby dodá, že úder a zelená zóna stojí na Síle). Záložka Postava ukazuje u každé vlastnosti seznam „Ovlivňuje“ s aktuálními čísly. Obrazovka růstu úrovně ukáže, co by bod změnil. Menu vybavení má řádek „Zlepšuje“ s konkrétním dopadem (například Obrana 12 → 14, o 10 % méně zásahů), souhrn postavy a šipky změn. Menu Schopnosti má velký popis s cenami, šancemi a poškozením pro aktuální postavu, „Roste s“ a u zamčených schopností „Jak se naučit“.
  - **Upozornění:** zbraň v kapitole 1 není, „zbraní“ je krumpáč ve slotu Nástroj. Vliv Inteligence a Charismy má zatím jen obecný popis, čísla čekají na rozhodnutí (návrh v inventar-a-vyroba, otevřená otázka 9).
  - **Uživatel 5. 12. 2026 (11:30):** čísla vlivu Inteligence a Charismy i cenu lekcí, stropy a odměny V1 až V5 zatím necháváme takto, doladí se hrou.
  - **Uživatel 5. 12. 2026 (11:30):** den je jen nejdřívější podmínka spouštěče, ne jediná. Další úkol stopy (Š, V) i hlavní úkol se nabídne až po dokončení předchozího v řetězu a splnění ostatních podmínek (pribeh-kapitola-1, Spouštěče úkolů). Dopad na kód: spouštěč kontroluje den a zároveň splněný předchozí úkol.
  - **Dopad na kód:** texty vlastností s dosazenými čísly, obrazovka růstu úrovně s náhledem změny, řádek „Zlepšuje“ a souhrn v menu vybavení, panel popisu schopností s výpočtem šancí a poškození, Valekův výklad v Š1 a Jirkova věta v tutoriálu, jednorázové zvýraznění záložky Postava.
- **Osmé kolo: mapa věznice a dolů** (uživatel zadal, obsah Claude, lze změnit, podrobnosti v novém dokumentu mapa-tabora-a-dolu):
  - **Uživatel rozhodl:** mapu tábora a dolů popsat podrobně, aby se Claude Code mělo od čeho odpíchnout.
  - **Claude doplnil:** nádvoří 40 x 25 dlaždic s brankou do dolů na severu, kanceláří a skladem nahoře, ubikací, jídelnou, dílnou a skrytým koutem dole a mříží tunelu na východě (plánek v ASCII se souřadnicemi). Pět interiérů (kancelář, ubikace, jídelna, dílna, kout goblina), sklad bez interiéru (Grim obsluhuje venku). Oblast 1 (48 x 28), oblast 2 (56 x 32), oblast 3 (60 x 34) a dungeon (72 x 28) s rozmístěním šesti ložisek, strážních bodů krys, úkolových bodů (Šeptající žíla, Hřmotný kámen, Tichý kámen, bylinka, skrýš, balík, Dorganův krumpáč), tabulka přechodů a poloh postav ráno a večer.
  - **Pravidlo nepřátel na mapě (návrh):** skupina stojí na místě a nehoní hrdinu, ze 3 dlaždic se otočí s vykřičníkem, boj začne až dotykem. Hráč tak může krysy obejít (sedí k Jirkově radě).
  - **Výjimky:** dílna je ráno zavřená, ale při úvodní prohlídce ve dni 1 otevřená. Večerní obřady Š2 a Š5 jsou v oblasti 1 po odevzdání normy.
  - **Dopad na kód:** Claude Code už tři oblasti má, má porovnat a doplnit podle dokumentu. Závazné jsou počty (6 ložisek, 2, 3 a 4 skupiny), vstupy (těžba 4 a 7), úkolové body a přechody. Doporučeno uložit ASCII mapy jako textová data a generovat z nich TileMap a značky.
  - **Otevřená otázka:** pevná místa ložisek a skupin, nebo losování z okruhu míst (návrh: pevná místa, losuje se jen složení skupiny).
- **Deváté kolo: rozpis dnů 1 až 20** (uživatel zadal, obsah a výpočet Claude, podrobnosti v novém dokumentu rozpis-dnu):
  - **Uživatel rozhodl:** rozepsat průběh kapitoly po dnech podle podkladů.
  - **Claude doplnil:** tabulka dnů 1 až 20 (úkoly, stopy Š a V, nové schopnosti, události) a kontrolní výpočet očekávaných hodnot pro dva typy hráče (těžař, typický). Pravidla jsem nezměnil.
  - **Nálezy (vyřízeno v desátém kole):** úroveň těžby 4 a 7 se kvůli křivce zkušeností těžby stihne až kolem dne 9 až 11 a 23, ale úkoly 3, 7, Š4 a 8 na ni čekají ve dnech 6, 9, 11 a 12. Úkol 8 a oblast 3 se do konce kapitoly nedostanou. Řetěz Š3 až Š5 je kvůli třem večerům Meditace delší, než tabulka tvrdí (Š4 den 13, Š5 den 15, úkol 5 den 16). Reputace +50 u stráží se bez bojů stihne kolem dne 19. Kapitola trvá 18 až 22 dnů.
  - **Návrh:** zkušenosti těžby na polovinu (10, 30, 60 až 450), opravit dny Š3 až Š5, případně zkrátit Š3 na dva večery. Otevřené otázky v rozpis-dnu.

### Desáté kolo: těžba, Š3 a alternativy (5. 12. 2026)
- **Uživatel rozhodl (5. 12. 2026):** délka kapitoly klidně i 30 dnů, není problém. Rozpory v podkladech řeší Claude sám: platí novější informace (Š3 je jeden večer, staré nadpisy a nezaškrtnuté body roadmapy opraveny).

- **Křivka těžby na polovinu:** součty 10, 30, 60, 100, 150, 210, 280, 360, 450. Důvod: těžba 4 a 7 se při staré křivce nestihla včas. Rozhodl uživatel.
- **Š3 "Večer ticha":** jeden večer místo tří večerů, doplněno příběhem o šamanech a duších (Orin, duch ticha). Důvod uživatele: stačí jeden večer. Důvod skrývání šamanů zůstává pro kapitolu 2.
- **Alternativy podmínek úkolů:** zlato nahrazuje energii a čas (Q3 lektvar 20 zl, Q4 záruka 15 zl, Q6 cihly 15 zl, Q7 po Q6, Q8 informace 30 zl, Š5 od dne 15 stačí 5 Blesků). Odměna je při alternativě o 1 až 2 zkušenosti menší. Rozhodl uživatel, podrobnosti Claude.
- **Délka kapitoly 18 až 22 dní** schválena uživatelem.
- **Měď:** uživatel soudí, že těžíme moc. Model: typický hráč přebytek 57 kusů za 20 dní, těžař 195. Výnos ložisek se zatím nemění, čeká na rozhodnutí.

## 2026-12-04

- **Čitelnost textu** (rozhodl Claude na pokyn uživatele, lze změnit): text se kreslí v plném rozlišení okna, hra zůstává 320 × 180 zvětšená. Důvod: ostrý text bez přestavby všech obrazovek. F11 celá obrazovka.

- **Chybějící grafika** (rozhodl uživatel): Claude ji nakreslí sám nebo upraví existující. Důvod: SpriteCook a podobné služby jsou zdarma jen na pár obrázků měsíčně, místní AI je pracná a styl nesedí. Kompletní grafická úprava možná později.

- **Kořist z krys a ranní události** (ocasy a kožichy rozhodl uživatel, události zadal uživatel, jejich obsah a čísla rozhodl Claude, lze změnit, podrobnosti v design-dokumentu, sekce Reputace): ocasy dává hrdina strážím (+1 za ocas), kožichy na pozdější výrobu, šest ranních událostí s volbou pro reputaci u vězňů. Důvod: průchod robotem ukázal 112 dní do propuštění a nedosažitelných +40 u vězňů. Teď 41 dní.

- **Hudba a zvuky** (rozhodl Claude na pokyn uživatele, lze změnit): z balíčku Ninja Adventure, výběr skladeb a zvuků viz design-dokument, Grafika a zvuk. Důvod: stejný balíček jako grafika, CC0, styl sedí; věznice dostala smutnou skladbu, protože hrdina je vězeň.

- **Grafika** (rozhodl uživatel): balíček Ninja Adventure (Pixel-boy, CC0), další balíčky lze přidat. Vzhled postav viz postavy-a-nestvury. Důvod: nejbližší stylu Pokémonů, 16 x 16, portréty do dialogů, hudba a zvuky v jednom balíčku. Jeskynní CC0 balíčky (gtkampos, GrafxKid) jsou z boku, proto ne.
- **Konec kapitoly** (rozhodl Claude na pokyn uživatele, lze změnit, podrobnosti v pribeh-kapitola-1, sekce Konec kapitoly):
  - Propouští předák Valek po odevzdání úkolu s tunelem. Podmínky: +50 u stráží a úkoly 1 až 5. Pátý úkol jsme přidali, protože cílem kapitoly je projít dungeon.
  - Valek zmíní chodbu ven za hnízdem (zvrat) a předá hrdinovi složku s cizím podpisem a pečetí (háček na kapitolu 2).
  - Závěr: čtyři stránky textu a titulky s uvedením SRD. Pak „Hrát dál“ nebo „Ukončit hru“. Důvod: kapitola 2 zatím není, hráč si může dohrát věci ve věznici.
- **Úkol 5 a dungeon** (rozhodl Claude na pokyn uživatele, lze změnit, podrobnosti v pribeh-kapitola-1, sekce Dungeon a boss):
  - Úkol „Krysí hnízdo v tunelu“: Valek ho nabídne při +50 u stráží, Dorgan při +40 u vězňů (a po úkolu 1). Cíl je porazit Krysí matku, odevzdat jde u kteréhokoli z nich. Odměna 10 zkušeností a stráže +5.
  - Tunel se otevře, jakmile úkol běží. Dungeon tvoří tři místnosti s velkými krysami a hnízdo Krysí matky, za ní je průvan (stará chodba ven, využije konec kapitoly).
  - Velká krysa podle SRD: 7 životů, Obrana 13, kousnutí +5 za 1d4 + 3, 3 zkušenosti. Pack Tactics zatím není. Důvod: náš boj zatím výhodu nemá.
  - Krysí matka (síla podle Goblin Boss, CR 1): 30 životů, Obrana 14, drtivé kousnutí 2d6 + 3 (stojí manu, 3×), pak drápy 1d6 + 3, 15 zkušeností. V boji ji doprovázejí 2 velké krysy. Po porážce se už neobjeví, velké krysy se obnovují jako v dolech.
  - Simulace bez lektvarů: úroveň 5 vyhraje asi v 80 % soubojů, úroveň 4 prakticky ne (dojde energie, potřebuje lektvary energie). Důvod: dungeon je na konec kapitoly. Doladí se po testu hraní.
  - Kolaps nebo prohra v dungeonu: stráže hrdinu vynesou do ubikace.
- **Úkoly 1 až 4** (rozhodl Claude na pokyn uživatele, podrobnosti v pribeh-kapitola-1, sekce Úkoly):
  - Nové postavy: mladý vězeň Jirka Smola a nemocný Hanuš Brt.
  - Rozepře má tři volby: nahlásit (stráže +2, vězni −3), krýt (vězni +2, stráže −1), usmířit (Charisma, obtížnost 12).
  - Nemocný potřebuje bylinku a Čistou vodu.
  - Balík: 30 zlaťáků, riziko 25 % (stráže −5), pak černý trh (ruda za 3 zlaťáky, 10% riziko).

- **Tři těžební oblasti** (rozhodl Claude na pokyn uživatele, podrobnosti v design dokumentu, sekce Těžba):
  - Oblasti jdou za sebou, vstup od úrovně těžby 1, 4 a 7.
  - Výnos ze zásahu 2, 3 a 4 kusy, těsně vedle 1, 1 a 2.
  - Krysy: 2, 3 a 4 na mapě, šance na krysu ze žíly 5, 10 a 15 % (+20 % za minutí).

- **Rozložení věznice** (rozhodl Claude na pokyn uživatele, podrobnosti v pribeh-kapitola-1, Mapa dolů a věznice):
  - Nádvoří uprostřed, doly na severu, kancelář vlevo nahoře, sklad vpravo nahoře.
  - Ubikace a jídelna vlevo dole, tunel na východě, goblin vpravo dole.
  - Pištík obchoduje až po úkolu 4.
  - Ukládání F5 zůstává kdekoli, dokud se nerozhodne otázka obtížností.

- **Meditace a lektvary** (rozhodl Claude na pokyn uživatele, podrobnosti v design dokumentu, sekce Energie a mana):
  - **Meditace** jednou denně v ubikaci: polovina many a +1 energie.
  - **Lektvar energie** +4 energie, **lektvar many** +4 many, oba za 15 zlaťáků (výkup 7).

- **Reputace ve hře** (rozhodl Claude na pokyn uživatele, podrobnosti v design dokumentu, sekce Reputace):
  - Stupeň = reputace / 10 a při jeho změně se ukáže hláška.
  - „Občas“ = 50 %. Losuje se ráno a u jídla.
  - Kontrola zabaví čtvrtinu rudy, rival ukradne 2 rudy nebo schová krumpáč (+1 energie za první žílu).
  - Norma ±1 podle kontroly.
  - Otrava: jídlo nic nedá a stojí 3 životy.
  - Pokažené nebo lepší jídlo: ∓1 k náhodné vlastnosti do rána.

- **Průběh dne** (rozhodl Claude na pokyn uživatele, důvody v design dokumentu, sekce Denní cyklus a ekonomika):
  - **Den nemá hodiny**, posouvají ho činy: ráno, těžba (vstup do dolů), večer (odevzdaná norma), spánek začne nový den.
  - **Spánek v posteli** doplní vše.
  - **Jídlo** jednou denně ráno: +4 energie, +2 životy.
  - **Kolaps:** hrdina usne na místě a ráno má vše nejvýš do poloviny.
  - **Prohra v boji:** jako kolaps a krysa navíc ukradne polovinu nesené rudy.
  - **Žíly** se obnoví každý den.

- **Denní norma** (rozhodl Claude na pokyn uživatele, důvody v design dokumentu, sekce Denní cyklus a ekonomika):
  - Normu převezme **vedoucí směny celou najednou**.
  - **Norma se určí ráno** podle úrovně těžby.
  - Dokud norma není odevzdaná, **prodat jde jen přebytek**.
  - Odevzdání se neplatí a dává **+1 reputace u zaměstnanců**, nesplnění stojí **−1**.
  - **Zásoba rudy nemá limit.**

- **Obchod a ceny** (rozhodl Claude na pokyn uživatele "když chybí rozhodnutí, rozhodni", podrobnosti a důvody v design dokumentu, sekce Denní cyklus a ekonomika):
  - **Výkup rudy 2 zlaťáky za kus**, takže za den asi 40 zlaťáků za přebytek.
  - **Léčivý lektvar 20 zlaťáků**, výkup za polovinu.
  - **Na začátku 0 zlaťáků.**
  - **Obchodník Grim Taler** má neomezené zásoby. Ceny upravuje reputace podle pravidla ±5 % za 10 bodů.

- **Čísla minihry těžby** (podrobnosti, důvody a zvažované varianty v design dokumentu, sekce Těžba):
  - **Zóna 10 → 25 %** lišty podle úrovně těžby 1 až 10, **ukazatel 1,0 → 1,6 s** na přejetí lišty, tam a zpět. Těsně vedle = polovina zóny po obou stranách.
  - **Síla: +2 % zóny** za každý bod modifikátoru, aby byla vlastnost vidět na liště.
  - **Zásah 2 kusy rudy, těsně vedle 1 kus**, mimo nic. Přesně "polovina" a bez náhody. Normu bude třeba doladit.
  - **1 energie za žílu**, stejně jako jedna schopnost.
  - **Krysa po žíle: 5 % + 20 % za chybu** (úder mimo). Dobrá těžba je skoro bezpečná, boj může přijít i znenadání.
  - **Úroveň těžby ze zkušeností těžby:** 1 bod za kus, součty 10, 30, 60, 100, 150, 210, 280, 360, 450 (od 5. 12. 2026, dřív 20, 60, 120, 200, 300, 420, 560, 720, 900). Odměňuje dobrou těžbu.
  - **6 žil v oblasti**, obnova další den. Limit dává energie.
  - **Úder bez časového limitu**, bez stresu.

## 2026-12-03

- **Pravidla reputace:** žebříček po 10 bodech, aby hráč změnu cítil často. Stálý efekt u zaměstnanců: každých 10 bodů ±5 % na ceny a výkup (strop ±25 %). Události u zaměstnanců od −40 do +50, u spoluvězňů od −40 do +40, včetně jídla (−20 pokažené, −40 otrava, +20 ochrana jídla, +40 lepší jídlo od kamaráda). Akce: norma +1/−1, pomoc strážím +1, donášení +2 u zaměstnanců a −3 u spoluvězňů, úplatek −1, černý trh přistižený −5, pomoc spoluvězni +2, boj −20, kradení −5. Propuštění: +50 u zaměstnanců a úkoly 1 až 4. Dungeon: předák při +50 nebo starý trpaslík při +40 u spoluvězňů. Tabulka: Sheets artifact "Ticho pod Kelmarem: žebříček reputace".
- **Čísla boje a postavy** (zapsáno při stavbě boje, M3; podrobnosti a zvažované varianty v design dokumentu, sekce Boj a Postava a staty):
  - **Krysa zesílená oproti SRD:** 4 životy, kousnutí +2 za 1d3, 1 bod zkušeností. Krysa ze SRD (1 život) padne na první zásah a boj by neměl co ukázat.
  - **Energie 10 + Odolnost**, s úrovní neroste, aby šetření energie platilo celou kapitolu.
  - **Útěk d20 + Obratnost ≥ 10** (hrdina 65 %), neúspěch stojí tah. Nejjednodušší varianta sedící na d20 testy.
  - **Zkušenosti 5, 15, 30, 50, 75, 105, 140, 180, 225** pro úroveň 2 až 10. Tvar z D&D zmenšený tak, aby úroveň 10 byla v kapitole 1 dosažitelná.
  - **Počáteční vlastnosti: Moudrost +3, Odolnost +2, Obratnost +2, Síla +1, Inteligence 0, Charisma 0** (bojový šaman), zatím pevně.
  - **Kostka života d8** jako léčivá povolání v SRD: hrdina úrovně 1 má 10 životů (dřív odhad "asi 8"), každá úroveň +5 + Odolnost.
  - **Iniciativa d20 + Obratnost** jednou na začátku boje, podle SRD.
  - **Každá schopnost stojí 1 energii**, kouzla k tomu manu podle stupně. Každý tah stojí stejně energie.
  - **Hromový náraz** zasáhne všechny nepřátele (v SRD je to plošné kouzlo), odhození ve hře není, protože boj nemá pozice.
- **Jméno hrdiny:** hrdina nemá žádné jiné jméno z "reálného světa", je jen Tomáš Varn. Otázka je uzavřena.
- **Denní cyklus:** ráno, jídlo, těžba, večer, spánek. **Norma rudy = úroveň těžby × 1** (provizorně). Přebytek lze prodat nebo ponechat jako zásobu. **Měna: zlaťáky.** Obsah se odemyká rozhovory s postavami a náhodnými událostmi.
- **Dungeon:** informaci o něm dá spoluvězeň nebo předák věznice po dosažení potřebné reputace.
- **Reference pro čísla:** D&D SRD 5.2.1/5.1 (CC-BY-4.0, nutná atribuce) a Pathfinder 2e Remaster (ORC) jako vodítko pro růst, odolnost tvorů a ceny. Hodnoty zmenšujeme na naši škálu.
- **Příběh kapitoly 1:** hrdina je vězněn za něco, co nezná (tělo patřilo vězni obviněnému z pašování). Duch léčení se ozve při probuzení, duch blesků při první ráně v dole, první krysa druhý den. Tři části (dny 1 až 5, 6 až 15, 16 až 20), asi 20 dnů a 3 až 4 hodiny. Úkoly: ztracený krumpáč, rozepře vězňů, nemocný spoluvězeň, balík pro pašeráka, cesta k dungeonu. Dungeon: vedení věznice posílá nejlepší vězně vyčistit tunel za slib propuštění, boss obří krysí matka. **Konec: hrdina je propuštěn jen podmíněně, musí strávit zkušební dobu v okolí vedlejší vesnice a nesmí dělat problémy.** Chce zjistit, jak se do vězení dostal. Jeden hlavní konec, volby ovlivňují reputaci a dialogy. Podrobnosti v souboru pribeh-kapitola-1.
- **Názvy a jména:** země Kelmar, věznice Kamenná brána, doly Doly Zlomené žíly, vedlejší vesnice Dolní Brod, hrdina Tomáš Varn (jméno těla). Postavy: předák Valek Horn, vedoucí směny Grim Taler, starý trpaslík Dorgan Kremen, rival Hruboš Rank, goblin Pištík. Mapa: ubikace, jídelna, kancelář předáka, sklad vedoucího směny, černý trh goblina, 3 těžební oblasti podle úrovně těžby, zavřený tunel do dungeonu. Podrobnosti v pribeh-kapitola-1.
- **Postavy kapitoly 1:** předák věznice (přísný, spravedlivý, normu nezadává, papírování a pravidla, později nabídne dungeon), vedoucí směny (také strážný, přebírá normu, vykupuje přebytky a prodává vybavení), starý spoluvězeň trpaslík, rival. Goblin pašerák (černý trh vedle vedoucího směny) je potvrzený.
- **Duchové a schopnosti:** na konci kapitoly 1 celkem 8 schopností (4 a 4), začíná se 2 od každého ducha. Odemykání podle stupně jako v D&D (stupeň 2 od úrovně 3, stupeň 3 od úrovně 5). Ceny: základní 0 many a 1 energie, 1. stupeň 2 many (cooldown 1), 2. stupeň 3 many (cooldown 2), 3. stupeň 5 many (cooldown 3). Maximální mana 2 + 2 × úroveň + Moudrost. Čísla zatím v D&D měřítku (hrdina úrovně 1 má asi 8 životů). Stavy v kapitole 1: otrava, omráčení, krvácení. Nepřátelé mají stejný systém. Tabulky v souboru postavy-a-nestvury.
- **Staty z D&D:** bereme z D&D SRD vše, co jde, čísla případně později zmenšíme. Šest vlastností (hráč vidí modifikátor), bonus dovednosti +2 až +4, testy hodem d20 plus modifikátor, poškození malými kostkami, život pevným průměrem, zkušenosti tvarem D&D tabulky se zmenšenými čísly. Vlastnosti rostou o čtvrtinu na úroveň (4 dílčí body = +1 modifikátor, jako D&D každé 4 úrovně). Moudrost pro ducha léčení, pro ducha blesků návrh Moudrost (čeká na potvrzení), Inteligence pro alchymii a učení.
- **Povolání a rasy:** jako pevný vzor bereme seznam z D&D SRD 5.2.1 (12 povolání a 9 druhů). Šaman je naše vlastní povolání hrdiny. Později lze pozměnit. Podrobnosti v souboru postavy-a-nestvury.
- **Boj: tahový** (jako Pokémoni). Menu: Schopnost, Předmět, Útěk. Útok i schopnosti ducha jsou jedna volba "Schopnost", před bitvou se vybírají 4 schopnosti. V kapitole 1 bojuje hrdina sám, ale systém se staví pro skupiny (v budoucnu totem a spojenci). Nepřátelé jsou vidět na mapě, ale mohou i přepadnout (třeba při těžbě), v dolech hlavně krysy. Vězni spolu v dolech bojovat nesmí.
- **Schopnosti:** každá má tři ceny (energie, mana, cooldown). Nekouzelná má manu 0, kouzelná může brát manu i energii, cooldown mají všechny (základní 0 nebo 1). Hráč se učí schopnosti postupně (až cca 10), do boje bere 4. Stejné omezení platí pro nepřátele.
- **Útěk z vězení nebude, je to příběhový postup:** hrdina získá dostatečnou reputaci, projde dungeon, je podmíněně propuštěn (zkušební doba v okolí vedlejší vesnice, nesmí dělat problémy) a začne kapitola 2. **Útěk z boje je možný** a závisí na statistikách.
- **Reputace:** u zaměstnanců věznice (propuštění, náhodné události, ceny nákupů) a u spoluvězňů (příkoří při nízké oblibě). Boj mezi vězni v dolech je zakázán a stál by velkou ztrátu reputace. Škála reputace je −100 až +100, čísla držíme malá, běžné akce dávají +1 nebo −1.
- **Těžba je minihra "úder na správném místě":** ukazatel běží po liště se zelenou zónou, jedno tlačítko, 3 údery na žílu (asi 10 s). Úroveň těžby zvětšuje zónu a zpomaluje ukazatel, chyby dělají hluk a zvyšují šanci, že po dokončení žíly přiběhne krysa. Boj také při dojití ke kryse na mapě.
- **Energie a mana:** energii spotřebovává boj i těžba, takže s ní hráč musí šetřit. Obnova energie a many: spánek, předměty, meditace, jídlo. Při nulové energii hrdina usne tam, kde je, a ráno se probudí s postihem: život i energie se mu doplní nejvýše do poloviny. Nulová energie uprostřed boje je prohra: krysa hrdinu okrade a zraní. Ostatní pravidla (spánek obnoví vše, jídlo energii, meditace manu, předměty podle typu, nejlevnější schopnost za 1 energii, trest za nesplněnou normu −1 reputace u zaměstnanců) jsou zatím návrhy a upraví se později.
- **Nepřátelé v kapitole 1:** krysy, žádná hlubší patra. Před koncem kapitoly hrdina objeví dungeon s velkými krysami a bossem. Dungeon se nesmí objevit příliš brzy, objeví se přes úkol odemčený reputací (informuje spoluvězeň nebo předák).
- **Svět: vlastní fantasy svět**, ne hra ve hře.
- **Hlavní postava: šaman.** Na začátku duch léčení a duch blesků, totem a elementálové později.
- **Jazyk hry: čeština**, texty v překladové tabulce, aby šla později přidat angličtina.
- **Platforma: Windows**, web případně později.
- **Premisa kapitoly 1:** postava zemřela v reálném světě a objevila se jako vězeň ve fantasy světě (isekai). Pracuje v dolech a denně odevzdává normu rudy podle své úrovně těžby. Podrobnosti se budou rozebírat.
- **Ovládání:** klávesnice i gamepad.
- **Ukládání:** automaticky každý den, ruční ukládání v ubikacích, v nastavení obtížnosti půjde povolit ukládání kdykoli.
- **Velikost dlaždice: 16 x 16 px.** Je to velikost původních Pokémonů i Stardew Valley, drtivá většina free balíčků (Kenney, OpenGameArt, itch.io) je právě 16 x 16, a malé dlaždice dávají méně práce při vlastní grafice. Základní rozlišení 320 x 180 s celočíselným zvětšením (6x na 1080p). Rozhodnutí lze změnit jen za cenu předělání grafiky, proto ho neměníme bez důvodu.
- **Engine: Godot 4.** Zdarma (MIT), určený pro 2D, mapy z dlaždic a dialogy má hotové, kód v textu se dobře vyvíjí s Claude Code.
- **Správa projektu:** dokumenty v tomto Projectu pro design, příběh a rozhodnutí, GitHub Projects pro úkoly, jakmile vznikne repozitář.
- **Grafika:** nejdřív placeholdery, poté jeden stylově jednotný free balíček (nejlépe CC0), vlastní grafika jen u klíčových postav.
- **Podmínka:** vše musí být zdarma (engine, nástroje, grafika, zvuk).
- **Rozsah:** hra po kapitolách, první kapitola se odehrává v dolech.
- **Právní rámec:** hra má vlastní svět, jména, postavy, texty a grafiku. Nic se nepřebírá z chráněných děl.
- **Úkoly 6 až 8 ve hře (6. 12. 2026, rozhodl Claude, lze změnit):** ocasy odevzdává Grim (velké krysy dávají vlastní předmět Ocas velké krysy, který počítá úkol 7). Úkol 6 nemá zatím limit 6 dní a cihly se do Výroby dostávají jen koupí od Lubora (15 zlaťáků při přijetí). Pevný krumpáč z úkolu 8 je odměna (kapsa dává zlomek pečeti), jeho kvalita přijde s inventářem (C1). Bylinka úkolu 3 leží zatím v oblasti 1.


## C4: prodej, zakázky, vaření, hlad (rozhodl Claude na pokyn uživatele, lze změnit)

- Steak se vaří v menu dílny (Lubor) jako ostatní recepty, ne u zvláštního ohniště; minihra Žár má stejnou šířku jako u tavby. Jirka dává skutečný steak (Slabá za 4 zl, od +40 Normální zdarma) a hrdina ho hned sní.
- Těžký žaludek se při více steacích bere jako nejhorší z nich (ne součet). Dušené maso dává +1 Sílu.
- Zakázka se odevzdává jen s nenošeným kusem s plnou odolností (kus po opravě stolem s nižším maximem se počítá, pokud je dur = max). Menu Úkoly zatím není, zakázky ukazuje HUD (menu přijde s C5).
- Hladový: příznak `Day.hungry` se nastaví při spánku v posteli bez jídla a zruší ho první jídlo; energie ráno jen na polovinu.

## C5: HUD a nápověda (rozhodl Claude na pokyn uživatele, lze změnit)

- Stavy (Hladový, Těžký žaludek) jsou v HUD zatím textové řádky místo ikon; ikony přijdou s grafikou (E).
- U vybavení se ukazuje řádek Zlepšuje s dopadem kusu a co ubírá odolnost; porovnání se šipkami (zeleně lepší, červeně horší) a souhrn pod sloty zatím nejsou.
- Nápověda je na obrazovce Postava (vlastnosti i schopnosti včetně zamčených), ne v samostatném hlavním menu se záložkami; to zůstává na později.
- Hladový ruší Těžký žaludek (rozhodl uživatel 6. 12. 2026): kdo jde spát bez jídla, ráno nemá sníženou maximální energii, jen polovinu energie z plného maxima.

## Jídlo: dvě jídla denně (rozhodl uživatel 6. 12. 2026, nahrazuje Těžký žaludek a předchozí bod)

- Snídaně v jídelně jen ráno, zdarma, +2 energie i nad maximum (do spánku) a +2 životy. Druhé jídlo z inventáře nepovinné, nejvýš jedno za den, kdykoli mimo boj: Chléb se sýrem +3 energie, Dušené maso +2 energie a +1 Síla, steak 0 až +3 energie podle kvality. Aspoň jedno jídlo denně, jinak Hladový.
- Těžký žaludek zrušen: byl to složitý obal na cenu pár bodů energie. Opakované jídlo už nejde kupovat jako levná energie.
- Energie nad maximem (snídaně, jídlo, meditace) vydrží i změnu vybavení, srovná ji až spánek (rozhodl Claude).
- Těžký žaludek vrácen jako jednorázový trest za špatný steak (rozhodl uživatel 6. 12. 2026): Zmetek −3 energie, Špatná −1, Slabá jen nasytí, Normální +3. Snědený přes den hned (nejvýš do 1 energie), po odevzdání normy až ráno (rozhodl Claude, aby večerní steak nebyl zadarmo).
- Upřesněno uživatelem 6. 12. 2026: Těžký žaludek se projeví vždy až ráno po probuzení, i když byl steak snězen přes den.

## D2: nádvoří a interiéry (rozhodl Claude na pokyn uživatele, lze změnit)

- Nádvoří zůstává ve scéně `prison.tscn` (ne `nadvori.tscn`), aby platily uložené hry a testy; zdroj mapy je `data/maps/nadvori.txt`.
- Dveře, brána i průchod do kouta jsou v textu mapy jako `warp scéna x,y [level=N] [quest=úkol]`; generátor z nich staví přechody.
- Hra bez úvodu (testy, starší uložené hry) začíná na nádvoří, nová hra s úvodem v kanceláři.
- Pištík stojí v uličce u kouta, dokud neodevzdá balík (úkol 4); pak je jen v koutě s černým trhem a průchod do kouta se otevře. Do té doby je průchod zatarasený bednami.
- Hanuš stojí vedle svého lůžka (4, 5), ne na něm. Lubor stojí u stolu na (7, 3). Zařízení dílny a ohniště v ubikaci jsou zatím jen nábytek, výroba dál běží přes Lubora.
- Stráže u brány mají jen krátké věty. Dílna je zatím otevřená celý den, zavírání ráno a rozvrh postav je D4.
- Po kolapsu v dungeonu odnesou stráže hrdinu do ubikace k posteli.

## D3: oblasti dolů a dungeon (rozhodl Claude na pokyn uživatele, lze změnit)

- Oblasti 1 až 3 a dungeon se generují z `data/maps` do stávajících scén `mine.tscn`, `mine2.tscn`, `mine3.tscn` a `dungeon.tscn` (uložené hry a testy platí dál).
- Příchod do oblasti je o dlaždici před východem (`@`), ne přímo na něm, aby první krok hned nevracel zpět.
- Bylinka (úkol 3) je v oblasti 2 podle dokumentu; úkol už dřív vyžadoval těžbu 4.
- Sesuv před skrýší v oblasti 3 zmizí, jakmile hráč přijme úkol 8.
- Dungeon: na mapě stojí jen vedoucí skupin (velká krysa v místnosti 1 a 3, dvojice v místnosti 2 jako jeden boj, Krysí matka s doprovodem jako jeden boj). Doprovod není vidět zvlášť. Hnízdo jde obejít až k průvanu, průvan nic nedělá, jen mluví.
- Podpěry (úkol 6) jsou zatím jen značky bez obrázku (doplní E: grafika).
- Pištík při úkolu 4 v zapadlém koutě oblasti 1 zatím nestojí, úkol dál zadává a přebírá na nádvoří.
- Postřeh pro ladění (F): robot ve velkých jeskyních krysy skoro vždy obejde (6 soubojů za kapitolu místo 56), kapitolu dohraje za 27 dní.

## Krysy v dolech: víc a jinde (rozhodl uživatel 6. 12. 2026)

- O 50 % víc skupin: oblast 1 má 3, oblast 2 má 5, oblast 3 má 6 (dřív 2, 3, 4). Nahrazuje závazné počty z mapa-tabora-a-dolu.
- Skupiny stojí při každém vstupu do oblasti na náhodném místě. Pravidla rozhodl Claude, lze změnit: místo dosažitelné od vstupu, uprostřed prostoru (všech 8 sousedních dlaždic volných, dá se obejít), ne vedle ložiska nebo jiné věci, aspoň 7 dlaždic od hrdiny a přechodů, skupiny aspoň 5 dlaždic od sebe. Uzavírá otevřenou otázku 2 v mapa-tabora-a-dolu (pevná místa, nebo los).

## D4: rozvrh postav, dílna, osvětlení (rozhodl Claude na pokyn uživatele, lze změnit)

- Části dne pro rozvrh: ráno = do odevzdání normy (včetně těžby), večer = po něm.
- Jirka ráno sedí v jídelně (7, 3, u stolu, docs uvádí 7, 4 na stole), večer stojí na nádvoří u studny. Lubor je v dílně jen večer. Při úvodní prohlídce dne 1 jsou večerní postavy vidět i ráno.
- Dílna je ráno zavřená s hláškou, otevřená večer a při úvodní prohlídce dne 1.
- Stráž u mříže tunelu (38, 10) stojí jen při běžícím úkolu 5.
- Nepřítomná postava zůstává ve scéně, jen je skrytá, neblokuje a nedá se s ní mluvit (přepíná se hned při změně části dne nebo úkolu).
- Osvětlení: nádvoří ráno bez tónu, večer modrý nádech; budovy a oblast 1 světlé, oblast 2 tmavší, oblast 3 a dungeon tmavé s kruhem světla kolem hrdiny (poloměr 72 px).
- Hanuš leží v ubikaci od začátku (docs: od dne 5); úkol s ním se stejně otevře až den 6.

## E: grafika a zvuk (rozhodl Claude na pokyn uživatele 6. 12. 2026, lze změnit)

- Tilesety skládá `tools/build_tiles.gd` z výřezů balíčku Ninja Adventure (kopie listů v `tools/ninja_src`) a z vlastních kreseb ve skriptu. Každá dlaždice má jméno, mapy v `data/maps` kreslí podle jmen (`tile N look=…`, `building S`, `deco …`), staré dlaždice (N, 0) zůstaly.
- Budovy na nádvoří: střecha a stěna s okny, průčelí je na straně dveří. U dolní řady budov (dveře nahoře) je proto stěna nahoře a střecha pod ní. Barvy střech: kancelář břidlice, sklad červená, ubikace došky, jídelna mech, dílna tmavá.
- Zdi a skály s podlahou pod sebou mají čelo, podlahy mají občasné drobnosti (asi každá osmá dlaždice, pevně podle polohy, ne náhodně).
- Předměty pro oko jsou na vlastní vrstvě `Deco` nad podlahou. Velké (sud, bedna, studna, strom, vůz, nábytek) překážejí, drobné (tráva, kosti, pavučiny, koleje, kaluže, houby) ne. Rozmístěné tak, aby nezavřely žádnou cestu. Lavice v kanceláři, kde se hrdina probouzí, je průchozí.
- Dílna má zařízení podle docs nakreslené (šicí stůl, rám na kůži, výheň, kovadlina, stoly, police), pořád jen jako nábytek. Kout goblina je zatarasený hromadou beden, sudů a pytlů.
- Sesuv v oblasti 3 má vlastní obrázek, podpěry z úkolu 6 jsou nakreslené.
- Zvuky navíc, vlastní syntéza (`tools/own_sfx.gd`): dveře při přechodu mapy, zamčeno (štola, kout, ranní dílna), krátké pípnutí při oslovení postavy. Kroky nehrají (rušilo by to).

## E: střídmější výzdoba (rozhodl uživatel 6. 12. 2026)

- Doly: na zemi jen houby, šedé kameny a šedá hlušina, asi 20 % dřívějšího počtu (pavučiny, koleje, trámy, pochodně a podpěry zůstaly). Kosti a lebka jen u hnízda Krysí matky.
- Ložiska mědi mají obrázek z balíčku: bohaté (oranžová a bílá) dá o 1 rudu víc než chudé (jen oranžová). Asi třetina žil je při každém vstupu do oblasti bohatá (podíl rozhodl Claude, lze změnit; doladí F).
- Nádvoří: podlaha zelenější, tráva a květiny asi 20 % a ztlumené, kameny šedé a asi 40 %, všechny prapory červené.
- Stráže mají vzhled přebarveného rytíře z balíčku (ocelově modrá zbroj), Samurai se nepoužívá.

## Vzhled hrdiny (rozhodl uživatel 6. 12. 2026)

- Hrdina Tomáš Varn je sebevědomý šaman: základ je postava Villager z balíčku, nově s hnědými střapatými vlasy.
- Brzy dostane šamanský plášť: zelený s kožešinovým límcem, zepředu rozepnutý. Místo klobouku nosí koženou helmu z krysí kůže (barvy krysy, šev, čistě černý lem, klapky na uši), bez per.
- Textury jsou připravené ve čtyřech variantách (začátek, plášť, helma, helma a plášť) v `assets/own/hero/`, kreslí je `tools/own_hero.gd`. Ve hře se zatím nepoužívají, navázání na nasazení helmy (slot Hlava, Kožená přilba) a pláště přijde s další změnou kódu.
- Nasazeno 6. 12. 2026: hrdina má základní vzhled, s Koženou přilbou ve slotu Hlava vzhled s helmou. Důlní přilba helmu nezobrazuje, krysí kůže k ní nesedí (rozhodl Claude, lze změnit). Varianty s pláštěm čekají na šamanský plášť, který zatím ve hře není.

## Šamanský plášť (zadal uživatel 6. 12. 2026, podrobnosti rozhodl Claude, lze změnit)

- Nový slot vybavení Plášť. Hrdina dostane Šamanský plášť od Valka po šamanském úkolu Š3 Večer ticha (den 10, úroveň 3), rovnou na sebe, takže nevadí plný inventář.
- Bonus: maximum many +3 a 2 dílčí body Moudrosti (spolu s Kamenným amuletem dají +1 Moudrost, tedy silnější Léčení, Blesk a Bouři). Plášť je nezničitelný a nedá se prodat.
- Na hrdinovi je vidět (vzhled s pláštěm, s Koženou přilbou vzhled s helmou i pláštěm). Ikona v inventáři je nová (assets/own/gear_cloak.png).
- V pozdějších kapitolách se hrdina změní na drakorozeného nebo nějakého polovičního draka, podoba je otevřená.
- Celý balíček Ninja Adventure má kromě lidí i zvířecí lid, démony, kostlivce a další. Další postavy se budou dělat obdobně, přebarvením a domalováním (rasa a povolání).

## Vzhled Valka Horna (rozhodl uživatel 6. 12. 2026)

- Valek Horn je **ork** (ze schválených ras jediná zelená), starý a vážený šaman v přestrojení předáka. V dalších kapitolách zůstává hrdinovým šamanským učitelem.
- Základ je postava Master z balíčku: zelená kůže, šedé vlasy, tmavší knír a vousy, špičaté uši, bez tesáků (na portrétu působily jako čenich). Nosí neutrální hnědý kabát, ne plášť, aby se neprozradil.
- Chodí s obyčejnou dřevěnou holí, kterou drží ve všech směrech. Na portrétu je vidět vršek hole za ramenem. Že je hůl šamanská (například svítící vršek), se ukáže později.
- Textury jsou v `assets/own/valek/`, kreslí je `tools/own_valek.gd`. Nasadí se spolu s ostatními postavami.

## Vzhled Dorgana Kremena (rozhodl uživatel 6. 12. 2026)

- Dorgan je starý trpaslík. Základ je postava OldMan2 z balíčku (podsaditý bručoun s čepicí), protože dosavadní OldMan neměl vousy.
- Má jednobarevné hnědé triko, šedé vlasy a plnovous napojený přímo na vlasy. Plnovous má vlnité okraje (1,5 vlny na každé straně) a mírně vlnité prameny a je vykrojený pod nosem. Uši odstraněné, oči kulaté, kůže světlejší.
- Nápad na později: v dalších kapitolách by mohl hrdinovi pomáhat na výpravách jako tank.
- Textury jsou v `assets/own/dorgan/`, kreslí je `tools/own_dorgan.gd`. Nasadí se spolu s ostatními postavami.

## Vzhled Grima Talera (rozhodl uživatel 6. 12. 2026)

- Grim je trpaslík, vedoucí směny a strážný. Základ je postava OldMan3 z balíčku (dlouhý plnovous).
- Má kulatou železnou přilbu s nýty (překreslenou z kuželovitého klobouku), dlouhé hnědé vousy, světlejší obličej a modrou tuniku ve stejném odstínu jako stráže.
- Textury jsou v `assets/own/grim/`, kreslí je `tools/own_grim.gd`. Nasadí se spolu s ostatními postavami.

## Vzhled Lubora Šika (rozhodl uživatel 6. 12. 2026)

- Lubor je trpaslík kovář, dílenský mistr. Základ je postava Monk z balíčku.
- Má koženou čepici a kovářskou zástěru, šedou košili, světlejší kůži, kulaté oči a tmavý plnovous od kotlet na hruď s knírem hned pod nosem.
- Textury jsou v `assets/own/lubor/`, kreslí je `tools/own_lubor.gd`. Nasadí se spolu s ostatními postavami.

## Vzhled Hruboše Ranka (rozhodl uživatel 6. 12. 2026)

- Hruboš je skřet, hrubý vězeň a rival. Základ je postava Caveman z balíčku (holá hlava s chomáčem vlasů, kožešina).
- Má žlutozelenou kůži a špičaté uši. Zvažoval se i troll (šedomodrý nebo mechový), uživatel vybral skřeta.
- Textury jsou v `assets/own/hrubos/`, kreslí je `tools/own_hrubos.gd`. Nasadí se spolu s ostatními postavami.

## Vzhled Pištíka (rozhodl uživatel 6. 12. 2026)

- Pištík je goblin pašerák. Původní základ DemonGreen (jednooký démon) nahradila zakuklená postava NinjaDark z balíčku.
- Má hnědou kuklu s rouškou přes pusu, šedozelenou kůži (tmavší než žlutozelený Hruboš, aby se nepletli) a špičaté uši vykukující z kukly.
- Textury jsou v `assets/own/pistik/`, kreslí je `tools/own_pistik.gd`. Nasadí se spolu s ostatními postavami.

## Vzhled Jirky Smoly (rozhodl uživatel 6. 12. 2026)

- Jirka zůstává člověk v původní podobě postavy Boy z balíčku (zrzavé vlasy, bílé triko). Zkoušely se varianty člověk, půlčík a gnóm, uživatel ponechal základ.
- Stráže také zůstávají, jak jsou (přebarvený Knight).

## Vzhled Hanuše Brta (rozhodl uživatel 6. 12. 2026)

- Hanuš je půlčík, nemocný (otrávený) vězeň. Základ zůstává postava Villager2 z balíčku, Lubor už ji nesdílí.
- Má bledou nazelenalou kůži (otrava), hnědé vlasy a fialovošedý oděv. Zkoušely se i varianty člověk a elf.
- Textury jsou v `assets/own/hanus/`, kreslí je `tools/own_hanus.gd`. Nasadí se spolu s ostatními postavami.

## Úpravy po prvním hraní (6. 12. 2026)

Uživatel zadal opravy, podrobnosti rozhodl Claude a lze je změnit.

- **Úvod.**
  - Hrdina se probouzí naproti Valkovi, před jeho stolem.
  - Valek v kanceláři kdykoli zopakuje odpovědi z úvodu.
- **Ovládání.** Kromě šipek funguje i WASD.
- **Průvodce.**
  - Jirka na prohlídce sám chodí k zastávkám a nad hlavou má žlutou šipku.
  - Na hráče počká, když se vzdálí víc než na 3 políčka.
  - Stálý Jirka je během prohlídky skrytý.
- **Ubikace.**
  - Hrdinova postel je modrá, ostatní zůstávají v původní barvě.
  - Truhla zmizela, protože nešla použít.
  - Postel a podložku kreslí jen mapa, už ne překrývající obrázek.
- **Inventář (I).**
  - Mřížka 24 míst s ikonami a počty. Barva rámečku vybavení ukazuje kvalitu.
  - Vpravo je detail vybrané věci a nahoře zlaťáky a obsazená místa.
  - Je v něm jen batoh. Enter použije věc nebo nasadí vybavení.
- **Postava (Tab).**
  - Vlevo je hrdina se sloty vybavení: 7 slotů kolem postavy a 5 prstenů pod ní. Enter kus sundá do batohu.
  - Uprostřed jsou staty, vlastnosti a schopnosti, vpravo popis vybrané položky.
- **Nová úroveň.** Popis vybrané vlastnosti je v samostatném rámečku s nadpisem.
- **Obchod.**
  - Po nákupu zůstane obraz na stejném zboží.
  - Úspěch se ukáže zeleně, i s počtem kusů a zbylými zlaťáky. Neúspěch se ukáže červeně i s důvodem (málo zlaťáků, plný batoh).
  - Při plném batohu se nákup nepovede a peníze zůstanou. Dřív se strhly.
- **Minihry výroby.** Dole běží pruh zbývajícího času a ukazuje se dosavadní úspěšnost. Ukazatel zezelená, když je v pásmu.

## Úpravy po druhém hraní (6. 12. 2026)

Uživatel zadal opravy, podrobnosti rozhodl Claude a lze je změnit.

- **Jedno menu.**
  - Záložky Batoh, Postava, Schopnosti a Úkoly.
  - I otevře Batoh, Tab otevře Postavu. Q a E přepínají záložky (Tab na další), Esc menu zavře.
- **Schopnosti.** Ukazují se jen naučené, ne zamčené.
- **Úkoly.**
  - Záložka ukazuje rozpracované a splněné úkoly a zakázky.
  - U úkolu je napsáno, co a kde udělat a za kým se vrátit. Šamanské úkoly mají vlastní popis („goal“).
- **Šamanská místa.**
  - Šeptající žíla, Hřmotný kámen a zkouška bouře neberou energii.
  - Hřmotný kámen je pulzující modrofialový krystal.
- **Kolaps únavou.**
  - Co se stalo, vysvětlí dialog, který je potřeba odkliknout.
  - Z dolů a z tunelu hrdinu stráže odnesou do ubikace, takže stihne snídani.
  - Ranní sen a náznaky úkolů jsou po probuzení také v dialogu, ne v krátké hlášce.
- **Ovládání.** Hrdina se nehýbe, dokud je otevřená jakákoli obrazovka. Obchod ani dílna se neotevřou přes výběr bodů z nové úrovně.
- **Doly.** Přechod do 2. a 3. oblasti mají schody dolů (dlaždice stairs).
- **Obchod a dílna.**
  - Menší písmo a položky seskupené podle druhu: lektvary, jídlo, hadrové, kožené a kovové vybavení, prsteny, ostatní vybavení, suroviny.
  - V dílně jsou ztlumené recepty, na které chybí suroviny.

## Nový název hry (rozhodl uživatel 6. 12. 2026)

- Hra se jmenuje **Ticho pod Kelmarem**. Původní pracovní název se už nepoužívá a zmizel ze hry, dokumentů, exe i repozitáře.
- Název vychází z vlastního světa: hory Kelmaru a duch ticha, nejstarší z duchů.
- Repo na GitHubu je `ticho-pod-kelmarem` a bude veřejné, aby šel sdílet odkaz na stažení exe.

## Úvodní menu a ukládání (6. 12. 2026)

Požadavek uživatele: po spuštění menu s volbou spustit nebo načíst hru. Podrobnosti rozhodl Claude, lze změnit.

- **Úvodní menu:** Pokračovat (nejnovější uložená hra), Nová hra, Načíst hru, Konec. Ve webové verzi Konec chybí.
- **Pozice:** jedna ranní (automatická) a tři ruční. U každé je den, úroveň, místo a čas uložení. Obsazenou pozici přepíše až druhé potvrzení.
- **Automatické ukládání:** každé ráno, po spánku v posteli i po kolapsu.
- **Ruční ukládání:** jen v ubikaci, přes pauzu na Esc (Zpět do hry, Uložit hru, Načíst hru, Hlavní menu). Mimo ubikaci je Uložit zašedlé s vysvětlením.
- Zkušební klávesy F5 a F9 jsou zrušené. Tím neplatí dřívější „Ukládání F5 zůstává kdekoli“; platí pravidlo z design dokumentu (ručně jen v ubikaci).
- Ukládání kdykoli podle obtížnosti zůstává otevřené (otázka 3).

## Celé body vlastností a lepší krumpáče (rozhodl uživatel 6. 12. 2026)

- **Vlastnosti po celých bodech.** Bod za novou úroveň i +1 z vybavení (prsteny, plášť, amulet) zvýší modifikátor hned o +1. Dílčí body (4 = +1) se ruší. Strop +5 se ruší taky; vyvážení až po dohrání (rozhodl uživatel).
- Šamanský plášť a Kamenný amulet dávají Moudrost +1 místo +2 (rozhodl Claude, lze změnit).
- Nahrazuje „Vlastnosti rostou o čtvrtinu na úroveň“ v sekci Staty z D&D a dílčí body i strop v design dokumentu (Růst vlastností) a v inventar-a-vyroba (Prsteny, Postava).
- **Krumpáče zvyšují těžbu.** Pevný +1, Mistrovský +3 k úrovni těžby při kopání (silnější údery do rudy, širší zóna, pomalejší ukazatel). Na vstup do hlubších oblastí a normu se nepočítá (rozhodl Claude, lze změnit). Zelená zóna z krumpáče zůstává.

## Úpravy po třetím hraní (rozhodl uživatel 6. 12. 2026, podrobnosti Claude)

- **Vykřičník nad postavou**, když má nový úkol, splněný úkol k odevzdání, zakázku nebo rozhovor do úkolu. Úkol vybírá stejně jako rozhovor.
- **Obchod** má záložky Nákup a Prodej (Q / E). Odevzdání normy je nahoře v obou. Černý trh jen výkup.
- **Dílna** má záložky Výroba (recepty a lekce) a Opravy (u Lubora a na stole).
- **Záložka Úkoly** ukazuje portrét postavy, za kterou se s úkolem vrátit.
- **Nový úkol** vyskočí jako okno k odkliknutí s názvem, cílem a komu ho odevzdat. Stejně tak ranní zprávy po spánku (zakázky, reputace, sen, náznaky úkolů); když se v noci nic nestalo, stačí krátká hláška.

## Vylepšení hratelnosti (rozhodl uživatel 6. 12. 2026, podrobnosti Claude, lze změnit)

- **Sledovaný úkol a šipka.** V záložce Úkoly Enter vybere jeden sledovaný úkol (» zlatě). Jen u něj ukazuje šipka cíl: nad cílem na této mapě, na okraji obrazovky, když je mimo, a k přechodu, když je cíl jinde. Nový úkol se sám sleduje, když žádný jiný není.
- **Mapa místa** na M (gamepad Back): průchozí místa, přechody s názvem, postavy (zlatě s vykřičníkem), cíl úkolu a hrdina.
- **Porovnání vybavení** u kusu v batohu: co se po nasazení změní (obrana, zóna, těžba, energie, mana, vlastnosti).
- **Rychlé lektvary:** 1 léčivý, 2 energie, 3 mana (gamepad L3 a R3).
- **Zvuky** pro nový úkol a splněný cíl (vlastní syntéza).
- **Souboj:** čísla zásahů nad cílem, červený záblesk při zásahu hrdiny, otřes obrazovky při kritickém zásahu.
- **Události přes den:** v dolech po vytěžení žíly 10 %, na nádvoří při příchodu 15 %, nejvýš jedna denně. Doly: padající kameny (Obratnost), ztracený měšec, uvolněná výdřeva, zbloudilý vězeň. Nádvoří: kostky (Charisma, sázka 5), hladový vězeň, bedna pro stráže.
- **Deník rozhovorů** jako pátá záložka menu (posledních 80 řádků).
- **Hlasitost** hudby a zvuků v úvodním menu a v pauze, ukládá se mimo uložené hry.
- **Gamepad všude:** Y postava, X inventář, LB / RB záložky, RB i seznam úkolů v HUD, Start pauza, Back mapa, A / B potvrdit a zpět.
- **Nové prsteny:** Havířský (zelená zóna +3 %, výroba úr. 4), Prsten ochrany (obrana +1, úr. 6), Prsten many (mana max +2, úr. 7). Stejně jako ostatní: 4 měděné dráty, minihra Kroužek.
- **Vlastní ikony** pro všechny prsteny (barva kamene podle vlastnosti), krumpáče podle kvality, oblečení, jídlo, krysí zub a velký ocas.
- Plynulý přechod dne a noci se nedělá (rozhodl uživatel). Ladicí klávesy se nedělají.

## Vyvážení po prvním dohrání (rozhodl uživatel 6. 12. 2026)

- **Životy:** 8 + Odolnost + 7 za každou další úroveň. Odolnost se do životů počítá jen jednou, ne za každou úroveň. Energie zůstává 10 + Odolnost. Důvod: hráč dával body do energie a životy mu narostly na asi 130 (úroveň 7, Odolnost +13); teď by měl 63. Hrdina s Odolností +2 má stejně jako dřív (úroveň 5: 38). Nahrazuje „životy +5 + Odolnost za úroveň“.
- **Krysí matka** má 40 životů místo 30 (číslo Claude, lze změnit). Hráč k ní došel 14. den na úrovni 7 v kompletní kožené zbroji a vyhrál snadno. Se 45 životy potřeboval robot 7 až 8 pokusů, simulace se 40: úroveň 5 bez bodů asi 31 % výher, úroveň 7 s body asi 99 %.
- **Cesta k Matce** vede přes dvě skupiny po dvou Krysích strážcích v průchodech mezi druhou a třetí místností a před hnízdem (rozhodl uživatel, rozmístění Claude). Obnovují se při každém vstupu jako velké krysy.

## Staty, popisy předmětů a texty, které se vejdou (rozhodl uživatel 6. 12. 2026, podrobnosti Claude)

- **Záložka Staty** v menu mezi Postavou a Schopnostmi. Ukazuje všechny hodnoty hrdiny: tělo (život, energie, mana, obrana, dovednost), vlastnosti, práci (těžba, zóna těžby, výroba) a reputaci. Po najetí na hodnotu: z čeho se skládá (základ, vlastnost, úrovně, body, vybavení, jídlo) a co dělá. Těžba a výroba dřív nebyly vidět nikde.
- **Šablona popisu předmětu:** „Účinek“ (statistiky, které předmět mění), u kusu v batohu porovnání s nasazeným, kvalita a odolnost, nakonec krátký popis bez čísel. Platí v batohu, na postavě i v obchodě. Čísla hra skládá z dat předmětu, v textech popisů nejsou.
- **Texty se musí vejít:** test `test_text_fit` otevře všechny obrazovky, projde všechna tlačítka a každý text z překladové tabulky (i jako řeč v dialogu) a v pixelech hlídá, že se vejde na své místo, do rámečku a na obrazovku. Pouští se po každé změně textů nebo rozhraní. Měří se v pixelech, ne podle počtu znaků, protože písmo je proporcionální (každé písmeno má jinou šířku).
- **Podklady srovnané se stavem hry** (zadal uživatel 6. 12. 2026): design dokument, inventář a výroba, postavy, příběh, mapa, rozpis dnů a roadmapa odpovídají hře k 6. 12. 2026. Zjištěno při srovnání: bonus krumpáče k zásahu Úderu (Pevný +1, Mistrovský +2) v design dokumentu ve hře není. Vyřešeno 7. 12. 2026: krumpáč přidá Sílu při Úderu (viz níže).

## Obrázky k minihrám (zadal uživatel 6. 12. 2026, podoba Claude, lze změnit)

- Důvod: minihry byly abstraktní (kruhy, pruhy, šipky) a hráč nepoznal, jak souvisí s tím, co vyrábí nebo těží.
- **Výroba:** nahoře řádek ikon suroviny × počet → výrobek. Pod ním scénka podle činnosti: kožich na rámu a palička (úder Enterem, kůže se s každým úderem zesvětlí), výheň s kelímkem mědi a měchem (barva mědi a plameny podle žáru), u steaku ohniště s masem na roštu (maso tmavne, při přepálení zčerná), cihla, průvlak a kleště s drátem (drát se chvěje a rudne před prasknutím), kus kůže nebo hadru s křídovou čarou, jehlou a stehy, trn s navíjenými závity. Ukazatele (teploměr, napětí) zůstávají vedle scénky.
- Nápovědy pojmenovávají činnost (Vydělávání, Tavení, Vaření, Tažení drátu, Navíjení, Šití) místo jména minihry.
- **Těžba:** nad lištou je ložisko s měděnými krystaly. Praská podle ubrané odolnosti, krumpáč při úderu švihne a zásah odrazí kamínky.
- Scénky jsou pixel art v paletě Ninja Adventure: vlastní sprity (tools/own_minigames.gd, assets/own/minigames) a u těžby ložisko a krumpáč z balíčku. Čísla, barvy žáru a pohyb dopočítává kód. Pravidla miniher se nemění.

## Další plány v kódu (zadal uživatel 7. 12. 2026: zapracovat co nejvíc, rozhodnutí Claude, lze změnit)

Podle dokumentu další plány (v0.2). Co není rozhodnuté výslovně, rozhodl Claude a je to zapsané tady.

- **Kontroly vlastností (bod 3.1):** d20 + modifikátor ≥ obtížnost. Volba ukazuje vlastnost, obtížnost a šanci pro aktuální postavu, například „Usmířit je [Charisma 12: 45 %]“. U dvou možných vlastností (past v hnízdě: Síla nebo Inteligence) hra použije tu lepší. Kontroly v událostech (padající kameny, kostky) ukazují šanci stejně. Volby v dialogu rostou doleva a nahoru, ať se delší texty vejdou.
- **Alternativy u rozpracovaného úkolu** nabízí zadavatel, když s ním hráč mluví a cíl ještě není splněný. První volba je vždy „Zatím nic“ (omylem stisknutý Enter nic nestojí). Neúspěšnou alternativu lze zkusit znovu až další den, povedená z nabídky zmizí. Alternativy se nenabízejí při přijetí úkolu, jen při dalším rozhovoru. Poznámka „Existuje jiná cesta“ v záložce Úkoly se zatím nepíše.
- **Ceny neúspěchu (čísla Claude):** úkol 1 −1 energie, úkol 3 −3 životy, úkol 5 past −5 životů a plížení −1 energie, úkoly 6 a 7 −1 energie.
- **Úkol 1:** Charisma 11 u Dorgana, Jirka krumpáč vrátí a hned se odevzdává.
- **Úkol 2:** Moudrost 12 (jednou) a pak znovu volba ze všech možností, po úspěchu vězni +1 navíc. Koupit Jirkovi rudy za 6 zlaťáků: vězni +1.
- **Úkol 3:** Inteligence 11 u Hanuše za 1 energii: houbový odvar, bez bylinky a bez Léčení, 5 zkušeností místo 6. Odchylka od plánu: alternativa nejde použít místo podmínky Těžba 4 pro přijetí úkolu, jen místo cesty pro bylinku a kouzla. Houby jako předmět (bod 4) zatím nejsou, odvar se uvaří rovnou.
- **Úkol 4:** při odevzdání se Pištík zeptá a nabídne tři volby: předat (riziko 25 %), předat nepozorovaně (Obratnost 12, riziko 5 %), nebo odnést strážím (8 zl, 2 zk., stráže +2, vězni −3, bez rizika). Po donesení strážím Pištík neobchoduje, dokud reputace u vězňů nestoupne o 20 (rozhodl uživatel, viz níže).
- **Úkol 5:** u Valeka nebo Dorgana: past z trámů (Síla nebo Inteligence 13, Matka začne s −15 životy) a proklouznutí (Obratnost 13, strážci v průchodech zmizí, dokud úkol běží). Obě jdou získat.
- **Úkol 6:** Inteligence 12 u Valeka, když hráč nemá 3 cihly: pak stačí 2.
- **Úkol 7:** Charisma 13 u Valeka, nejdřív se 3 ocasy: pak 3 stačí. Nákup ocasů u Pištíka se nedělal.
- **Úkol 8 a Š1 až Š5 se nedělaly:** jméno z pečeti je rozhodnutí příběhu (kapitola 2). Š1 a Š4 už ukazuje šipka sledovaného úkolu, Š2 energii nestojí (šamanská místa jsou zdarma), Š5 by potřebovalo volbu u Valeka před nabídkou úkolu.
- **Události:** zraněný vězeň nově Odolnost 11 (odtáhnout na ošetřovnu: vězni +2, neúspěch −1 energie a vězni +1), hladový vězeň Charisma 11 (přemluvit jiné: vězni +3 bez vlastního jídla, neúspěch = dáš své jídlo, když nějaké máš), zbloudilý vězeň Moudrost 11 (vyvést bez energie, neúspěch −1 energie).
- **Minihry a vlastnosti (bod 2.1):** okno roste o 2 % za bod: Buben Moudrost, Žár Odolnost, Napětí Síla, Kroužek Inteligence, Steh Obratnost. Záporný modifikátor okno zmenšuje (nejméně na polovinu). Obratnost zpomalí ukazatel těžby o 3 % za kladný bod (číslo Claude).
- **Plížení:** skupina krys si hrdiny všimne na 3 dlaždice, s Obratností +4 a +5 na 2, od +6 na 1 (prahy Claude). Boj dál začíná až dotykem.
- **Dávky (bod 2.3, schválil uživatel):** v dílně šipkami ←/→ na receptu. Zpracování je výchozí plná dávka, hotové kusy po jednom. Steak se v dávce nevaří. Zkušenosti za každý vyrobený kus. Denní strop ušetřené energie není, užší okno stačí (rozhodl uživatel).
- **Bonusy po kroku (bod 2.2):** Hladký krok, Bez odpadu (vrací první surovinu receptu), Dar ducha (+1 kus výstupu, u drátu +1 drát), Mistrovské dílo (jen Normální při přesnosti od 95 %, výsledek Dobrá). Šance se ukážou v popisu receptu, výsledek pod hláškou Hotovo. Kus kvality Dobrá dá +1 zkušenost Výroby navíc (stopa V z bodu 3.3).
- **Charisma (bod 2.4):** odměna zakázek +3 % za kladný bod, od +3 tři aktivní zakázky, výkup vyrobených kusů +3 % za bod. Dobrá u zakázky: +25 % za kus a +1 reputace. Výkup kusu kvality Dobrá má koeficient 1,25.
- **Nápověda k vlastnostem** popisuje nové účinky (minihry, bonusy, plížení, zakázky).
- **Houby (bod 4):** Jeskynní hřib (oblast 1: 4, oblast 2: 3) a Svítivka (oblast 2: 2, oblast 3: 4) rostou na volné podlaze, každý den jinde, sebraná vyroste až další den. Dekorativní houby nejsou (upřesnil uživatel, viz níže). Sběr nestojí energii, houby neblokují cestu, mají vlastní ikonu.
- **Recepty z hub (Výroba 2, minihra Žár na ohništi):** Houbová polévka (3 hřiby, druhé jídlo: +2 energie a +4 životy), Houbový odvar (2 hřiby, léčí 1d4 + 1 a jde dát Hanušovi místo bylinky a Léčení, plné zkušenosti), Svítivkový nálev (3 svítivky, +4 many). Houbový steak se nedělal (plán ho dovoluje vynechat). Otrava zatím ve hře jako stav není, odvar proto léčí.
- **Svítivka jako světlo:** použití z batohu zvětší kruh světla o 30 px do odchodu z oblasti, svítí nejvýš jedna.
- **Lepší polévka:** zadává Jirka po rozepři (den 5, vězni ≥ +10), 6 hřibů, 3 zkušenosti a vězni +3, snídaně pak dává +3 energie místo +2 (schválil uživatel). Je to hlavní stopa (počítá se do limitu rozpracovaných), k propuštění není potřeba.
- **Výkup hub:** jen Grim (hřib 1 zl, svítivka 2 zl). Pištík houby nevykupuje, jeho černý trh bere jen rudu.
- **Volby v těžbě a výrobě (bod 1) se nedělaly:** jsou [NÁPAD] a čekají na otázky 1 a 2.

## Odpovědi na otázky dalších plánů (rozhodl uživatel 7. 12. 2026, čísla Claude)

- **Specializace** nemusí být důležitá, ale hráč ji má pocítit. Obtížnosti kontrol zůstávají 11 až 14.
- **Volby schopností v těžbě a výrobě** (bod 1 dalších plánů, zatím nejsou ve hře) hráče uzavřou. Změnu dovolí až drahý lektvar v dalších kapitolách.
- **Charisma zvětšuje zisk reputace:** kladné zisky +10 % za bod Charismy, zlomky se sčítají (číslo Claude). Ztráty se nemění. Hlášky ukazují skutečný zisk.
- **Dávky:** jako hlídač stačí užší okno, denní strop ušetřené energie nebude.
- **Balík strážím** nezavře černý trh navždy: vězni −3 a Pištík neobchoduje, dokud reputace u vězňů nestoupne o 20 nad hodnotu po donesení. Pištík to řekne v rozhovoru.
- **Houby** stačí na volné podlaze. Dekorativní houby v dolech proto nejsou (hra je při načtení oblasti odstraní). Sběrné houby mají místa podle dne a oblasti, sebraná se objeví až další den (uloží se v uložené hře).
- **Snídaně +3 energie** za Lepší polévku platí.
- **Krumpáč přidá Sílu při Úderu:** Pevný a Krumpáč z minulosti +1, Mistrovský +2, platí pro zásah i poškození (2 × Síla). Nahrazuje dřívější návrh „+1 a +2 k zásahu“, který ve hře nebyl. Ukazuje se v popisu krumpáče, v porovnání při nasazení a v nápovědě k Síle.
- Hotové body (alternativy úkolů 1 až 7, kontroly v událostech, vlastnosti v minihrách, dávky, bonusy, Charisma, houby) jsou propsané do design-dokumentu, inventar-a-vyroba, pribeh-kapitola-1, mapy a postav a z dalších plánů odebrané.
- **Alternativy Š1, Š2 a Š4 se nedělají** (rozhodl uživatel 7. 12. 2026), nic by neušetřily. Zbývá Š5 (Moudrost 13, o 2 Blesky méně).
- **Volby schopností v těžbě a výrobě přijdou až v kapitole 2** (rozhodl uživatel 7. 12. 2026), spolu s lektvarem na jejich změnu.
- **Jméno z pečeti: Orlan Vesk, správce Horní celnice pod Kelmarem** (vymyslel Claude na pokyn uživatele 7. 12. 2026: v kapitole 1 ho hrdina nepotká). Celník podepsal obvinění z pašování. Úkol 8 má při odevzdání volbu „Poskládat písmena“ (Inteligence 13): úspěch +1 zkušenost a hra si zapamatuje, že hrdina jméno zná, neúspěch nic nestojí.

## Pracoviště, dílna celý den, nové interiéry a záře (7. 12. 2026)

- **Dílna je od dne 2 otevřená celý den** a Lubor je v ní celý den (rozhodl uživatel, dřív jen večer po normě). Den 1 zůstává zavřená, kromě úvodní prohlídky. Hráč sám volí, jestli energii dá ráno do výroby, nebo do dolů.
- **Výroba po pracovištích** (zadal uživatel, obsah Claude): káď a rám na kůži, šicí stůl, výheň, kovadlina, nová pec (vaření se přesunulo z ohniště v ubikaci) a pracovní stůl hrdiny (opravy vlastní rukou a tabule zakázek s odevzdáním). U Lubora opravy za zlaťáky a lekce. Jedno velké menu dílny se záložkami zmizelo. Pracoviště se v kapitole 1 nevylepšují (rozhodl uživatel).
- **Šipka k dalšímu kroku** ukáže po dokončení kroku pracoviště, kde řetězec pokračuje. Vypíná se v nastavení (pauza, Nastavení).
- **Interiéry přepracované** (zadal uživatel: chudé a nudné): vlastní kreslená sada dlaždic a nové rozmístění všech pěti místností. Polohy postav, dveří a míst zůstaly.
- **Žlutá záře** (zadal uživatel): pracoviště, postel, jídlo, podložku, ložiska, nálezy a stopy šamana obklopuje pulzující žlutý rámeček. Postavy mají dál své značky.

## Správa podkladů (rozhodl uživatel 7. 12. 2026)

- Podklady v `docs/` udržuje Claude Code aktuální podle hry, Claude Project už není zdroj pravdy. Výjimka: `dalsi-plany.md` píše uživatel, Claude z něj jen odebírá zapracované body.
- Zastaralé podklady se smějí zkrátit, ale zůstane, co se rozhodlo a proč. Proč: podklady mají popisovat hru, jaká je, a deník vysvětlovat, jak k tomu došlo.
- Zkrácen rozpis-dnu: odhadové tabulky z 5. 12. 2026 nahradil robot, zůstal záměr dnů, rozhodnutí a otevřené body. Z deníku odebrán starý seznam „Čeká na rozhodnutí“, jeho body jsou rozhodnuté výše nebo v otevřených otázkách design dokumentu.
