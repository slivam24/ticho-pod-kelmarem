# Ticho pod Kelmarem: design dokument

Stav: zkráceno 7. 12. 2026 na platný stav hry. Popisuje, jak hra funguje, a u důležitých rozhodnutí krátce proč. Historie změn je v denik-rozhodnuti. Položky [OTEVŘENÉ] čekají na rozhodnutí. Podrobnosti jinde: inventář, výroba a jídlo v inventar-a-vyroba, příběh a úkoly v pribeh-kapitola-1, mapy v mapa-tabora-a-dolu, staty nepřátel v postavy-a-nestvury.

## Vize a pilíře

Příběhové RPG v pixel artu, pohled shora, vizuálně blízké původním Pokémonům a Stardew Valley. Vydává se po kapitolách, první se odehrává v dolech.

1. Příběh a svět vedou hráče, ne grind.
2. Rozvoj postavy je cítit (staty, schopnosti, předměty).
3. Malé, srozumitelné systémy. Raději málo mechanik dobře než mnoho napůl.
4. Každá kapitola je hratelná a uzavřená sama o sobě.

**Právní rámec:** vlastní svět, jména, postavy, texty a grafika, nic z chráněných děl. Čísla pravidel vycházejí z D&D SRD 5.2.1 (CC-BY-4.0, atribuce v ASSETS.md a v titulcích), zmenšená na naši škálu.

## Kapitola 1: doly

- **Premisa:** hrdina zemřel v reálném světě a probudil se jako vězeň ve fantasy světě (isekai). Pracuje v dolech a denně odevzdává normu rudy.
- **Cíl:** získat reputaci, projít dungeon a být podmíněně propuštěn na zkušební dobu v Dolním Brodu (odchod hlavní branou, začátek kapitoly 2). Útěk z vězení nebude, propuštění je příběhový postup. Proč: hrdina chce zjistit, jak se do vězení dostal, a zkušební doba dává kapitole 2 rámec.
- **Dungeon** se nesmí najít brzy: úkol 5 nabídne předák při +50 u stráží nebo starý trpaslík při +40 u vězňů.
- **Délka:** kolem 18 až 22 dní, klidně i 30 (uživatel: délka není problém).
- **Svět:** země Kelmar, věznice a důlní tábor Kamenná brána, Doly Zlomené žíly, vesnice Dolní Brod.
- **Hrdina:** Tomáš Varn, šaman. Na začátku nemá duchy ani kouzla, jen Úder krumpáčem. Šamanem ho udělá předák Valek (úkoly Š1 až Š5). Proč: zvrat a postupné učení, hráč nedostane všechno první den. Později totem a elementálové.

## Kapitola 2: vesnice (rozestavěná)

- **Stav:** přechod a jádro vesnice (roadmapa-kapitola-2, K2-M1 a K2-M2). Mapa v mapa-vesnice, postavy a úkoly v pribeh-kapitola-2.
- **Zkušební doba místo normy:** žádná norma ani části dne. Platba starostovi 8 zl denně (nájem 4 a vybavení 4, vybavení o 1 zl míň za každých 10 u výrobců, od 40 zdarma) (prvních 5 dní zdarma, jinak dluh a −1 denně), hlášení jednou za 3 dny (+2, zameškané −2). Po začátku Odhalení starosta zmizí a platba, dluh ani hlášení už neběží. Konec zkušební doby přinese příběh (Odhalení po talismanech), reputace 100 u starosty podmínkou není (19. 12. 2026).
- **Reputace vesnice:** pět skupin (starosta, výrobci, obchodníci, kněžka, zemědělci), prostý průměr, zapnuté všechny (kněžka a zemědělci od K2-M6). Charisma zesiluje zisky jako ve vězení. Ceny v obchodě podle obchodníků, u hospodáře Klase podle zemědělců.
- **Statek (K2-M6):** hospodář Bohuslav Klas na statku za vesnicí. Jednou denně pomoc na poli (3 energie, 45 minut, 5 zl, zemědělci +1). Prodává hadry, kančí kůži (10 zl, náhrada lovu v lese) a chléb se sýrem. Úkoly Krysy v sýpce (tři krysy ze sýpky, +10) a Plot kolem pole (4 prkna, +10). Len, vlna a sezonní zakázky zatím nejsou.
- **Kostel Svitu a přízeň (K2-M6):** přízeň Svitu je vlastní osa (−100 až 100), ne skupina vesnice. U kněžky Vlasty jednou denně modlitba (30 minut, bez energie, přízeň +1) s požehnáním do rána podle volby: +1 k vybrané vlastnosti, odolnost proti zemi 25 % nebo zkušenosti +10 %; od přízně 50 dvojnásobné. Dar do pokladničky 5 zl jednou denně (přízeň +1, kněžka +1). Od přízně 20 kněžka jednou denně zdarma doléčí. Ztráty přízně (temné předměty, vázání duchů) přijdou s nimi.
- **Hájovna:** postel, truhla na 40 míst (materiály z ní platí na všech pracovištích a pro úkoly, nejdřív se bere z batohu), podložka, pracovní stůl. Ukládá se v ní.
- **Jídlo:** v hostinci za 3 zl jednou denně (jako snídaně ve vězení), hlad a spánek platí dál.
- **Výroba po řemeslech:** Činění, Šití, Kování a Vaření s vlastní úrovní, celková Výroba z poloviny jejich zkušeností, recepty až 6 nad úrovní s přísnějšími prahy, záporné efekty Špatné a Zmetku, dílny vesnice zdarma, vybavení v denní platbě (inventar-a-vyroba, Výroba v kapitole 2).

