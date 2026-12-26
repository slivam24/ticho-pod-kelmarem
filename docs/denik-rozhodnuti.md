# Ticho pod Kelmarem: deník rozhodnutí

Nejnovější nahoře. Co jsme se rozhodli, kdo a proč. Zkráceno 7. 12. 2026: podrobnosti, které popisují hru, jsou v ostatních dokumentech; tady zůstávají rozhodnutí, důvody a co čím bylo nahrazeno. „Uživatel“ = rozhodl uživatel, „Claude“ = rozhodl Claude na pokyn uživatele a lze to změnit.

## 2026-12-07

**Testovací vydání 27. 12. 2026**
- Uživatel schválil build s těžším útěkem: pre-release test-2026-12-27 (Windows, macOS, Android version/code 9) a web.

**Těžší útěk z Dolního Brodu (27. 12. 2026)**
- Uživatel schválil ztížení závěrečného útěku. Důvod: po příběhových úkolech měl robot skupiny na 20 až 46, práh 20 už skoro nikoho neodmítl (zachránění 6 až 7 ze 7) a prohraný boj ve štole nic nestál.
- Čísla rozhodl Claude: práh 25 pro toho, komu hrdina splnil všechny jeho úkoly, 45 pro ostatní. Návrat na 30 ne, protože práce u Klase dává jen +1 denně.
- Každý nevyhraný boj ve štole (prohra, vyčerpání i útěk) znamená, že se jeden vesničan vrátí domů. Boj zůstal stejně silný: robot ho vyhrává s 1 až 5 energie. Zkusit ho jde znovu i bez vesničanů, příběh se nezasekne.
- Aby to bylo férové: před přemlouváním se hra zeptá (dřív ho spustil první rozhovor), podmínky píše úkol i nápověda a kněžka na ně upozorní už při Talismanech, kdy jdou úkoly vesničanů ještě splnit. Závěr jmenuje i ty, kdo zůstali.
- Opraveno: úkol uváděl starý práh 30.
- Robot, seedy 0 až 3: 5 zachráněných ze 7 ve všech, kapitolu dohrál vždy.

**Testovací vydání 26. 12. 2026 e**
- Uživatel schválil build se stromem voleb Těžby a vysvětlením mechanik: pre-release test-2026-12-26e (Windows, macOS, Android version/code 8) a web.

**Vysvětlení mechanik ve hře (26. 12. 2026)**
- Uživatel: některé mechaniky nejsou dost vysvětlené, hlavně výroba, a hráč si nemusí všimnout, že už má Bouři. Schválil čtyři body: výměnu schopností, výrobu přes Lubora, rady postav a opravu neplatných textů.
- Příčina u Bouře: čtyři místa zaplní Úder, Léčení, Meditace a Blesk, pátá schopnost se nezařadila a hra to neřekla. Teď se při dalším kroku zeptá, kterou vyměnit. První volba nic nemění, ať výběr nezkazí rychlé odklepnutí. O schopnosti, kterou hráč odložil sám, se znovu neptá. Starší uložená hra se zeptá jen na Bouři.
- Claude: místo tajné nápovědy jednorázové rady, protože nápovědu už máme a hráč ji nehledá. Rada zazní, jen když je mluvčí na mapě, ne v prohlídce prvního dne.
- Opravené texty: Grim sliboval 2 zl za rudu (základ je 1), dřevo prý platilo vstup do dílny, oprava u Lubora prý byla úplná (maximum klesne o 10 %), Schopnosti psaly 4 místa i po zkoušce (je jich 6).

**Strom voleb Těžby (26. 12. 2026, uživatel: „vymysli to“)**
- Vymyslel Claude, zatím: 3 Šetrný úder / Čich na rudu, 5 Silná ruka / Tiché kopání, 7 Pevná žíla / Oko pro kameny, 9 Mistr žíly / Důvěra správce. Přesná pravidla v design-dokumentu (Těžba). Jen v kapitole 2 jako u Výroby, volí se u ložiska.
- Změny proti plánu: Rychlá směna (menší norma) odpadla, v kapitole 2 norma není. Čich na rudu dává i víc bohatých ložisek, samotné vidění umí Inteligence +1 a drak. Silná ruka ubere víc místo úderu zdarma, jinak by se kryla s Šetrným úderem.
- Šetrný úder vrátí nejvýš 3 energie za den a Mistr žíly dá třetinu, ne polovinu. Proč: ve výpočtu dávaly první verze dohromady 3 až 4krát víc rudy za energii.
- Robot (seedy 0 až 3, vybírá vždy první možnost): všechny průchody dohrané za 27 až 33 dní, na konci 31 až 275 zlatých (před tím 28 až 42 dní a 50 až 153). Seed 0 zbohatl nejvíc, sledovat při hraní.
- Oprava: volba schopnosti v dílně byla bez zvuku (soubor se jmenuje level_up).

**Testovací vydání 26. 12. 2026 d**
- Uživatel schválil build s pohodlnějším dotykovým ovládáním: pre-release test-2026-12-26d (Windows, macOS, Android version/code 7) a web.

**Pohodlnější dotykové ovládání (26. 12. 2026)**
- Uživatel: páčka a tlačítka jsou malé a potvrzovat by chtěl klepnutím kamkoli.
- Páčka má poloměr 28 bodů (dřív 22, v pruzích 13 až 18), OK a Batoh/Zpět 19 (dřív 13), pauza a záložky 13 (dřív 9). Na telefonu se tlačítka drží v pruhu, jen páčka na mapě přesahuje do hry. Na tabletu 4:3 je hra nahoře, pruh pod ní je tak dvakrát vyšší.
- Klepnutí kamkoli je OK. Rozhodl Claude, lze změnit: v nabídce prázdné místo nic nepotvrdí, klepne se na položku. Proč: rychlé odklepávání rozhovoru by jinak vybralo první volbu nebo koupilo zboží. Tlačítko OK zůstává.
- V boji na displeji bez pruhů (16:9, 16:10) jdou OK a Zpět nahoru, dole by zakryly nabídku příkazů.

**Testovací vydání 26. 12. 2026 c**
- Uživatel schválil build s opravou dotykového ovládání a tlačítka Pokračovat: pre-release test-2026-12-26c (Windows, macOS, Android version/code 6) a web. Uživatel na svém Androidu potvrdil, že se ovládání ukazuje a funguje.

**Pokračovat načetlo jinou hru (26. 12. 2026)**
- Uživatel: po novém spuštění dal Pokračovat a byl ve 24. dnu. Příčina v kódu: nová hra od kapitoly 1 se poprvé uložila až po prvním spánku, Pokračovat proto vzalo starší hru. Den 24 je příchod do kapitoly 2, ten se ukládá hned.
- Rozhodl Claude: hra se uloží i po úvodním rozhovoru s Valkem a tlačítko Pokračovat ukáže den a místo. Ukládání kdykoli zůstává [OTEVŘENÉ].

**Dotykové ovládání se na Androidu neukázalo (26. 12. 2026)**
- Uživatel: ve staženém APK chybí ovládání. Pravděpodobná příčina (oprava na zařízení uživatele pomohla): ovládání se schovávalo při každém připojeném gamepadu a Android tak hlásí i vestavěná zařízení, třeba čtečku otisků.
- Rozhodl Claude: ovládání schová až použitý gamepad (tlačítko nebo páčka přes polovinu) nebo klávesa, každý dotyk ho vrátí.

**Testovací vydání 26. 12. 2026 b**
- Uživatel schválil build s vyptáváním, příběhy vesničanů, rozložením úkolů a opravou zaseknutého boje: pre-release test-2026-12-26b (Windows, macOS, Android version/code 5) a web. Exe ověřené spuštěním, APK podpisem (stejný klíč) a výpisem balíčku, web načtením hlavní nabídky.

**Vyptávání a čtyři příběhy vesničanů (26. 12. 2026)**
- Uživatel schválil typ úkolu Zjisti informaci, příběhy Kdo bere lampy, Čísla, která nesedí, Kvete po setmění a Klepání ve skále a vizi před Odhalením bez draka. Všechno je ve hře, popis v pribeh-kapitola-2.
- Rozhodl Claude (lze změnit): všechny zkoušky mají obtížnost 13; volba „Nechat to být“ je první, ať omylem stisknutý Enter nic nestojí; Strnad o mlčení prosí hned, takže zatajení jde zvolit i bez úspěšné zkoušky; větev země uklidní ducha bez hodu; úkoly se nabízejí jen před Odhalením.
- U Elišky jde vybrat i špatný závěr (kostky): 3 zkušenosti, reputace beze změny. Stejně tak obvinění zapomnětlivého Kubáta.
- Robot (seedy 0 až 3): všechny průběhy dohrály, kapitola trvá 27 až 40 dní, zachránění 7 ve všech čtyřech. Tabulka v rozpis-dnu.
- Opravy nalezené cestou: čtvrtá volba dialogu při druhém otevření spadla přes text (i u starosty); vzkaz „Předák s tebou chce mluvit“ z kapitoly 1 svítil i ve vesnici tomu, kdo nedodělal předákovy vedlejší úkoly.

**Rozložení úkolů a kdo hrdinu shání (26. 12. 2026)**
- Uživatel: v kapitole 2 nejvýš 3 nové úkoly za den a hráč se má dozvědět, kdo pro něj má úkol, aby nemusel obcházet všechny.
- Dny podle Clauda (lze změnit): úkoly vesnice mají nejdřívější den od příchodu (`vday`), rozpis je v pribeh-kapitola-2. Strop 3 denně platí i pro ostatní úkoly kapitoly.
- Zadavatelé se hlásí v HUD a v seznamu (J), v ranní zprávě a v záložce Úkoly (Shánějí tě), kde Enter zapne šipku k nim. Kapitola 1 zůstává u vzkazu od předáka.
- Robot chodí za tím, kdo ho shání, i ve dnech dolu a bez peněz už nechodí marně pro kámen (uvízlý průběh z měření).
- Rozhodl Claude (lze změnit): Dorganův případ jde na radnici hned po Lavicích, Divočáci a Lucerny až po něm. Proč: po rozložení začínal případ až kolem 13. až 22. dne a střed kapitoly byl prázdný.
- Robot (seedy 0 až 3): všechny průběhy dohrály, kapitola trvá 30 až 36 dní, zachránění 4, 5, 7 a 2 (před rozložením 7 ve třech dohraných průbězích). Tabulka v rozpis-dnu.
- Oprava boje: tam, odkud nejde utéct (stráže starosty, zkouška, Temný lovec), nabere vyčerpaný nepřítel dech (+2 energie místo čekání). Dřív se boj mohl zaseknout, když nepřátelům došla energie a hrdinovi zbyla 1 (Úder stojí 2).
- Uživatel chce nový typ úkolu Zjisti informaci s vlivem Charismatu, Inteligence a Moudrosti: viz záznam výš.

**Testovací vydání 26. 12. 2026**
- Uživatel schválil build s opravami po auditu a odvodem při kolapsu: pre-release test-2026-12-26 (Windows, macOS, Android version/code 4) a web. Exe ověřené spuštěním, APK podpisem (stejný klíč jako dřív) a výpisem balíčku.

**Oprava po auditu (26. 12. 2026)**
- Uživatel: opravit nálezy auditu. Systémové Zpět na Androidu funguje jako Esc (dřív ukončilo hru a rozehraný den propadl). Třesení boje se vrací na posunuté místo (displej s pruhy). Schované dotykové ovládání pustí držený směr. HUD překresluje čas po minutách (dřív po hodinách). Přes otevřené okno nejde otevřít menu hrdiny. Nepovedený zápis (plný disk) nepřepíše uloženou hru a automatické uložení chybu ohlásí.
- Rozhodl Claude: dotykové ovládání se schová i po stisku klávesy a dotyk ho vrátí (notebook s dotykovým displejem). export_presets.cfg je nově v repu jako záloha, hesla ani cesta ke klíči v něm nejsou a nesmí tam přijít.
- Smazáno: nepoužívaný seznam vytěžených žil v Day (starší uložené hry jdou načíst), Orders.pending, main.vein_key.
- Uživatel: odvod rudy se vybere i při kolapsu v civilním dole (dřív propadl, protože platí jen v den těžby). Po prohře krysa nejdřív ukradne polovinu rudy, odvod se bere ze zbytku. Robot (oblast3, seedy 0 až 3): konec kapitoly 49. až 58. den, zachránění 4 až 7, stejně jako před změnou; kolapsy 0 až 1.

**Testovací vydání 21. 12. 2026 b**
- Uživatel schválil zveřejnění s ikonou: pre-release test-2026-12-21b (Windows, macOS, Android version/code 3) a web. Exe ověřené spuštěním, APK podpisem a výpisem balíčku.

**Ikona hry (21. 12. 2026)**
- Uživatel schválil vlastní ikonu. Rozhodl Claude: pixel art 32 × 32 (noční hora Kelmar se sněhem, hvězdy a měsíc, vstup do dolu se světlem lucerny), kreslí tools/own_art.gd, zvětšená 8× na res://icon.png (ostré pixely). Exe ji dostane přes application/modify_resources v presetu Windows, Android má adaptivní popředí (ikona 320 px uprostřed 432, launcher ořízne okraje) a pozadí v barvě noci. Presety jsou mimo repo (export_presets.cfg je v .gitignore), proto nastavení zapsané tady.

**Testovací vydání 21. 12. 2026**
- Uživatel schválil build: pre-release test-2026-12-21 (Windows, macOS, Android version/code 2) a web. Exe ověřené spuštěním, APK podpisem a výpisem balíčku.

**Temný lovec jako mrak, pomalejší čas, lišta dne (21. 12. 2026)**
- Uživatel: lovec vypadal strašně, místo něj letící mrak, který zaútočí, když k němu hrdina dojde, a informace, že ho nevidí kvůli velkému rozdílu úrovní. Rozhodl Claude: černý mrak s bledýma očima se vznáší a pulzuje, zaútočí sám na 3 políčka (CombatData pounce), v boji bez pruhu života a s hlášením „je o mnoho silnější než ty, jeho sílu neodhadneš“ (CombatData unknown). Nepřátelé úrovně nemají, proto hláška mluví o síle, ne o úrovních.
- Uživatel: po vyjití z dolu byla nečekaně noc, čas by mohl běžet pomaleji a chce vidět, kolik je hodin. Rozhodl Claude: 150 kroků venku za hodinu (dřív 100) a 15 minut za energii práce (dřív 20); energie za kroky zůstává 1 za 100. Pod zlaťáky lišta dne se sluncem (v noci měsícem) a barevnými úseky den, stmívání od 18:00, noc od 20:00. Čas se zaokrouhluje na setiny minuty, jinak by 150 kroků po 0,4 dalo 59,999 minuty.

**Testovací vydání 20. 12. 2026 d**
- První vydání s APK (version/code 1): pre-release test-2026-12-20d (Windows, macOS, Android) a web. APK ověřené podpisem a výpisem balíčku, na zařízení nespuštěné; ovládání v pruzích ověřené v prohlížeči s emulací telefonu 20:9 a tabletu 4:3.

**Android a ovládání v pruzích (20. 12. 2026)**
- Uživatel: APK do každého vydání. Rozhodl Claude: export bez Gradle, jen arm64-v8a (33 MB), na šířku podle senzoru, celá obrazovka. Nástroje mimo repo: Java 17 a Android SDK v C:/Users/Sliva/Android (cesty v nastavení editoru Godot), podpisový klíč v C:/Users/Sliva/.android-keys, heslo se předává při exportu proměnnými GODOT_ANDROID_KEYSTORE_RELEASE_*. Proč mimo repo: repo je veřejné. Klíč se nesmí ztratit, jinak další APK nepůjde nainstalovat přes starší (jen po odinstalaci i s uloženými hrami). Při každém vydání zvýšit version/code v presetu Android. Projekt nemá vlastní ikonu, APK má zatím ikonu Godotu.
- Uživatel: když hra nevyplní displej, ovládání mimo grafiku hry. Godot do černých pruhů nekreslí (vykresluje jen plochu hry), proto se při pruhu aspoň 30 bodů okno roztáhne (aspect expand), všechny CanvasLayer dostanou posun doprostřed, pruhy začerní dotyková vrstva a kamera má meze rozšířené o pruh (main.fit_camera). Ovládací prvky přes celou obrazovku (pozadí menu) přesahují do pruhů, ty jsou černé; vystředěný obsah (úvodní karta, mapa místa, minihry) má proto pevnou velikost 320 × 180.

