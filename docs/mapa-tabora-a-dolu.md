# Ticho pod Kelmarem: mapa věznice a dolů

Stav: zkráceno 7. 12. 2026. **Zdroj pravdy jsou textové mapy v `data/maps/*.txt`** (plánek v ASCII, legenda, polohy postav, přechody a výzdoba), ze kterých `tools/build_maps.gd` staví scény. Proč: mapa se mění bez editoru a ASCII v dokumentu by se s ní rozcházelo. Tady je přehled, pravidla a proč. Souřadnice jsou v dlaždicích (x doprava, y dolů, od 0 vlevo nahoře).

## Pravidla všech map

- **Dlaždice 16 × 16, obrazovka 20 × 11 dlaždic.** Malé interiéry se vystředí, velké mapy sleduje kamera, která se na okraji zastaví. Přechod mezi mapami krátce ztmaví obraz, hrdina se objeví o dlaždici před dveřmi nebo východem (aby první krok nevracel zpět).
- **Pohyb** asi 5 dlaždic za sekundu. Čas v dolech určují údery a boje, ne chůze.
- **Chodby** nejméně 2 dlaždice široké, aby šlo obejít nepřítele.
- **Vrstvy:** podlaha, zdi (kolize), výzdoba (`Deco`: velké kusy překážejí, drobné ne, nic nezavře cestu), věci k použití se žlutou září, postavy.
- **Grafika:** nádvoří a doly z balíčku Ninja Adventure (tileset `mine`, `prison`), interiéry vlastní sada `interior` (prkna, dlažba, hlína, omítka s obkladem, kámen, srub, nábytek). Skládá je `tools/build_tiles.gd`.
- **Ať mapa nevypadá vygenerovaně** (revize 20. 12. 2026): kde se potkají dvě podlahy, kreslí MapData okrajovou dlaždici `podlaha~soused.<maska>` (vlní se a navazuje přes hranice dlaždic, vnitřní rohy `.c<roh>`). Venku se okraje prolínají (cesta do trávy, potok s písčitým břehem, pole), v dolech skála nepravidelně zasahuje do štoly a pod čelem je stín, v interiérech, na nádvoří a v dungeonu jen stín podél zdí. Podlaha a temeno skály v dolech jsou vlastní (zrnitá hlína, kameny různé velikosti) místo vzorku, který se opakoval v mřížce, s víc variantami. Předměty z více dílů mají jednu variantu na celý předmět (stromy: listnáč, zrcadlený, tmavší, smrk); s dílem `.fill` (stromy) jsou liché řady posunuté o buňku a kam se celý strom nevejde, přijde keř.
- **Osvětlení:** nádvoří ráno bez tónu, večer modrý nádech (hráč vidí, že je večer). Budovy a oblast 1 světlé, oblast 2 tmavší, oblast 3 a dungeon tmavé s kruhem světla kolem hrdiny (72 px, Svítivka ho zvětší).
- **Hudba:** nádvoří a budovy Melancholia, doly The Cave, dungeon Dungeon.
- **Scény:** nádvoří je `prison.tscn`, oblasti `mine.tscn`, `mine2.tscn`, `mine3.tscn`. Proč staré názvy: platí uložené hry a testy.

## Přehled

| Mapa | Rozměr | Co v ní je |
|---|---|---|
| nadvori | 40 × 25 | budovy kolem dokola, studna, brána do dolů na severu, hlavní brána s vrátnicí na západě, mříž tunelu na východě |
| kancelar | 12 × 9 | Valek, psací stůl, lavice, kde se hrdina probudí |
| ubikace | 22 × 12 | hrdinova modrá postel (spánek, ruční ukládání), podložka na meditaci, Hanuš |
| jidelna | 18 × 10 | výdejní pult (snídaně), dva dlouhé stoly, Jirka ráno |
| dilna | 16 × 10 | Lubor a šest pracovišť |
| kout_goblina | 10 × 8 | Pištík, černý trh |
| doly_1 Horní štoly | 48 × 28 | 6 ložisek, 3 skupiny, Šeptající žíla, Hřmotný kámen |
| doly_2 Střední štoly | 56 × 32 | 6 ložisek, 5 skupin, Tichý kámen, bylinka |
| doly_3 Hluboké chodby | 60 × 34 | 6 ložisek, 6 skupin, skrýš za sesuvem |
| dungeon | 72 × 28 | tři místnosti, dva průchody se strážci, hnízdo, za ním zával |

Sklad nemá interiér, Grim obsluhuje venku před okénkem.

## Nádvoří

- Kancelář vlevo nahoře, sklad vpravo nahoře, ubikace, jídelna a dílna dole, skrytý kout goblina vpravo dole za uličkou, brána do dolů nahoře uprostřed se dvěma strážemi, mříž tunelu na východní zdi. Hlavní brána na západní zdi (2 dlaždice, zavřená po celou kapitolu) se strážcem, lucernou a vozem, pod ní vrátnice (budova 4 × 3 bez vstupu). Proč na západě: volný úsek zdi daleko od dílny i mříže (Claude).
- Budovy mají průčelí na straně dveří, barvy střech je rozlišují (kancelář břidlice, sklad červená, ubikace došky, jídelna mech, dílna tmavá).
- Průchod do kouta je zatarasený bednami a Pištík stojí v uličce, dokud nepředá balík (úkol 4). Pak se kout otevře.
- Mříž tunelu se otevře, když běží úkol 5, a stojí u ní stráž.