## Ovládání, menu a ukládání

- Pohyb po mřížce, klávesnice (šipky i WASD) a gamepad všude.
- **Dotykové ovládání** (uživatel 20. 12. 2026, tablet ve webové verzi): na mapě páčka vlevo dole, OK a Batoh vpravo dole, pauza vpravo nahoře; v menu, dialogu, boji a minihrách místo páčky čtyři šipky a Batoh je Zpět, v menu se záložkami ◀ ▶ po stranách. Dotyky se převádějí na stejné akce jako klávesnice (scripts/touch_controls.gd), hra jinak nic neví. Ukáže se na dotykovém zařízení, schová ho použití gamepadu nebo klávesnice (pouhé připojení ne) a každý dotyk ho vrátí. Klepnutí kamkoli mimo ovládání je OK (rozhovor, minihra, věc před hrdinou); v nabídce se klepne přímo na položku a prázdné místo nic nepotvrdí (26. 12. 2026). Na tabletu 4:3 je hra nahoře a celé volné místo pod ní patří ovládání, na telefonu páčka na mapě mírně přesahuje do hry. Systémové Zpět na Androidu je jako Esc. S ovládáním přes hru je dialog nahoře, aby ho nezakrylo. Když displej nemá poměr 16:9 a kolem hry zbude pruh aspoň 30 bodů (telefon: vlevo a vpravo, tablet 4:3: dole), jde ovládání do pruhů mimo hru a dialog zůstane dole (uživatel 20. 12. 2026). Okno se pak roztáhne, vrstvy rozhraní se posunou doprostřed a pruhy jsou černé. Proč: hráč chce hrát na tabletu i bez gamepadu.
- **Menu hrdiny:** Batoh, Postava, Staty, Schopnosti, Úkoly, Deník, Nápověda, přepínání Q / E (LB / RB). Staty ukazují všechny hodnoty a po najetí, z čeho se skládají. Úkoly mají sledovaný úkol se šipkou k cíli. Deník drží posledních 80 řádků rozhovorů. Mapa místa na M, rychlé lektvary 1, 2, 3.
- **Nápověda** (uživatel 20. 12. 2026): záložka menu hrdiny a položka pauzy i úvodního menu. Vlevo 25 témat v šesti skupinách (Základy, Práce, Postava, Boj, Svět, Kapitola 2), vpravo text, který se posouvá; šipky nahoru a dolů téma, vpravo nebo Enter čtení, vlevo zpět, Esc zavřít. Témata kapitoly 2 jsou vidět hned (uživatel). Čísla se skládají z konstant v kódu (scripts/help_book.gd), takže nezastarají. Proč: pravidla byla roztroušená po rozhovorech a kontextových popiscích a hráč neměl kde si je dohledat.
- **Rady postav** (uživatel 26. 12. 2026): co jinak stojí jen v nápovědě, řekne jednou někdo, kdo je právě na mapě, a zůstane to v Deníku. Jirka klávesy (den 2) a dvě jídla denně (den 3), hrdina sám truhlu a podložku v hájovně, Eliška klesající výkup, Bořek těžké recepty a výztuž, Hynek les, noc a stan. Výrobu vysvětluje Lubor v úkolech V1 až V5, podložku a deset Blesků před Bouří Valek v Š1 a Š2.
- **Popis předmětu a schopnosti má jednotnou formu** (uživatel 20. 12. 2026): řádek k čemu to je, pak body s čísly z dat, u kusu kvalita a výdrž a porovnání s nasazeným. Výroba vysvětluje, co přesnost udělá s kvalitou a co znamenají šance bonusů. Opotřebení kusu se jmenuje výdrž, aby se nepletlo s vlastností Odolnost. Podrobnosti v inventar-a-vyroba, HUD a nápověda. Proč: čísla v textech by se rozcházela s daty a hráč nevěděl, k čemu věc je.
- **Texty se musí vejít:** test_text_fit měří v pixelech všechny obrazovky a texty. Proč: písmo je proporcionální, počet znaků nestačí.
- **Interakce:** věci, se kterými jde něco dělat (pracoviště, postel, jídlo, podložka, ložiska, nálezy, šamanská místa), obkresluje slabý pulzující žlutý obrys přímo kolem jejich obrázku (uživatel: čtverce kazily dojem). Věc na zemi jde sebrat i z políčka, kde hrdina stojí, nebo ze sousedního. HUD ukazuje jen sledovaný úkol malým písmem a počet dalších, celý seznam na J (uživatel: úkoly překážely). Postavy mají vykřičník, když pro hráče něco mají. Když má předák Valek nový úkol, HUD to napíše prvním řádkem „Předák s tebou chce mluvit“ (uživatel 7. 12. 2026: nemuset ho chodit kontrolovat ráno i večer). V kapitole 2 se takhle hlásí každý, kdo má nový úkol, i s místem, kde čeká (uživatel 26. 12. 2026).
- **Ukládání:** automaticky každé ráno, po úvodu nové hry a při příchodu do vesnice, ručně jen v ubikaci (pauza). Jedna ranní a tři ruční pozice. Úvodní menu Pokračovat (nejnovější uložená hra, ukáže její den a místo), Nová hra (Kapitola 1, nebo Kapitola 2 s připraveným hrdinou), Načíst, Konec. V kapitole 2 se ručně ukládá v hájovně. Ukládání kdykoli podle obtížnosti je [OTEVŘENÉ] (obtížnosti zatím nejsou).

