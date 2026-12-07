# Ticho pod Kelmarem: UI, inventář, vybavení a výroba

Stav: návrh v0.3 (5. 12. 2026), srovnáno se stavem hry 7. 12. 2026 (čtvrté kolo: pracoviště a dílna celý den) (třetí kolo: výroba stojí energii; druhé kolo: zakázky, prodej, maso a vaření, poloviční odolnost ložisek). Označení: **(rozhodl uživatel)** zadal Michal, **(rozhodl Claude)** vymyslel Claude na pokyn "vymysli to", lze změnit. Položky [OTEVŘENÉ] čekají na rozhodnutí. Číselné hodnoty jsou první odhad pro ladění při hraní.

## UI mimo boj (rozhodl Claude)

- **Stálý HUD:** vlevo nahoře tři úzké pruhy (život, energie, mana) s ikonou a číslem. Vpravo nahoře zlaťáky. Vlevo dole číslo dne a část dne. Vedle ruda ve formátu vytěženo / norma (například 3/5). V dialogu a v menu se HUD schová.
- **Menu hrdiny (I nebo Tab, gamepad X nebo Y, stav 6. 12. 2026):** záložky Batoh, Postava (panák s vybavením, staty, vlastnosti), Staty (všechny hodnoty, z čeho jsou a co dělají), Schopnosti (výběr 4 do boje), Úkoly (sledovaný úkol), Deník (rozhovory). Esc otevře pauzu (Uložit jen v ubikaci, Načíst, hlasitost, Hlavní menu). Výroba je v dílně, ne v menu.
- **Varování:** při energii pod 3 pruh bliká, protože při 0 hrdina usne.
- **Stavy (hladový, otrava, posila):** malé ikony pod pruhy, po najetí kurzorem popis.

## Nápověda v menu: vlastnosti, vybavení, schopnosti (zadal uživatel 5. 12. 2026, obsah rozhodl Claude, lze změnit)

Zadal uživatel: hráč má vědět, na co která vlastnost působí (silnější kouzla dává Moudrost, Síla má vliv na jiné věci), v menu s vybavením vidět, co nasazený kus zlepšuje a na co působí, a u výběru schopností dostat delší popis. Hráč nemá nic hádat ani počítat z hlavy: hra ukazuje **konkrétní čísla pro aktuální postavu**.

**1. Vlastnosti (záložky Postava a Staty):** u každé vlastnosti je řádek s modifikátorem a seznamem „Ovlivňuje“ s aktuálními čísly:

| Vlastnost | Ovlivňuje |
|---|---|
| Síla | šance zásahu a poškození **Úderu** (2d8 + 2 × Síla), zelená zóna těžby (+2 % za bod) |
| Obratnost | **Obrana** (10 + Obratnost), pořadí tahů v boji, šance na **útěk** |
| Odolnost | **životy** (8 + Odolnost + 7 za každou další úroveň, od 6. 12. 2026) a **energie** (10 + Odolnost) |
| Moudrost | **síla kouzel** (Léčení, Blesk, Bouře: šance zásahu a +1 poškození nebo léčení za bod), **maximum many** (2 + 2 × úroveň + Moudrost), obtížnost testu na polovinu u Bouře |
| Inteligence | výroba a rychlost učení schopností (přesná čísla [OTEVŘENÉ], viz otevřená otázka 9) |
| Charisma | reputace, ceny a dialogy (přesná čísla [OTEVŘENÉ], viz otevřená otázka 9) |

- **První výklad podá Valek** při úkolu Š1 (viz pribeh-kapitola-1, Zvrat): duchové poslouchají moudrost, síla jde do Úderu a těžby, obratnost do úhybu a útěku, odolnost do životů a energie. Hned potom hra upozorní na záložku Postava (blikající ikona, jednou).
- **Obrazovka růstu úrovně:** při výběru vlastnosti pro bod se u každé zobrazí „Ovlivňuje“ a **změna čísel** (například „Moudrost 3 → 4: mana 7 → 8, Blesk a Léčení +1“). Od 6. 12. 2026 dá každý bod hned +1 modifikátor.

**2. Vybavení (menu nasazení):** hrdina v kapitole 1 nemá zbraň, jeho „zbraní“ je **krumpáč** ve slotu Nástroj (útočí se Úderem, viz design-dokument). Vedle porovnání (zelené plus, červené minus) přibývá:
- **Řádek „Zlepšuje“** s konkrétním dopadem na aktuální postavu a vysvětlením na co působí. Příklady: „Obrana +2: Obrana 12 → 14, nepřátelé tě trefí o 10 % méně (každý bod Obrany je asi 5 %)“, „Zelená zóna +3 %: zóna těžby 12 % → 15 %, snadnější zásah při těžbě“, „+1 maximum energie: energie 12 → 13“, „Moudrost +1: mana 13 → 14“.
- **Řádek „Odolnost a kvalita“:** aktuální a maximální odolnost, co ji ubírá (zásah, Úder, ložisko, noc u prstenu) a co dělá kvalita (Zmetek 40 % odolnosti, Normální 100 %).
- **Souhrn postavy** pod sloty: Obrana, šance Úderu na krysu, zelená zóna těžby, maximum energie, životy, mana. Při výběru kusu se vedle čísel ukáže šipka s novou hodnotou (zeleně lepší, červeně horší).
- **Šablona popisu předmětu (rozhodl uživatel 6. 12. 2026):** v batohu, na postavě i v obchodě má každý předmět stejné pořadí: „Účinek“ (statistiky, které mění: obrana, zóna, těžba, energie, mana, vlastnosti, léčení, nasycení), u kusu v batohu porovnání s nasazeným, kvalita a odolnost s tím, co ji ubírá, a nakonec krátký popis bez čísel. Čísla hra skládá z dat předmětu.

