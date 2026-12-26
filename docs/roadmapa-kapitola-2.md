# Ticho pod Kelmarem: roadmapa kapitoly 2 (vesnice Dolní Brod)

Stav: 10. 12. 2026. Ve hře je K2-M1 a základ K2-M2 (popis v `pribeh-kapitola-2.md` a `mapa-vesnice.md`), ostatní je plán. Podrobné návrhy jsou v `dalsi-plany.md` (čísla v závorkách), sem se přepisuje, co je rozhodnuté a v jakém pořadí se to postaví. Každý milník jde zahrát a vyladit sám, jako v kapitole 1.

Cíle kapitoly (9.7): důvěra starosty (zkušební doba, končí příběhem), šamanská zkouška a drak, zlepšení ve výrobě, osvobození Dorgana. Pod tím skrytý příběh se starostou (9.11), kapitola končí jeho odhalením.

## K2-M1 Přechod (ve hře)

- **Rozhodnuto:**
  - Po konci kapitoly 1 se pokračuje se stejným hrdinou, v menu navíc „Začít kapitolou 2“ s připraveným hrdinou (testeři, robot).
  - Přenáší se vše kromě úkolových věcí: úroveň, vlastnosti, výroba (převedená na podkategorie, 7.3), vybavení, batoh, zlaťáky. Reputace se nepřenáší, skupiny vesnice začínají od nuly (9.2).
  - Příbytek: opuštěná hájovna na kraji vesnice zdarma, opravy jsou první drobné úkoly. Truhla 40 míst, materiály z ní platí na všech pracovištích a prodávají se i z ní (9.16).
  - Mapa vesnice zhruba 40 × 25, do budov se vchází z jihu (9.5).
- **Hotovo:** volba „Do kapitoly 2“ na konci kapitoly 1, Nová hra → „Kapitola 2: Dolní Brod“ s připraveným hrdinou, mapa vesnice a pěti interiérů, hájovna s postelí, truhlou (okno truhly), podložkou a pracovním stolem, materiály z truhly pro výrobu a úkoly, ukládání v hájovně, test `test_chapter2`.
- **Zatím ne (rozhodl Claude, doplní se):** kusy vybavení do truhly, prodej z truhly v obchodě (s potvrzením posledního kusu), převod Výroby na podkategorie (až s K2-M3).

## K2-M2 Jádro vesnice (základ ve hře)

- **Rozhodnuto:**
  - Radnice se starostou, hlášení každé 3 dny, zameškané −2 reputace u starosty.
  - Platba starostovi 5 zlatých denně, prvních 5 dní zdarma. Když hrdina nemá, jde částka do dluhu (platí se při hlášení), každý den dluhu −1 reputace u starosty.
  - Reputace: pět skupin, prostý průměr. Zapnuté tři: starosta, výrobci, obchodníci. Bez časového limitu, konec zkušební doby přinese příběh (Odhalení po talismanech, 19. 12. 2026), reputace 100 u starosty podmínkou není.
  - Obchod, hostinec, kovárna. Energie, hlad, spánek a denní cyklus jako v kapitole 1, norma ne.
- **Hotovo:** starosta (hlášení, splacení dluhu, úkoly Střecha hájovny, Rumpál na návsi, Lavice, Divočáci a Lucerny, každý +10), denní platba a dluh, HUD s hlášením a dluhem, reputace pěti skupin v datech a tři na obrazovce Staty (průměr nahoře), obchod Elišky (suroviny, +1 u obchodníků za 20 zl obratu, nejvýš +2 denně, ceny podle obchodníků), hostinec (jídlo za 3 zl jednou denně), kovárna (výheň, kovadlina, pracovní stůl zdarma), zakázky kováře (výrobci) a Strnada (obchodníci), jen kůže a měď, po nich opakované za dvojnásobek; plný výkup kusů s nasycením trhu (11. 12. 2026).
- **Hotovo (11. 12. 2026):** pět úkolů radnice, hlavní úkoly kováře a Strnada (po dvou, +10), drby v hostinci (pribeh-kapitola-2).
- **Zbývá:** rozvrh postav, další hlavní úkoly skupin (výrobci a obchodníci mají po dvou, cíl 4 až 5). Zdroje reputace jsou podle návrhu 9.10, čísla doladit hraním.