## Boj

- **Tahový jako Pokémoni.** Menu Schopnost, Předmět, Útěk. Hrdina zná víc schopností, do boje bere čtyři (stejně nepřátelé). V kapitole 1 bojuje sám, systém je ale stavěný pro skupiny (totem, spojenci později).
- **Obrazovka boje** (rozvržení B, uživatel 20. 12. 2026): nahoře záznam posledních tří tahů (tah = řádek, starší tlumeně), uprostřed aréna (hrdina a spojenci vlevo, nepřátelé vpravo, pruh života pod každým kromě hrdiny), dole tři okna: nepřátelé s pruhy | hrdina (úroveň, život, energie, mana) | menu s posunem a řádkem ceny nebo čekání schopnosti. Cíl se vybírá v okně nepřátel (šipky, potvrzení, Zpět), v aréně ho ukáže šipka. Postavy se v klidu pohupují, útoky mají výpad a sek, Blesk a Bouře blesky ze shora, voda a kámen střelu, Příval vlnu, Zemětřesení otřesy, Bahno kapky, léčení a posila jiskry, štít a kůže kruh. Nad cílem vyskočí poškození (kritický zásah větší, zlatý, se štítkem a otřesem obrazovky), minutí, úhyb, léčení, mana, odolnost, slabina a stavy a vydrží asi 1,5 s. Vodní štít je vidět jako bublina, Kamenná kůže a zpomalení jako odstín. Proč: dřív byl boj jen text a čísla jen problikla. Vzhled nepřátel (sprite, snímky) je v datech nepřítele a platí na mapě i v boji.
- **Ceny:** každá schopnost má energii, manu a cooldown. Proč jedna energie za tah: počítání je jednoduché a platí, že při 0 energii hrdina usne. Výjimky: Úder 2, Meditace 0.
- **Útok** (uživatel 9. 12. 2026) má tři kroky:
  - **Zásah:** d20 + vlastnost zásahu + bonus dovednosti (+ postih schopnosti) ≥ 11 + Obratnost cíle. Hrdina míří Inteligencí, nepřátelé vlastností útoku (krysy Obratností, matka Sílou). 20 kritický zásah (kostky dvakrát), 1 vždy mine.
  - **Úhyb:** zasažený cíl uhne, když d20 + jeho Obratnost ≥ 20 + Obratnost útočníka, tedy 5 % při stejné Obratnosti, +5 % za bod rozdílu, nejvýš 25 %. Kritickému zásahu uhnout nejde.
  - **Obrana** ubere 1 poškození za bod, nejvýš polovinu zásahu, i u Blesku a Bouře (uživatel 9. 12. 2026: krysí kůže chrání i před kouzlem).
  - Proč: dřív Obrana jen ubírala šanci na zásah a Inteligence v boji nic nedělala. Teď Inteligence stojí proti Obratnosti nepřítele (zásah neroste donekonečna), Obratnost dává úhyb a zbroj je vidět na poškození. Strop poloviny proto, aby zbroj neudělala krysy neškodnými. Mrštnost krys (postih rušený Inteligencí) byla zkoušená a zahozená: stejné hodnoty se vyrušily.