**3. Schopnosti (menu výběru čtyř):** vlevo seznam pěti schopností a čtyři sloty do boje, vpravo **velký popis** vybrané schopnosti:
- **Název, zdroj a vlastnost**, která ji posiluje (Úder: krumpáč a Síla, kouzla: duch a Moudrost).
- **Ceny:** energie, mana, cooldown, a kdy ji lze použít (boj, mimo boj, jen u podložky u Meditace).
- **Popis účinku** několika větami (co dělá, na koho, jak funguje test).
- **Čísla pro hrdinu právě teď:** šance zásahu na krysu, velkou krysu a Krysí matku a poškození nebo léčení včetně průměru (například „Blesk: zásah 80 % na krysu, 65 % na velkou krysu, poškození 1d8 + 3, průměr 7,5“). Čísla se přepočítají podle vlastností a vybavení.
- **Roste s:** které vlastnosti a které kusy schopnost zlepšují (Úder: Síla a krumpáč, Blesk: Moudrost).
- **Jak se naučit** u zamčených schopností: kdo ji učí a co chybí (Bouře: „Blesk 6 z 10, úroveň 3 z 5, úkol Š4“).
- V boji u položky Schopnost zůstává **krátký popis na jeden řádek** s cenou a šancí zásahu.

## Inventář a sloty (rozhodl Claude)

- **Inventář:** mřížka 24 míst. Suroviny se skládají po 99, vybavení po jednom kuse. Záložky Vybavení, Spotřební, Suroviny, Úkolové (úkolové věci nejdou prodat ani zahodit).
- **Sloty vybavení:** Hlava, Tělo, Nohy, Ruce, Nástroj (krumpáč), Talisman a **5 slotů na prsteny**. Zbraň ve vězení není, útočí se schopnostmi duchů.
- **Nasazení:** výběr kusu v inventáři a "Nasadit". U porovnání ukazuje rozdíl (zelené plus, červené minus), včetně odolnosti a kvality.
- **Obrana** = 10 + Obratnost + součet Obrany ze vzdělaného vybavení. Rozbité vybavení Obranu nedává.
- **Začátek hry:** Vězeňská košile, Vězeňské kalhoty, Dřevěné cokle a **Věznický krumpáč** (zapůjčený, nelze ho zničit ani opravit, žádné bonusy). Důvod: aby se hráč nikdy nezasekl bez krumpáče, když si nemůže dovolit nový.

## Materiály a řetězec zpracování (rozhodl uživatel, doplnil Claude)

- **Ruda v dolech je měď** (rozhodl uživatel). Z mědi se dají vyrábět cihly, dráty a prsteny. **Krumpáče se vyrobit nedají, jen koupit u vedoucího směny a jsou drahé** (rozhodl uživatel).
- **Kůže se musí před použitím upravit** (rozhodl uživatel). Zdroj: krysí kožichy z krys (viz design-dokument, sekce Reputace).
- **Řetězec mědi** (rozhodl uživatel, čísla Claude): 3 rudy → 1 **měděná cihla** (tavení) → 2 **měděné dráty** (tažení) → 4 dráty → 1 **drátěný prsten** (navíjení).
- **Řetězec kůže:** **syrový kožich** → **vyčiněná kůže** (vydělávání, **1 kožich → 1 kůže**, rozhodl Claude 5. 12. 2026: dřív to byly 2 kožichy na 1 kůži, ale Kožená přilba by pak chtěla 6 kožichů, tedy asi 20 krys). Z vyčiněné kůže se **šitím** dělá zbroj. Hadry (z rozbitého vybavení a z ubikace) jdou ke šití jednoduchých látkových věcí.
- **Houby z dolů** (od 7. 12. 2026): Jeskynní hřib a Svítivka, viz Houby.
- **Maso z krys** se zpracovává vařením (viz Vaření a krysí maso). Z krys tedy padá ocas (odevzdává se Grimovi, stráže), kožich (kůže) a maso (jídlo).
- **Výroba stojí energii: 1 za každý krok** (zpracování, hotový kus, vaření, oprava u stolu). Rozhodl uživatel 5. 12. 2026, původně byla zdarma. Důvod: energie je hlavní zdroj hry a nahrazuje čas, takže hráč nestihne za den všechno (viz design-dokument, Energie, den a jídlo). **Výroba se nezačne, pokud by energie klesla na 0**, protože u stolu hrdina neusíná, kolaps hrozí jen v dolech a v boji. Oprava u mistra Lubora energii nestojí, platí se zlaťáky.
- **Kdy a kde se vyrábí:** v **dílně**, každý krok u svého pracoviště, i vaření (u pece). Od dne 2 je dílna otevřená celý den, i ráno před normou (rozhodl uživatel 7. 12. 2026, dřív jen večer po normě). Hráč sám volí, kam energii dá: ráno do výroby a pak do dolů, nebo naopak. Zakázané věci (zbraně) hrdina vyrábět nesmí. Viz Dílna a mistr Lubor Šik.

## Vybavení kapitoly 1 (rozhodl uživatel + Claude)

Odolnost (viz níže) je základ pro kvalitu Normální. Efekty jsou malá čísla.