## Interiéry

- **Kancelář:** Valek u psacího stolu celý den, lavice, police, kamna, koberec. Dveře jsou v úvodu zamčené, dokud hrdina nepoloží tři otázky. Tady probíhá šamanský výklad (kromě obřadů u Hřmotného kamene).
- **Ubikace:** lůžka vězňů, hrdinova postel (modrá) vlevo nahoře, podložka na meditaci (od Š1), ohniště jen jako výzdoba, Hanuš stojí u svého lůžka.
- **Jídelna:** výdejní pult s jídlem (snídaně ráno, bez postavy), stoly a lavice, Jirka ráno u pultu. Večer je okénko zavřené.
- **Dílna:** kamenná dlažba. Pracovní stůl hrdiny a tabule zakázek, rám a káď na kůži, šicí stůl, výheň, pec, kovadlina, uprostřed Luborův velký stůl, Lubor za ním. Pracoviště viz inventar-a-vyroba.
- **Kout goblina:** hlína se slámou, srub, Pištíkovo lože, hromádky lupu, svíčky.

## Kdo kde stojí

Části dne: **ráno** do odevzdání normy (včetně dolů), **večer** po něm. Nepřítomná postava je skrytá a neblokuje.

| Postava | Ráno | Večer |
|---|---|---|
| Valek | kancelář | kancelář, při Š2 a Š5 u Hřmotného kamene |
| Grim | před okénkem skladu | tamtéž |
| Jirka | jídelna | nádvoří u studny |
| Dorgan | lavička na nádvoří | tamtéž |
| Hruboš | východ nádvoří | tamtéž |
| Lubor | dílna od dne 2 (den 1 jen při prohlídce) | dílna |
| Hanuš | ubikace | ubikace |
| Pištík | ulička, po úkolu 4 kout | tamtéž |
| Stráže | brána do dolů, hlavní brána, při úkolu 5 i mříž | tamtéž |

Při úvodní prohlídce dne 1 jsou vidět i večerní postavy.

## Doly

- **Oblasti jdou za sebou:** nádvoří → oblast 1 → (těžba 4) oblast 2 → (těžba 7) oblast 3. Stráž u štoly bez potřebné těžby hrdinu vrátí a doporučí úroveň postavy. Přechody do hlubších oblastí mají schody.
- **Ložiska:** 6 v oblasti, pevná místa u stěn, rozprostřená po celé mapě. Asi třetina je při každém vstupu bohatá (+1 ruda, jiný obrázek).
- **Skupiny krys:** 3, 5 a 6. Při každém vstupu stojí na náhodném místě: dosažitelném, s volným okolím (dá se obejít), ne u ložiska, aspoň 7 dlaždic od hrdiny a přechodů a 5 od sebe. Proč (uživatel): na pevných místech je hráč skoro vždy obešel.
- **Obnova:** ložiska i skupiny při každém vstupu.
- **Houby** na volné podlaze, každý den jinde. Na zemi jinak jen pár kamenů a hlušiny, na stěnách pochodně, trámy, koleje. Přechod do další oblasti označují schody.
- **Oblast 1:** hlavní sál uprostřed, severní jeskyně přes chodbu s podpěrami (úkol 6), Dorganův krumpáč v nice (úkol 1), západní jeskyně se slepou chodbou k Šeptající žíle (Š1, od dne 3), východní jeskyně s Hřmotným kamenem (Š2, Š5) a štolou do oblasti 2, zapadlý kout s balíkem (úkol 4).
- **Oblast 2:** vstup v jihovýchodním rohu, jihozápadní jeskyně a vlhká jeskyně s bylinkou (úkol 3), severozápadní nika s Tichým kamenem (Š4, ložisko bez rudy, jednou), severní jeskyně se štolou do oblasti 3.
- **Oblast 3:** vstup vlevo nahoře, velký sál, ze západu chodba k sesuvu a skrýši (úkol 8; sesuv zmizí, jakmile úkol běží), východní sál a dlouhá galerie.

## Dungeon

Jedna trasa zleva doprava bez odboček, aby hráč nezabloudil. Vstupní chodba, místnost 1 (velká krysa), místnost 2 (dvojice velkých krys, jeden boj), průchod se dvěma strážci, místnost 3 (velká krysa), průchod se dvěma strážci, hnízdo (Krysí matka a 2 velké krysy, jeden boj), průvan za ním. Na mapě stojí jen vedoucí skupiny. Krysy a strážci se obnovují, Matka po porážce ne. Průvan jen promluví, hrdina odchází branou. Kosti a lebka jen u hnízda.

## Přechody

Dveře budov vedou na nádvoří a zpět. Dílna je den 1 zavřená (kromě prohlídky), kout po úkolu 4, brána do dolů vždy, štoly podle těžby 4 a 7, mříž do dungeonu při běžícím úkolu 5. Zamčené místo ozve zvukem a hláškou. Přesné souřadnice jsou v `data/maps` (řádky `warp`).

## Otevřené otázky

1. Sklad bez interiéru: kdyby byl potřeba (Grim uvnitř, regály), je to nová scéna.
2. Obřady Š2 a Š5 jsou večer v dolech, oblast se při tom obnoví. Výjimka z rytmu dne, zatím v pořádku.