**Testovací vydání 20. 12. 2026 c**
- Uživatel schválil build s dotykovým ovládáním: pre-release test-2026-12-20c a web v gh-pages. Exe ověřené spuštěním, dotykové ovládání jen v prohlížeči s emulací (kliky myší), na skutečném tabletu nezkoušené.

**Dotykové ovládání (20. 12. 2026)**
- Uživatel: ovládání pro dotykovou obrazovku, páčka pro pohyb, která se mimo mapu mění na šipky, OK, tlačítko do batohu, záložky a pauza. Rozhodl Claude: rozložení (páčka vlevo dole, OK a Batoh/Zpět vpravo dole, pauza pod zlaťáky, ◀ ▶ jen v menu se záložkami), páčka 4směrná s mrtvou zónou, šipky mimo mapu reagují na klepnutí (bez opakování při držení), ovládání se schová při připojeném gamepadu, dialog jde na dotykovém zařízení nahoru, protože ho páčka a tlačítka zakrývala. Proč dotyky jako akce: menu, boj i minihry fungují bez úprav, držení tlačítka funguje i v minihrách.

**Testovací vydání 20. 12. 2026 b**
- Uživatel schválil nový build s novou obrazovkou boje, nápovědou, zkrášlenými mapami a ikonami, popisky a přízní za úkoly kněžky: pre-release test-2026-12-20b a web v gh-pages. Exe ověřené spuštěním, web po úvodní menu a nápovědu, boj ani verze pro Mac v buildu nespuštěné.

**Nová obrazovka boje (20. 12. 2026)**
- Uživatel: boj byl jen textový, chtěl vidět nepřátele, animace útoků a kouzel a čitelné výsledky tahu (zásah, minutí, poškození, kritický zásah, léčení, odolnost), které dřív jen problikly. Claude ukázal dvě rozvržení 320 × 180 (snímky z Godotu se skutečnými sprity), uživatel vybral B: čistá aréna jen s pruhy pod nepřáteli, dole tři okna nepřátelé | hrdina | menu. Proč B: se třemi až čtyřmi nepřáteli se jména a čísla v aréně (varianta A) tlačila.
- Mlok a krtek dostali vlastní sprite (tools/own_art.gd). Uživatel chtěl i na mapu, ale na mapě se dnes nevyskytují (jen v přepadení), proto je vzhled v datech nepřítele (sprite, frames) a mapa i boj berou totéž.
- Schopnosti v menu jen jménem, cena nebo čekání na řádku pod seznamem, seznam se posouvá. Proč: okno má 114 px a „Kamenná střela III E1 M4“ se nevešla. Popis schopnosti v boji není, je v Postavě a nápovědě.
- Cíl se vybírá v okně nepřátel, ne v aréně. Proč: řádky jsou tlačítka, takže šipky, gamepad i myš fungují bez vlastní navigace, a v menu zůstane Zpět.
- Animace jsou kreslené kódem (čáry, body, kruhy), ne obrázky. Boj s delay 0 (testy, roboti) se neanimuje. Battle hlásí výsledek signálem shown (druh a číslo pro cíl) místo dřívějšího damaged.

**Nápověda pravidel v menu (20. 12. 2026)**
- Zadání: komplexní nápověda všech mechanik obou kapitol, čísla podle kódu. Claude navrhl strukturu, uživatel vybral: záložka menu hrdiny i položka pauzy a úvodního menu, dva sloupce (témata a text), všechna témata včetně kapitoly 2 hned, 25 témat v šesti skupinách.
- Text se skládá z šablon v texts.csv a čísel z konstant (help_book.gd, args). Proč: ručně psaná čísla by se rozešla s kódem. Kvůli tomu dostaly jména dosud zapsaná čísla: vzorce životů, energie a many a velikost výběru s drakem (hero.gd), prahy kvality (Craft.QUALITY_PCT), přízeň za sebrání opálu se přesunula z main.gd do church.gd. test_help hlídá, že každá šablona dostane tolik čísel, kolik chce; test_text_fit měří všechna témata.
- Nápověda nepopisuje příběh, jen mechaniky. Čísla pro konkrétního hrdinu zůstávají v popiscích Postavy, Schopností a předmětů.
- Lišta záložek se se sedmou záložkou nevešla: nápověda „Q / E: přepnout“ zkrácena na „Q / E“. Pauza má šest položek, tlačítka jsou proto o 2 px nižší.

**Jednotné popisky předmětů a schopností (20. 12. 2026)**
- Uživatel: text bývá zbytečně velký a nevejde se, popisky nemají stejnou formu a u předmětů chybí, k čemu jsou. Při výrobě prstenu hráč viděl šanci, ale nevěděl, k čemu prsten je ani co šance znamená. Claude navrhl formu na snímcích a uživatel ji schválil i se třemi návrhy níže.
- Forma: řádek k čemu to je, pak body s čísly z dat (účinky, kvalita, výdrž, porovnání s nasazeným). Nahrazuje pořadí z 6. 12. (Účinek nahoře, krátký popis dole). Proč: hráč se nejdřív potřebuje dozvědět, k čemu věc je, čísla pak čte po bodech.
- Atmosférické věty u předmětů zmizely, nahradil je řádek k čemu věc je. U úkolových věcí zůstaly, protože nesou příběh. Jídla a prsteny vlastností mají společný řádek, čísla se liší jen v bodech.
- Suroviny ukazují „Na výrobu“ z receptů a schopnosti trvání štítu, kůže, meditace a zpomalení z dat. Proč: čísla ani recepty nejsou v textech dvakrát.
- Recept ukazuje prahy kvality podle přesnosti a co která kvalita dá. Každý bonus má vysvětlení. Nad úrovní se prahy posunou (místo řádku „nejlepší X, Zmetek do Y“).
- Opotřebení kusu se jmenuje výdrž (dřív odolnost). Proč: u Prstenu Odolnosti se pletla vlastnost s opotřebením.
- Písmo: popisy 7, dialog, volby, zprávy HUD a nápověda miniher 8 místo 10. Názvy a seznamy zůstávají 8. Na další přání uživatele i boj, zlaťáky v horním a den ve spodním řádku HUD 8 (čísla poškození 8, kritický zásah 10).
- Nástroj tools/ui_shot.gd ukládá snímky obrazovek s textem pro kontrolu.

**Revize vzhledu map a ikon (20. 12. 2026)**
- Uživatel: lokace nemají vypadat jako vygenerované počítačem a ikony mají být jednotné. Claude zvolil obecné řešení v generátoru místo ručního kreslení každé mapy: okrajové dlaždice mezi podlahami (prolnutí venku, skála v dolech, stín u zdí uvnitř), vlastní cesta, podlaha a skála v dolech, víc variant trávy a dvora, barevné květiny, čtyři podoby stromů a posun lichých řad lesa. Proč: platí pro všechny mapy najednou a nové mapy to dostanou zadarmo. Rozmístění budov a cest zůstalo (testy, robot a polohy postav na něm stojí), přibyla jen výzdoba (květiny, tráva, pár keřů a kamenů mimo cesty).
- Oprava: varianty dlaždic jednoho jména teď mají pořadí podle atlasu. Dřív mohly díly jednoho stromu vzít různé varianty a hlavní dlaždice nebyla vždy ta první přidaná.
- Ikony: lektvary, voda ze studny (měla ikonu lektvaru many), byliny, hrubý kámen, ruda a balík byly z cizího balíčku v jiné velikosti a stylu, teď vlastní 16 × 16 (tools/own_art.gd), cívka drátu překreslená.

**Testovací vydání s celou kapitolou 2 (19. 12. 2026)**
- Uživatel schválil vydání: pre-release test-2026-12-19 (exe pro Windows, zip pro macOS) a webová verze v gh-pages. Před vydáním prošli roboti kapitoly 1 (propuštění 22. den) a ekonomiky (seedy 0 a 3, 30 dní bez kolapsu). Exe a web ověřené spuštěním (web až po začátek kapitoly 2), verze pro Mac nespuštěná.

**Oprava po auditu (20. 12. 2026)**
- Po začátku Odhalení starosta z radnice zmizí, ale noc mu dál strhávala platbu, za dluh i zmeškané hlášení brala reputaci u starosty. Kubát (útěk při 20 u starosty) tak mohl odmítnout kvůli nepřítomnému starostovi, po konci kapitoly dluh rostl bez konce. Teď noc po začátku Odhalení nic z toho nedělá (rozhodl Claude, uživatel schválil opravu).
- Ztráta přízně za temné kameny jde přes Church.gain_favor místo tří ručních výpočtů.

**Přízeň za úkoly kněžky (20. 12. 2026)**
- Uživatel: přízeň Svitu se vrací i za úkoly kněžky, Talismany do palisády a Odhalení po +10 (čísla navrhl Claude). Úkoly ostatních skupin přízeň nedávají, přízeň je vztah k bohu, ne k vesnici. Proč: temné kameny stáhnou přízeň na −21 a bez modlitby se z ní hráč nedostal. Odměna úkolu má nový klíč favor.

**Testovací vydání 20. 12. 2026**
- Uživatel schválil nový build s Odhalením hned po talismanech: pre-release test-2026-12-20 a web v gh-pages. Exe a web ověřené spuštěním po začátek kapitoly 2, verze pro Mac nespuštěná.

**Odhalení hned po talismanech (19. 12. 2026)**
- Uživatel: Odhalení přijde ráno po talismanech, podmínka 100 u starosty odpadá (nahrazuje rozhodnutí z 10. 12., že 100 u starosty je podmínka finále). Proč: po starostových úkolech zbývá jen hlášení (+2 za 3 dny), robot čekal 6 až 13 dní a hráč s 70 by čekal přes 40 dní. Zkušební doba tak končí příběhem.
- Oprava: automatický úkol (spouští ho ráno, například vize) už postava nenabízí. Bez brány 100 nabízela kněžka po talismanech rozhovor o Odhalení.
- Robot (oblast3, seedy 0 až 3): Odhalení 1 až 2 dny po talismanech, konec kapitoly 50. až 59. den.

**Práh evakuace 20 (19. 12. 2026)**
- Rozhodl uživatel: vesničan se k útěku přidá od reputace 20 u své skupiny (dřív 30). Robot končí se skupinami mezi 14 a 28, při 30 šel skoro vždy jen Kubát. Síla posledního boje zůstává.

**Robot dohraje příběh kapitoly 2 (19. 12. 2026)**
- Robot s úkoly hraje finále ráno před prací: opál a soška (nasadí ji kvůli úkolu), očištění, 6 temných opálů, požehnání, kamení od kameníka, posvátné sošky, palisáda, přístroj, obejití vesničanů (po dvou dnech jde ke štole i bez všech) a štola, až když má energii na boj. Temné kameny kněžce neodevzdává.
- Našel chybu hry: po talismanech a před Odhalením nabízela kněžka rozhovor o úkolu, který neměla, a hra se zasekla. Opraveno (nabídka jen u nového dostupného nebo rozdělaného úkolu), test v test_chapter2.
- Výsledky seedů 0 až 3: konec kapitoly 51. až 69. den. Mezi talismany a Odhalením se čeká 6 až 13 dní na 100 u starosty. Přízeň skončí na −21 (sebrání, výroba a nasazení temných kusů, robot nic neodevzdá). Reputace výrobců, obchodníků a zemědělců končí mezi 14 a 28, takže se při prahu 30 přidá skoro vždy jen Kubát (jednou i Eliška a Strnad). Boj ve štole s Mor-Gazhem a dvěma gobliny je těžký: hrdina končí s 1 až 7 energie, na jednom seedu dvakrát padl vyčerpáním. K rozhodnutí uživatele: práh 30, síla posledního boje.

**Útěk z Dolního Brodu, část 4 finále a konec kapitoly 2 (19. 12. 2026)**
- Podle plánu z deníku (útěk štolou, práh 30). Rozhodl Claude: úkol dává kněžka, Valek a Dorgan stojí v kostele jen během úkolu. Každý vesničan se ptá jednou (výsledek se nemění, aby hráč nemohl reputaci dohnat až po odmítnutí). Bylinkářka patří k výrobcům, Kubát k radnici (při 100 u starosty jde vždy, Dorgan s ním zná štolu).
- Uvolnění závalu 3 energie, ústup kryje boj s Mor-Gazhem a dvěma gobliny (stejné hodnoty jako v skrytém dole), po prohře nový pokus. Úkol se po vítězství odevzdá rovnou (bez návratu ke kněžce, je s hrdinou). Konec kapitoly používá stejnou obrazovku jako kapitola 1, bez přechodu do další kapitoly, Hrát dál vrátí hráče do hry.
- Neuděláno: časový limit do rána, útok vojska na vesnici, posedlá zvířata, Strnad jinde než v závěru, kapitola 3.

**Odhalení starosty, část 3 finále (19. 12. 2026)**
- Rozhodl Claude: spouštěč je 100 u starosty a hotové talismany (řetězec opál, talismany, odhalení jde popořadě), vize draka přijde ráno jako automatický úkol (váže se na kapitolu 2, jinak by ho test kapitoly 1 bez podmínek spustil). Zakázaná část lesa je mýtina za trním na severovýchodě lesa, přechod se otevře přijetím úkolu (nová volba přechodu open=úkol).
- Starosta se přizná sám (jeho pýcha), důkazy jmenuje on: rozkaz Mor-Gazha, Strnadova chodba. Bojuje se jen se stráží (dva strážci a goblin, útěk nejde), starosta zmizí v mlze přístroje. Úkol se odevzdá kněžce, ta pošle zprávu Dorganovi (most do části 4). Radnice je od vize prázdná.
- Robot příběh nehraje (nedělá opál ani talismany), Odhalení mu nikdy nezačne.

**Palisáda a Temný lovec, část 2 finále (19. 12. 2026)**
- Podle 9.13. Rozhodl Claude: brána se zavírá ve 20:00 (Začíná noc), jen přechod vesnice a les (statek je uvnitř). Lovec stojí na mapě lesa od soumraku u cesty, ne na ní, takže se mu dá vyhnout; objeví se při vstupu do lesa (zkratka, uprostřed pobytu se nezjeví). Neporazitelný přes čísla (999 životů, útěk nejde), prohra jako kolaps s krádeží rudy a probuzením v kostele.
- Nocleh u kameníka a bylinkářky za 3 zl jako v posteli, protože bez stanu by hrdina venku jen čekal na 23:00. Robot (seedy 0 až 4) po zavření brány přespí u kameníka 0 až 2× za 40 dní, zlato 240 až 341 (dřív 240 až 413, průměr 302 proti 327), ekonomický robot 339 místo 420 (jeden nocleh). Pozdní návraty z dolu teď stojí: hráč musí z dolu odejít do 19:00.
- Talismany se odevzdávají kněžce v její nabídce (sošky jsou kusy výbavy, ne předměty batohu, úkol je nezná), zasazení do palisády je jen dialog. Kruh zatím nemá herní účinek.
- Neuděláno: zvuky a stíny na palisádě, povídačky vesničanů o šelmě, duch horníka o době příchodu.

**Prokleté kameny, část 1 finále (19. 12. 2026)**
- Podle 9.12 s čísly přízně z plánu (sebrání −2, výroba −2, nasazení −3 jednou za kus, odevzdání +3, nejvýš 3 denně). Kletba −2 max. energie, Moudrost −1, ráno −1 energie.
- Rozhodl Claude: skrytý důl je nová mapa na sever od lesa stezkou podél potoka (přechod stojí hodinu). Opál leží jako houby a doroste druhý den, místo těžby v žíle (bez nové minihry). Úkol se splní nasazením sošky (starosta chce, aby ji hrdina nosil). Opálová soška Odolnost +2 a Síla +1, posvátná Obrana 1 a Moudrost +1. Očištění zachová sošce celý bonus (plán navrhoval polovinu u nálezů; soška není nález). První očištění zdarma, další 10 zl. Požehnání kamene dělá kněžka (1 energie hrdiny, 3 kusy denně), hráč se ho neučí jako schopnost. Goblini 14 životů, Zubatý nůž 1d6, vrací se denně jako divočáci. Rozkaz s podpisem Mor-Gazh jako jediná stopa jména a důkaz pro finále.
- Neuděláno: prokleté nálezy na mapě, rozebrání temných předmětů, hlášky při těžbě opálu.