| Slot | Kus | Efekt | Jak získat | Odolnost |
|---|---|---|---|---|
| Hlava | Látková čapka | Obrana +1 | šití z hadrů, Výroba 1 | 20 |
| Hlava | **Kožená přilba** | **Obrana +2** (rozhodl uživatel) | šití, 3 vyčiněné kůže, Výroba 3 | 30 |
| Hlava | Důlní přilba | Obrana +2 | koupit, 60 zlaťáků | 50 |
| Tělo | Vězeňská košile | Obrana +0 | start, nezničitelná | ∞ |
| Tělo | Kožená vesta | Obrana +2 | šití, 5 vyčiněných kůží, Výroba 4 | 40 |
| Tělo | Pevná vesta | Obrana +3, Síla +1 | šití, 6 kůží a 2 měděné dráty, Výroba 7 | 50 |
| Nohy | Dřevěné cokle | Obrana +0 | start, nezničitelné | ∞ |
| Nohy | Kožené boty | Obrana +1 | šití, 3 vyčiněné kůže, Výroba 2 | 30 |
| Ruce | Hadrové rukavice | zelená zóna těžby +2 % | šití z hadrů, Výroba 1 | 20 |
| Ruce | Kožené rukavice | zelená zóna +3 %, Obrana +1 | šití, 2 vyčiněné kůže, Výroba 4 | 30 |
| Nástroj | Věznický krumpáč | žádný bonus | start, nezničitelný | ∞ |
| Nástroj | Pevný krumpáč | zelená zóna +5 %, těžba +1 při kopání, Síla při Úderu +1 | **jen koupit, 100 zlaťáků** | 40 |
| Nástroj | Mistrovský krumpáč | zelená zóna +8 %, těžba +3 při kopání, Síla při Úderu +2 | **jen koupit, 300 zlaťáků** | 60 |
| Talisman | Kamenný amulet | Moudrost +1 | odměna za úkol 3 | nemá |
| Talisman | Zub velké krysy | Obrana +1 | kořist z dungeonu | nemá |
| Prsten | Měděný prsten (6 druhů) | +1 k vlastnosti | navíjení z drátů | 30 |
| Prsten | **Prsten vytrvalosti** | **+1 maximum energie** (nejvýš 2 na sobě) | navíjení z drátů, Výroba 5 | 30 |
| Prsten | Havířský prsten | zelená zóna +3 % | navíjení z drátů, Výroba 4 | 30 |
| Prsten | Prsten ochrany | Obrana +1 | navíjení z drátů, Výroba 6 | 30 |
| Prsten | Prsten many | mana max +2 | navíjení z drátů, Výroba 7 | 30 |
| Plášť | Šamanský plášť | mana max +3, Moudrost +1 | odměna za Š3, nezničitelný | nemá |
| Nástroj | Pevný krumpáč (z úkolu 8) | jako Pevný krumpáč | skrýš v oblasti 3, úkol 8 | 40 |

- **Prsteny** (rozhodl uživatel: až 5 na sobě, bonusy do statistik; typy a čísla Claude). Každý prsten vlastnosti dá **+1** k jedné vlastnosti (od 6. 12. 2026 celý bod, dřív dílčí bod, viz design-dokument, Růst vlastností). Stejná vlastnost se skládá. Recept podle úrovně Výroby: Odolnosti 3, Síly 4, Obratnosti 5, Moudrosti 6, Inteligence 7, Charismy 8.
- **Prsten vytrvalosti** (zadal uživatel 5. 12. 2026, čísla Claude): místo bodu vlastnosti dá **+1 maximum energie**. Recept Výroba 5, 2 cihly (6 rud), 4 dráty a navíjení, tedy **5 energie na výrobu**. Na sobě **nejvýš 2** (spolu s ostatními prsteny platí limit 5 slotů). Důvod: energie je hlavní zdroj a uživatel chce, aby zůstala vzácná. Dva prsteny dají +2, tedy asi 14 energie místo 12, a jejich výroba stojí 10 energie, takže se vyplatí až po pěti dnech. Prsten se opotřebovává jako ostatní (−1 odolnost za noc, kus 30), a tak ho hráč čas od času obnovuje. Prsten Odolnosti dává od 6. 12. 2026 také +1 energie (a +1 život).
- **Důvod cen krumpáčů:** výkup rudy je 2 zlaťáky za kus, takže Pevný krumpáč je práce na týden až dva a Mistrovský na většinu kapitoly.

## Kvalita (rozhodl uživatel, stupně a čísla Claude)

Deset stupňů, aby bylo kam růst v dalších kapitolách. **V kapitole 1 hráč vyrobí nejvýš Normální**, jedinou výjimkou je vzácná **Dobrá** z bonusu Mistrovské dílo (rozhodl uživatel 7. 12. 2026, viz Dávky a bonusy). Vyšší stupně jsou zatím jen v pravidlech.

| Stupeň | Název | Odolnost | Efekt |
|---|---|---|---|
| 1 | Zmetek | 40 % | základní |
| 2 | Špatná | 60 % | základní |
| 3 | Slabá | 80 % | základní |
| 4 | **Normální** | 100 % | základní (strop kapitoly 1) |
| 5 | Dobrá | 125 % | základní |
| 6 | Výborná | 150 % | hlavní efekt +1 |
| 7 | Mistrovská | 180 % | +1 |
| 8 | Vynikající | 210 % | +2 |
| 9 | Legendární | 250 % | +2 |
| 10 | Mýtická | 300 % | +3 |