## K2-M3 Výroba (první část ve hře)

Podkategorie (Činění, Šití, Kování, Vaření, Alchymie, Truhlařství, Kamenictví, 7.1 až 7.3), pracoviště po vesnici a nářadí (7.9), sekyra a kácení jako samostatná úroveň (7.12), kategorie a statistiky předmětů (6).
- **Rozhodnuto:**
  - Každá výroba dá plné zkušenosti podkategorii a polovinu celkové Výrobě (vlastní zkušenosti, ne průměr). Celková řídí okno miniher, dávky a strom voleb, podkategorie recepty, obtížnost a strop kvality.
  - Převod z kapitoly 1: Činění, Šití, Kování a Vaření dostanou dosavadní úroveň Výroby. Nová podkategorie začíná od 1.
  - Vaření a Alchymie vedle sebe. Štěpení na Moudrost. Činidla jen rozšiřují okno minihry.
  - Recepty mají tři sloty materiálu (hlavní, výztuž, ozdoba). Strop kvality jen podle úrovně a pracoviště. Názvy tierů zůstávají.
  - Recept nad úrovní: prahy +5 % za bod rozdílu, Slabá od 4 nad úrovní zničí suroviny.
  - Dílny zdarma, vybavení v denní platbě 5 zl, −1 za 10 u výrobců (11. 12. 2026, dřív denní vstup 4 zl). Krumpáče a sekery nezničitelné. Truhlařství učí kovář. Šamanská hůl až v kapitole 3.
- **Hotovo (10. 12. 2026):** řemesla Činění, Šití, Kování a Vaření s převodem z kapitoly 1, zkušenosti řemeslu a polovina celkové Výrobě, obtížnost receptů nad úrovní a zkažené suroviny, Dobrá od úrovně řemesla 6, záporné efekty kvality, koželužna a krejčovství, pec v hostinci, řemesla na obrazovce Staty, krb v hájovně (jednoduché Vaření zdarma), oprava dá 1 zkušenost řemeslu kusu. Pravidla v inventar-a-vyroba (Výroba v kapitole 2).
- **Hotovo (10. 12. 2026, Alchymie a Kamenictví):** bylinkářka Liduše s kotlíkem a bylinami, lektvary a odvary v Alchymii, kameník Hynek s kamenem a kamenickou sadou, opracovaný kámen a kamenný amulet.
- **Hotovo (10. 12. 2026, dřevo):** sekyra, Kácení (2 stromy ve vesnici), Truhlařství u kováře s truhlářskou sadou, prkna a pohodlná postel, vstup za 3 dřeva.
- **Hotovo (10. 12. 2026, strom voleb):** Výroba 3, 5, 7 a 9, dvě schopnosti na úroveň (inventar-a-vyroba).
- **Hotovo (26. 12. 2026, strom voleb Těžby):** těžba 3, 5, 7 a 9, volí se u ložiska (design-dokument, Těžba).
- **Hotovo (10. 12. 2026, výztuž):** druhý slot materiálu u kožených kusů (drát, plát, hadr), měděný plát.
- **Zbývá:** ozdoba (třetí slot) s jádry, nové tiery (bronz, silná kůže, plátno), lepší sady, tvrdé dřevo a tvrdé kameny, vlastní obrázky nových miniher.
- **Rozhodnuto (uživatel 10. 12. 2026):** Zmetek a Špatná bez denního stropu zkušeností, hodnota kusu = 2 × cena všech surovin (třetí slot se přičte), pracovní stůl v hájovně bez poplatku.

## K2-M4 Šaman