**Finále kapitoly 2: odhalení a útěk z vesnice (19. 12. 2026)**
- Uživatel: starostu odhalíme, pak mu přijde podpora a hrdina, kněžka, kamarád a předák musí utéct z vesnice a vzít s sebou spoustu místních, aby je zachránili. Kamarád je **Dorgan** (uživatel). Předák je Valek.
- Claude navrhl průběh ve čtyřech částech (roadmapa K2-M7): opál a kletba, palisáda a talismany, odhalení u přístroje, evakuace a útěk starou štolou pod Kelmarem. Útěk štolou (stará štola v civilním dole se podle plánu otevírá ve finále, Dorgan byl štajgr) a práh reputace 30 u skupiny, aby se vesničan přidal (pět skupin se tak na konci vyplatí), rozhodl Claude, uživatel na ně neodpověděl, lze změnit.
- Mění rozhodnutí z 9.13: bestie se nevyžene se starostou, vesnice padne a utíkají hrdinové.

**Robot kapitoly 2: prsteny špatné kvality nenosí (19. 12. 2026)**
- Seed 8 se statkem skončil na 94 zl (bez statku 326). Příčina nebyl statek: robot nosil pět prstenů Odolnosti, tři Zmetky (−1) a dvě Špatné (0), dohromady Odolnost −3, a nové nevyráběl, protože počítal jen kusy. Kvalitu u robota určuje náhoda, statek jen posunul hody.
- Uživatel: opravit robota. Prsten kvality 1 a 2 robot nenosí, nepočítá do svých pěti, neopravuje a obchod ho vykoupí (BAD_Q).
- Seedy 0 až 9: zlato 240 až 452 (průměr 340, dřív 296), starosta +97 až +100, vše splněno, kolapsy 0 až 2. Seed 8 432 zl. Ekonomický robot 420 zl (dřív 314).

**Statek a zemědělci (19. 12. 2026, K2-M6)**
- Uživatel schválil výchozí návrh Claude: hospodář **Bohuslav Klas**, statek na okraji vesnice, úkoly Krysy v sýpce a Plot kolem pole (po +10 u zemědělců), pomoc na poli jednou denně, prodej hadrů, kůže a jídla, bez lnu, vlny a sezonních zakázek.
- Claude: na okraji vesnice místo nebylo, statek je vlastní mapa za jižním okrajem pojmenovaná vesnice_statek, aby patřila k vesnici (přechod bez hodiny a energie, bez přepadení). Pomoc na poli 3 energie, hodina, 5 zl, zemědělci +1. Kančí kůže u Klase za 10 zl (dřív se nedala koupit, je to náhrada lovu v lese za peníze). Krysa ze sýpky je vlastní druh s čísly velké krysy, aby úkol nesplnily krysy z dolu; nejdřív měla doprovod krysy, tři boje pak robotovi vzaly 11 energie a 4 hodiny, proto sama. Ceny u Klase podle zemědělců (Reputation.shop_rep(speaker)). Skupina zemědělci zapnutá, všech pět skupin je teď na obrazovce Staty.
- Robot s úkoly plní statek v den bez dolu (práci na poli ne). Seedy 0 až 9: vše splněno, starosta +94 až +100, zlato 94 až 452 (dřív 261 až 445, průměr 296 proti 333), kolapsy 0 až 2. Ekonomický robot 314 zl (dřív 376). Pokles jde nejspíš na prkna na plot a ranní cesty na statek, neověřeno.

**Robot kapitoly 2 chodí do kostela (19. 12. 2026)**
- Uživatel: naučit robota chodit do kostela. Robot se každé ráno po starostovi pomodlí a vybere požehnání Odolnosti (+1 k max. energii a zdraví do rána, od přízně 50 +2), léčit se nechá pod 80 % zdraví (od přízně 20).
- Dar do pokladničky dával nejdřív kdykoli nad rezervu 20 zl: seedy 5 a 8 pak neměly na truhlařinu a dřevo, úkoly se zasekly (starosta +46 a +48). Proto dar jen nad 100 zl (GIFT_FROM).
- Seed 8 tím zchudl (166 zl, bez kostela 356): cesta a modlitba zaberou 78 minut, robot dorazí do dolu o hodinu později a vytěží o žílu méně. Uživatel: modlit se a dávat dar jen ve dny bez dolu (robot vyrábí každý třetí den), v den dolu jen léčení. Pak seedy 0 až 9: zlato 163 až 425, starosta +93 až +100, kolapsy 0 až 2, ekonomický robot 401 zl.
- Ani to nestačilo, seed 5 spadl na 163 zl (bez kostela 448): modlitba v den výroby stála čas, robot vyrobil o prsten Odolnosti méně, měl trvale o 1 energii méně a do třetí oblasti dolu se dostal o 5 dní později. Uživatel: robot se nemodlí, do kostela jen pro léčení a dar (nad 100 zl, v den bez dolu). Seedy 0 až 9: zlato 261 až 445, starosta +97 až +100, kolapsy 1 až 2, ekonomický robot 376 zl. Pro hráče jde o zlato modlitba nevyplatí (48 minut cesty a 30 minut), vyvážení počká na hraní.
- Výsledek, robot s úkoly seedy 0 až 9: vše splněno, starosta +99 až +100 (dřív +97 až +100), zlato 166 až 614 (dřív 281 až 466, průměr zhruba stejný), kolapsy 0 až 3 (dřív 1 až 2). Ekonomický robot 452 zl (dřív 401).

**Kostel Svitu a přízeň (19. 12. 2026, K2-M6)**
- Uživatel schválil návrh: kněžka **Vlasta Svítková**, kostel s oltářem, pokladničkou a léčením, hřbitov zatím jen kulisa. Modlitba jednou denně (30 minut, bez energie, přízeň +1) s požehnáním do rána: +1 k vybrané vlastnosti, odolnost proti zemi nebo zkušenosti navíc, od přízně 50 dvojnásobné. Dar 5 zl jednou denně (přízeň +1, kněžka +1). Od přízně 20 kněžka jednou denně zdarma doléčí. Strop přízně 100. Skupina kněžka zapnutá.
- Claude: odolnost proti zemi 25 % a zkušenosti +10 % za stupeň (od 50 tedy 50 % a 20 %); nové požehnání nahradí dnešní předchozí (modlitba je stejně jednou denně). Přízeň je Reputation.favor (vlastní osa, ne skupina vesnice), návštěvy dne Village.church. Kostel stojí na východním kraji vesnice (x 34 až 38) se zelenomodrou střechou, pod ním hřbitov; strom ke kácení se posunul z 36,16 na 36,20. Kněžka je Woman z balíčku přebarvená do bílého roucha.
- Dialog: víc než 5 voleb se skládá do dvou sloupců (6 vlastností u požehnání se pod sebe nevešlo).

**Robot kapitoly 2: prsteny navíc nad zakázku nasadí (19. 12. 2026)**
- Seed 1 spadl z 535 na 188 zl: ráno měl energii 15 až 16 místo 19, takže v dole stihl jednu žílu místo čtyř. Prsteny Odolnosti vyráběl v době, kdy měl od kováře zakázku na prsten, a robot pak nenasadil žádný z nich, ani ty navíc; ty potom prodal jako přebytečné.
- Claude: na zakázku se odkládá jen tolik kusů, kolik zakázky chtějí, ostatní robot nasadí.
- Výsledek, robot s úkoly seedy 0 až 9: zlato 281 až 466 (dřív 188 až 436), starosta +97 až +100, kolapsy 1 až 2, vše splněno. Ekonomický robot 401 zl (dřív 292).

**Robot kapitoly 2: do dolu jen do 15:00, z dolu v 17:00 (19. 12. 2026)**
- Zbylé kolapsy na seedech 6 a 9: robot vyrážel do dolu i v 18:36 (cesta tam trvá skoro 3 hodiny) nebo odcházel z dolu v 19:05 a cesta lesem domů trvala skoro 4 hodiny; třetí kolaps je souboj s kancem na úkol při 6 až 8 energie.
- Claude: do dolu vyráží nejpozději v 15:00 (GO_OUT_UNTIL), těžbu a lov končí v 17:00 místo 18:00 (LEAVE_AT). Zkoušené lovit kance jen s energií aspoň 10 zhoršilo seed 1 (jeden kanec denně, víc dní v lese místo dolu, dluh 221 a robot se z chudoby nedostal), proto vráceno: kolaps po kanci zůstává.
- Výsledek, robot s úkoly seedy 0 až 9: kolapsy 1 až 2 (dřív 1 až 3), zlato 188 až 436, starosta +97 až +100, vše splněno, dluh 0. Ekonomický robot beze změny (292 zl, +100, 0 kolapsů).

**Robot kapitoly 2: večer hlídá čas, při dluhu prodá rudu hned (19. 12. 2026)**
- Seed 6 měl 6 kolapsů: robot po práci obcházel tavení, starostu, obchod a hostinec bez ohledu na čas a do hájovny do 23:00 nedošel. Seed 9 uvízl ve dnech 31 až 50 na 0 až 2 zl: rudu prodával jen po výrobním dni, výtěžek spolkl poplatek a dluh u starosty, dny s dluhem stály reputaci (starosta +79).
- Uživatel schválil obě úpravy: pochůzky jen do 21:30, hostinec do 22:00; když robot dluží starostovi nebo nemá na poplatek, prodá rudu kdykoli (výjimka z pravidla "ruda až po výrobním dni").
- Výsledek, robot s úkoly seedy 0 až 9 (40 dní): zlato 241 až 535 (dřív 123 až 615), starosta +97 až +100 (dřív +79 až +100), kolapsy 1 až 3 (dřív 1 až 6), vše splněno, dluh 0. Ekonomický robot 292 zl (dřív 365), +100, 0 kolapsů.

**V1: Lubor doplní hadry (19. 12. 2026)**
- Uživatel: upravit V1 jako V3. Hráč, kterému se čapka nepovedla (pod Slabou), přišel o 4 hadry a úkol šel splnit jen koupí nových. Teď mu Lubor při rozhovoru doplní hadry do 4 a řekne, že čapka musí být aspoň Slabá (V1_REGIVE). Platí obecně pro úkol s give a regive bez give_gear.

**Robot kapitoly 1: hadry na Luborovu čapku dokoupí (19. 12. 2026)**
- Seed 5: robot ušil čapku na V1 s přesností 55 %, kvalita pod Slabou se do úkolu nepočítá (MIN_QUALITY_EVENT) a 4 hadry od Lubora byly pryč. Nové nekoupil, V1 zůstal rozdělaný a V2 až V5 se nenabídly; výroba den 15 jen 1, propuštění den 27.
- Claude: robot u obchodníka dokoupí hadry na V1 (4) i na opravu ve V3 (1). Seedy 0 až 5: všechny úkoly kapitoly 1 hotové, V1 den 3 až 4, propuštění den 21 až 26 (seed 5 den 22).

**Robot kapitoly 1: s Bleskem natěží normu + 60 % (19. 12. 2026)**
- Uživatel: naučit robota rychleji zvedat těžbu. Zkušenosti z těžby jsou vytěžená ruda; robot s Bleskem natěžil normu + 30 % (13 až 17 rudy denně) a zbytek energie dal do lovu krys a výroby.
- Claude: norma + 60 %. Seedy 0 až 3: těžba 6 den 15 a 7 den 20 (dřív 5 a 6 až 7), všechny úkoly kapitoly 1 hotové na všech seedech (i Stopa na seedu 2, dřív chyběla těžba 7), propuštění den 22, 23, 21 a 21 (dřív 22, 23, 20 a 23), zlato 33 až 86. Zkoušená norma + 100 %: stejná těžba, seed 2 propuštěn až den 25.

**Robot kapitoly 1: šetří 30 zl na Stopu (19. 12. 2026)**
- Uživatel: naučit robota platit 30 zl za Stopu (náhrada za reputaci u vězňů). Platba se ve hře strhne sama při rozhovoru s Dorganem, robot jen nikdy neměl 30 zl: na seedu 1 dosáhl těžby 7 den 18, den předtím utratil 75 zl za krumpáč a do konce kapitoly už nevydělal.
- Claude: od dne 12, když Stopě chybí reputace u vězňů (a případně ještě těžba), robot drží 30 zl stranou (krumpáč a lekce u Lubora jen nad ně). Šetření od prvního dne brzdilo lekce a výrobu, kapitola se protáhla až o 9 dní, proto až od dne 12.
- Výsledek (seedy 0 až 3): Stopa hotová na seedech 0, 1 a 3 (den 20, 20, 18), propuštění den 22, 23, 20 a 23 (dřív 25, 22, 20, 23). Seed 2 má do konce kapitoly těžbu 6 a Stopa chce 7, tu platba nenahradí.

**Robot kapitoly 1: čapka (V3) a Stopa (19. 12. 2026)**
- Příčiny: robot opravoval první ošoupanou čapku v seznamu, tedy svou vlastní (27/32), ne Luborovu rozbitou (0/24), a s přesností 52 % (úkol chce 55 %) spotřeboval jediný hadr; nový nekoupil. Pečeť pro Stopu leží v oblasti 3, kam robot bez Bouře nechodí, a Bouři dostal až den před koncem kapitoly.
- Uživatel: opravit obojí. Claude: robot opravuje nejrozbitější čapku a při V3 bez hadru si hadr koupí u obchodníka; při Stopě zajde do oblasti 3 jen pro pečeť (leží u vstupu) a vrátí se těžit do oblasti 2.
- Výsledek (seedy 0 až 3): V3, V4 i V5 hotové vždy (den 8 až 12, V5 den 15 až 18); Stopa hotová na seedech 0 a 3 (den 22 a 18). Na seedech 1 a 2 se Stopa do konce kapitoly nenabídne (málo u vězňů, těžba pod 7); robot nevyužívá náhradní platbu 30 zl.

**Logy robotů (19. 12. 2026)**
- Uživatel: roboti mají dávat podrobné logy, aby se dalo snadno zjistit, co se s nimi dělo. Claude: jeden společný log pro robota kapitoly 1 i 2 (BOT_LOG=1, soubor logs/<robot>_seed<N>.txt, složka v .gitignore). Zapisuje rozdíly stavu hry místo výpisů na desítkách míst: příchod na mapu, změny věcí a zlata (nákup, prodej, výroba, kořist i odvod), úkolů a výbavy (nový kus, oprava), boje s výsledkem, k tomu výrobu s přesností a rozhodnutí robota (útěk a proč). Na konci vždy INFO nesplněno: stav úkolu a co mu chybí (podmínky spouštěče nebo věci).
- Robot kapitoly 1 seeduje i Inventory; robot kapitoly 2 teď taky (dřív jen kapitola 1).

**Robot: v dole z přepadení vždy uteče (19. 12. 2026)**
- Proč byl robot na seedu 0 chudý: 30 žil za 40 dní (seed 4 45). Den s jednou žílou je prodělečný (asi 16 rudy, polovina odvod, zbyde kolem 8 zl proti platbě 8 zl a jídlu 3 zl). Ve čtyřech dnech ho po dlouhé cestě přepadli hned v třetí oblasti, boj vzal 8 energie a půl zdraví a žílu už nezačal.
- Uživatel: útěk i před těžbou. Claude: v dole robot z přepadení uteče vždy (útěk energii nebere), z krysy ze žíly ne. Zvažované: těžit ve druhé oblasti, platit poplatek místo odvodu.
- Výsledek (40 dní, seedy 0 až 5): vše splněné, bez dluhu, zlato 306, 131, 322, 314, 420 a 461 (dřív 5 až 295), starosta +88 až +99, kolapsy 1 až 3. Ekonomický robot 365 zl, +98.