- Stupně 1 až 3 jen snižují odolnost (rozhodl uživatel: špatná výroba dá nízkou odolnost). Efekt kusu zůstává stejný, aby špatný kus pořád k něčemu byl.
- Kvalita se jen **vyrábí** (kupovaný kus je vždy Normální). Barva názvu: šedá, bílá (Normální), zelená, modrá, fialová, oranžová a výš.
- **Výsledek minihry → kvalita** (rozhodl Claude): přesnost 0 až 29 % Zmetek, 30 až 54 % Špatná, 55 až 79 % Slabá, od 80 % Normální. Každá úroveň Výroby zvětší okna minihry (viz níže), takže Normální se dělá jednodušeji.

## Odolnost a oprava (rozhodl Claude)

- **Opotřebení:** oděv a zbroj −1 odolnost za každý přijatý zásah (kromě Obrany z talismanu), krumpáč −1 za každý Úder v boji (i při minutí) a za každé vytěžené ložisko, rukavice −1 za každé vytěžené ložisko, prsteny −1 za každou noc. Talismany se neopotřebovávají.
- **Rozbité vybavení** (odolnost 0) nedá žádný efekt, ale nezmizí. Dá se opravit.
- **Oprava u stolu v dílně:** hrdina zopakuje **jedno kolo minihry daného materiálu** (šití u kůže, klepání u mědi). Obnoví se odolnost podle přesnosti (100 % přesnost = úplná oprava). Oprava stojí 1 jednotku materiálu a 1 energii a **každá oprava sníží maximální odolnost kusu o 10 %** (zaokrouhleno nahoru, po úkolu V3 Pečlivá oprava jen o 5 %). Důvod: kus nemá žít věčně a hráč má důvod vyrábět nové.
- **Oprava u mistra Lubora Šika** (od 5. 12. 2026, dřív u vedoucího směny, Grim už neopravuje): vždy úplná, stojí zlaťáky podle chybějící odolnosti (1 zlaťák za bod, po úkolu V5 1 zlaťák za 2 body, zaokrouhleno nahoru), reputace u zaměstnanců mění cenu jako u obchodu. Také sníží maximum o 10 %. Důvod: pohodlná cesta pro hráče, který nechce minihru ani nechce utratit energii (zlaťáky nahrazují energii).
- Kupovaný krumpáč se opravuje stejně, Věznický krumpáč a vězeňské oblečení se neopotřebovávají.

## Dílna a mistr Lubor Šik (zadal uživatel 5. 12. 2026, čísla rozhodl Claude, lze změnit)

Dílna je na jižní zdi nádvoří a hrdinovi ji ve dni 1 ukáže Jirka (viz pribeh-kapitola-1, Úvod). Vede ji **Lubor Šik**, zaměstnanec věznice (reputace u stráží). Příběh a stopa úkolů V1 až V5 jsou v pribeh-kapitola-1, sekce Mistr Lubor Šik.

- **Otevírací doba:** od dne 2 celý den, Lubor je v dílně celý den (rozhodl uživatel 7. 12. 2026, dřív jen večer po normě). Den 1 je dílna zavřená, otevře ji jen úvodní prohlídka s Jirkou (hrdina nemá suroviny ani energii navíc). Důsledek: výroba už není večerní činnost po normě, ranní výroba ubírá těžbě a norma hlídá, aby hráč na důl nezapomněl.
- **Pracoviště** (zadal uživatel 7. 12. 2026, obsah Claude, lze změnit): každý krok Výroby se dělá u svého zařízení. U zařízení se otevře jen jeho nabídka (recepty, dávka šipkami ←/→, náhled surovin a bonusů, minihra). Minihry, energie, dávky, bonusy a kvalita se nezměnily.

| Pracoviště | Co se tu dělá | Minihra a vlastnost | Vstup → výstup |
|---|---|---|---|
| **Káď a rám na kůži** | vydělávání | Buben, Moudrost | syrový kožich → vyčiněná kůže |
| **Šicí stůl** | šití oděvů a zbroje | Steh, Obratnost | hadry a kůže → čapka, boty, rukavice, přilba, vesty |
| **Výheň** | tavení | Žár, Odolnost | 3 rudy → měděná cihla |
| **Kovadlina** | tažení drátu, navíjení prstenů | Napětí (Síla), Kroužek (Inteligence) | cihla → 2 dráty, 4 dráty → prsten |
| **Pec** | vaření | Žár s užším pásmem, Odolnost | maso → steak, hřiby a svítivky → polévka, odvar, nálev |
| **Pracovní stůl** (vlastní stůl hrdiny) | opravy vlastní rukou, tabule zakázek | kolo minihry materiálu | opravený kus (−10 %, po V3 −5 %), odevzdání zakázky |