Valek ve vesnici, strom elementů (4.1 až 4.4), šamanská zkouška, drak mimo boj a 6 slotů (4.5), nepřátelé s živlem a odolní proti blesku (4.8).
- **Hotovo (10. 12. 2026, první část):** Valek u podložky, úkoly Hlas vody a Hlas země s vizí elementála, strom (voda a země, 3 stupně), živly a odolnosti v boji, šamanská zkouška s Kamenným stínem, drak (vyvolání, chodí za hrdinou, mluví) a 6 schopností do boje. Podrobnosti v pribeh-kapitola-2 (Šamanská cesta).
- **Rozhodnuto (uživatel 10. 12. 2026):** setkání s elementálem je vize při meditaci (potok a důl až v K2-M5), zkouška je boj ve vizi propletený příběhem, drak se zatím jen vyvolá a mluví.
- **Hotovo (10. 12. 2026, druhá část):** role ve větvích (Vodní štít, Kamenná kůže, Příval, Zemětřesení se zpomalením) a kombinace Bahno.
- **Zbývá (K2-M5):** nepřátelé se živlem v okolí a v dole, užitek draka v dole (hotovo v K2-M5). Oheň, vzduch jako větev a další kombinace až s jejich živly.
- **Rozhodnuto (uživatel 10. 12. 2026):** Valka hrdina vyvolá přes meditační podložku (nebydlí ve vesnici), maximum many roste jako dnes (strom přidá jen schopnosti, lze změnit), živly kapitoly 2 jsou země (kamenní tvorové v dole, odolní proti blesku) a voda (potok), drak mimo boj svítí v dole a ukáže bohatou žílu, krmení až v kapitole 3.

## K2-M5 Okolí

Les, pole, potok, civilní důl s těžebním právem (9.14), čas podle kroků, nebezpečné lokality a tábořiště (9.15).
- **Rozhodnuto (uživatel 10. 12. 2026):** v civilním dole běží čas jako všude jinde a platí napětí (útoky krys), okolí je několik menších map (40 × 25) jako doly, nejdřív les a potok, pole se statky v K2-M6. Délku dne a energii ověří robot.
- **Hotovo (10. 12. 2026, první část):** čas podle kroků (hodiny v HUD, práce, jídlo a meditace stojí čas, stmívání, upozornění v 19:00 a 20:00, odpadnutí ve 23:00, uložení času). Otevírací doby nejsou, všichni jsou k zastižení 7:00 až 23:00 (uživatel)..
- **Hotovo (10. 12. 2026, druhá část):** les u potoka (jedna mapa, potok v ní), přechod (hodina, od 11. 12. bez energie), energie za kroky mimo vesnici a varování při 3, napětí a přepadení, lesní nepřátelé se živly (divočák, mlok, krtek).
- **Hotovo (10. 12. 2026, třetí část):** stan (rám z Truhlařství, plachta z Šití, kvalita určí doplnění spánku) a tábořiště v lese.
- **Hotovo (10. 12. 2026, čtvrtá část):** civilní důl s těžebním právem (povolení u starosty, poplatek nebo odvod, vzácné nálezy granát a zemní krystal).
- **Hotovo (10. 12. 2026, pátá část):** správce Kubát u vstupu do dolu, drak v dole svítí a ukáže bohaté žíly, civilní důl je tmavý (pochodeň).
- **Hotovo (10. 12. 2026, šestá část):** bylinkářka (domek na kraji lesa) a kameník (u cesty k dolu) přestěhovaní z vesnice, názvy lesa a dolu v nabídce uložení.
- **Hotovo (10. 12. 2026, sedmá část):** tři oblasti civilního dolu (od úrovně těžby 1, 4 a 7), poplatek podle nejhlubší dostupné oblasti. K2-M5 je tím uzavřená.
- **Přesunuto:** další tábořiště (u opálového dolu) a pozastavení hlášení během výpravy do K2-M7 (úkoly goblinů), brána ve 20:00 k palisádě (K2-M7), sprity lesních nepřátel do K2-M8 (vzhled).

## K2-M6 Rozšíření