**Robot: usně na úkol kupuje, na kamenictví prodá rudu (19. 12. 2026)**
- Příčiny nesplněných úkolů: Zástěry (seed 1) chtějí 3 usně, robot je dělal jen z krysích kožek a z bojů teď utíká; Země, Brus a Zkouška stínu (seed 0) čekají na kamenictví (lekce 10, sada 30, kámen 6 zl), na které robot ráno ve výrobní den před prodejem rudy nikdy neměl.
- Uživatel: udělat obě úpravy. Claude: chybějící usně na úkol koupí u Elišky (s rezervou 20 zl); když na kamenictví chybí jen peníze za rudu, nejdřív ji prodá. Rezerva po zaplacení kamenictví 15 zl místo 5: s 5 zl robot utratil vše, bez jídla vstával s 8 energie a týdny netěžil.
- Opravená chyba robota: bez peněz na jídlo jde do dolu s 8 energie, ale rezerva navíc u žíly (10) mu nedovolila těžit, takže každý den došel do dolu a vrátil se prázdný (seed 4, dluh 178). Rezervu navíc teď drží jen s penězi na jídlo.
- Výsledek (40 dní, seedy 1 až 5): vše splněné, bez dluhu, 49 až 295 zl, starosta +77 až +93. Seed 0 je chudý celou hru (dluh od dne 33) a kamenictví nestihne: Brus, Země a Zkouška stínu zůstanou. Ekonomický robot 257 zl, +90.

**Robot: s málem energie z přepadení uteče (19. 12. 2026)**
- Uživatel: naučit robota vyhýbat se přepadení v lese cestou domů. Napětí roste krokem v lese i v dole celý den a vynuluje ho jen boj nebo spánek, takže večer cestou domů přepadení přijde skoro jistě a boj dobere energii (kolaps).
- Claude: s energií pod 10 robot z přepadení uteče (útěk energii nebere, po útěku napětí klesne na půl). Neutíká ze zkoušek a úkolových bojů (jen nestvůry z tabulek přepadení) ani od kořisti, která chybí na úkol. Útěky počítá souhrn robota.
- Porovnáno na seedech 0 až 5 (40 dní): bez útěku 3 až 12 kolapsů a na seedech 4 a 5 nesplněné úkoly (seed 5 dluh 202); útěk jen v lese 5 až 9 kolapsů; útěk všude 1 až 2 kolapsy, zlato 86, 282, 157, 208, 200 a 272, starosta +79 až +100. Nasazen útěk všude. Na seedu 0 zůstaly Brus a dva šamanské úkoly, na seedu 1 Zástěry nesplněné (Brus čeká na zlato na kámen a lekci, ne na útěk). Ekonomický robot 301 zl, +100, bez kolapsu.

**Robot: další žílu začne jen s rezervou navíc (19. 12. 2026)**
- Uživatel: naučit robota odcházet z dolu dřív, aby nekolaboval (po kolapsu má ráno 9 energie a den odpočívá). Příčina kolapsů: krysa ze žíly vezme až 15 energie a přepadení v lese cestou domů další, rezerva 4 na cestu nestačí.
- Claude: další žílu začne jen s 2 energie navíc (VEIN_MARGIN). Zkoušené: vyšší rezerva HOME_RESERVE 7 a 8 (méně kolapsů, ale robot pak ráno nevyráží a zadluží se) a rezerva navíc 4 (stejně).
- Výsledek (40 dní): robot s úkoly 141, 115 a 112 zl, +96, +100 a +96 u starosty, vše splněné, bez dluhu (dřív 65, 73 a 108 zl, +85, +84 a +87). Ekonomický robot 139 zl a +100 (dřív 166). Kolapsů skoro stejně (12, 9, 12): méně těžby v jednom dni se vyplatí jinak, kolapsy dál dělá hlavně přepadení cestou.

**Robot: výrobní den bez práce v dílně jde do dolu (19. 12. 2026)**
- Robot s úkoly na seedu 0 měl po divočácích 197 zl místo 461. Příčina: každý třetí den je výrobní a robot ho netěžil, ani když neměl z čeho vyrábět (dny 48, 60 a 63 skončil v 11 hodin s plnou energií). Dřív mu materiál dodala kořist ze dvou dnů v lese navíc.
- Uživatel: upravit robota. Claude: když ve výrobní den nic nevyrobí ani neopraví, pokračuje jako v běžný den (les, důl). Zkoušené varianty: jít do dolu po každém výrobním dni (víc kolapsů, dluhy, úkoly nesplněné) a nepočítat opravy (horší).
- Výsledek (40 dní): všechny úkoly splněné na seedech 0, 1 i 2 a nikde dluh (dřív seed 1 nedošel na Dorganův případ 2, seed 2 dluh 46). Starosta +85, +84 a +87 (dřív +98, +69 a +72), zlato 65, 73 a 108 (dřív 197, 126 a 12). Ekonomický robot 166 zl a +100 (dřív 120 a +99). Zlato na konci jednoho seedu hodně kolísá náhodou, porovnávat součty přes seedy.

**Divočáci na mapě lesa (18. 12. 2026)**
- Robot s úkoly se na seedech 1 a 2 nezasekl, jen pomalu sháněl kůže na Divočáky: z přepadení jsou zhruba dvě za den, kanec jen v 55 % skupin (seed 2 měl za celou hru 1 kůži). Uživatel: dát kance na mapu lesa jako krysy do dolů.
- Claude: tři divočáci na mapě, každý jednou za den (stejný záznam jako pokácený strom), aby kůže nešly sbírat opakovaným vstupem do lesa. Přepadení v lese zůstávají. Sprite kreslí tools/own_art.gd.
- Výsledek (40 dní): robot s úkoly splní všechny úkoly na seedu 0 i 2 (seed 2 dluh 46), seed 1 došel k Dorganovu případu 2; ekonomický robot +99 u starosty, bez dluhu (dřív dluh 136). Robot s úkoly na seedu 0 skončil s 197 zl místo 461.

**Úkol V3 (oprava čapky) se nedá zaseknout (18. 12. 2026)**
- Chyba: čapka z úkolu šla opravit za zlaťáky u Lubora (pak byla celá a u stolu ji opravit nešlo), prodat nebo rozebrat, a na vysoké úrovni ji oprava pod 55 % opravila celou bez splnění. Úkol pak nešel dokončit.
- Uživatel: během V3 čapku Lubor za peníze neopraví (hráč pochopí, že ji má opravit sám). Claude: když hráč nemá rozbitou čapku, Lubor mu při rozhovoru o úkolu dá novou i s hadrem (pojistka pro prodej, rozebrání a vysokou úroveň).

**Světlo v light.gd, mapy zůstaly v main.gd (18. 12. 2026)**
- Uživatel: oddělit z main.gd i světlo a mapy. scripts/light.gd: barvy map, večer a noc, kruh světla kolem hrdiny (svítivka, drak). Tma a kruh světla (shade, torch) zůstaly jako uzly v main.gd, apply_light v main.gd je jednořádkový cíl signálu Day.changed.
- Claude nepřesunul načítání map (load_map): je to hlavní úkol main.gd a volá se z 91 míst, přesun by jen přepsal odkazy.

**Spánek a tábořiště v rest.gd (18. 12. 2026)**
- Meditace (uživatel: oddělit i ji) je v shaman.gd jako meditate_spot: v kapitole 2 vede na podložku a v kapitole 1 nese příběh Š3, samostatný soubor by měl 15 řádků.
- Uživatel: oddělit z main.gd i spánek a tábořiště. scripts/rest.gd: noc v posteli, přespání ve stanu, ranní zprávy (sen, náznaky úkolů). Meditace zůstala v main.gd (zadání ji nezmínilo).
- Robot kapitoly 1 nebyl mezi běhy stejný (48, 58, 63 a 69 soubojů). Příčina: bez seedu běželo opotřebení zbroje (Gear.rng) a účinek lektvarů (Inventory.use si pokaždé vyrobil nový generátor). Lektvary mají teď stálý Inventory.rng a robot nastavuje seed i Gear a Inventory; dva běhy pak dopadnou stejně (74 soubojů, 55 zl). Roboti kapitoly 2 se nezměnili.

**Ovládání a menu v controls.gd (18. 12. 2026)**
- Uživatel: oddělit z main.gd i ovládání a menu. scripts/controls.gd: přiřazení kláves a gamepadu (BINDINGS), vstup na mapě, úvodní menu, pauza, menu se záložkami, rychlé lektvary. V main.gd zůstalo _unhandled_input jako jednořádkové předání, Godot ho volá jen na uzlu.

**Boj a kolaps ve fight.gd (18. 12. 2026)**
- Uživatel: oddělit z main.gd i boje a kolaps. scripts/fight.gd: přepadení venku, boj (kořist, zkušenosti, nová úroveň), kolaps. Výsledek posledního boje (last_outcome) zůstal v main.gd jako stav hry, kolaps se z boje dál spouští bez čekání jako dřív.

**Šamanská cesta v shaman.gd (18. 12. 2026)**
- Uživatel: oddělit z main.gd i šamanskou část a podložku. scripts/shaman.gd: místa stopy kapitoly 1, podložka (meditace s vizí, zkouška, Valek a jeho nabídka, drak), studna. Proměnná vyvolaného draka (dragon_pet) zůstala v main.gd, čte ji světlo a testy.

**Rozhovory v talk.gd (18. 12. 2026)**
- Uživatel: oddělit z main.gd i rozhovory s postavami. scripts/talk.gd: rozhovor s postavou (úkoly a volby, zakázky, obchod a černý trh, ocasy, propuštění), starosta, předák a Jirkův steak. Konstanty propuštění (RELEASE_INT, RELEASE_MDR, GATE_INSIDE) zůstaly v main.gd, testy je čtou odtud. Rozhovor s Valkem u podložky zůstal u šamanských věcí v main.gd.

**Doly v mine.gd, jídlo v inn.gd (18. 12. 2026)**
- Uživatel: oddělit z main.gd i hostinec a důl. scripts/mine.gd: sběrné houby, rozmístění krys, těžba žíly, civilní důl (vstup, odchod s odvodem, nálezy). scripts/inn.gd: jídlo (jídelna i placené jídlo v hostinci) a počet drbů. Statické funkce s parametrem main jako save.gd a workshops.gd.

**Dílny a učitelé ve workshops.gd (18. 12. 2026)**
- Uživatel: oddělit z main.gd i dílny a učitele. scripts/workshops.gd (statické funkce s parametrem main, jako save.gd): Luborova dílna, pracoviště, kácení, učitelé řemesel, zavřená dílna. main.gd je drží jako const Workshops.

**Ukládání v save.gd (18. 12. 2026)**
- Uživatel: rozdělit main.gd, ukládání a načítání zvlášť. scripts/save.gd má statické write(main, path) a read(main, path), main.gd ho drží jako const SaveGame (preload). Bez class_name: testy se překládají před autoloady a přímý odkaz na skript, který používá autoloady, by se nepřeložil.

**Z dalších plánů do kapitoly 1** (uživatel: „všech 5 bodů zapracuj“, podrobnosti Claude)
- Okno výsledku po výrobě, opravě a rozebrání, v Nastavení plné nebo zkrácené. Okno stojí místo seznamu, ne přes něj.
- Rozebírání u pracoviště materiálu: polovina skutečně vložených surovin, 1 energie, bez bonusů a zkušeností, dávka nejhorších kusů. Kus si pamatuje vložené suroviny (staré kusy bez záznamu podle receptu). Krumpáč a plášť jen náhradní, dobrý kus a kus pro zakázku po upozornění. Proč: suroviny se vždy ztrácejí (uživatel), smyčka nic nenamnoží.
- Pištík prodá ocasy do Hlášení o škůdcích (8 zl, 20 % riziko), jen kolik chybí (proč: jinak by šlo kupovat reputaci u Grima). Valek zkrátí přípravu na Bouři (Moudrost 13, o 2 Blesky méně), prosba platí i po uložení. „Existuje jiná cesta“ v Úkolech po prvním rozhovoru o úkolu.
- Houbový steak (jakýkoli steak + hřib, Výroba 4, +3 energie, bez Těžkého žaludku), Pištík vykupuje houby (2 a 3 zl).
- Vlastnosti: Síla úder do ložiska +1 a batoh +1 místo za 2 body, Inteligence lekce +1 zk. za bod a od +1 bohaté žíly zdálky, Moudrost meditace +1 energie za 2 body, Charisma cena rudy ±3 % za bod. Proč se Charisma i reputace u rudy počítají z celé dávky: při 1 zl za kus by je zaokrouhlení spolklo (Claude). Tím neplatí poznámka u levnější rudy, že reputace výkup rudy nemění.
- Zatím ne: dialogy, kde Inteligence odhalí detaily, a rozhovory s duchy jen pro vysokou Moudrost. Potřebují příběhový obsah, zůstávají v dalších plánech. (Prvních pár vět při propuštění 9. 12. 2026.)

**Platba starostovi 8 zl (12. 12. 2026)**
- Uživatel: snížit platbu na 8 zl. Claude rozdělil napůl jako dřív: nájem 4 a vybavení 4 (vybavení o 1 zl míň za každých 10 u výrobců, od 40 jen nájem).
- Robot (odvod, 40 dní, seed 0, 1, 2): ekonomický dokončí Dorganův případ na všech třech (+72 až +74 u starosty), dluh 0, 19 a 136 zl (na seedu 0 má 95 zl, dluh splácí sám jen s rezervou 20 zl nad dluhem). Robot s úkoly: seed 0 +96 a 461 zl, seed 1 +69 a 182 zl bez dluhu, seed 2 +27 a dluh 91.

**Robot šetří suroviny na úkoly (12. 12. 2026)**
- Uživatel: naučit robota šetřit. Příčina chudoby: kančí kůže z lesa robot hned vyčinil na usně, Divočáci se nesplnili a robot chodil do lesa místo do dolu. Teď nic, co chtějí rozpracované úkoly (kůže, usně, dráty, cihly), do výroby nedá; lekci a sadu truhlařiny kupuje až po prodeji rudy (ráno na ně neměl) a ve výrobní den dělá prkna jako první.
- Výsledek (odvod, 40 dní, seed 0, 1, 2): ekonomický robot na všech třech dokončí Dorganův případ (+70 u starosty), chybí mu jen Brus; dluh ale zůstává 90 až 159 zl. Robot s úkoly na seedu 0 +95 u starosty, 214 zl bez dluhu; na seedu 1 a 2 se zasekne (Lucerny, dluh 61 a 109).

**Dluh a denní platba (12. 12. 2026)**
- Oprava podle dokumentace (pribeh-kapitola-2: do dluhu jde platba, jen když hrdina nemá): s dluhem z dřívějška šla každá další platba do dluhu, i když hrdina peníze měl, takže dluh rostl o 10 denně. Teď se zaplatí, kdykoli na ni hrdina má.
- Robot dobrovolně splácí dluh, jen když mu zbude 20 zl (dřív dal starostovi všechno, pak neměl na jídlo, ráno měl 8 až 9 energie a nevydělal). Hlášení dál splácí, kolik jde.
- Ekonomický robot (odvod, 40 dní) tím dál končí v dluhu na seedech 0, 1 i 2 (141 až 217 zl): denní výdaj 13 zl (platba a jídlo) převyšuje to, co při kolapsech a výrobě vydělá. Na Lucernách se zasekne, protože rudu prodá dřív, než z ní udělá pláty.

**Dorganův případ (11. 12. 2026)**
- Uživatel potvrdil zkrácenou verzi: Strnad nevinný obětní viník (rozhodnuto 10. 12., volba udat nebo dohodnout vypadla), svědek je duch horníka ve staré štole civilního dolu (kněžka a hřbitov ještě nejsou), jeden řetězec tří úkolů u starosty od 30 u starosty, +25 u starosty, Dorgan zatím jen zpráva.
- Claude: podpis jde porovnat u kováře (rozhovor) nebo hodem na Inteligenci 12 u starosty; ducha bez hodu na Moudrost (šaman duchy slyší, ať se případ nezasekne); výdřeva 4 prkna a 2 dráty; −5 u obchodníků (Strnad padne). Brána podmínky reputace u starosty přibyla do úkolů (gate mayor).
- Robot: robot s úkoly (seed 1, 45 dní) případ dokončí, +85 u starosty. Na seedu 0 a 2 se oba roboti zaseknou dřív na Lucernách (měděné pláty) a ekonomický robot spadne do chudoby (bez peněz na jídlo, dluh přes 100), takže k případu nedojdou.