- **Pec** stojí vedle výhně. Vaření se z ohniště v ubikaci přesunulo k peci, ohniště zůstává jako výzdoba.
- **Pracovní stůl** drží všechny opravy vlastní rukou bez ohledu na materiál a tabuli zakázek: přehled aktivních zakázek a odevzdání hotového kusu, ať hráč nemusí k zadavateli. Odevzdání u zadavatele zůstává.
- **Lubor** nabízí opravy za zlaťáky a lekce (a úkoly V1 až V5).
- **Šipka k dalšímu kroku:** po dokončení kroku ukáže žlutá šipka (stejná jako u sledovaného úkolu) pracoviště, kde řetězec pokračuje (vyčiněná kůže → šicí stůl, cihla → kovadlina). Zhasne u toho pracoviště nebo po odchodu z dílny. Vypíná se v nastavení (Esc, Nastavení, Šipka k dalšímu kroku).
- **Vylepšení pracovišť** v kapitole 1 nejsou (rozhodl uživatel 7. 12. 2026). Nápad na pozdější kapitoly: vylepšení u Lubora za zlaťáky (měch, napínák, průvlak).
- **Záře:** pracoviště, postel, jídlo, podložka, ložiska, nálezy a stopy šamana obklopuje pulzující žlutá záře, ať hráč pozná, s čím jde něco udělat (zadal uživatel 7. 12. 2026). Postavy mají vlastní značky.
- **Oprava za zlaťáky** se přesunula od Grima k Luborovi (viz Odolnost a oprava). Grim dál prodává a vykupuje, krumpáče kupuje hráč u něj.
- **Lekce za zlaťáky:** od úkolu V1 jednou za den, **10 zlaťáků za 5 bodů zkušeností Výroby**, bez energie. Lekce nepřekročí **strop** podle postupu ve stopě V: do V1 nejsou, po V1 do úrovně Výroby 3, po V2 do 5, po V4 do 7. Důvod: zlaťáky nahrazují energii, hotový kus dá 3 až 7 bodů za 1 až 5 energie, lekce 5 bodů za 10 zlaťáků. Čisté příjmy hráče v prvních dnech jsou 6 až 16 zlaťáků denně, takže lekce je vždy volba mezi lekcí a nákupem.
- **Úkoly V1 až V5:** nepovinné, odměna zkušenosti postavy, zkušenosti Výroby, Pečlivá oprava (V3) a sleva oprav na polovinu (V5). Dohromady asi 41 bodů Výroby navíc.
- **Pečlivá oprava (V3):** vlastní oprava u stolu sníží maximum odolnosti kusu o 5 % místo 10 %.

## Výroba (rozhodl uživatel, minihry navrhl Claude)

- Samostatná dovednost **Výroba**, úroveň 1 až 10 jako těžba. Zkušenosti dostává hráč za každý hotový krok: zpracování (kůže, cihla, drát) 1 bod, hotový kus 3 + úroveň receptu, uvařený steak 2 body. Úroveň 2 chce 15 bodů, další součty 45, 90, 150, 225, 315, 420, 540, 675 pro úroveň 3 až 10 (první odhad).
- **Recepty se odemykají úrovní Výroby** a rozhovory (starý trpaslík učí práci s mědí, goblin zakázané věci).
- **Energie:** 1 za každý krok. Příklady: Látková čapka 1 (šití), Kožená přilba 4 (3 vyčinění a šití), Měděný prsten 5 (2 tavení, 2 tažení a navíjení), Krysí steak 1.
- **Přesnost minihry** (0 až 100 %) určuje kvalitu kusu (viz Kvalita). Úroveň Výroby zvětší okna minihry o 4 % za úroveň.
- Každý krok má vlastní minihru, všechny se ovládají jedním tlačítkem nebo šipkami (klávesnice i gamepad):

| Krok | Minihra | Jak se hraje | Přesnost |
|---|---|---|---|
| Těžba mědi | Úder | Ukazatel běží po liště, úder do zelené (viz design-dokument, Těžba) | podle zásahu |
| Vydělávání kůže | Buben | Šest pulzů, stisk v okamžiku, kdy se kruh zavře | průměr šesti zásahů |
| Tavení cihly | Žár | Držení tlačítka přidává žár, puštění ho snižuje, 8 s udržet ukazatel v pásmu | čas v pásmu |
| Tažení drátu | Napětí | Držení táhne drát a roste napětí, pustit v zelené, 3 tahy s užší zónou. Přetržení tahu = 0 % za tah | průměr tří tahů |
| Navíjení prstenu | Kroužek | Čtyři šipky v pořadí, které se na chvíli ukáže, a pak se zadá z paměti, 4 s | správné šipky |
| Šití | Steh | Ukazatel jede po křivce stehu a hráč ho šipkami drží na čáře | čas na čáře |
| Vaření | Žár | stejná minihra jako tavení, jen užší pásmo (moc žáru maso spálí, málo ho nechá syrové) | čas v pásmu |

- **Oprava** používá jedno kolo příslušné minihry (viz Odolnost).

## Vlastnosti v minihrách, dávky a bonusy (zadal uživatel 6. a 7. 12. 2026, čísla Claude, lze změnit)

- **Každá minihra má svou vlastnost:** okno roste o 2 % za bod modifikátoru (záporný ho zmenšuje, nejméně na polovinu). Buben Moudrost, Žár Odolnost, Napětí Síla, Kroužek Inteligence, Steh Obratnost. Těžba: Síla zónu, Obratnost rychlost ukazatele (viz design-dokument).
- **Dávky:** v dílně šipkami ←/→ na receptu hráč zvolí, kolik kusů udělá jednou minihrou za 1 energii. Popis receptu ukáže náhled („Dávka 2 z 3: 4× Měděný drát“) a suroviny na celou dávku.

| Úroveň Výroby | Dávka zpracování (cihla, drát, kůže, vaření z hub) | Dávka hotových kusů |
|---|---|---|
| 1 | 1 | 1 |
| 2 až 3 | 2 | 1 |
| 4 až 6 | 3 | 2 |
| 7 a víc | 5 | 3 |