- **Živly (od kapitoly 2, K2-M4):** schopnost i nepřítel mohou mít živel (vzduch: Blesk a Bouře, voda, země). Odolnost ubere podíl poškození: nepřítel ji má vlastní, hrdina ji má jen od nasazené schopnosti elementála (10, 20 a 30 % podle stupně, platí nejvyšší). Protilehlý živel cíle (voda a oheň, země a vzduch) přidá 25 %. Krysy živel nemají, kapitola 1 se nemění. **Zpomalení** (Bahno, Zemětřesení): nepřítel ztratí další tah. Vodní štít a Kamenná kůže platí jen v boji, kde je hrdina seslal.
- **Iniciativa:** d20 + Obratnost jednou na začátku boje. Proč: trocha napětí, krysa může začít.
- **Útěk:** d20 + Obratnost ≥ obtížnost nejsilnějšího nepřítele: krysa 5, velká krysa 10, Krysí strážce 12, Krysí matka 14 (s Obratností +2: 90, 65, 55, 45 %). Neúspěch stojí tah, po útěku skupina zmizí do dalšího vstupu. Proč: první dny má hrdina jen Úder a útěk před krysou musí být spolehlivý.
- **Setkání:** skupiny stojí na mapě a nehoní hrdinu, boj začne dotykem. Krysa může přiběhnout i po vytěžení ložiska. **Plížení:** skupina si hrdiny všimne ze 3 dlaždic, s Obratností +4 ze 2, od +6 z 1.
- **Nejvýš 1 nepřítel do Blesku** (Š2, den 5). Proč: s jediným Úderem stojí dvě krysy asi 7 energie a hrdina je v pětině případů prohraje. Na Léčení (Š1) to vázané není, Léčení nezabíjí.
- **Prohra (0 životů nebo 0 energie):** hrdina usne jako při kolapsu a krysa ukradne polovinu nesené rudy. Z dolů a tunelu ho stráže odnesou do ubikace. Odkud nejde utéct, tam vyčerpaný nepřítel nabere dech, takže boj vždy skončí (26. 12. 2026).
- **Stavy:** otrava, omráčení, krvácení, zatím jen u nepřátel.
- **Vězni** jsou v dolech neutrální, boj mezi nimi je zakázaný (−20 u vězňů; u koho další ztráta, [OTEVŘENÉ]).

## Schopnosti

Kapitola 1 má pět schopností, do boje se berou čtyři. Proč pět místo původních osmi: méně, ale každá s jasnou rolí, a volba čtyř z pěti je skutečná volba. Když se nová schopnost do boje nevejde, hra se hned zeptá, kterou za ni vyměnit (26. 12. 2026).

| Schopnost | Energie | Mana | Cooldown | Účinek | Kdy |
|---|---|---|---|---|---|
| **Úder** (krumpáč, Síla) | 2 | 0 | 0 | zásah −3, poškození 2d8 + 2 × Síla | od začátku |
| **Léčení** (Moudrost) | 1 | 2 | 1 | 2d8 + Moudrost životů, od úrovně 3 ukončí otravu | Š1, den 3 |
| **Blesk** (Moudrost) | 1 | 2 | 0 | 1d8 + Moudrost jednomu | Š2, den 5, úroveň 2 |
| **Meditace** | 0 | 0 | 4 | +4 many, první použití za den +2 energie a +1 za 2 body Moudrosti | Š1, pak i u podložky |
| **Bouře** (Moudrost) | 1 | 5 | 3 | 3d8 + Moudrost všem, test na polovinu | Š5: úroveň 5, 10 Blesků |

- **Úder** je silný, drahý a špatně trefuje (úroveň 1: krysa 45 %, velká krysa 30 %). Krumpáče jsou nezničitelné (uživatel 10. 12. 2026). Krumpáč přidá Sílu: Pevný a Krumpáč z minulosti +1, Mistrovský +2. Proč: spojuje těžbu a boj, Síla je vidět na liště i v boji.
- **Meditace** dává energii jen jednou za den (boj i podložka sdílejí limit). Proč: jinak by hráč v boji energii farmil.
- **Bouře** přijde těsně před dungeonem a jen tomu, kdo používal Blesk. Menu ukazuje postup. Je nutná na cestu ke Krysí matce (dvě dvojice strážců a matka, bez Bouře skoro 0 % výher) a na oblast 3. Matka sama už je i bez Bouře snadná (test vyvážení, 9. 12. 2026). Test na polovinu: d20 + Obratnost nepřítele proti 8 + Moudrost + bonus dovednosti.
- **Maximální mana:** 2 + 2 × úroveň + Moudrost. Duch blesků stojí na Moudrosti (návrh, potvrzení [OTEVŘENÉ]).
- Výběr čtyř schopností jen mimo boj.

## Postava a staty

Bereme z D&D SRD, co jde, čísla zmenšená.