**Robot: les, kanci a kácení (11. 12. 2026)**
- Uživatel: robot má chodit do lesa na kance a těžit dřevo. Při Divočácích jde robot místo dolu do lesa a chodí mezi stromy, tábořištěm a kameníkem, dokud mu přepadení nedají 3 kančí kůže. Při Lavicích si u Elišky koupí měděnou sekeru (25 zl) a dřevo kácí ve vesnici a v lese; dřevo kupuje, jen dokud sekeru nemá. Minihru kácení hraje s průměrnou přesností.
- Výsledek (seed 0, 35 dní): ekonomický robot splní všech 5 úkolů radnice (+62 u starosty, 45 zl, bez dluhu), chybí mu jen Brus (kámen nedělá). Robot s úkoly splní všech 12 úkolů kapitoly 2 včetně draka (+66 u starosty, 8 zl).

**Robot: truhlařina a houby (11. 12. 2026)**
- Uživatel: naučit robota truhlařinu a sbírat houby. Robot při Lavicích koupí u kováře lekci a sadu, u Elišky dřevo (rezerva 20 zl na jídlo a platbu) a prkna dělá u ponku v kovárně; při Houbách sebere hřiby v první oblasti dolu, než jde hlouběji.
- Výsledek (seed 0, 30 dní): oba roboti splní Lavice, Houby i Zástěry, robot s úkoly i Brus (+44 u starosty, bez dluhu). Ekonomický robot se po truhlařině a s cestami pro houby dostane do dluhu (+30 u starosty, dluh 16). Oba se zastaví na Divočácích: do lesa za kanci nechodí.

**Víc úkolů ve vesnici (11. 12. 2026)**
- Uživatel: začít bodem víc úkolů ve vesnici. Obsah Claude: tři další úkoly radnice za sebou (Lavice z prken, Divočáci za 3 kančí kůže, Lucerny z měděných plátů), aby úkoly radnice daly +50 u starosty; kovář a Strnad po dvou hlavních úkolech (+10 u skupiny); každý úkol chce jiné řemeslo nebo místo (Truhlařství, les, Kování, Kamenictví, důl, Činění). Drby: Strnad místo pevných řádků řekne pozdrav a drb dne (6 drbů, jen stopy).
- Pravidla počtu (uživatel 11. 12. 2026, po prvním běhu robota): v kapitole 2 žádný limit rozpracovaných úkolů ani jeden nový za den; jen postava nenabídne další úkol, dokud hráč nesplní její rozpracovaný (Valkovy úkoly živlů také). Kapitola 1 má limity dál. Důvod: dva úkoly, na které hráč zatím nemá, zablokovaly všechno ostatní.
- Robot (seed 0, 25 dní): splní Střechu, Rumpál a Hřebíky; Lavice (neumí truhlařinu) a Houby (nesbírá houby) mu zůstanou rozpracované a zaberou oba sloty, takže Brus a Zástěry nevezme. Starosta +34 až +38. Po zrušení limitu vezme i Brus (robot s úkoly ho splní); Lavice a Houby dál čekají, takže řada radnice stojí.

**Robot s úkoly jen ve výrobní den (11. 12. 2026)**
- Uživatel: úkoly a zakázky jen ve výrobní den (každý třetí), ostatní dny těžba. Robot s úkoly (seed 0, odvod) pak za 25 dní splní všechny úkoly i draka a skončí na 199 zl bez dluhu, za 40 dní 296 zl (krátký dluh jen kolem dne 37 až 39). Většinu příjmu dává prodej rudy (223 kusů za 25 dní), za kusy jen 12 zl.

**Nájem a vybavení místo vstupu do dílen (11. 12. 2026)**
- Uživatel: denní platba starostovi 10 zl, napůl nájem 5 a vybavení 5; dílny vesnice zdarma; vybavení zlevňuje reputace u výrobců (zvedají ji zakázky). Claude převzal stávající slevu: −1 zl za každých 10, od 50 jen nájem; Dílenská známost ruší část za vybavení. Dílny při záporné reputaci u výrobců dál zavřené. Placení vstupu dřevem zrušeno s celým vstupem.
- Robot (seed 0, odvod): ekonomický za 15 dní 60 → 35 zl (se vstupem 41). S úkoly za 25 dní úkoly a drak, ale dluh 142: po lekci a sadě u kameníka (43 zl) má málo, 10 zl denně nevydělá a propadá do dluhu, Rumpál nedokončil.

**Výdělek z výroby: zakázky a nasycení trhu (11. 12. 2026)**
- Problém: robot s úkoly kamenictví nezaplatí, ekonomický robot za 15 dní 60 → 4 zl. Uživatel navrhl dražší výrobky a zákaz nákupu surovin; Claude navrhl místo zákazu nasycení trhu a opakované zakázky, uživatel souhlasil a k tomu: zakázky kapitoly 2 bez hadrů (hráč chce pracovat s kůží a mědí).
- Výkup kusů v kapitole 2 za celou hodnotu, −20 % za každý prodaný kus druhu, za noc o krok zpět. Nákup surovin zůstává (opravy), smyčku nedělá, protože kupované suroviny stojí aspoň celou hodnotu kusu.
- Opakované zakázky po příběhových: dvojnásobek hodnoty, kvalita Normální, další 2 dny po vyřízení.
- Robot (seed 0, odvod): ekonomický za 15 dní 60 → 41 zl (dřív 4), 6 zakázek, za kusy 31 zl. S úkoly za 25 dní všechny úkoly a drak, skončí na 0 zl bez dluhu (dřív dluh 33). Pořád to není přebytek; páky: PAY, REPEAT_GAP, vstup do dílen.

**Druhý robot: úkoly (11. 12. 2026)**
- Uživatel: dva roboti, druhý plní i úkoly. `tests/test_playthrough2q.gd` hraje jako ekonomický robot a navíc šamanskou cestu u Valka (voda ze studny, lekce a sada u kameníka, opracovaný kámen, meditace s vizí, zkouška se Stínem) a body stromu dává do větví. Fáze si ukládá zvlášť (k2q_).
- Výsledek (seed 0, 25 dní, odvod): Hlas vody den 24, Hlas země den 31, zkouška den 37, drak, voda i země na stupni 3, oba úkoly starosty. Ekonomicky ale padá: kamenictví stojí 40 zl (lekce 10, sada 30) a 61 zl s kamenem a rezervou robot nikdy nenašetří (nejvýš 52); s menší rezervou zaplatí, pak nemá na jídlo, ráno má 8 energie a dluh u starosty roste (na konci 33, starosta +34 → +18).
- Oba roboti nově jdou do dolu i s 8 energiemi, když nemají na jídlo (jinak by nikdy nevydělali).

**Opotřebení a opravy (11. 12. 2026)**
- Uživatel: kožená zbroj se kazí moc rychle. Odolnost všech kusů dvojnásobná, zásah opotřebí jen jeden kus (náhodný z těch, které drží, dřív všechny čtyři), oprava podle úrovně řemesla: menší přesnost stačí na plnou opravu.
- Rozhodl Claude: hranice plné opravy 94 % na úrovni 1, o 6 bodů méně za úroveň, 40 % na úrovni 10; pod hranicí se vrátí poměrná část. Kapitola 1 bere celkovou Výrobu. Uložené kusy si nechají staré maximum.
- Robot (seed 0, 15 dní, odvod, výroba každý třetí den): 5 prstenů Odolnosti, přilba i boty, celá výbava drží (přilba 34/48, vesta 72/80), stačila 1 oprava (dřív 10 za 14 dní a rozbitá přilba). Prodáno 64 rudy, 40 neprodaných na konci, zlato 60 → 4, bez dluhu.

**Robot s výrobními dny (11. 12. 2026)**
- Uživatel: robot každý druhý den vyrábí a opravuje (5 prstenů Odolnosti, kožená přilba a boty), rudu prodává až po výrobním dni.
- Výsledek (seed 0, 14 dní, odvod): 5 prstenů hotových za 6 dní (max. energie 14 → 19), přilba vyrobená, 10 oprav, prodáno 76 rudy, odvedeno 81, zlato 60 → 8, bez dluhu. Přilba a rukavice skončily rozbité: usně jsou jen z kůží z bojů (divočák, krysy), na opravy nestačí. Dílny stojí 4 zl za vstup, výrobní den tedy 8 zl.

**Přechod bez energie (11. 12. 2026)**
- Uživatel: přechod mezi částmi mapy (vesnice, les, důl) už nebere energii, jen hodinu.
- Robot (seed 0, 12 dní, rezerva na cestu domů 4 místo 6): s odvodem zlato 60 → 71, prodáno 61 rudy, odvedeno 36, bez dluhu. S poplatkem zlato 60 → 0, poplatky 118 zl, dluh 21. O cenách rozhodne uživatel.

**Civilní důl, přepadení a kořist (10. 12. 2026)**
- Uživatel: v dolech větší a bohatší ložiska (hrdina už těží vysoko), menší šance přepadení, v dole se energie za kroky nebere, z nestvůr má padat kořist (např. kůže z divočáka).
- Rozhodl Claude: výnos civilního dolu 8, 12 a 16 (dřív 2, 3, 4), bohatá žíla o třetinu víc (aspoň 1, kapitola 1 beze změny). Odolnost 12 až 20, 18 až 30, 25 až 40, aby žíla stála 2 až 4 údery při těžbě 7; větší odolnost by dala méně rudy na energii než dřív (robot: 10 energie za 16 rudy). Šance přepadení na čtvrtinu (les 0,01 %, důl 0,006 % za krok); poloviční by první přepadení oddálila jen o 40 %, protože šance roste s kroky.
- Kořist: divočák vždy kančí kůži (nový předmět, Činění 2 ji vyčiní na 2 usně), mlok bylinu 50 % a svítivku 20 %, krtek kámen 60 % a rudu 50 %.
- Robot (seed 0, 12 dní): 43 rudy prodáno, zlato 60 → 6. Brzdí poplatek (počítá se z výnosu všech 6 žil, takže s bohatšími žilami vzrostl, robot stihne 2 žíly) a cesta do dolu (dva přechody po hodině a energii, z 14 energie zbude na těžbu asi 8). Robot nově nezačne žílu, když by mu nezbylo na cestu domů.
- Robot s odvodem (BOT_MINE=tithe, uživatel 11. 12. 2026, seed 0, 12 dní): odvedeno 27 rudy, prodáno 38, zlato 60 → 45, bez dluhu. S poplatkem: poplatky 57 zl, zlato 60 → 6, dluh 9. Odvod vychází líp, ekonomika je ale pořád mírně záporná; o cenách rozhodne uživatel.

**Vydání pro Windows, macOS a web (10. 12. 2026)**
- Uživatel: hra má jít i na MacBooku a na webu. Release má exe pro Windows a univerzální aplikaci pro macOS (čip M i Intel, podepsaná jen lokálně, ne od Applu: první spuštění přes pravé tlačítko → Otevřít). Webová verze běží na GitHub Pages z větve gh-pages (slivam24.github.io/ticho-pod-kelmarem), uložené hry drží prohlížeč.
- Export pro Mac vyžaduje v projektu kompresi textur ETC2/ASTC (pixel art je bezztrátový, vzhled se nemění). Šablona macos.zip se ručně přidala do šablon Godotu 4.7.2.

**Revize map (10. 12. 2026)**
- Uživatel: rozpůlené stromy, svítící prázdná místa, přechody v dolech poznat jen z mapy, koleje nekonzistentní. Mapu zkrášlit, chybějící grafiku nakreslit.
- Rozpůlené stromy: strom 2 × 2 se skládá z dílů podle polohy v bloku, stromy dotčené s posunem o jedno políčko se rozpadly na půlky. Generátor lesa teď klade stromy v mřížce a předem vyhradí místa (domek, tábořiště, kameník, kácení), nic se po stromech nevyklízí.
- Místa ke kácení v lese mají strom (dřív prázdný svítící plácek). Test map hlídá, že každé místo akce stojí na předmětu.
- Přechody v dolech: na buňce přechodu bez ozdoby kreslí stavba mapy schody (všechny doly, i v kapitole 1). Test hlídá, že každý přechod v dole je vidět.
- Koleje v civilním dole jedou jednou souvislou tratí od vstupu k vozíku s jednou odbočkou, vozík stojí na konci trati.
- Vlastní kresby: voda potoka (vlnky, 3 varianty) a travnatá zem lesa (3 varianty), les je zelený a odliší se od udusané hlíny vesnice. Ve vesnici zrušena slepá cestička u východní palisády.

**Oprava po hraní a auditu (10. 12. 2026)**
- Úkol jen na přinesení věcí (bez počítadla) se po přijetí hlásil jako splněný, deník pak místo věcí psal „Vrať se“. Teď je splněný, až hrdina věci má (v batohu nebo v truhle).
- Portrét v dialogu patří mluvčímu, který ho nastavil; jinak zůstával z minulého rozhovoru (u podložky portrét postavy z dolů). Hotový úkol přestane být sledovaný.
- Po kolapsu v civilním dole se ráno před těžbou platí znovu. Nová hra nuluje napětí a kroky venku. Napětí nuluje každý spánek (rozhodl Claude, dřív jen stan). Ve 23:00 už výroba nejde (čas stojí, práce by nic nestála). Starosta vítá nového obyvatele jen poprvé.

**Kapitola 2, robot (10. 12. 2026)**
- Uživatel: robot má dávat průběžné výstupy a jít rozdělit do fází, aby se nemusela pouštět celá kapitola.
- Rozhodl Claude: samostatný `test_playthrough2.gd` nad robotem kapitoly 1 (sdílí chůzi, boje, těžbu a dialogy), fáze podle postupu hrdiny (povolení, úroveň těžby 4 a 7) místo dnů, protože kapitola 2 nemá normu ani pevné dny. Robot odpočívá, když má ráno méně než 12 energie.
- První běh (seed 0, 12 dní): skoro každý den v dole končí kolapsem z únavy. Cesta vesnice → důl stojí 2 hodiny a 2 energie za přechody, žíla asi 5 energie a 2 hodiny, přepadení v lese berou energii. Za den 1 až 2 žíly, zlato kleslo z 60 na 0. Čísla energie a cest čekají na rozhodnutí uživatele.

**Kapitola 2, oblasti civilního dolu (K2-M5, sedmá část, 10. 12. 2026)**
- Podle 9.14 (uživatel): důl má oblasti od úrovně těžby 1 a 7.
- Rozhodl Claude, zatím: tři oblasti jako v kapitole 1 (od úrovně 1, 4 a 7, stejné odolnosti a výnosy). Dosavadní důl je teď oblast 1 (dřív měl hodnoty oblasti 2). Poplatek se platí jednou za den podle nejhlubší oblasti, kam hrdinu pustí, aby se nevyplatilo platit málo a jít hlouběji. Mezi oblastmi se chodí bez hodiny a energie navíc, odvod se počítá z rudy ze všech oblastí při odchodu z dolu.

**Kapitola 2, bylinkářka a kameník za palisádou (K2-M5, šestá část, 10. 12. 2026)**
- Podle 9.3 a 9.13 (uživatel): bylinkářka na kraji lesa, kameník na cestě k dolu, mimo vesnici.
- Rozhodl Claude, zatím: domek bylinkářky stojí v lese u západního okraje (blízko vesnice, ale cesta už stojí čas a energii), kameník u východní cesty k civilnímu dolu. Kotlík a obchod zůstávají stejné. Ve vesnici po domku zbyly dva stromy.

**Kapitola 2, drak a správce v dole (K2-M5, pátá část, 10. 12. 2026)**
- Podle rozhodnutí uživatele (K2-M4): drak mimo boj svítí v dole a ukáže bohatou žílu.
- Rozhodl Claude, zatím: drak zvětší kruh světla o 30 px (jako svítivka) a odkryje všechny bohaté žíly oblasti, i když hrdina nemá Inteligenci +1. Civilní důl je tmavý jako oblast 2 kapitoly 1. Správce Kubát (Villager3) má zatím tři věty, jedna zmíní zával za Dorgana.

**Kapitola 2, civilní důl (K2-M5, čtvrtá část, 10. 12. 2026)**
- Podle 9.14 (uživatel): povolení od starosty, zaplatit nebo odvést polovinu, poplatek z výnosu (40 %), sleva podle reputace, kameny bez odvodu, velmi vzácné nálezy, poslední volba výchozí.
- Rozhodl Claude, zatím: zatím jedna oblast civilního dolu (jako oblast 2 kapitoly 1, výnos 3, 6 žil), vstup přímo z lesa. Volba se dělá jednou za den při vstupu, platí do konce dne. Odvod se bere při odchodu z rudy vytěžené dnes v dole. Drahý kámen je granát, krystal zemní (země je živel dolu). Nálezy se losují na vytěženou žílu (granát 2 %, krystal 1 %, kámen 30 %). Správce dolu Kubát je zatím jen jméno v dialogu u vstupu. Kolaps v civilním dole: probudí se na místě (ve vězení ho nesli strážci). Povolení se ve starostově nabídce objeví až od reputace 10.
- Opraveno: zkušenosti z těžby se při úpravě omylem počítaly jen v civilním dole, test těžby to chytil.