Bylinkářka a Alchymie (7.4), kameník a jádra (7.8), krejčí a koželuh, kostel, hřbitov a přízeň Svitu (10), statky a zemědělci. Zapnou se skupiny kněžka a zemědělci.
- **Rozhodnuto (uživatel 10. 12. 2026):** batohy (sekce 8) se přesouvají do kapitoly 3 včetně zaklínání lehkosti, postih batohu bude pevný. Kostel zůstává. Alchymii učí bylinkářka **Liduše Mátová** (jméno vymyslel Claude). Spojování jader naučí kameník při Kamenictví 6, kombinace po vyzkoušení. Náboženství: jeden bůh a duchové přírody, přízeň začne požehnáním a léčením, temný šaman zatím bez jména.
- **Hotovo (19. 12. 2026, kostel):** kostel Svitu na východním kraji vesnice, hřbitov jako kulisa, kněžka Vlasta Svítková, přízeň Svitu (modlitba s požehnáním do rána, dar, léčení od 20, od 50 dvojnásobné požehnání), skupina kněžka zapnutá. Zbývá: úkoly kněžky, duchové na hřbitově a ztráty přízně (s příběhem K2-M7).
- **Hotovo (19. 12. 2026, statek):** statek za vesnicí (mapa a sýpka), hospodář Bohuslav Klas, pomoc na poli, obchod podle zemědělců, úkoly Krysy v sýpce a Plot kolem pole, skupina zemědělci zapnutá. Robot s úkoly statek plní (bez práce na poli). Zbývá: len a vlna (s recepty), sezonní zakázky. K2-M6 je tím hotová až na kostel spojený s příběhem.
- **Zvážit dál:** co dalšího přesunout do kapitoly 3, kapitola 2 je velká.

## K2-M7 Příběh

- **Hotovo (19. 12. 2026, část 1 finále):** Prokleté kameny: zakázka starosty, skrytý důl goblinů, Temný opál, sošky, kletba, očištění, odevzdání a Požehnání kamene (pribeh-kapitola-2). 
- **Hotovo (19. 12. 2026, část 2 finále):** palisáda s noční bránou, Temný lovec u palisády, probuzení v kostele, nocleh u kameníka a bylinkářky, úkol kněžky Talismany do palisády. 
- **Hotovo (19. 12. 2026, část 3 finále):** Odhalení: vize draka ráno po talismanech (od 19. 12. 2026 bez podmínky 100 u starosty), zakázaná část lesa s přístrojem, starostova zpověď, boj se strážemi, útěk starosty, zpráva kněžce. 
- **Hotovo (19. 12. 2026, část 4 finále):** Útěk z Dolního Brodu: Valek a Dorgan v kostele, přesvědčování vesničanů podle reputace skupiny (od 27. 12. 2026 25 s hotovými úkoly vesničana, jinak 45), zával staré štoly, boj s Mor-Gazhem, konec kapitoly se závěrečnými stránkami. Kapitola 2 má příběh dohraný od začátku do konce.
- **Hotovo (11. 12. 2026):** Dorganův případ ve zkrácené verzi (spis, podpis, duch ve štole, výdřeva, +25 u starosty), pribeh-kapitola-2.

Dorganův případ (9.8, začíná při 30 u starosty, dává starostovi +20 až +30), prokleté kameny a kletba (9.12), palisáda a Temný lovec (9.13), goblini a Mor-Gazh (9.14), odhalení starosty (9.11).
- **Rozhodnuto (uživatel 10. 12. 2026):** finále je odhalení a útěk starosty, bojuje se s jeho strážci. Kletba podle 9.12 (−2 max energie, Moudrost −1, ráno −1 energie), sejme ji kněžka. Strnad je v Dorganově případu nevinný obětní viník, hráč to zjistí po finále. 100 u starosty byla podmínka finále, od 19. 12. 2026 už není (Odhalení hned po talismanech).
- **Změna finále (uživatel 19. 12. 2026):** starostu hrdina odhalí, ale starostovi pak přijde podpora a vesnici neudrží. Hrdina, kněžka Vlasta, kamarád **Dorgan** a předák **Valek** musí utéct a vezmou s sebou co nejvíc místních, aby je zachránili. Starosta s Temným lovcem nejsou vyhnáni, vesnice padne (nahrazuje „vyžene bestii se starostou“ z 9.13).
- **Návrh průběhu (Claude 19. 12. 2026, schválený uživatelem; útěk štolou a práh 30 rozhodl Claude, lze změnit):**
  1. **Opál, skrytý důl a kletba (9.12):** starostova zakázka na sošku z Temného opálu, skrytý důl goblinů (jen jméno Mor-Gazh), soška v Kamenictví, kletba po nasazení, kněžka ji očistí, vysvětlí přízeň a naučí Požehnání kamene.
  2. **Palisáda a Temný lovec (9.13):** brána se večer zavírá, šelma v prstenci kolem vesnice, smrt znamená probuzení u kněžky. Úkol kněžky: 6 posvátných talismanů do palisády.
  3. **Odhalení:** po talismanech (původně po 100 u starosty) skončí zkušební doba, drak ve vizi ukáže přístroj v zakázané části lesa, hrdina tam najde starostu s goblinami, odhalí ho a porazí jeho stráže. Starosta uteče a vrátí se s vojskem Hlubinné říše (goblini Mor-Gazha, posedlá zvířata, Temný lovec). Valek poprvé přijde osobně, Dorgan se vrátí do vesnice.
  4. **Evakuace a útěk:** kněžka drží kruh, talismany koupí čas do rána. Hrdina obchází vesničany, přidá se ten, u jehož skupiny má reputaci aspoň 20, původně 30 (Bořek a Hynek výrobci, Strnad a Eliška obchodníci, Klas zemědělci, Liduše a Kubát podle skupiny). Útěk vede starou zavalenou štolou v civilním dole (Dorgan a Kubát ji znají) pod Kelmarem na druhou stranu hory, v dole hrdina kryje ústup proti goblinům (nejsilnější Mor-Gazh). Na druhé straně Strnad zjistí, že ho starosta obvinil křivě. Kapitola 3 začne jako odboj uprchlíků.

