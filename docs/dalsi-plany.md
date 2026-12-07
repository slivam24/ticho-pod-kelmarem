# Ticho pod Kelmarem: další plány

Stav: v0.5 (7. 12. 2026). Jen to, co ještě není ve hře ani v jiných dokumentech. Hotové věci a rozhodnutí jsou v deníku (7. 12. 2026) a v ostatních podkladech. Označení: [NÁPAD] čeká na rozhodnutí uživatele, čísla jsou první odhad pro ladění.

## 1. Vlastnosti a dovednosti: co zbývá [NÁPAD]

### Hlavní zásada (platí)

Energie určuje jen tempo, ne obtížnost (uživatel 6. 12. 2026). Každá vlastnost dává jiný druh užitku: Síla výkon, Obratnost přesnost a vyhýbání, Odolnost výdrž, Moudrost duchové, Inteligence informace a kvalita, Charisma lidé. Specializace nemusí být důležitá, ale hráč ji má pocítit (uživatel 7. 12. 2026).

### Zbývající návrhy po vlastnostech

**Síla**
- Údery do ložiska ubírají odolnost silněji: Síla přidává k úderu do rudy, žíla padne za méně úderů.
- Nosnost: batoh 24 míst + 1 místo za 2 body Síly.

**Inteligence**
- Lekce u Lubora levnější nebo dávají víc bodů Výroby.
- Těžba: bohaté žíly (oranžová a bílá) vidět už zdálky od Inteligence +1 nebo +2, jinak až po prvním úderu.
- Dialogy: odhalené detaily (čtení pečeti, falešná zpráva).

**Charisma**
- Ceny nákupu i výkupu rudy ±3 % za bod (vedle reputace ±5 % za 10 bodů, strop jako dnes). Dnes Charisma mění jen výkup vyrobených kusů.

**Moudrost**
- Meditace dává +1 energii navíc za každé +2 Moudrosti.
- Rozhovory s duchy (Valek, Šeptající žíla, Tichý kámen): volby, které slyší jen vysoká Moudrost.

### Dovednosti: těžba a výroba jako stromy voleb

Plán pro kapitolu 2 (termín a uzavření volby viz deník 7. 12. 2026). Na úrovni 3, 5, 7 a 9 hráč vybere jednu ze dvou schopností.

Těžba:
- Úr. 3: **Čich na rudu** (bohaté žíly viditelné) nebo **Šetrný úder** (zásah v zelené zóně vrátí 1 energii, nejvýš 1 za žílu).
- Úr. 5: **Tiché kopání** (menší šance krysy po žíle) nebo **Silná ruka** (první úder do žíly stojí 0 energie).
- Úr. 7: **Pevná žíla** (aspoň 1 kus navíc při dokonalé sérii) nebo **Rychlá směna** (norma o 1 rudu menší).
- Úr. 9: **Mistr žíly**.

Výroba:
- Úr. 3: **Šetrné zpracování** (šance vrácení suroviny) nebo **Pevná ruka** (širší okna miniher).
- Úr. 5: **Kvalita před množstvím** (vyšší kvalita, vyšší cena) nebo **Rychlá práce** (první krok dne zdarma).
- Úr. 7: oprava vlastním dílem (−5 % místo −10 %) pro všechny, nebo prsten navíc.

Pozor: v kapitole 1 hráč dosáhne těžby 7 až kolem dne 20, takže použije 2 až 3 volby. Šetrné zpracování a Pevná ruka se dnes překrývají s bonusem Bez odpadu a s vlastnostmi v minihrách, před zapracováním je potřeba je odlišit.

## 2. Alternativy úkolů: co zbývá [NÁPAD]

Pravidla kontrol a hotové alternativy jsou v design-dokumentu a pribeh-kapitola-1.

| # | Alternativa | Úspěch | Neúspěch |
|---|---|---|---|
| 7 Hlášení o škůdcích | **Pištík:** koupit ocasy za 8 zl kus, 20 % riziko (stráže −5) | bez boje, za zlaťáky | |
| Š5 Zkouška bouře | **Moudrost 13:** Valek obřad zkrátí | o 2 Blesky méně (nejvýš 8 místo 10) | |

- Úkol 8 je hotový (7. 12. 2026), viz pribeh-kapitola-1.
- Poznámka „Existuje jiná cesta“ v záložce Úkoly po prvním pokusu zatím není.

## 3. Houby: co zbývá [NÁPAD]

- **Houbový steak:** krysí steak + 1 hřib, Těžký žaludek nenastane.
- **Pištík vykupuje houby** (svítivka 3 zl, hřib 2 zl). Dnes vykupuje jen Grim.
- **Červenka** (jedovatá houba) a otrava jako stav: kapitola 2.

## 4. Výroba po pracovištích a volný vstup do dílny [NÁPAD]

Zadal uživatel 7. 12. 2026: kromě dne 1 má hrdina smět do dílny kdykoli a výroba se má rozdělit na pracoviště (výheň, pec, pracovní stůl, kovadlina a další). Obsah a čísla Claude, lze změnit. Rozpracované věci v kódu se nemění, tento návrh na ně navazuje.