**Kapitola 2, stan a tábořiště (K2-M5, třetí část, 10. 12. 2026)**
- Podle 9.15 (uživatel): stan z Šití a Truhlařství, doplnění 70 až 90 %, stavba 1 energie a 20 minut, sbalení 10 minut, na tábořišti bez přepadení.
- Rozhodl Claude, zatím: rám stanu (4 prkna, Truhlařství 2) a stan (rám, 4 kůže, 4 hadry, Šití 3). Hra si pamatuje nejlepší stan místo kvality každého kusu (stačí jeden). Doplnění 70 % při Normální, ±10 % za stupeň, rozsah 50 až 90 %. Spánek ve stanu vynuluje napětí a nebere bonus postele z prken. Zatím jedno tábořiště v lese, další přijdou s cestou k dolům.

**Kapitola 2, les a přepadení (K2-M5, druhá část, 10. 12. 2026)**
- Podle 9.15 (uživatel): přechod hodina a energie, 100 kroků mimo vesnici = 1 energie, varování při 3, napětí roste s kroky, noc dvakrát, po útěku polovina, HUD bez čísla.
- Rozhodl Claude, zatím: les a potok jsou jedna mapa (potok teče lesem), aby cesta nebyla jen přecházení map. Přírůstek 0,05 % za krok pro celý les (cesta zvlášť zatím ne). Hranice indikátoru 1 % a 3 %. Lesní nepřátelé divočák, potoční mlok (voda) a kamenný krtek (země, Blesk napůl, 4.8), čísla v postavy-a-nestvury. Nepřátelé jen přepadají, na mapě nestojí, proto zatím bez spritů. Noc přidá jednoho nepřítele do skupiny. Dlaždice potoka z Ninja Adventure (TilesetWater, CC0), zatím bez okrajů.

**Kapitola 2, čas podle kroků (K2-M5, první část, 10. 12. 2026)**
- Podle 9.15 (uživatel): den 7:00 až 23:00, 100 kroků = hodina, práce 20 minut za energii, upozornění v 19:00 a 20:00, ve 23:00 odpadnutí.
- Uživatel: otevírací doby z 9.15 odpadají, všichni obyvatelé jsou k zastižení 7:00 až 23:00 (jednodušší).
- Rozhodl Claude, zatím: v 9.15 stojí „ve vesnici a v interiérech chůze energii nestojí, čas ano“ i „interiéry čas nestojí“, platí druhé (chůze v interiéru čas nestojí). Ve 23:00 hrdina odpadne až při dalším kroku, ne uprostřed boje nebo výroby. Za energii v boji se počítá jen to, co hrdina utratil za schopnosti. Kácení stojí 20 minut. Stmívání od 18:00 do plné tmy ve 22:00. Hláška ve 20:00 zatím bez brány a nebezpečí, ty přijdou s palisádou a přepadením.

**Kapitola 2, role ve větvích a Bahno (K2-M4, druhá část, 10. 12. 2026)**
- Rozhodl Claude, zatím: stupeň 2 větve přidá obranu, stupeň 3 hromadný útok, aby body nedávaly jen silnější střelu (4.2). Voda brání proti kouzlům (odolnost 50 % proti živlům), země proti ranám (Obrana +3), obojí na 3 tahy. Ochromení je zpomalení = ztráta dalšího tahu (Zemětřesení při neubránění, Bahno všem). Z kombinací jen Bahno, protože kapitola 2 má jen vodu a zemi. Léčení vody zůstává Léčení z kapitoly 1, léčení spojenců až s drakem v boji (kapitola 3).

**Kapitola 2, šamanská cesta (K2-M4, uživatel 10. 12. 2026)**
- Uživatel: setkání s elementálem ve vizi při meditaci, zkouška jako boj ve vizi „proplést příběhem, něco tam vymysli“, drak zatím jen vyvolat a mluvit.
- Rozhodl Claude, zatím: Valek se zjeví na podložce (průsvitný). Voda: miska ze studny vlastníma rukama. Země: kámen opracovaný hrdinou (váže Kamenictví na šamana). Zkouška: Kamenný stín u pramene pod Kelmarem, pouto z kořenů od někoho, kdo váže duchy (háček k temnému šamanovi, kdo to je, nerozhodnuto). Čísla: Vodní proud 1d6 až 3d6 + Moudrost za 2 až 3 many, Kamenná střela 1d8 až 3d8 + Moudrost za 3 až 4 many, odolnost 10, 20 a 30 %, Kamenný stín 30 životů, Obrana 2, polovina od Blesku. Body stromu zpětně za úrovně (hrdina z kapitoly 1 hned otevře oba stupně). Valkova nabídka posílení je podnabídka a v boji se 6 schopnostmi chybí tlačítko Zpět (vede Esc), jinak by se nevešly na obrazovku.

**Kapitola 2, Alchymie a Kamenictví (uživatel 10. 12. 2026: „tak je nějak vytvoř, co nevíš, rozhodni“)**
- Rozhodl Claude, zatím: bylinkářka bydlí do K2-M5 v domku na kraji vesnice a kameník stojí u zavřené cesty k dolu, protože les ani cesta ještě nejsou. Lekce 10 zl, kamenická sada 30 zl (lepší až s tvrdými kameny). Suroviny prodávají učitelé (byliny a měkký kámen po 3 zl), než půjdou sbírat a těžit. Houbový odvar a svítivkový nálev jsou od kapitoly 2 Alchymie (minihra Kapky), v kapitole 1 zůstávají v peci. Kamenictví vyrábí kamenný amulet, stejný jako odměna z úkolu 3. Postavy: Liduše OldWoman, kameník Hynek OldMan3 (jméno vymyslel Claude).

**Kapitola 2, dřevo a Truhlařství (uživatel 10. 12. 2026: „tak je nějak vytvoř, co nevíš, rozhodni“)**
- Rozhodl Claude, zatím: sekyra jen měděná, v obchodě 25 zl nebo z kovadliny, nemusí být nasazená (slot Zbraň až s holí). Kácení samostatná úroveň s tabulkou Výroby, výnos 1 až 3 dřeva, 1 energie, strom doroste další den. Les chybí (K2-M5), proto 2 stromy ve vesnici. Lekce Truhlařství 10 zl, truhlářská sada 30 zl (lepší sady až s tvrdým dřevem). První nábytek je pohodlná postel (+1 energie), nic silnějšího. Nové minihry zatím převezmou mechaniku stávajících s vlastní nápovědou, aby šlo hrát hned.

**Kapitola 2, strom voleb Výroby (uživatel 10. 12. 2026: „nějak to vymysli a vytvoř, poté doladíme“)**
- Vymyslel Claude, zatím: 3 Pevná ruka / Rychlé ruce, 5 Rychlá práce / Dílenská známost, 7 Mistr řemesla / Zkušený učeň, 9 Mistr dílny / Opravář. Proč: původní kandidáti z plánů (Šetrné zpracování, Kvalita před množstvím, oprava −5 %) se překrývali s Bez odpadu, s Charismou u prodeje a s V3. Volí se v dílně, platí napořád, jen v kapitole 2. Hrdina z kapitoly 1 s Výrobou 5 až 7 volí hned po příchodu dvakrát nebo třikrát.

**Kapitola 2, výztuž (K2-M3, uživatel 10. 12. 2026)**
- Druhý slot materiálu jako výztuž kožených kusů hned se stávajícími surovinami: měděný drát Obrana +1 a Obratnost −1, hadr mana +1 a Obrana −1 (návrh Claude, schválil uživatel), **měděný plát** Obrana +2 a Obratnost −2 (nápad uživatele). Plát ze 2 cihel na kovadlině, Kování 3. Rozhodl Claude, zatím: 1 kus výztuže na kus, varianty jako samostatné řádky v dílně, výztuž jen u kožených kusů. Ozdoba až s jádry.

**Kapitola 2, výroba po řemeslech (K2-M3, první část, 10. 12. 2026)**
- Řemesla Činění, Šití, Kování a Vaření podle pracoviště, převod z Výroby kapitoly 1, plné zkušenosti řemeslu a polovina (nahoru) celkové Výrobě, Zmetek a Špatná 1 zkušenost. Celková Výroba řídí okno miniher a dávky, řemeslo seznam receptů, obtížnost a strop kvality.
- Obtížnost: recept až 6 nad řemeslem, prahy +5 % za úroveň. **Výklad Claude:** „Slabá od 4 nad úrovní zničí suroviny“ platí pro Slabou i horší, jinak by Zmetek dopadl lépe než Slabá.
- Dobrá (Mistrovské dílo) až od úrovně řemesla 6 (6.6). Záporné efekty kvality (Špatná −1, Zmetek −2) platí od kapitoly 2 i pro starší kusy.
- **Rozhodl Claude, zatím:** koželužna a krejčovství jako jedna budova bez postavy na jižní straně vesnice, pec v hostinci, denní vstup jen za zlaťáky (dřevo ve hře ještě není), vstup zdarma za zakázku zatím ne, krb v hájovně umí recepty pece do úrovně 2 (steak, polévka, odvary) zdarma, oprava dá 1 zkušenost řemeslu kusu, Odvar z hřibů a Svítivkový nálev zatím ve Vaření.
- **Velikost kletby:** platí původní návrh z plánů 9.12 (−2 max energie, Moudrost −1, ráno −1 energie). Uživatel 10. 12. 2026 vrátil krátce schválené −1 k vlastnosti zpět.

**Kapitola 2, odpovědi ke zbylým milníkům (uživatel 10. 12. 2026)**
- **Valek** do vesnice nepřijde, hrdina ho vyvolá přes meditační podložku. Maximum many roste jako dnes (lze změnit). Živly kapitoly 2: země a voda.
- **Civilní důl:** čas běží jako všude jinde a platí napětí, útočí krysy. Okolí je několik menších map jako doly.
- **Batohy** (sekce 8) i se zaklínáním lehkosti až v kapitole 3, postih bude pevný. Proč: kapitola 2 je asi trojnásobek kapitoly 1. Kostel zůstává, kněžka nese prokleté kameny.
- **Bylinkářka Liduše Mátová** (jméno vymyslel Claude) učí Alchymii.
- **Finále:** odhalení a útěk starosty, boj s jeho strážci. 100 u starosty je podmínka finále, propuštění až po něm. Strnad je nevinný obětní viník.
- Ostatní doporučení přijata: bez denního stropu zkušeností za Zmetek, hodnota kusu 2 × suroviny, stůl v hájovně zdarma, drak svítí a hledá žíly, krmení v kapitole 3, spojování jader od Kamenictví 6, náboženství podle doporučení (jeden bůh a duchové přírody, přízeň od požehnání a léčení).

**Kapitola 2, stavba přes noc (uživatel 10. 12. 2026: postavit K2-M1 a K2-M2, nerozhodnuté rozhodnout a označit)**
Rozhodl Claude, uživatel vše schválil (10. 12. 2026). Vzhled nových postav se překreslí najednou v K2-M8.
- **Volba kapitoly** je pod „Nová hra“ (Kapitola 1 / Kapitola 2), ne šesté tlačítko úvodního menu. Proč: šest tlačítek se na obrazovku nevešlo.
- **Připravený hrdina kapitoly 2:** úroveň 10, body Moudrost +3, Odolnost +2, Obratnost +2, Síla +1, Inteligence +1, těžba 6, výroba 5, kožená vesta, boty, rukavice a pevný krumpáč, 60 zl, den 24, kapitola 1 vedená jako dohraná. Proč: odpovídá tomu, s čím robot kapitolu 1 dohraje.
- **Konec kapitoly 1** nabízí „Do kapitoly 2“, „Hrát dál“ (zůstat ve vězení) a „Ukončit“.
- **Jména:** starosta Ambrož Kalina, Eliška Strnadová (Strnadova dcera, obchod), kovář Bořek. Vzhled z Ninja Adventure: Noble, Woman, Hunter, Strnad Villager4 (dřív vybrané Master, OldMan2 a Villager jsou základem Valka, Dorgana a hrdiny).
- **Rozvržení vesnice** (docs/mapa-vesnice.md): obchod, radnice a hostinec na severu, náves se studnou, hájovna a kovárna na jihu, cesta západ–východ. Venkovní grafika zatím z nádvoří.
- **Jídlo v hostinci 3 zl,** jednou denně jako snídaně ve vězení. Události u jídla a ranní události vězňů ve vesnici nejsou.
- **Hlášení:** okna po 3 dnech od příchodu, hlásit jde kdykoli v okně, jednou. Platba se strhne sama ráno za včerejšek, s dluhem se nové platby přidávají k dluhu.
- **Úkoly radnice:** Střecha hájovny (4 hadry, 1 vyčiněná kůže) a Rumpál na návsi (2 měděné dráty, 1 měděná cihla). Eliška proto prodává vyčiněnou kůži (8), měděný drát (3) a měděnou cihlu (6).
- **Obchodníci:** +1 za každých 20 zl obratu u Elišky, nejvýš +2 za den. Ceny v obchodě se ve vesnici řídí reputací u obchodníků.
- **Zakázky:** kovář (2 hadrové rukavice, pak prsten Síly) pro výrobce, Strnad (kožené boty, pak 2 čepice) pro obchodníky. Vězeňské zakázky ve vesnici nejsou a rozpracované při přechodu skončí.
- **Truhla** zatím jen pro předměty (ne kusy vybavení a úkolové věci), prodej z truhly až s dalším milníkem. Kovárna zatím bez poplatku.
- **Odměny reputace ve vesnici** jsou skupiny v Reputation (mayor, crafters, merchants, priest, farmers), Charisma je zesiluje jako ve vězení.

**Kapitola 2, výroba (uživatel 10. 12. 2026)**
- Celková Výroba má vlastní zkušenosti: každá výroba dá plné zkušenosti podkategorii a polovinu celkové Výrobě. Proč: celková pak neklesne, když hráč odemkne nový obor (místo průměru z návrhu).
- Nová podkategorie (Alchymie, Kamenictví, Truhlařství) začíná od úrovně 1. Jde to díky vlastním zkušenostem celkové Výroby.
- Recepty mají tři sloty materiálu (hlavní, výztuž, ozdoba).
- Strop kvality jen podle úrovně podkategorie a pracoviště, materiál mění statistiky, ne strop.
- Vaření a Alchymie jsou dvě podkategorie vedle sebe.
- Obtížnost receptu nad úrovní posouvá prahy o 5 % za bod (místo 8 %). Výsledek Slabá u receptu od 4 nad úrovní zničí suroviny.
- Šamanská hůl až v kapitole 3. Štěpení (Kamenictví) na Moudrost. Činidla jen rozšiřují okno minihry. Názvy tierů (bronz, silná kůže, plátno, vlna, hedvábí) zůstávají.

**Kapitola 2, přechod (uživatel 10. 12. 2026)**
- Kapitola 2 jde hrát po kapitole 1 se stejným hrdinou i samostatně z menu („Začít kapitolou 2“ s připraveným hrdinou, pro testery a robota).
- Hrdina si odnese vše kromě úkolových věcí: úroveň, vlastnosti, výrobu (převedenou na podkategorie, 7.3 v plánech), vybavení, batoh a zlaťáky.
- Příbytek je opuštěná hájovna zdarma, opravy jsou první drobné úkoly. Starostovi se ale odvádí 5 zlatých denně, prvních 5 dní zdarma.
- Truhla v příbytku má 40 míst.
- Platba starostovi: když hrdina nemá, částka jde do dluhu a za každý den dluhu −1 reputace u starosty, jiný trest není.
- Hlášení u starosty každé 3 dny (platí se při něm i dluh), zameškané −2 reputace u starosty.
- Reputace vesnice je prostý průměr pěti skupin. V jádru vesnice (K2-M2) se zapnou tři: starosta, výrobci, obchodníci.