- **Šest vlastností,** hráč vidí jen modifikátor. Každá dává jiný druh užitku (proč: specializace nemá být nutná, ale má být cítit):
  - Síla: poškození Úderu, minihra Napětí, úder do ložiska +1 za každý bod nad počáteční +1 (žíla padne za méně úderů, uživatel 9. 12. 2026), batoh +1 místo za 2 body.
  - Obratnost: úhyb a jak těžko hrdinu trefí, iniciativa, útěk, pomalejší ukazatel těžby (−3 % za bod), plížení, minihra Steh, bonus Bez odpadu.
  - Odolnost: životy, energie, minihra Žár.
  - Moudrost: mana a síla kouzel, minihra Buben, bonus Dar ducha, první meditace dne +1 energie za 2 body.
  - Inteligence: zásah Úderem a Bleskem (+1 za bod), zelená zóna těžby (+2 % za bod), minihra Kroužek, bonusy Hladký krok a Mistrovské dílo, lekce u Lubora +1 zkušenost za bod, od +1 vidí bohaté žíly zdálky (jinak se pozná až při těžbě).
  - Charisma: kladný zisk reputace +10 % za bod (zlomky se sčítají), zakázky a výkup kusů +3 % za bod, cena rudy +5 % za bod (nejvýš 2 zl za kus), od +3 tři zakázky.
- **Kontroly mimo boj:** d20 + modifikátor ≥ 11 až 14. Volba ukazuje vlastnost, obtížnost a šanci, například „Usmířit je [Charisma 12: 45 %]“. Neúspěch nezavře hlavní cestu, jen něco stojí a znovu jde až další den.
- **Počáteční vlastnosti:** Moudrost +3, Odolnost +2, Obratnost +2, Síla +1, Inteligence 0, Charisma 0 („bojový šaman“), zatím pevně.
- **Růst:** každá úroveň dá 1 bod, modifikátor +1 hned. Stejně +1 z vybavení. Bez stropu. Proč: dílčí body (4 = +1) byly málo cítit.
- **Bonus dovednosti:** +2 (úroveň 1 až 4), +3 (5 až 8), +4 (od 9).
- **Životy:** 8 + Odolnost + 7 za každou další úroveň. Proč: dřív se Odolnost počítala za každou úroveň a hráč měl na úrovni 7 asi 130 životů.
- **Energie:** 10 + Odolnost, s úrovní neroste. Proč: šetření energie má platit celou kapitolu.
- **Obrana:** jen z vybavení (nepřátelé mají přirozenou: krysa 0, velká krysa 1, strážce a matka 2). Snižuje poškození, viz Útok.
- **Zkušenosti:** součty 5, 15, 30, 50, 75, 105, 140, 180, 225 pro úroveň 2 až 10. Proč: tvar z D&D, ale úroveň 10 je v kapitole dosažitelná.

## Energie, den a jídlo

**Energie je hlavní zdroj a nahrazuje čas** (uživatel). Den nemá hodiny, hráč stihne tolik, na kolik mu stačí energie.

**Čas v kapitole 2 (K2-M5, uživatel 10. 12. 2026):** den má hodiny 7:00 až 23:00, energie zůstává hlavní limit práce. 150 kroků venku je hodina, chůze v interiérech čas nestojí. 1 energie práce (těžba, výroba, kácení, boj) je 15 minut (do 21. 12. 2026 100 kroků a 20 minut; uživatel: po vyjití z dolu byla nečekaně noc, čas může běžet pomaleji, zpomalení zvolil Claude), jídlo 10 minut a meditace 30 minut. Ve 19:00 hláška „Stmívá se“, ve 20:00 „Začíná noc“, od 18:00 se venku stmívá. Ve 23:00 hrdina odpadne jako při kolapsu a probudí se v 7:00. Spánek v posteli posune čas na 7:00. Všichni obyvatelé jsou k zastižení po celý den 7:00 až 23:00 (uživatel 10. 12. 2026, otevírací doby nejsou). Pod zlaťáky je lišta dne 7:00 až 23:00 (den, od 18:00 stmívání, od 20:00 noc), po které se posouvá slunce, v noci měsíc (uživatel 21. 12. 2026: chtěl vidět, kolik je hodin).

**Palisáda (K2-M7):** brána mezi vesnicí a lesem je od 20:00 do 7:00 zavřená, od soumraku u ní stojí neporazitelný Temný lovec, nocleh venku u kameníka nebo bylinkářky za 3 zl (pribeh-kapitola-2).

**Venku (K2-M5):** přechod mezi částmi mapy (vesnice a les) stojí hodinu, energii ne (uživatel 11. 12. 2026). Každých 100 kroků v lese ubere 1 energii (v dole ne, uživatel 10. 12. 2026), při 3 energiích hra varuje, při 0 hrdina zkolabuje. V nebezpečné zóně (les) roste **napětí**: šance přepadení na kroku je 0,01 % (v dole 0,006 %) × kroky od posledního boje po ochranné lhůtě 10 kroků, v noci dvojnásobek. Po boji a po spánku (postel, stan i kolaps) napětí klesne na nulu, po útěku na polovinu. HUD ukazuje Klidno, Napjato nebo Hrozba (pod 1 %, pod 3 %, víc), číslo ne. Napětí i kroky se ukládají.