### 4.1 Volný vstup

- **Od dne 2 je dílna otevřená celý den**, i ráno před odevzdáním normy. Lubor je v ní celý den (dosud jen večer). Zmizí zámek s hláškou „Večer“.
- **Den 1** zůstává jako dnes: dílnu otevře jen úvodní prohlídka s Jirkou. Mimo prohlídku je zavřená, hráč na den 1 nemá co vyrábět (nemá suroviny ani energii navíc). Potvrdil uživatel 7. 12. 2026.
- **Důsledek:** výroba už není „večerní činnost po normě“. Hráč si sám volí, kam energii dá: ráno do výroby a pak do dolů, nebo naopak. Energie zůstává hlavní měnou, takže ranní výroba ubírá těžbě a norma hlídá, aby hráč na důl nezapomněl. Zakázky s limitem ve dnech se stihnou snáz, protože hráč nemusí čekat na večer.
- Pokyn pro Claude Code: rozvrh postav (D4) a tabulka poloh v mapa-tabora-a-dolu se mění jen u dílny a Lubora, ostatní postavy beze změny.

### 4.2 Pracoviště

Pět pracovišť podle řetězce suroviny → výrobek. Většinu zařízení dílna už má nakreslenou (mapa-tabora-a-dolu, Dílna), nově přibývá pec. Minihry se nemění, jen se přiřadí ke zařízení.

| Pracoviště | Co se tu dělá | Minihra a vlastnost | Vstup → výstup |
|---|---|---|---|
| **Káď a rám na kůži** | vydělávání | Buben, Moudrost | syrový kožich → vyčiněná kůže |
| **Šicí stůl** | šití oděvů a zbroje | Steh, Obratnost | hadry a kůže → čapka, boty, rukavice, přilba, vesty |
| **Výheň** | tavení | Žár, Odolnost | 3 rudy → měděná cihla |
| **Kovadlina** | tažení drátu, navíjení prstenů | Napětí (Síla), Kroužek (Inteligence) | cihla → 2 dráty, 4 dráty → prsten |
| **Pec** (nová) | vaření | Žár s užším pásmem, Odolnost | maso → steak, hřiby a svítivky → polévka, odvar, nálev |
| **Pracovní stůl** | opravy vlastní rukou, tabule zakázek | kolo minihry materiálu | opravený kus (−10 %, po V3 −5 %), odevzdání zakázky |

- **Pec** stojí vedle výhně (10 až 11, 1), obě mají společný komín. Vaření se tím přesouvá z menu dílny k peci, účinky receptů i dávky zůstávají. Ohniště v ubikaci zůstává jen jako výzdoba.
- **Pracovní stůl** (vlastní stůl hrdiny, potvrdil uživatel 7. 12. 2026) drží všechny opravy vlastní rukou bez ohledu na materiál, jak je to dnes, a nově tabuli zakázek (přehled a odevzdání kusu), ať si hráč nemusí pro zakázky chodit k zadavateli, když ji vyrobil v dílně. Odevzdání zakázky u zadavatele zůstává.
- **Oprava za zlaťáky** zůstává u Lubora, stejně jako lekce.

### 4.3 Jak to hráč používá

- U zařízení se otevře **jen jeho nabídka**: recepty tohoto pracoviště, dávka šipkami ←/→, náhled surovin a bonusů a scénka minihry. Dnešní jedno velké menu Výroba a Opravy odpadá, hráč vidí, co se kde dělá.
- **Šipka k dalšímu kroku:** po dokončení kroku ukáže stejná žlutá šipka jako u sledovaného úkolu pracoviště, kde řetězec pokračuje (vydělaná kůže → šicí stůl, cihla → kovadlina). Vypíná se v nastavení.
- Lubor dál nabízí lekce, opravy za zlaťáky a zakázky. Hráč do dílny chodí i kvůli zakázkám a lekcím, ne jen vyrábět.
- Žádný nový krok ani surovina nevzniká, energie, dávky, bonusy a kvalita se počítají jako dnes.

### 4.4 Vylepšení pracovišť

V kapitole 1 se pracoviště nevylepšují (rozhodl uživatel 7. 12. 2026). Nápad na pozdější kapitoly: vylepšení u Lubora za zlaťáky (měch, napínák, průvlak), ale okna miniher už rostou z vlastností, úrovně Výroby a dávek, takže čtvrtý zdroj by byl nepřehledný.

### 4.5 Co se změní v podkladech po schválení

- inventar-a-vyroba: sekce Dílna, Kdy a kde se vyrábí a Vaření (pec místo menu), Opravy.
- mapa-tabora-a-dolu: Dílna (plánek s pecí, dveře otevřené, Lubor celý den), tabulka poloh.
- pribeh-kapitola-1: Úvod a Mistr Lubor Šik (ranní vstup, Lubor celý den).
- design-dokument a deník: rozhodnutí o volném vstupu.

## 5. Otevřené otázky

Žádné k bodům 1 až 3.