**Rozhovory pro Moudrost a Inteligenci 10. 12. 2026** (uživatel zadal, obsah a hranice Claude)
- Pět voleb při odevzdání úkolů, které vidí jen hrdina s vlastností na hranici (Š1, Š4, Š5 Moudrost +4/+5/+6, balík Inteligence +2, Hlášení o škůdcích Inteligence +3). Dají kus příběhu a +1 zkušenost. Proč hranice místo hodu: specializaci má hráč pocítit jistě (zásada z 7. 12.). Proč volba a ne věta navíc: hráč ví, že ji má díky vlastnosti.
- Podkategorie výroby až od kapitoly 2, kapitola 1 se nemění (uživatel).

**Audit 10. 12. 2026** (uživatel: „oprav vše“)
- Valek propustí jen jednou (značka u úkolu Krysí hnízdo, ukládá se). Dřív se po „Hrát dál“ konec přehrával při každém rozhovoru a Valek nedával vedlejší úkoly ani odpovědi z úvodu.
- Když k propuštění něco chybí: rozpracovaný úkol u Valka má přednost, nový Valek nabídne po výčtu, co chybí. Proč: výčet dřív blokoval Podpěry a Hlášení o škůdcích, které zvedají důvěru stráží potřebnou k propuštění.
- Dva testy občas selhávaly náhodou (Úder mine, Dorgan nabídl zakázku), teď jsou pevné.

**Zbylé úkolové věci 10. 12. 2026** (uživatel: „oprav to“)
- Po dokončení úkolu zmizí z batohu úkolové věci, které úkol spotřebovává, i když se vyřešil alternativou. Totéž po načtení hry. Proč: u Nemocného spoluvězně zůstala bylinka, když hrdina úkol vyřešil Inteligencí nebo odvarem, a nešlo s ní nic dělat. Ostatní úkoly to nemají (Dorganův krumpáč se při nalezení rovnou odevzdá, balík a střepy alternativu bez předmětu nemají). Tichý kámen a zlomek pečeti zůstávají (spotřebuje je jiný úkol, nebo jsou památka).

**Krumpáče nezničitelné 10. 12. 2026** (uživatel)
- Žádný krumpáč nemá odolnost, neopotřebí se těžbou ani Úderem a neopravuje se. Platí už v kapitole 1. Krumpáč ze starší uložené hry se při načtení stane nezničitelným. Nahrazuje odolnost 80 a 120 z 9. 12. 2026. Proč: plán na další kapitoly počítá s nezničitelnými krumpáči a sekerami, opotřebení nástroje jen nutilo kupovat druhý.

**Hodnoty kusů podle vzorce 9. 12. 2026** (uživatel: „sjednotit“, hodnoty surovin Claude)
- Hodnota kusu = 2 × hodnota surovin z receptu: hadr 1, vyčiněná kůže 4, drát 1,5. Změny: boty 15 → 24, čapka 6 → 8, kožené rukavice 18 → 16, vesta 36 → 40, prsten Strážce a Many 15 → 12. Proč: boty a přilba ze stejných 3 kůží měly různou hodnotu; kůže 4 zachová přilbu i Pevnou vestu. Shodu s recepty hlídá test_orders.

**Hlavní brána a nový konec 9. 12. 2026** (uživatel: „vše zapracuj“, podrobnosti Claude)
- Věznice má hlavní bránu na západní zdi nádvoří s vrátnicí a stráží, celou kapitolu zavřenou. Proč: dřív nebylo jasné, jak se hrdina do věznice dostal; hlavní brána to vysvětluje (přivezli ho vozem) a je cestou ven při propuštění.
- Stará chodba za hnízdem (průvan) nahrazena závalem. Valek už nemluví o útěku, oznámí propuštění na zkušební dobu v Dolním Brodu, starosta podává hlášení. Proč: útěk nebude a chodba ven by svedla k otázce, proč jí neutéct.
- Při odchodu se u brány rozloučí Dorgan (háček na přejímku v kapitole 2). Mapa „Před bránou“ pro začátek kapitoly 2 zatím ne, kapitola 2 ještě není.
- Úvodní scéna se světly před probuzením (uživatel, repliky Claude).
- Inteligence +2 a Moudrost +5 přidají Valkovi při propuštění věty navíc (obkreslený podpis, duch). Hranice Claude: Inteligence začíná na 0, Moudrost na +3. Proč jen věty a ne volby: první ochutnávka, víc obsahu přijde s kapitolou 2.
- Stráž u hlavní brány mluví podle důvěry stráží (pod 0, do +29, od +30).

**Krumpáče a zlato 9. 12. 2026** (uživatel)
- Krumpáče mají dvojnásobnou odolnost: Pevný a Krumpáč z minulosti 80, Mistrovský 120 (dřív 40 a 60). Proč: Pevný se v pokusném běhu rozbil za 9 dní a robot kupoval druhý.
- Robot nekupuje lektvary, zlaťáky dává na lepší krumpáč. Pokus: bosse porazil napoprvé i bez lektvarů (kapitola 22., 27. a 23. den), lektvary mu braly skoro všechno zlato. Zjištění: i tak má během kapitoly jen 12 až 77 zl, Pevný krumpáč (100 zl) koupí 12. až 17. den, Mistrovský (300 zl) nikdy.

**Obrana i proti kouzlům, robot loví 9. 12. 2026** (uživatel zadal, čísla Claude)
- Obrana ubírá poškození i z Blesku a Bouře (uživatel: krysí kůže chrání i před kouzlem). Nahrazuje „magie Obranu ignoruje“ z téhož dne. Kouzla se nezesilují: hráč, který dává body do Moudrosti, má poškození dost (simulace: strážci 93 %, dungeon úroveň 10 89 %), slabší hráč si vyrobí prsteny Moudrosti (uživatel).
- Robot: body střídavě do Moudrosti, Inteligence a Odolnosti (dřív do nejnižší, takže Moudrost skoro nerostla). Do Blesku 20 % energie do výroby a 6 rud nad normu na prsteny. S Bleskem natěží normu + 30 %, loví krysy v oblasti 1, dokud nespotřebuje asi 75 % energie, zbytek dá do výroby (uživatel). Prsteny Moudrosti do volného slotu nebo místo prstenu Odolnosti.
- Výsledek, semínka 1 až 3: kapitola 29., 26. a 23. den, 66 až 89 soubojů, Výroba 5 až 7, semínko s prsteny Moudrosti (+11) porazí bosse napoprvé.
- Test vyvážení: simulovaný hrdina nosí prsteny Odolnosti a Výdrže jako robot, pásma dungeonu posunutá podle robota (uživatel): úroveň 7 od 5 %, úroveň 10 od 50 %; test dungeonu úroveň 7 od 70 %, úroveň 5 bez bodů od 15 %.

**Načtení hry ztrácelo výbavu, robot po úsecích 9. 12. 2026**
- Oprava (Claude): po načtení uložené hry (i Pokračovat) hráč přišel o všechnu výbavu, protože načtení hrdiny výbavu znovu vynulovalo. Chyba od začátku, našel ji robot po úsecích. Test v test_save.
- Robot po úsecích (uživatel navrhl): každý 5. den uloží stav, `tests/bot_parallel.sh` z každého stavu souběžně odehraje 5 dní (3 semínka: 72 s proti 209 s celého běhu). Úsek začíná ze stavu minulého běhu, takže ukazuje vliv změny na každé období zvlášť; celkový počet dní dál dává celý běh.
- Z auditu (Claude): rozpis Obrany bez zbroje ukazuje Základ 0, těžbu pro hrdinu skládá jedna funkce (Help.mining_for_hero), test hlídá, že těžba počítá Sílu od počáteční hodnoty z hero.gd.

**Robot vyrábí 9. 12. 2026** (uživatel zadal, postup Claude)
- Robot si nechá 10 % energie na výrobu (uživatel). Pořadí: 3 cihly pro Podpěry, úkoly stopy V u Lubora, oprava nasazené zbroje pod polovinou, houbová polévka do zásoby, kožená zbroj, činění kožichů. Bez kožichů cihly, drát a prsteny Odolnosti (uživatel). Ve dny s dungeonem vyrábí ráno, protože po prohře večer nebývá. Na bosse jde nejvýš každý druhý den (uživatel).
- Každé ráno snídaně, meditace a vlastní houbová polévka (uživatel). Rychlejší Výroba 2 (uživatel): úkoly V a lekce u Lubora do Výroby 3, Výroba 2 do 5. dne (dřív kolem 18.).
- Výsledek, semínka 1 až 3: kapitola 24., 30. a 22. den (bez výroby 30 až 54 dní), Obrana kolem 20. dne 4 až 6, Odolnost +4 až +5. Chyby robota po cestě: cihly hned tažené na drát, takže Podpěry stály, a rozbitá zbroj se po prohře s bossem neopravila.

**Síla 9. 12. 2026** (uživatel)
- Úder do ložiska +1 za každý bod Síly nad počáteční +1 (dřív za 2 body). Proč: Síla byla nejslabší vlastnost, Úder v boji je schválně slabý (bez šamanských schopností se vězeň krysám vyhýbá), takže Síla dostala jasnou roli horníka. Počáteční Síla dál nic nepřidává, aby se nezrychlila těžba všem.

**Těžba, ruda a nový útok 9. 12. 2026** (uživatel zadal, čísla Claude)
- Ložiska větší: oblast 2 odolnost 7 až 13 (dřív 5 až 10), oblast 3 12 až 20 (dřív 8 až 13). Výnos 2, 3, 4 (dřív 3, 4, 5). Síla úderu může přesáhnout těžbu 10, takže Mistrovský krumpáč pomáhá i na konci. Proč: s dobrým krumpáčem padalo všechno na jeden úder a zlepšování nebylo cítit, ruda vydělávala moc.
- Norma zůstává 2 × úroveň těžby (uživatel): hráč má i snídani, meditaci a houbovou polévku. Test vyvážení proto počítá s 18 energiemi denně.
- Výkup rudy: Grim 1 zl, s reputací (dvojnásobně) a Charismou (+5 % za bod) nejvýš 2 zl. Pištík vždy 2 zl. Proč: ruda přes Pištíka vydělávala víc než výroba (až 16 zl za energii) a lektvar energie se vyplácel.
- Inteligence rozšiřuje zelenou zónu (+2 % za bod), Síla jen sílu úderu (uživatel).
- Útok: zásah Inteligencí proti 11 + Obratnost cíle, úhyb Obratností (5 až 25 %), Obrana ubírá poškození, nejvýš polovinu (uživatel navrhl, základ 11 a Úder −3 vybral Claude simulací). Mrštnost krys (postih k zásahu rušený Inteligencí) zahozena, protože se stejné hodnoty vyrušily a hrdinu výrazně oslabila.
- Simulace soubojů teď počítá s běžnou zbrojí podle úrovně (Obrana 0, 1, 5, 6, 8), protože bez ní nová Obrana nic nedělá. Robot dává body do nejnižší z Moudrosti, Odolnosti a Inteligence.

**Test vyvážení 9. 12. 2026** (uživatel: „Rychlé testy 1–4“, pásma Claude)
- `tests/test_balance.gd`: koupit a prodat zpět je vždy ztráta (každá reputace), marže 2× po slevách, koupit hadry, vyrobit a prodat nevydělá ani s Dobrou kvalitou, maximální reputací a Charismou 10, rozebrání vrátí méně. Souboje: hrdina bez výbavy, body a tahy jako robot, 400 bojů. Norma: průměrný hráč (úder nejvýš 15 % lišty od středu), nejhlubší přístupná oblast, nejvýš 60 % z 12 energie.
- Lektvary zdraženy (uživatel: „zdraž prodej, nezlevňuj výkup“): léčivý 20 → 32 zl, energie a many 15 → 21 zl, výkup zůstává 10 a 7. Nejnižší ceny, kdy po plné slevě platí marže 2× (24 proti 12, 16 proti 8). Nahrazuje ceny ze 4. 12. 2026.
- Simulovaný hrdina je bez výbavy schválně (uživatel): čísla se drží nízko, aby byl vliv výbavy hodně znát.
- Zjištění: Krysí matka sama je i bez Bouře na úrovni 7 snadná (99 %), těžká je cesta přes strážce (úroveň 7 s Bouří 22 %, úroveň 10 83 %, bez výbavy). Rukavice z hadrů se při Charismě 10 prodají přesně za cenu hadrů (6 zl), od Charismy 14 by vydělaly.

**Audit 9. 12. 2026** (opravy Claude, uživatel schválil)
- Kořist, nálezy, ruda a odměny přeplní plný batoh místo tiché ztráty (hra přitom napsala „Našel jsi…“, houba se zapsala jako sebraná). Nákup ocasu u Pištíka s plným batohem nic nestrhne. Upozornění před rozebráním platí jen do zavření dílny.

**Z hraní uživatele** (dohráno 15. den, úroveň 10 už 13. den; robot 22 až 28 dní)
- Předák s tebou chce mluvit: první řádek HUD, když má Valek nový úkol (uživatel). Proč: hráč nemusí chodit ráno a večer do kanceláře kontrolovat nabídky. Jen předák, ostatní postavy mají vykřičník.
- Večer ticha jde splnit i po ranní meditaci (uživatel: zbytečná podmínka). Meditace se tím nezdvojí, energii a manu dá jen jednou denně.

**Robot: průběžné hlášení a pevná náhoda** (uživatel navrhl hlášení, Claude náhodu)
- Každé páté ráno vypíše úroveň, těžbu, výrobu, splněné úkoly, zlato, rudu, reputaci, souboje, kolapsy a pokusy o bosse.
- Boje, těžba, výroba a rozmístění krys mají pevné semínko. Proč: stejná verze dřív vycházela 20 až 76 dní (boss 1 až 53 pokusů), změny šly porovnat jen náhodou. Teď dva běhy dají totéž, s dnešními změnami 22 dní.
- Jiný průběh: proměnná BOT_SEED. Šest semínek ukázalo chybu robota (uživatel si všiml, že ostatní bosse porazí napoprvé): po prohře šel další ráno znovu zraněný a bez lektvarů, protože prohra ukončí den dřív, než dojde k obchodníkovi a do postele (38 a 70 pokusů). Teď jde na bosse jen s aspoň 80 % životů, jinak těží. Výsledek 22 až 28 dní, boss na 1. nebo 2. pokus. Kolaps cestou (přesun k posteli) robot dřív hlásil jako chybu cesty.

**Levnější ruda** (uživatel: „sniž cenu rudy a uvidíme“): výkup u Grima 2 → 1 zl, u Pištíka 3 → 2 zl (od vězňů +30 4 → 3). Proč: Mistrovský krumpáč šel koupit už 10. den. Reputace u stráží výkup rudy po zaokrouhlení nemění. Původní důvod pro 2 zl (1 by prodej zbavil smyslu) se ověří hrou. S rudou zlevnilo, co z ní vychází (uživatel): prsten 24 → 12 (Strážce a Many 30 → 15), Pevná vesta 60 → 54 (drát), 3 cihly od Lubora 15 → 8 zl, Jirkovy 3 rudy 6 → 3 zl. Odměny úkolů a ceny u Grima zůstaly, z rudy se nepočítají.

**Připomínky z hraní** (uživatel)
- Krumpáče kreslené nastojato s hroty na obou stranách, vězeňská košile s krátkými rukávy a pruhy. Proč: krumpáče vypadaly jako kosa.
- Záře je slabý obrys přímo kolem obrázku věci, ne čtverec. Postel v ubikaci měla místo o políčko vedle.
- Věc na zemi jde sebrat i ze svého nebo sousedního políčka. Počet hub zůstává (uživatel: snížení na jednu na patro vzal zpět).
- Splněný úkol jde odevzdat kdykoli, i Š a V. Proč: střep šel odevzdat jen večer a hra to neřekla.
- Opravené chyby: zakázka po odevzdání dál visela v HUD, volby v dialogu zajížděly pod portrét, dlouhé skládané řádky (odměny, popis úkolu) přetékaly z okna, nadpis opravy přetékal do popisu, na mapě se překrývaly popisky širokého přechodu. Jehla při šití míří hrotem na místo stehu. Test textů nově hlídá i překryv textů a portrétu.
- HUD úkolů menší: jen sledovaný úkol malým písmem a počet dalších, seznam na J úzký podle obsahu (Claude, uživatel zadal „vymysli s tím něco“).