**Civilní důl (K2-M5, 9.14):** důl patří vesnici, vstup hlídá správce Kubát. Těžební povolení dá starosta při reputaci 10 (volba se v jeho nabídce objeví až pak), při záporné reputaci neplatí. Při prvním vstupu za den hráč volí: zaplatit poplatek (40 % očekávaného denního výnosu: žíly × výnos × cena rudy) a nechat si vše, nebo odvést polovinu vytěžené rudy při odchodu. Obojí má slevu 5 % za 10 bodů u starosty (nejvýš 25 %). Poslední volba se nabídne první. Důl má tři oblasti (vstup od úrovně těžby 1, 4 a 7); poplatek se počítá podle nejhlubší oblasti, kam hrdinu pustí, a platí pro všechny. Kameny a nálezy jsou bez odvodu: surový kámen 30 %, granát 2 % a zemní krystal 1 % na vytěženou žílu. V dole běží čas, platí energie za kroky a napětí (krysy). Kolaps v dole: hrdina se probudí na místě, nikdo ho nenese, a odvod si správce vezme i tak (uživatel 26. 12. 2026).

**Tábořiště (K2-M5):** v lese je jedno tábořiště (ohniště). Se stanem v batohu se tu dá přespat: stavba stojí 1 energii a 20 minut, spánek doplní život, energii a manu podle kvality stanu (70 až 90 %, design viz inventar-a-vyroba), ráno se stan za 10 minut sbalí (probuzení v 7:10). Napětí se spánkem vynuluje. Postel z prken ve stanu energii nepřidá. Bez stanu se na tábořišti nespí. Kapitola 1 hodiny nemá.

- **Stojí energii:** úder do ložiska 1, schopnosti (viz tabulka), krok výroby 1. **Zdarma:** chůze, rozhovory, obchod, jídlo, spánek, oprava a lekce u Lubora za zlaťáky. Výroba se nezačne na poslední bod energie (u stolu se neusíná).
- **Velikost:** 10 + Odolnost, Prsten vytrvalosti +1 (nejvýš 2). Proč: vězeň prochází rutinou a nemá mít v 10. dni vše vyrobeno.
- **Části dne:** ráno od probuzení, těžba od vstupu do dolů, večer od odevzdání normy, spánek v posteli začne nový den.
- **Spánek v posteli** doplní vše. **Kolaps** (0 energie mimo boj): hrdina usne na místě, ráno má vše nejvýš na polovinu.
- **Jídlo:** snídaně v jídelně ráno zdarma (+2 energie i nad maximum, +2 životy) a nejvýš jedno další jídlo z batohu. Kdo za den nejí, je Hladový (ráno jen polovina energie). Podrobnosti v inventar-a-vyroba.
- **Lektvary:** léčivý 32 zl, energie (+4) a many (+4) po 21 zl, výkup 10 a 7 zl (marže obchodníka aspoň 2× i po slevě za reputaci, hlídá `test_balance`).
- **Marže obchodníka** (uživatel 7. 12. 2026): co obchodník vykoupí za 20, prodává aspoň za 40, i po všech slevách (reputace ±25 %, Charisma u výkupu kusů). Platí pro každé zboží i budoucí obchody. Proč: koupit a prodat dokola nesmí vydělat. V boji stojí tah, ne energii.
- **Události přes den:** v dolech po ložisku 10 %, na nádvoří při příchodu 15 %, nejvýš jedna denně. Ranní události po spánku 70 %.

## Ekonomika a norma

- **Norma = 2 × úroveň těžby**, určí se ráno a odevzdává se celá najednou Grimovi. Odevzdání +1 u stráží, nesplnění −1. Dokud není odevzdaná, prodat jde jen přebytek. Zásoba nemá limit.
- **Měna zlaťáky,** na začátku 0. Výkup rudy u Grima 1 zl za kus (uživatel 7. 12. 2026, dřív 2), reputace u rudy platí dvojnásobně (až +50 %) a Charisma +5 % za bod, nejvýš 2 zl za kus (uživatel 9. 12. 2026). Pištík vykupuje rudu vždy za 2 zl, nic to nezvedne (dřív 3 zl od reputace u vězňů 30). Proč: ruda přes Pištíka vydělávala víc než jakákoli výroba a lektvar energie se vyplácel. Reputace a Charisma se počítají z celé prodávané dávky (proč: z 1 zl za kus by je zaokrouhlení spolklo), aspoň 1 zl za kus.
- **Obchodník Grim Taler,** neomezené zásoby. Reputace u stráží mění ceny o 5 % za 10 bodů (nejvýš 25 %). Černý trh u Pištíka po úkolu 4.
- Obsah se odemyká rozhovory a událostmi.
- [OTEVŘENÉ] Přebytek mědi u hráče, který jen těží (od úrovně 7 asi 30 a víc kusů za den proti normě 14 až 20): výkup snížen na 1 zl (uživatel 7. 12. 2026), jestli stačí nebo zvednout i normu, ověřit hrou.