- Zpracování má výchozí plnou dávku, hotové kusy po jednom. Steak se vaří po jednom.
- **Zpracování:** přesnost od 80 % dá všechny kusy, pod 80 % poměrnou část (aspoň 1). Nepovedené vstupy se vrátí.
- **Hotové kusy:** každý další kus v dávce zúží okno o 10 % a všechny kusy mají stejnou kvalitu. Užší okno stačí jako hlídač, denní strop ušetřené energie není (rozhodl uživatel 7. 12. 2026).
- Zkušenosti Výroby se dávají za každý vyrobený kus.
- **Bonusy po kroku:** každý se losuje zvlášť, šance 5 % za kladný bod vlastnosti, strop 30 %. Šance jsou vidět v popisu receptu, výsledek v hlášce po kroku.

| Bonus | Co dělá | Vlastnost | Kde |
|---|---|---|---|
| Hladký krok | krok nestojí energii | Inteligence | všude |
| Bez odpadu | vrátí 1 kus první suroviny receptu | Obratnost | zpracování a šití |
| Dar ducha | +1 kus výstupu | Moudrost | jen zpracování |
| Mistrovské dílo | kus Normální se změní na Dobrou | Inteligence (10 % + 5 % za bod, strop 30 %) | jen hotové kusy při přesnosti od 95 % |

- Kus kvality Dobrá dá +1 zkušenost Výroby navíc, u zakázky +25 % odměny a +1 reputaci, ve výkupu koeficient 125 %.

## Prodej vyrobených kusů (rozhodl uživatel: ano, ale levně, čísla Claude)

- Vedoucí směny vykoupí **hotové kusy** (zbroj, oblečení, prsteny). Nevykoupí polotovary (cihla, drát, vyčiněná kůže), kožichy, ocasy, maso ani steaky.
- **Cena = 50 % hodnoty kusu × koeficient kvality × stav.** Koeficient kvality: Zmetek 25 %, Špatná 50 %, Slabá 75 %, Normální 100 %, Dobrá 125 %. **Charisma** zvedne výkup vyrobených kusů o 3 % za kladný bod (od 7. 12. 2026). Stav = aktuální odolnost / maximální odolnost. Výkupní cena se zaokrouhluje dolů, nejméně 1 zlaťák. Reputace u zaměstnanců ji mění jako u rudy (±5 % za 10 bodů).
- **Hodnota kusu** (základ pro prodej i zakázky): Látková čapka 6, Hadrové rukavice 6, Kožené boty 15, Kožené rukavice 18, Kožená přilba 24, Kožená vesta 36, Pevná vesta 60, Měděný prsten 24.
- **Prodej Normálního kusu:** čapka 3, hadrové rukavice 3, boty 7, kožené rukavice 9, přilba 12, vesta 18, Pevná vesta 30, prsten 12.
- Prsten se prodává za cenu svého materiálu (6 rud po 2 zlaťácích), takže prodej prstenů nic nevydělá a ještě stojí 5 energie. Vydělat se dá na zakázkách. To je záměr: prodej je nouzová cesta, zakázky jsou odměna za dobrou práci.

## Zakázky (zadal uživatel, čísla a obsah rozhodl Claude, lze změnit)

Stráže a spoluvězni zadávají hráči výrobu konkrétních kusů s časovým limitem. Platí lépe než prodej a mění reputaci.

**Pravidla:**
- **Zadání v rozhovoru** s postavou. Hráč smí mít **nejvýš 2 aktivní zakázky**, od Charismy +3 tři (od 7. 12. 2026). Nabídku může odmítnout a nic ho to nestojí. Zakázka se objeví v menu Úkoly, podzáložka Zakázky (zadavatel, kus, minimální kvalita, zbývající dny, odměna).
- **Limit se počítá ve dnech**, ubývá při každém spánku v posteli. Zbývající dny jsou vidět v menu.
- **Odevzdá se nový, nenošený kus** zadavateli osobně (ne při odevzdání normy).
- **Kvalita:** kus pod požadovanou minimální kvalitou zadavatel odmítne a kus zůstane hráči (limit běží dál). **Normální kvalita platí plnou hodnotu kusu, Slabá 75 %.** Odolnost nehraje roli, kvalita ji už obsahuje.
- **Odměna:** zlaťáky podle hodnoty kusu (viz Prodej). To je asi dvojnásobek toho, co by dal prodej. Charisma přidá 3 % za kladný bod, kus kvality Dobrá +25 % a +1 reputaci (od 7. 12. 2026).
- **Reputace u skupiny zadavatele:** splnění v limitu **+2**, kus kvality Normální navíc **+1** (celkem +3), **nesplnění −2** (stejně jako zisk, aby limit měl váhu). Nesplněná zakázka zanikne při spánku, po kterém zbývá 0 dní. Kus hráči zůstane a může ho prodat.
- **Další zakázka** od téhož zadavatele přijde nejdřív druhý den po vyřízení. Každý zadavatel má v kapitole 1 pevný seznam zakázek, které si hráč nemůže naklonovat.
- Důvod: reputace z výroby se nedá nabrat bez rizika. Zisk je stejně velký jako ztráta a stropem je pevný seznam sedmi zakázek (asi +17 reputace za kapitolu, k prahu +50 to je užitečný přídavek, ale ne samostatná cesta).

