# Ticho pod Kelmarem: roadmapa kapitoly 2 (vesnice Dolní Brod)

Otázky ke zbylým milníkům jsou v `otazky-kapitola-2.md`.

Stav: 10. 12. 2026. Ve hře je K2-M1 a základ K2-M2 (popis v `pribeh-kapitola-2.md` a `mapa-vesnice.md`), ostatní je plán. Podrobné návrhy jsou v `dalsi-plany.md` (čísla v závorkách), sem se přepisuje, co je rozhodnuté a v jakém pořadí se to postaví. Každý milník jde zahrát a vyladit sám, jako v kapitole 1.

Cíle kapitoly (9.7): reputace 100 u starosty (konec zkušební doby), šamanská zkouška a drak, zlepšení ve výrobě, osvobození Dorgana. Pod tím skrytý příběh se starostou (9.11), kapitola končí jeho odhalením.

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
  - Reputace: pět skupin, prostý průměr. Zapnuté tři: starosta, výrobci, obchodníci. Bez časového limitu, konec zkušební doby je reputace 100 u starosty plus hlavní úkoly.
  - Obchod, hostinec, kovárna. Energie, hlad, spánek a denní cyklus jako v kapitole 1, norma ne.
- **Hotovo:** starosta (hlášení, splacení dluhu, úkoly Střecha hájovny a Rumpál na návsi, každý +10), denní platba a dluh, HUD s hlášením a dluhem, reputace pěti skupin v datech a tři na obrazovce Staty (průměr nahoře), obchod Elišky (suroviny, +1 u obchodníků za 20 zl obratu, nejvýš +2 denně, ceny podle obchodníků), hostinec (jídlo za 3 zl jednou denně), kovárna (výheň, kovadlina, pracovní stůl zdarma), zakázky kováře (výrobci) a Strnada (obchodníci).
- **Zbývá:** víc úkolů radnice (cíl 4 až 5 po +10), hlavní úkoly výrobců a obchodníků, drby v hostinci, rozvrh postav. Zdroje reputace jsou podle návrhu 9.10, čísla doladit hraním.

## K2-M3 Výroba

Podkategorie (Činění, Šití, Kování, Vaření, Alchymie, Truhlařství, Kamenictví, 7.1 až 7.3), pracoviště po vesnici a nářadí (7.9), sekyra a kácení jako samostatná úroveň (7.12), kategorie a statistiky předmětů (6).
- **Rozhodnuto:**
  - Každá výroba dá plné zkušenosti podkategorii a polovinu celkové Výrobě (vlastní zkušenosti, ne průměr). Celková řídí okno miniher, dávky a strom voleb, podkategorie recepty, obtížnost a strop kvality.
  - Převod z kapitoly 1: Činění, Šití, Kování a Vaření dostanou dosavadní úroveň Výroby. Nová podkategorie začíná od 1.
  - Vaření a Alchymie vedle sebe. Štěpení na Moudrost. Činidla jen rozšiřují okno minihry.
  - Recepty mají tři sloty materiálu (hlavní, výztuž, ozdoba). Strop kvality jen podle úrovně a pracoviště. Názvy tierů zůstávají.
  - Recept nad úrovní: prahy +5 % za bod rozdílu, Slabá od 4 nad úrovní zničí suroviny.
  - Denní vstup do dílny 4 zl nebo 3 dřeva, zdarma od 40 u výrobců. Krumpáče a sekery nezničitelné. Truhlařství učí kovář. Šamanská hůl až v kapitole 3.
- **Zbývá rozhodnout:** denní strop zkušeností za Zmetek a Špatnou (6.10/8, lze po hraní). Hodnota kusu se třemi sloty (vzorec 2 × suroviny z kapitoly 1 se rozšíří, navrhnu při stavbě).

## K2-M4 Šaman

Valek ve vesnici, strom elementů (4.1 až 4.4), šamanská zkouška, drak mimo boj a 6 slotů (4.5), nepřátelé s živlem a odolní proti blesku (4.8).
- **Zbývá rozhodnout:** otevřené body v sekci 4 (maximum many, Bouře a zastínění 4.6, který živel má v kapitole 2 nepřítele nebo místo).

## K2-M5 Okolí

Les, pole, potok, civilní důl s těžebním právem (9.14), čas podle kroků, nebezpečné lokality a tábořiště (9.15).
- **Zbývá rozhodnout:** otázky k 9.15.

## K2-M6 Rozšíření

Bylinkářka a Alchymie (7.4), kameník a jádra (7.8), krejčí a koželuh a batohy (8), kostel, hřbitov a přízeň Svitu (10), statky a zemědělci. Zapnou se skupiny kněžka a zemědělci.
- **Zbývá rozhodnout:** 8.5, 10.9, bod 11 otázky 7, 9, 13, 14.
- **Zvážit:** co z rozšíření přesunout do kapitoly 3, kapitola 2 je teď asi trojnásobek kapitoly 1.

## K2-M7 Příběh

Dorganův případ (9.8, začíná při 30 u starosty, dává starostovi +20 až +30), prokleté kameny a kletba (9.12), palisáda a Temný lovec (9.13), goblini a Mor-Gazh (9.14), odhalení starosty (9.11).
- **Zbývá rozhodnout:** forma finále se starostou, velikost kletby, Dorganův případ po zvratu (9.9/0, 4).

## K2-M8 Ladění a vydání

Robot pro kapitolu 2 (start z menu „Začít kapitolou 2“), vyvážení, test vejití textů pro nové obrazovky, build.