## Těžba

Minihra „úder na správném místě“: ukazatel běží tam a zpět po liště se zelenou zónou, jedno tlačítko, bez časového limitu (proč: bez stresu, čistá dovednost).

- **Zóna** 10 % (těžba 1) až 25 % (těžba 10), Inteligence +2 % za bod (uživatel 9. 12. 2026, dřív Síla), krumpáč může přidat. **Ukazatel** přejede lištu za 1,0 až 1,6 s, Obratnost ho zpomalí o 3 % za bod. Těsně vedle = polovina zóny po obou stranách.
- **Ložisko má odolnost** (oblast 1: 3 až 8, 2: 7 až 13, 3: 12 až 20). Úder mimo ubere těžba / 2 (aspoň 1), těsně vedle těžba, zásah těžba + 2, Síla +1 za každý bod nad +1. Proč: dřív byla těžba moc rychlá a růst úrovně nebyl vidět. Oblasti 2 a 3 zvětšené 9. 12. 2026 (uživatel): s dobrým krumpáčem padalo všechno na jeden úder a zlepšování nebylo cítit.
- **Výnos** 2, 3, 4 kusy mědi podle oblasti (uživatel 9. 12. 2026, dřív 3, 4, 5), bohaté ložisko (asi třetina) +1. Bohaté je zdálky vidět jen od Inteligence +1, jinak se pozná při těžbě.
- **Krumpáče** zvyšují těžbu při kopání: Pevný +1, Mistrovský +3 (ne pro vstup do oblastí a normu). Síla úderu může přesáhnout těžbu 10 (dřív strop 10 a Mistrovský krumpáč na konci nic nepřidal), zóna a rychlost ukazatele se drží na hodnotách těžby 10.
- **Úroveň těžby:** 1 zkušenost za kus, součty 10, 30, 60, 100, 150, 210, 280, 360, 450. Proč tak rychle: s dvojnásobnou křivkou přišla těžba 7 až kolem dne 23 a oblast 3 by hráč skoro neviděl.
- **Krysa po ložisku:** 5, 10, 15 % podle oblasti + 20 % za každý úder mimo (nejvýš 80 %).
- **6 ložisek v oblasti,** ložiska i nepřátelé se obnoví při každém vstupu do oblasti (uživatel). Limit dává energie, ne mapa.
- **Strom voleb Těžby** (kapitola 2, 26. 12. 2026): na těžbě 3, 5, 7 a 9 se u ložiska vybere jedna ze dvou schopností, platí napořád a ukazují ji Staty.

| Těžba | Volba A | Volba B |
|---|---|---|
| 3 | **Šetrný úder:** ložisko se zásahem v zelené vrátí 1 energii, nejvýš 3krát za den | **Čich na rudu:** bohaté jsou dvě třetiny ložisek místo jedné a jsou vidět zdálky |
| 5 | **Silná ruka:** první úder do ložiska ubere o polovinu víc | **Tiché kopání:** krysa přijde jen po úderu mimo, 10 % za každý |
| 7 | **Pevná žíla:** ložisko bez úderu mimo dá o čtvrtinu rudy víc | **Oko pro kameny:** nálezy v civilním dole třikrát častěji |
| 9 | **Mistr žíly:** všechny údery v zelené dají o třetinu rudy víc | **Důvěra správce:** poplatek i odvod o třetinu nižší |

## Oblasti dolů a nepřátelé

Vstup hlídá stráž, pustí od úrovně těžby 4 a 7 a doporučí úroveň postavy (jen rada).

| Oblast | Vstup | Doporučená úroveň | Ložiska | Skupin na mapě | Útok po ložisku |
|---|---|---|---|---|---|
| 1 Horní štoly | hned | 1 | 3 až 8, 2 kusy | 3 | 5 % |
| 2 Střední štoly | těžba 4 | 3 | 7 až 13, 3 kusy | 5 | 10 % |
| 3 Hluboké chodby | těžba 7 | 5 s Bouří | 12 až 20, 4 kusy | 6 | 15 % |

Skupiny stojí při každém vstupu na náhodném místě (dosažitelném, s volným okolím, daleko od hrdiny a od sebe). Skupin je o polovinu víc než v původním návrhu, protože hráč krysy skoro vždy obešel.

| Oblast | Skupiny (váha) |
|---|---|
| 1 | krysa 80 %, 2 krysy 20 % |
| 2 | velká krysa 30 %, 3 krysy 25 %, velká a 2 krysy 25 %, 2 velké 20 % |
| 3 | 3 velké 30 %, strážce a 2 velké 30 %, 2 strážci a velká 25 %, 3 strážci 15 % |

