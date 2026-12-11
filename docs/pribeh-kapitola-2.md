# Ticho pod Kelmarem: příběh kapitoly 2 (vesnice Dolní Brod)

Stav: 10. 12. 2026. Popisuje, co už je ve hře. Plán celé kapitoly je v `roadmapa-kapitola-2.md`, podrobné návrhy (Dorganův případ, starosta, prokleté kameny) zatím v `dalsi-plany.md` bod 9.

## Premisa

Po propuštění z Kamenné brány má hrdina zkušební dobu v Dolním Brodě, vesnici pod horou. Musí se hlásit u starosty, odvádět mu platbu a získat důvěru vesnice. Zkušební doba skončí reputací 100 u starosty a hlavními úkoly kapitoly (bez časového limitu).

## Začátek

- **Po kapitole 1:** na závěrečné obrazovce volba „Do kapitoly 2“. Hrdina si odnese vše kromě úkolových věcí z vězení (úroveň, vlastnosti, výrobu, vybavení, batoh, zlaťáky). Rozpracované zakázky z vězení skončí.
- **Z menu:** Nová hra → „Kapitola 2: Dolní Brod“ začne s připraveným hrdinou (úroveň 10, všech pět schopností, těžba 6, výroba 5, kožená výbava, 60 zlaťáků, den 24). Hodnoty odpovídají tomu, s čím robot kapitolu 1 obvykle dohraje (rozhodl Claude, zatím).
- **Příchod:** hrdina sejde po západní cestě do vesnice. Úvodní text řekne, kde bydlí (hájovna na jižním kraji), kde je radnice a jak funguje platba a hlášení.

## Zkušební doba (pravidla ve hře)

- **Platba starostovi:** 10 zl denně (nájem 5 a vybavení 5, vybavení o 1 zl míň za každých 10 u výrobců, od 50 zdarma), prvních 5 dní zdarma. Platí se samo ráno za včerejšek. Když hrdina nemá, částka jde do dluhu a každý den s dluhem stojí −1 u starosty. Dluh se splácí u starosty (při hlášení nebo volbou „Splatit dluh“).
- **Hlášení:** jednou v každém okně tří dnů, u starosty volbou „Ohlásit se“ (+2 u starosty). Okno bez hlášení stojí −2. HUD ukazuje, do kterého dne se hlásit, a dluh.
- **Ukládání:** ručně jen v hájovně, ráno automaticky.

## Postavy

| Postava | Kde | Co dělá |
|---|---|---|
| Starosta Ambrož Kalina | radnice | hlášení, dluh, úkoly radnice. Skrytý protivník kapitoly (vyslanec Hlubinné říše), hráč to nesmí poznat před finále. |
| Hostinský Matěj Strnad | hostinec | jídlo za 3 zlaťáky, zakázky (obchodníci), první zmínka o Dorganovi |
| Eliška Strnadová | obchod | Strnadova dcera, prodej a výkup |
| Kovář Bořek | kovárna | výheň a kovadlina (denní vstup 4 zl, od 40 u výrobců zdarma), zakázky (výrobci) |

Jména starosty, Elišky a kováře vymyslel Claude (zatím, lze změnit). Matěj Strnad je pracovní jméno z plánů.

## Úkoly radnice

| Úkol | Co | Odměna |
|---|---|---|
| Střecha hájovny | přinést starostovi 4 hadry a 1 vyčiněnou kůži | +10 u starosty, 4 zkušenosti |
| Rumpál na návsi (po Střeše) | 2 měděné dráty a 1 měděnou cihlu | +10 u starosty, +2 u výrobců, 10 zlaťáků, 4 zkušenosti |

Suroviny prodává Eliška. Předměty k odevzdání se berou nejdřív z batohu, pak z truhly.

## Šamanská cesta (K2-M4)

- **Valek** do vesnice nepřijde. Hrdina ho zavolá na podložce v hájovně a zjeví se jako průsvitná postava. Nabízí úkoly šamanské cesty a posílení stromu.
- **Hlas vody:** nabrat vodu ze studny na návsi vlastníma rukama a s ní meditovat. Ve vizi přijde vodní elementál a otevře větev vody (Vodní proud).
- **Hlas země:** přinést kámen, který hrdina sám opracoval (Kamenictví u kameníka Hynka), a meditovat s ním. Přijde zemní elementál a otevře větev země (Kamenná střela).
- **Šamanská zkouška** (po obou živlech): Valek vede hrdinu ve vizi k prameni pod Kelmarem, kde má uvidět svůj odraz. Místo něj z vody vystoupí **Kamenný stín**, pouto poskládané cizí rukou (země, Blesk ho bere jen napůl). Po vítězství zbyde černé lano z kořenů a z hladiny vystoupí malý **drak**, spirituální odraz hrdiny. Valek: někdo v okolí váže duchy násilím a o hrdinovi ví, o drakovi nemá nikomu říkat. Háček k temnému šamanovi a prokletým kamenům (K2-M6, K2-M7), kdo to je, zatím není rozhodnuté.
- Prohra ve vizi nebere rudu ani den, stojí 2 energie a zkouška jde znovu. Odměna: 10 zk., 2 body do stromu, drak a 6 schopností do boje.
- **Drak** se volá na podložce, chodí za hrdinou a občas něco řekne. V dole svítí (větší kruh světla) a ukáže bohaté žíly (K2-M5), do boje až v kapitole 3.
- **Strom:** 1 bod za každou úroveň od 2 (zpětně, hrdina z kapitoly 1 jich má hned několik) a body z úkolů. Větev se otevře setkáním, první stupeň stojí 2 body, druhý a třetí po 1. Vyšší stupeň nahradí schopnost nižšího (Vodní proud I až III, Kamenná střela I až III).
- **Role ve větvích:** stupeň 2 přidá obranu (voda **Vodní štít**: 3 tahy odolnost 50 % proti všem živlům, země **Kamenná kůže**: 3 tahy Obrana +3), stupeň 3 hromadný útok (voda **Příval** 2d6, země **Zemětřesení** 2d8, kdo se neubrání, ztratí další tah).
- **Kombinace Bahno:** otevře se, když jsou obě větve na stupni 2. Nepřátelé, kteří se neubrání (d20 + Obratnost), ztratí další tah. V boji jde použít, jen když je nasazená i schopnost vody a země, takže zabere tři sloty. Léčení vody je dál Léčení z kapitoly 1.

## Zakázky

- Kovář: 2 hadrové rukavice, pak prsten Síly (výrobci).
- Strnad: kožené boty, pak 2 čepice (obchodníci).
- Zakázky z vězení se ve vesnici nenabízejí.