| # | Zadavatel | Zakázka | Minimální kvalita | Limit | Odměna Normální / Slabá | Energie na výrobu | Odemkne se |
|---|---|---|---|---|---|---|---|
| 1 | Grim Taler (stráže) | 2× Látková čapka | Slabá | 4 dny | 12 / 9 | 2 | Výroba 1, od dne 3 |
| 2 | Jirka Smola (vězni) | 1× Kožené boty | Slabá | 6 dní | 15 / 11 | 4 | Výroba 2 |
| 3 | Dorgan Kremen (vězni) | 1× Měděný prsten Odolnosti | Normální | 6 dní | 24 / ne | 5 (a 6 rud) | Výroba 3, po úkolu 1 |
| 4 | Grim Taler (stráže) | 2× Hadrové rukavice | Slabá | 5 dní | 12 / 9 | 2 | Výroba 1, druhý den po zakázce 1 |
| 5 | Dorgan Kremen (vězni) | 1× Kožené rukavice | Slabá | 6 dní | 18 / 13 | 3 | Výroba 4, po zakázce 3 |
| 6 | Valek Horn (stráže) | 1× Kožená vesta | Slabá | 8 dní | 36 / 27 | 6 | Výroba 4, +10 u stráží |
| 7 | Valek Horn (stráže) | 1× Pevná vesta | Normální | 9 dní | 60 / ne | 9 (a 3 rudy) | Výroba 7, po zakázce 6 |

- Všechny zakázky stojí dohromady asi 31 energie výroby (a 9 rud), tedy zhruba dva a půl dne celé energie. Hráč je nestihne všechny, limit ve dnech i energie ho nutí vybírat.
- Zakázky 2, 5, 6 a 7 spotřebují dohromady 16 vyčiněných kůží (3, 2, 5 a 6). Hráč si je musí rozvrhnout mezi vlastní vybavení a zakázky a to je záměr, kůže je vzácná.
- Zakázky na zbraně a pro černý trh nejsou. Pištík by mohl později zadávat riskantní zakázky (vyšší odměna, přistižení −5), to je [OTEVŘENÉ].

## Vaření a krysí maso (zadal uživatel, čísla rozhodl Claude, lze změnit)

- **Kořist z krys:** krysí maso padá z krysy v 40 % a z velké krysy v 80 %. Krysí matka maso nedává. Maso nejde prodat (jako ocasy a kožichy) a **nehnije**. Zvažovali jsme zkažení po několika dnech, ale to by chtělo evidovat stáří každého kusu v inventáři.
- **Vaření je krok Výroby** (stejná dovednost, stejné zkušenosti, 2 body za steak), ne samostatná dovednost. Důvod: malé systémy (pilíř 3), jedna dovednost a jedna minihra Žár navíc. Samostatné Vaření jde přidat v další kapitole.
- **Recept Krysí steak:** 1 krysí maso → 1 steak, odemkne se Výrobou 2. Vaří se u pece v dílně (do 7. 12. 2026 u ohniště v ubikaci), za 1 energii. Kvalita podle přesnosti stejně jako u ostatních kusů.
- **Steak je jídlo z inventáře** (viz Jídlo a hlad, druhé jídlo dne): nasytí a podle kvality dá energii do spánku, nebo naopak Těžký žaludek (rozhodl uživatel 6. 12. 2026): jednorázová ztráta energie, která se projeví až ráno po probuzení (nejvýš do 1 energie).

| Kvalita steaku | Bonus do spánku |
|---|---|
| 1 Zmetek | nasytí, ale Těžký žaludek −3 energie |
| 2 Špatná | nasytí, ale Těžký žaludek −1 energie |
| 3 Slabá | jen nasytí |
| 4 Normální | +3 energie (jako Chléb se sýrem, ale zdarma) |

## Houby (zadal uživatel 7. 12. 2026, čísla Claude, lze změnit)

- **Jeskynní hřib** (oblast 1: 4, oblast 2: 3) a **Svítivka** (oblast 2: 2, oblast 3: 4) rostou na volné podlaze dolů, **každý den jinde**. Sebraná houba se objeví až další den. Dekorativní houby v dolech nejsou, aby se nepletly se sběrnými (rozhodl uživatel 7. 12. 2026). Sběr nestojí energii, houby neblokují cestu. Nehnijí.
- **Recepty** (Výroba 2, minihra Žár, 1 energie, jdou v dávce):

| Výrobek | Suroviny | Účinek |
|---|---|---|
| Houbová polévka | 3 hřiby | druhé jídlo dne: +2 energie a +4 životy |
| Houbový odvar | 2 hřiby | léčí 1d4 + 1 životů, vyléčí Hanuše v úkolu 3 místo bylinky a Léčení |
| Svítivkový nálev | 3 svítivky | +4 many (jako lektvar many) |

- **Svítivka jako světlo:** použitá z batohu zvětší kruh světla o 30 px do odchodu z oblasti.
- **Výkup:** jen Grim (hřib 1 zl, svítivka 2 zl). Pištík bere jen rudu.
- **Lepší polévka:** vedlejší úkol od Jirky (viz pribeh-kapitola-1), po něm dává snídaně +3 energie místo +2.

## Jídlo a hlad (rozhodl Claude)

Dosavadní pravidlo: spánek doplní život, energii i manu úplně, takže jídlo je zbytečné. Nově:

- **Dvě jídla denně (rozhodl uživatel 6. 12. 2026):** snídaně v jídelně a nepovinné druhé jídlo z inventáře. Aspoň jedno jídlo za den hrdinu nasytí.
- **Hladový:** když hrdina za celý den nejedl (ani snídani, ani jídlo z inventáře), ráno mu spánek doplní život a manu, ale **energii jen na polovinu**. Stav drží, dokud se nenají.
- **Snídaně v jídelně:** jednou denně, jen ráno, zdarma: **+2 energie i nad maximum** (do spánku, jako meditace) a +2 životy. Po úkolu Lepší polévka +3 energie (schválil uživatel 7. 12. 2026). Proto se vyplatí i hráči, který má plnou energii.
- **Druhé jídlo z inventáře:** nejvýš jedno za den, kdykoli mimo boj, bonus platí do spánku a energie jde i nad maximum: Chléb se sýrem 3 zlaťáky (+3 energie), Dušené maso 8 zlaťáků (+2 energie a +1 Síla), krysí steak podle kvality (Zmetek −3, Špatná −1, Slabá 0, Normální +3 energie), Houbová polévka (+2 energie a +4 životy). Kdo snídani zmešká, nasytí se tímto jídlem. Důvod: jídlo nejde spamovat jako levná energie, snídaně má smysl a hráč si druhé jídlo vybírá podle toho, co ten den chystá.
- **Ukáže se na HUD:** štítek Hladový vedle pruhů.
- **Kamarád a hlad (zadal uživatel, podrobnosti Claude):** kamarád ze spoluvězňů je zatím **Jirka Smola** (rozhodl Claude, může být jiná postava). Událost se spustí podle reputace u spoluvězňů:
  - **Od +10, ranní upozornění:** když hrdina dnes nejedl a míří k vchodu do dolů, Jirka ho osloví: "Zapomněl ses najíst?" Hláška bez ceny, hráč se může vrátit do jídelny. Jednou za den. Důvod: hlad se projeví až po spánku a hráč na něj může zapomenout.
  - **Od +20, večerní nabídka:** když hrdina jde spát, dnes nejedl a nemá jídlo v inventáři, Jirka nabídne: "Zapomněl ses najíst. Můžu ti prodat steak z krysy, ať nejdeš spát hladový." Steak stojí **4 zlaťáky**, je kvality Slabá (jen nasytí) a hrdina ho hned sní. Odmítnutí znamená Hladový. Chléb se sýrem za 3 zlaťáky je lepší a hráč si pro něj může dojít, ale kamarád je pohodlný a dává mu důvod k rozhovoru.
  - **Od +40:** Jirka dá steak kvality Normální **zdarma** (+3 energie do spánku). Platí vedle ranní události "kamarád dá lepší jídlo" z design-dokumentu.
  - Když hráč zlaťáky nemá, Jirka steak jen nabídne a hráč ho nekoupí.

## Těžba (změna, rozhodl uživatel)

Přesný popis těžby je v design-dokument, sekce Těžba. Změny z 5. 12. 2026:

- Ruda je měď.
- Každé **ložisko má odolnost podle oblasti: začátečnická 3 až 8, střední 5 až 10, nejlepší 8 až 13** (náhodně). Rozhodl uživatel 5. 12. 2026: původní hodnoty 5 až 15, 10 až 20 a 15 až 25 sníženy zhruba na polovinu, aby těžba nebyla ze začátku příliš pomalá. Doladí se po testu hraní.
- **Úder** ubere podle zásahu: mimo **těžba / 2** (zaokrouhleno dolů, aspoň 1), těsně vedle **těžba**, do zelené **těžba + 2**. Těžba = úroveň těžby.
- **Každý úder stojí 1 energii** (dřív to byla 1 energie za žílu).
- Po vytěžení ložiska (odolnost 0) hráč dostane rudu (viz design-dokument).

## Otevřené otázky

1. Přesná velikost zelené zóny a rychlost ukazatele u minihry Buben, Žár, Napětí, Kroužek a Steh (rozhodl uživatel 5. 12. 2026: zatím necháme, první odhad při programování).
2. Počty krys za kapitolu: kožich padá z krysy v 50 % a z velké krysy vždy (dřív 30 % a 50 %, rozhodl Claude 5. 12. 2026). Ověřit hraním, jestli kůže vystačí na vlastní vybavení i zakázky.
3. (Uzavřeno 5. 12. 2026: ložiska se obnoví při každém vstupu do oblasti, takže strop 6 ložisek neplatí a rudu omezuje energie. Nový odhad příjmu viz design-dokument, otevřená otázka 3.)
4. Ceny krumpáčů po zrychlení těžby: úroveň 1 vydělá asi 16 zlaťáků čistého denně, Pevný krumpáč (100) tedy asi 6 dní, Mistrovský (300) asi 12 dní. Doladit po testu.
5. Energie 12 a výroba: zbývá večer jen pár bodů a to je záměr (uživatel 5. 12. 2026: vězeň prochází rutinou a nemá mít za 10 dní všechno vyrobené). Energii zvedá Odolnost a Prsten vytrvalosti. Ověřit hraním, jestli hráče nenutí k jediné činnosti za den.
6. Vzhled ikon vybavení v balíčku Ninja Adventure.
7. Jméno a role kamaráda: zatím Jirka Smola. Pištík jako zadavatel riskantních zakázek.
8. Lubor Šik (5. 12. 2026): cena lekcí (10 zlaťáků za 5 bodů Výroby), stropy lekcí, cena oprav a odměny V1 až V5 jsou první odhad. Ověřit hraním, jestli se lekce nevyplatí příliš (hráč by kupoval úrovně místo výroby) nebo vůbec.
9. (Uzavřeno 7. 12. 2026: Inteligence a Charisma mají čísla, viz Vlastnosti v minihrách, dávky a bonusy, a design-dokument, Postava a staty.)