## K2-M8 Ladění a vydání

Robot pro kapitolu 2 (start z menu „Začít kapitolou 2“), vyvážení, test vejití textů pro nové obrazovky, build.
- **Hotovo (27. 12. 2026, build):** test-2026-12-27 s těžším útěkem z Dolního Brodu (Android version/code 9).
- **Hotovo (26. 12. 2026, build e):** test-2026-12-26e se stromem voleb Těžby, výměnou nové schopnosti a radami postav (Android version/code 8).
- **Hotovo (26. 12. 2026, build d):** test-2026-12-26d s klepnutím kamkoli jako OK a větší páčkou a tlačítky (Android version/code 7).
- **Hotovo (26. 12. 2026, build c):** test-2026-12-26c s opravou dotykového ovládání a tlačítka Pokračovat (Android version/code 6).
- **Hotovo (26. 12. 2026, build b):** test-2026-12-26b s vyptáváním, čtyřmi příběhy vesničanů, nejvýš 3 novými úkoly denně a opravou zaseknutého boje (Android version/code 5).
- **Hotovo (19. a 20. 12. 2026, build):** testovací vydání test-2026-12-19 pro Windows, macOS a web s celým příběhem kapitoly 2, test-2026-12-20 s Odhalením hned po talismanech, test-2026-12-20b s novou obrazovkou boje, nápovědou a zkrášlenými mapami, test-2026-12-20c s dotykovým ovládáním, test-2026-12-20d s APK pro Android, test-2026-12-21 s lovcem jako mrakem, pomalejším časem a lištou dne, test-2026-12-21b s ikonou hry, test-2026-12-26 s opravami po auditu a odvodem rudy při kolapsu.
- **Hotovo (19. 12. 2026, robot dohraje příběh):** robot s úkoly hraje i finále: opál a soška, očištění, talismany, odhalení, evakuace a štola, běh končí závěrem kapitoly. Seedy 0 až 3 dohrály kapitolu 51. až 69. den. Zjištění k ladění v deníku (19. 12., robot a příběh).
- **Hotovo (11. 12. 2026, robot s úkoly):** `tests/test_playthrough2q.gd` navíc plní Valkovy úkoly a strom živlů (deník 11. 12.).
- **Hotovo (10. 12. 2026, základ robota):** `tests/test_playthrough2.gd` hraje starostu (hlášení, úkoly, povolení), civilní důl, tavení cihly, prodej, jídlo a spánek. Každý den řádek DEN (konec dne, energie ráno a večer, zlato, reputace), BOT_LOG=1 vypíše přechody a žíly s časem a energií. Fáze start, dul, oblast2 a oblast3 si uloží stav, BOT_PHASE=fáze odehraje jen BOT_DAYS dní od ní. Zatím nehraje šamanskou cestu, les ani výrobu mimo cihlu.
