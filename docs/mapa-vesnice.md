# Ticho pod Kelmarem: mapa vesnice Dolní Brod (kapitola 2)

Stav: 10. 12. 2026, K2-M1 a K2-M2 (jádro vesnice). Mapy jsou text v `data/maps`, scény staví `tools/build_maps.gd`. Pravidla map platí jako v kapitole 1 (`mapa-tabora-a-dolu.md`), navíc: **do budov se vchází z jihu** (dveře na spodní straně, uvnitř se vchází i vychází dolní stěnou).

## Vesnice (40 × 25, `vesnice.txt`, scéna `vesnice.tscn`)

- **Cesta** vede napříč vesnicí v řádku 12. Na západ k Kamenné bráně (odtud hrdina přichází, buňka 2,12), na východ do **lesa u potoka** (přechod 39,12, K2-M5).
- **Severní řada:** obchod (červená střecha, x 4 až 10), radnice (břidlice, x 16 až 23), hostinec (mech, x 28 až 35). Ke dveřím vedou cestičky z hlavní cesty.
- **Palisáda** (K2-M7, 9.13): okraj vesnice jsou kůly (vlastní dlaždice, místo keřů), otvory jen pro cesty na západ, k lesu a na statek. Brána k lesu (39,12) je od 20:00 do rána zavřená (hláška, přechod nejde oběma směry). Statek je uvnitř.
- **Náves** se studnou a lampami mezi radnicí a hostincem.
- **Jižní řada:** hájovna hrdiny (došková střecha, jihozápadní kraj, x 3 až 8, rozhodnutí 9.9/2), koželužna a krejčovství (červená střecha, x 14 až 19, K2-M3) a kovárna (tmavá střecha, x 25 až 31). K jejich dveřím se jde cestičkou kolem.
- **Bylinkářka a kameník** žijí za palisádou (9.3, přestěhovaní v K2-M5): domek Liduše stojí na kraji lesa, kameník Hynek u cesty k dolu (viz Les u potoka).
- **Kostel Svitu** (K2-M6, bílá omítka a zelenomodrá střecha, x 34 až 38, y 13 až 16, dveře 36,16) na východním kraji za kovárnou, cestička k němu z cesty u kovárny. Pod ním **hřbitov** s náhrobky (zatím jen kulisa, duchové zemřelých přijdou s příběhem).
- Dva stromy ke kácení: na návsi (13,8) a na hřbitově pod kostelem (36,20, dřív 36,16, kde stojí kostel).
- Okraj tvoří keře. Z cestičky u hájovny vede na jih (10,24) **statek** (K2-M6).
- Grafika: dlaždice nádvoří z kapitoly 1 (`prison.tres`), zelenější dvůr jako udusaná hlína se stébly. Cesty jsou vlastní vyšlapaná hlína s nepravidelnými kraji (revize 20. 12. 2026, dřív dlažba v rovných pruzích), před domy trsy květin, v rozích u palisády keře.

## Les u potoka (40 × 25, `les.txt`, scéna `les.tscn`, K2-M5)

- Vstup ze západu z vesnice (0,12), cesta napříč v řádku 12, potok sever-jih (sloupce 24 až 27) s brodem na cestě. Na východě cesta vede do civilního dolu (39,12).
- Travnatá zem (vlastní dlaždice), potok s vlnkami. Hustý les ze stromů 2 × 2 (žádné useknuté stromy): čtyři podoby (listnáč, zrcadlený, tmavší, smrk), liché řady posunuté o buňku a na krajích keře, ať les nestojí v mřížce (revize 20. 12. 2026). Keře, tráva a barevné trsy květin. Cesty a potok mají nepravidelné kraje. **Domek bylinkářky** Liduše (došky, x 9 až 13, y 14 až 16, dveře 11,16, cestička k hlavní cestě), **kameník Hynek** u cesty k dolu (36,11). Dvě místa ke kácení se stromem (6,9 a 33,15) a **tábořiště** s ohništěm (30,9) u cesty za potokem.
- **Temný lovec** (K2-M7, 9.13): od soumraku (19:00) stojí v prstenci u palisády (3,10, kousek od cesty), objeví se při vstupu do lesa po soumraku s hláškou o mraku. Na 3 políčka zaútočí sám, boj který nejde vyhrát ani utéct, a probuzení v kostele (5,6). Dál od vesnice nechodí.
- **Nocleh:** po zavření brány nabídne kameník Hynek i bylinkářka Liduše slamník za 3 zl (spánek jako v posteli).
- **Nebezpečná zóna:** přepadení podle napětí (design-dokument, Venku). 
- **Tři divočáci na mapě** (14,9, 31,18 a 20,23, uzly Kanec až Kanec3): stojí jako krysy v dolech, boj začne dotykem. Poražený divočák se vrátí až další den (Village.chopped jako pokácený strom), po útěku do dalšího vstupu do lesa. Vlastní sprite assets/own/boar.png.

- **Příběhové úkoly** (26. 12. 2026): čtyři noční svíce (18,10, 20,14, 12,23 a vzdálená 28,2 mezi pahýly) a klepající skála (35,9). Vidět jsou jen, dokud úkol běží. V obchodě leží při úkolu na pultu účetní kniha (3,1).
- **Stezka na sever** (K2-M7) vede podél potoka ve sloupci 22 k přechodu 22,0 do skrytého dolu goblinů.