**Proč takhle** (simulace 5. 12. 2026): oblast 1 je bezpečná od úrovně 1, oblast 2 od úrovně 3, oblast 3 je bez Bouře nehratelná a s Bouří průchozí (70 až 99 % na úrovni 5). Oblast 3 je tak zkouškou, jestli si hráč Bouři vzal, a nejlepší ruda má svou cenu. Od úrovně 5 Bouře skoro smete skupiny v oblastech 1 a 2, to je odměna. Krysí strážce je silnější krysa jen pro oblast 3, staty v postavy-a-nestvury.

**Kořist:** krysa ocas, kožich 50 %, maso 40 %; velká krysa a strážce ocas velké krysy a kožich vždy, maso 80 %. Ocasy bere Grim (+1 u stráží za kus), kožichy a maso jdou do výroby. Proč: ocasy dělají z bojů zdroj reputace, bez nich trvala kapitola robotovi přes 100 dní.

**Krysí matka:** 40 životů, cesta k ní vede přes dvě skupiny po dvou strážcích. Proč: hráč k ní poprvé došel na úrovni 7 a s 30 životy vyhrál moc snadno.

## Reputace

Dvě stupnice od −100 do +100: **stráže** (zaměstnanci věznice) a **vězni**. Čísla malá, běžné akce ±1 až 3. Stupeň = reputace / 10, při jeho změně hláška.

- **Stráže:** norma +1 / −1, ocas +1, donášení +2, přistižení na černém trhu −5, zakázka +2 (Normální +3, nesplnění −2), úkoly. Propuštění chce +50 a úkoly 1 až 5 a Š1 až Š5.
- **Vězni:** hlavně ranní události (70 % po spánku v posteli, šest událostí s volbou), pomoc +2, donášení −3, boj −20, krádež −5, zakázky, úkoly. Proč ranní události: bez nich robot +40 u vězňů nedosáhl vůbec.
- **Charisma** zvětšuje kladné zisky (viz Postava a staty), ztráty ne.
- **Stálý efekt u stráží:** ceny ±5 % za 10 bodů.
- **Události podle stupně** („občas“ = 50 %, losuje se ráno a u jídla):
  - Stráže −40 kontrola zabaví čtvrtinu rudy, −30 norma +1, +10 občas +1 energie u jídla, od +20 vždy +2, +30 norma −1, +50 Valek nabídne dungeon.
  - Vězni −40 občas otrava jídlem (3 životy, jídlo nic nedá), −30 rival schová krumpáč (první ložisko +1 energie), −20 rival ukradne 2 rudy a občas pokažené jídlo (−1 k vlastnosti do rána), +10 Jirka ráno upozorní na hlad, +20 večer nabídne steak, +40 steak zdarma, občas lepší jídlo (+1 k vlastnosti) a Dorgan nabídne dungeon.
  - Ostatní stupně mají zatím jen hlášku.
- **Černý trh a donášení:** odnese-li hrdina Pištíkův balík strážím, Pištík neobchoduje, dokud reputace u vězňů nestoupne o 20.

## Technika, grafika a zvuk

- Godot 4 (MIT), GDScript, texty v překladové tabulce CSV (čeština, později angličtina). Windows a web.
- Dlaždice 16 × 16 px, základní rozlišení 320 × 180 s celočíselným zvětšením, ostré pixely. Text se kreslí v plném rozlišení okna (proč: ostrý text bez přestavby všech obrazovek). F11 celá obrazovka.
- **Grafika:** balíček Ninja Adventure (Pixel-boy, CC0). Proč: nejblíž stylu Pokémonů, 16 × 16, portréty, hudba i zvuky v jednom. Co chybí, kreslí Claude sám v jeho paletě (assets/own, tools/own_*.gd), interiéry mají vlastní sadu (tools/build_tiles.gd). Placené generátory ne, vše musí být zdarma.
- **Hudba a zvuky** ze stejného balíčku (věznice Melancholia, doly The Cave, dungeon Dungeon, boj Fight, Krysí matka Tension, závěr End Theme) a pár vlastních syntetizovaných zvuků. Hlasitost v menu a pauze.
- Každý asset je v ASSETS.md se zdrojem a licencí.

## Otevřené otázky

1. Obtížnosti hry a s nimi ukládání kdykoli.
2. Potvrdit Moudrost pro ducha blesků (ve hře se s ní počítá).
3. Přebytek mědi u těžaře (viz Ekonomika).
4. U koho dál stojí boj mezi vězni reputaci.
5. Proč se Valek skrývá a zda zná tělo, které hrdina zdědil (kapitola 2).
6. Vyvážení po hraní: norma, lekce a odměny u Lubora, čísla reputace, Krysí matka.
