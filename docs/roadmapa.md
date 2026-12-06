# Ticho pod Kelmarem: roadmapa kapitoly 1 (doly)

Stav: návrh v0.1 (3. 12. 2026), odškrtnuto podle stavu hry 6. 12. 2026. Bez termínů, pořadí je důležitější než datum. Až bude repozitář, každý bod se stane úkolem v GitHub Projects.

## M0: Příprava
- [x] Nainstalovat Godot 4
- [x] Založit repozitář na GitHubu (včetně .gitignore pro Godot)
- [x] Založit GitHub Project (tabule: Backlog, Probíhá, Hotovo)
- [x] Soubor ASSETS.md pro evidenci licencí
- [x] Rozhodnout velikost dlaždice (16 x 16 px)

## M1: Pohyb a svět
- [x] Postavička s pohybem po mřížce
- [x] Mapa z dlaždic (placeholder) a kolize
- [x] Mapy věznice a dolů podle mapa-tabora-a-dolu (nádvoří, pět budov, doly 1 až 3, dungeon, přechody a souřadnice)
- [x] Kamera
- [x] Přechod mezi mapami (vesnice, vstup do dolů)

## M2: Interakce
- [x] Dialogový systém
- [x] NPC a základ úkolů (přijmout, plnit, odevzdat)
- [x] Ukládání a načítání postupu

## M3: Boj
- [x] Rozhodnutí o typu boje (tahový)
- [x] Základní bojový systém (připravený pro skupiny, 4 schopnosti na bitvu)
- [x] Tři ceny schopností (energie, mana, cooldown)
- [x] Jeden typ nepřítele (krysa)
- [x] Zkušenosti a růst úrovně

## M4: Postava a předměty
- [x] Staty podle D&D (šest vlastností s modifikátory, bonus dovednosti, hody d20; od 6. 12. 2026 celý bod vlastnosti za úroveň)
- [x] Schopnosti (pět: Úder, Léčení, Blesk, Meditace, Bouře; do boje čtyři; hrdina začíná jen s Úderem, ostatní odemykají šamanské úkoly Š1, Š2, Š5 od Valeka)
- [x] Energie jako hlavní zdroj (těžba, boj i výroba stojí energii, výroba se nezačne na poslední bod)
- [x] Inventář a vybavení (24 míst, sloty, 5 prstenů, kvalita, odolnost a oprava u mistra Lubora za zlaťáky nebo u stolu v dílně), viz inventar-a-vyroba
- [x] HUD (život, energie, mana, zlaťáky, den) a hlavní menu
- [x] Nápověda v menu: popis vlastností s čísly, řádek „Zlepšuje“ u vybavení, souhrn postavy, velký popis schopností, náhled změny při růstu úrovně
- [x] Výroba v dílně (kůže, cihly, dráty, prsteny, šití, vaření krysích steaků v ubikaci) a minihry, dovednost Výroba, lekce u Lubora za zlaťáky
- [x] Prodej vyrobených kusů a zakázky od stráží a spoluvězňů (7 zakázek, limit ve dnech, reputace nahoru a dolů)
- [x] Krysí maso, steak a dvě jídla denně (Těžký žaludek od 6. 12. 2026 jen jednorázová ztráta energie ráno po špatném steaku), kamarád a hlad (upozornění, nabídka steaku)
- [x] Stav Hladový a jídla
- [x] Těžba mědi (minihra "úder na správném místě", ložiska s odolností 3 až 13 podle oblasti, úder ubere těžba / 2, těžba nebo těžba + 2)
- [x] Prsten vytrvalosti (maximum energie, nejvýš 2) a růst energie z Odolnosti
- [x] Obnova ložisek a nepřátel při každém vstupu do oblasti dolů
- [x] Systém reputací (zaměstnanci věznice, spoluvězni)
- [x] Systém energie a many (spotřeba v boji a těžbě, obnova spánkem, předměty, meditací a jídlem, kolaps při nulové energii)
- [x] Denní cyklus (ráno, jídlo, těžba, večer, spánek)
- [x] Denní norma rudy (úroveň těžby × 2), prodej přebytku, zásoba
- [x] Měna zlaťáky
- [x] Obchodník (nákup a prodej)

## M5: Obsah kapitoly 1
- [x] Vesnice a postavy
- [x] Doly (bez hlubších pater)
- [x] Úvod: první den (kancelář předáka, tři otázky, Jirka provede, jídlo, těžba, Úder; bez šamanských schopností)
- [x] Šamanská stopa Š1 až Š5 u Valeka (Šeptající žíla a střep, Hřmotný kámen, Tichý kámen, obřad Bouře) a odevzdání krysích ocasů u Grima
- [x] Dílna a mistr Lubor Šik (nová postava, dílna na jižní zdi nádvoří, opravy za zlaťáky, stopa V1 až V5) a omezení na nejvýš 1 nepřítele ve skupině do Blesku (Š2)
- [x] 3 až 5 úkolů a spouštěče úkolů (nejdřívější den, podmínky, nápověda), úkoly 6 až 8
- [x] Oblasti dolů 1 až 3: tabulka skupin nepřátel, nový nepřítel Krysí strážce
- [x] Úkol k objevení dungeonu (odemčený reputací)
- [x] Dungeon s velkými krysami a bossem (závěrečný souboj)
- [x] Konec kapitoly: podmíněné propuštění a zkušební doba ve vedlejší vesnici (kapitola 2)

## M6: Grafika a zvuk
- [x] Vybrat jeden free balíček grafiky
- [x] Nahradit placeholdery
- [x] Hudba a zvuky (free, CC0)

## M7: Ladění a vydání
- [ ] Testování celé kapitoly (robot test_playthrough a první dohrání uživatelem 6. 12. 2026, vyvážení probíhá)
- [ ] Oprava chyb
- [x] Build pro PC (případně web): exe v GitHub release a webová verze
- [ ] Rozhodnout způsob sdílení (soukromě, nebo itch.io); zatím testovací exe a webová verze pro testery

## Pořadí práce

M0 a M1 hned. Obsah (M5) píšeme paralelně jako příběh a design, aby bylo co do hry vkládat, až bude technika hotová.