## Zakázaná část lesa (30 × 20, `pristroj.txt`, scéna `pristroj.tscn`, K2-M7)

- Mýtina obklopená lesem, vstup z lesa na jihu (15,19). Do lesa vede stezka na severovýchodě (sloupec 38, přechod 38,0), která je zarostlá trním, dokud hrdina nemá úkol Odhalení (přechod s volbou open=úkol).
- Uprostřed **přístroj** Hlubinné říše (vlastní dlaždice, tmavý obelisk s tyrkysovými žilkami, 15,5). Během úkolu u něj stojí **starosta** (15,5 vedle, uzel Starosta) a před ním **stráže** (15,8, dva strážci a goblin).

## Skrytý důl goblinů (30 × 20, `opal.txt`, scéna `opal.tscn`, K2-M7)

- Vstup z lesa na jihu (15,19). Jeskyně se dvěma pilíři skály, tábor goblinů u bedny a sudu na severu, pochodně. Přechod z lesa stojí hodinu jako jiný kraj, nebezpečná zóna jako les.
- **Temný opál** na čtyřech místech (6,4, 22,3, 25,9 a 4,12): sebere se jako houba, doroste další den, každé sebrání stojí přízeň −2.
- **Tři goblini** (14,6, 20,11, 9,9) stojí jako divočáci, poražený se vrátí další den. **Rozkaz** s podpisem Mor-Gazh (16,3) leží u tábora během úkolu Prokleté kameny, jednou. Tam i **Mor-Gazh** s goblinem (17,2), nepovinný.

## Civilní důl (40 × 25, `dul.txt`, scéna `dul.tscn`, K2-M5)

- Vstup z lesa na jihu (23,23), koleje jednou tratí od vstupu k vozíku s odbočkou na západ, 6 žil. Přechody v dolech mají schody. Na severozápadě zavalená stará štola, u ní **zával** (5,9, uzel Zaval se sutí z kapitoly 1): mimo finále jen hláška, ve finále cesta ven (pribeh-kapitola-2, Útěk).
- Tři oblasti jako doly kapitoly 1: **oblast 1** (`dul`, 40 × 25, odolnost 12 až 20, výnos 8), **oblast 2** (`dul_2`, 30 × 20, 6 žil, od úrovně těžby 4, odolnost 18 až 30, výnos 12, přechod na severu 31,2), **oblast 3** (`dul_3`, 30 × 20, 6 žil, od úrovně 7, odolnost 25 až 40, výnos 16; bohatá žíla o třetinu víc). Žíly jsou větší a bohatší než v kapitole 1, hrdina už těží na vysoké úrovni (2 až 4 údery na žílu při těžbě 7, uživatel 10. 12. 2026). Přechody mezi oblastmi nestojí hodinu ani energii (jeden kraj). Přepadení krys podle napětí (slabší než les), kroky v dole energii neberou. V dole je tma, svítí pochodeň (a drak). U vstupu stojí **správce Kubát** (21,22): řekne, jak důl funguje, a zmíní zavalenou štolu z doby, kdy byl štajgrem Dorgan.

## Statek (30 × 20, `statek.txt`, scéna `vesnice_statek.tscn`, K2-M6)

- Vstup ze severu z vesnice (10,0), cestička na jih přes pole a cesta v řádku 7. Scéna se jmenuje `vesnice_statek`, aby patřila k vesnici: přechod nestojí hodinu ani energii, chůze ubírá čas a večer se stmívá (jako oblasti dolu patří k dolu).
- **Stavení** hospodáře (došky, x 3 až 8), před ním **Bohuslav Klas** (7,7). **Sýpka** (červená střecha, x 16 až 21, dveře 18,6). Pod cestou dvě pole s brázdami (vlastní dlaždice), seno, sudy a pytle.
- Přepadení tu nejsou.

## Interiéry

| Mapa | Velikost | Co je uvnitř |
|---|---|---|
| Hájovna | 10 × 8 | postel (spánek, ukládání hry), truhla (40 míst), meditační podložka, krb (jednoduché Vaření zdarma), pracovní stůl (opravy, zakázky) |
| Radnice | 12 × 9 | starosta Ambrož Kalina u stolu: hlášení, splacení dluhu, úkoly radnice |
| Hostinec | 14 × 9 | hostinský Matěj Strnad, jídlo u pultu za 3 zlaťáky (jednou denně, jako snídaně ve vězení), pec (Vaření), zakázky |
| Obchod | 10 × 8 | Eliška Strnadová prodává a vykupuje |
| Kovárna | 12 × 9 | kovář Bořek, výheň, kovadlina a pracovní stůl, zakázky, lekce Truhlařství (10 zl) a truhlářská sada (30 zl) |
| Domek bylinkářky | 10 × 8 | Liduše Mátová (obchod s bylinami, lekce Alchymie), kotlík |
| Sýpka (statek) | 10 × 8 | pytle a sudy, tři krysy ze sýpky, dokud běží úkol Krysy v sýpce |
| Kostel Svitu | 12 × 9 | kněžka Vlasta Svítková u oltáře: modlitba s požehnáním do rána, dar do pokladničky (5 zl), léčení od přízně 20; lavice, svíce |
| Koželužna a krejčovství | 12 × 9 | káď a rám (Činění), šicí stůl (Šití). Zatím bez postavy. |

## Kdo kde stojí

Všechny postavy vesnice stojí celý den na svém místě (rozvrh jako ve vězení zatím není).