**Opravy po auditu kódu** (uživatel: opravit)
- Úkolové věci nezabírají místo v batohu. Proč: s plným batohem se střep, Tichý kámen nebo balík ztratily a úkol (i propuštění) nešel dokončit.
- Energie nad maximem má jedno pravidlo: snídaně, jídlo i meditace přidávají nad maximum do spánku a načtení hry ji nechá. Proč: meditace po snídani energii nepřidala, ale ubrala, a načtení ořízlo energii na maximum + 2.
- Výroba nezačne, když se výrobek do plného batohu nevejde. Proč: suroviny a energie se spotřebovaly a výrobek se ztratil.

**Správa podkladů** (uživatel)
- Podklady v `docs/` udržuje Claude Code podle hry, Claude Project už není zdroj pravdy. `dalsi-plany.md` píše uživatel, Claude z něj jen odebírá zapracované body.
- Zastaralé podklady se smějí zkrátit, ale zůstane, co se rozhodlo a proč. Proč: dokumenty mají popisovat hru, jaká je, deník vysvětlovat, jak k tomu došlo. Zkráceny všechny podklady. Mapa odkazuje na `data/maps` místo kopie ASCII plánků (rozcházely se s hrou), role postav jsou v příběhu, vzhled a nestvůry v postavy-a-nestvury, roadmapa jen s tím, co zbývá.

**Pracoviště, dílna celý den, interiéry, záře**
- Dílna je od dne 2 otevřená celý den, Lubor v ní celý den (uživatel). Proč: hráč sám volí, jestli energii dá ráno do výroby, nebo do dolů.
- Výroba po pracovištích: káď a rám, šicí stůl, výheň, kovadlina, pec (vaření z ubikace sem), pracovní stůl hrdiny (opravy, zakázky); u Lubora opravy za zlaťáky a lekce (obsah Claude). Pracoviště se v kapitole 1 nevylepšují (uživatel).
- Šipka k dalšímu pracovišti po kroku, vypínatelná v Nastavení.
- Interiéry překreslené vlastní sadou dlaždic (uživatel: byly chudé a nudné).
- Žlutá pulzující záře kolem věcí, se kterými jde něco dělat (uživatel). Proč: hráč nepoznal, co je jen nábytek.

**Odpovědi na další plány** (uživatel, čísla Claude)
- Specializace nemusí být důležitá, ale má být cítit: kontroly vlastností 11 až 14, vlastnosti v minihrách (+2 % okna za bod), bonusy po kroku výroby, Charisma u zakázek a reputace (+10 % zisku za bod, ztráty ne).
- Alternativní řešení úkolů 1 až 7 přes kontroly vlastností nebo zlaťáky. Alternativy Š1, Š2 a Š4 se nedělají, nic by neušetřily. Proč alternativy: neúspěch nemá zavřít cestu, jen něco stát.
- Volby schopností v těžbě a výrobě až v kapitole 2, s drahým lektvarem na změnu. Proč: hráče uzavřou, v kapitole 1 by to bylo brzy.
- Dávky ve výrobě: jako hlídač stačí užší okno, denní strop ne.
- Balík strážím nezavře černý trh navždy: Pištík neobchoduje, dokud vězni nestoupnou o 20.
- Houby jen sběrné, na volné podlaze, každý den jinde (dekorativní houby zmizely, pletly se). Recepty z hub, Lepší polévka (snídaně +3).
- Krumpáč přidá Sílu při Úderu (Pevný +1, Mistrovský +2). Nahrazuje nikdy nezavedený bonus k zásahu.
- Jméno z pečeti Orlan Vesk, správce Horní celnice (Claude). Proč: háček na kapitolu 2, v kapitole 1 ho hrdina nepotká.

## 2026-12-06

**Vyvážení po prvním dohrání** (uživatel)
- Životy 8 + Odolnost + 7 za úroveň. Nahrazuje d8 (5 + Odolnost za úroveň). Proč: s body do Odolnosti měl hrdina na úrovni 7 asi 130 životů.
- Krysí matka 40 životů (dřív 30) a cesta přes dvě dvojice strážců. Proč: hráč ji na úrovni 7 porazil moc snadno.
- Vlastnosti po celých bodech (bod za úroveň i z vybavení = +1 hned), bez stropu. Nahrazuje dílčí body (4 = +1) a strop +5. Proč: růst nebyl cítit.
- Krumpáče zvyšují těžbu při kopání (Pevný +1, Mistrovský +3), ne pro vstup do oblastí a normu (Claude).

**Jídlo: dvě jídla denně** (uživatel)
- Snídaně zdarma ráno a nejvýš jedno další jídlo z batohu, jinak Hladový.
- Těžký žaludek nejdřív zrušen (složitý obal na pár bodů energie), pak vrácen jako jednorázová ztráta energie ráno po špatném steaku. Proč: aby se jídlo nedalo kupovat jako levná energie a špatný steak něco stál.

**Úpravy po hraní** (uživatel, podrobnosti Claude)
- Jedno menu se záložkami, sledovaný úkol se šipkou, mapa místa, porovnání vybavení, rychlé lektvary, vykřičníky nad postavami, nový úkol jako okno, zvuky, souboj s čísly zásahů, gamepad všude.
- Události přes den (doly 10 %, nádvoří 15 %, nejvýš jedna). Proč: den byl jednotvárný.
- Nové prsteny (Havířský, ochrany, many) a vlastní ikony.
- Záložka Staty a šablona popisu předmětu. Proč: těžba a výroba nebyly vidět nikde, čísla v textech se rozcházela s daty.
- Test test_text_fit. Proč: texty přetékaly, písmo je proporcionální, počet znaků nestačí.
- Obrázky k minihrám (kůže, výheň, drát...). Proč: abstraktní minihry hráč nespojil s tím, co vyrábí.
- Šamanská místa nestojí energii. Kolaps vysvětlí dialog, stráže hrdinu odnesou do ubikace.
- Plynulý přechod dne a noci a ladicí klávesy se nedělají (uživatel).

**Ukládání a název**
- Úvodní menu, jedna ranní a tři ruční pozice, ručně jen v ubikaci (Claude). Nahrazuje ukládání F5 kdekoli.
- Hra se jmenuje Ticho pod Kelmarem, repo je veřejné (uživatel). Proč: vlastní svět (hory Kelmaru, duch ticha) a sdílení odkazu na exe.

**Grafika a vzhled postav** (uživatel, podrobnosti v postavy-a-nestvury)
- Postavy dostaly rasy a vlastní úpravy z balíčku: Valek ork, Dorgan, Grim a Lubor trpaslíci, Hruboš skřet, Pištík goblin v kukle, Hanuš půlčík. Proč: odlišit postavy a připravit další kapitoly.
- Šamanský plášť po Š3 (slot Plášť, mana +3, Moudrost +1, nezničitelný) (uživatel zadal, podrobnosti Claude).
- Střídmější výzdoba nádvoří a dolů (asi pětina) a bohatá ložiska (+1 ruda). Proč: mapy byly přeplácané.
- Více krys: 3, 5, 6 skupin podle oblasti, náhodná místa při každém vstupu (uživatel). Proč: robot krysy skoro vždy obešel (6 soubojů za kapitolu).
- Tilesety skládá `tools/build_tiles.gd` z balíčku a vlastních kreseb, mapy jsou textové soubory v `data/maps` (Claude). Proč: mapy jde měnit bez editoru a z textu se generují scény.
- Rozvrh postav podle části dne (ráno do odevzdání normy, večer po něm), osvětlení podle oblasti (Claude).

## 2026-12-05

**Energie jako hlavní zdroj** (uživatel)
- Energie nahrazuje čas, stojí ji vše: těžba, boj, výroba (1 za krok). Proč: den nemá hodiny a limit dne má dávat energie. Dřív byla výroba zdarma.
- Energie 10 + Odolnost, Prsten vytrvalosti +1 (nejvýš 2). Proč: vězeň nemá mít v 10. dni vše vyrobeno.
- Ložiska i nepřátelé se obnoví při každém vstupu do oblasti. Nahrazuje obnovu další den. Proč: limit má dávat energie, ne mapa.

**Pět schopností** (uživatel, čísla Claude)
- Úder, Léčení, Blesk, Meditace, Bouře, do boje čtyři. Nahrazuje osm schopností dvou duchů se stupni. Proč: méně, ale každá s jasnou rolí a skutečná volba čtyř z pěti.
- Úder silný, drahý (2 energie), špatně trefuje. Bouře od úrovně 5 po 10 Blescích. Proč: Bouře je odměna za používání ducha blesků a přijde těsně před dungeonem.

**Zvrat: hrdina není šaman** (uživatel, obsah Claude)
- Začíná jen s Úderem, Valek je tajný šaman a učí ho v úkolech Š1 až Š5. Šeptající žíla v oblasti 1 hrdinu k Valkovi zavede.
- Nejvýš 1 nepřítel do Blesku (Š2), ne do Léčení (Claude). Proč: Léčení nezabíjí, dvě krysy by zůstaly stejně drahé.
- První krysa zůstává ve dni 2, místo toho útěk podle nepřítele (krysa 5, velká 10, strážce 12, Matka 14) a Jirkova rada. Nahrazuje jednotný útěk 10. Proč: před krysou se musí dát spolehlivě utéct.
- Ocasy odevzdává Grim s normou, ne Valek.

**Výroba, těžba, inventář** (uživatel, čísla Claude; podrobnosti v inventar-a-vyroba)
- Ruda je měď, krumpáče se jen kupují. Kůže a měď se zpracovávají v řetězci, každý krok má minihru. Vybavení se opotřebovává a opravuje. Kvalita o 10 stupních, v kapitole 1 nejvýš Normální (od 7. 12. Dobrá jako bonus).
- Těžba přepracována: ložisko má odolnost (3 až 8, 5 až 10, 8 až 13, napoprvé dvojnásobek, uživatel snížil), úder ubere podle zásahu, výnos 3, 4, 5. Nahrazuje 3 údery na žílu a kusy za zásah. Proč: těžba byla moc rychlá a růst úrovně nebyl vidět.
- Křivka zkušeností těžby na polovinu (10, 30 až 450). Proč: těžba 4 a 7 se nestíhala včas a oblast 3 by hráč skoro neviděl.
- Norma 2 × úroveň těžby (pracovně). Nahrazuje 1 ×.
- Prodej vyrobených kusů levně, zakázky s limitem a reputací, vaření z krysího masa, kamarád Jirka a hlad. Proč zakázky: ztráta stejná jako zisk, aby výroba nebyla farma reputace.
- Kožich z krysy 50 %, z velké vždy. Proč: kůže byla moc vzácná (přilba by chtěla asi 20 krys).
- Mistr Lubor Šik a dílna, stopa V1 až V5 a lekce za zlaťáky (uživatel zadal, obsah Claude). Opravy se přesunuly od Grima k Luborovi.
- Nápověda k vlastnostem, vybavení a schopnostem v menu s čísly pro aktuální postavu (uživatel).

**Příběh a struktura**
- Spouštěče úkolů: den je jen nejdřívější podmínka, další úkol řetězu přijde po dokončení předchozího (uživatel). Nejvýš jeden nový hlavní a jeden mistrovský úkol za den. Proč: úkoly se nesměly dát všechny hned.
- Úkoly 6 až 8 (Podpěry, Hlášení o škůdcích, Stopa po předchozím vězni), tři oblasti dolů s Krysím strážcem, úvod v kanceláři a Jirkova prohlídka (Claude).
- Š3 je jeden večer s příběhem o šamanech (uživatel). Nahrazuje tři večery meditace.
- Alternativy podmínek úkolů za zlaťáky (uživatel, čísla Claude). Proč: zlato nahrazuje energii a čas.
- Délka kapitoly 18 až 22 dní, klidně i 30 (uživatel).
- Mapa věznice a dolů podrobně v mapa-tabora-a-dolu (uživatel zadal, obsah Claude). Rozpory v podkladech řeší Claude, platí novější (uživatel).
- [OTEVŘENÉ] Měď: uživatel soudí, že se těží moc. Výnos se zatím nemění.

## 2026-12-04

- **Grafika:** balíček Ninja Adventure (uživatel). Proč: nejblíž Pokémonům, 16 × 16, portréty, hudba a zvuky v jednom; jeskynní CC0 balíčky jsou z boku. Co chybí, nakreslí Claude (uživatel). Proč: generátory jsou zdarma jen na pár obrázků a styl nesedí.
- **Hudba a zvuky** ze stejného balíčku (Claude). Proč: CC0 a stejný styl, věznice smutná skladba.
- **Čitelnost:** text v plném rozlišení okna, hra zůstává 320 × 180 (Claude). Proč: ostrý text bez přestavby obrazovek.
- **Kořist a ranní události:** ocasy pro stráže, kožichy, šest ranních událostí (ocasy uživatel, události Claude). Proč: robot dohrál kapitolu za 112 dní a +40 u vězňů nešlo vůbec, potom za 41 dní.
- **Konec kapitoly:** propouští Valek po úkolu 5, chodba ven za hnízdem (9. 12. 2026 nahrazena závalem a hlavní branou) a složka s pečetí jako háček, pak „Hrát dál“ (Claude). Proč: kapitola 2 zatím není.
- **Úkol 5 a dungeon:** Krysí hnízdo v tunelu, tři místnosti a Krysí matka (síla podle Goblin Boss) (Claude). Proč úkol 5: cílem kapitoly je projít dungeon.
- **Úkoly 1 až 4**, Jirka Smola a Hanuš Brt (Claude).
- **Den a ekonomika** (Claude): den bez hodin (proč: limit dává energie, hodiny by přidaly zbytečný tlak), spánek doplní vše, kolaps doplní nejvýš na polovinu, prohra = kolaps a krysa ukradne polovinu nesené rudy (citelné, ne zničující), norma celá najednou u Grima, určená ráno (cíl během dne neuteče), prodat jen přebytek (hráč si omylem neprodá normu), zásoba bez limitu, výkup rudy 2 zl, léčivý lektvar 20 zl, lektvary energie a many 15 zl, start s 0 zl.
- **Reputace ve hře** (Claude): stupeň = reputace / 10 s hláškou, „občas“ = 50 % (proč: jedna šance se snadno pamatuje), konkrétní ranní a jídelní události.
- **Minihra těžby** (Claude): zóna 10 → 25 %, ukazatel 1,0 → 1,6 s, Síla +2 % zóny (vlastnost je vidět na liště), krysa 5 % + 20 % za chybu (dobrá těžba je skoro bezpečná), úder bez časového limitu (bez stresu).

## 2026-12-03

- **Základ:** Godot 4 (zdarma, 2D, dobře se vyvíjí s Claude Code), GDScript, čeština v překladové tabulce, Windows, klávesnice i gamepad, dlaždice 16 × 16 a 320 × 180 (velikost Pokémonů, většiny free balíčků a méně práce s vlastní grafikou). Vše zdarma. Hra po kapitolách, první v dolech.
- **Svět a příběh:** vlastní fantasy svět, isekai, hrdina Tomáš Varn (jen jméno těla), šaman. Názvy (Kelmar, Kamenná brána, Doly Zlomené žíly, Dolní Brod) a postavy (Valek, Grim, Dorgan, Hruboš, Pištík). Konec podmíněným propuštěním, ne útěkem.
- **Boj:** tahový jako Pokémoni, čtyři schopnosti do boje, tři ceny (energie, mana, cooldown), stavěný pro skupiny. Iniciativa d20 + Obratnost (podle SRD). Krysa zesílená oproti SRD (4 životy), aby boj měl co ukázat.
- **Staty z D&D SRD**, zmenšená čísla: šest vlastností (hráč vidí modifikátor), počáteční „bojový šaman“ (Moudrost +3, Odolnost +2, Obratnost +2, Síla +1), tabulka zkušeností 5 až 225 (úroveň 10 dosažitelná), energie 10 + Odolnost bez růstu s úrovní (šetření platí celou kapitolu).
- **Reputace:** stráže a vězni, −100 až +100, malá čísla, žebříček po 10 bodech (změnu hráč cítí často), ceny ±5 % za 10 bodů, propuštění při +50 u stráží.
- **Těžba** jako minihra „úder na správném místě“, energie sdílená s bojem, chyby přivolají krysu.
- Reference pro čísla: D&D SRD (CC-BY-4.0, atribuce) a Pathfinder 2e (ORC), hodnoty zmenšujeme.
