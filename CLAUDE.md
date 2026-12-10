# Ticho pod Kelmarem

Příběhové RPG v pixel artu (pohled shora, styl původních Pokémonů a Stardew Valley), Godot 4, GDScript. Vše musí být zdarma (engine, nástroje, grafika, zvuk).

## Dokumenty

Složka `docs/` je zdroj pravdy o hře. Udržuje ji Claude Code aktuální podle stavu hry, kromě `docs/dalsi-plany.md`, který píše uživatel:

- `docs/design-dokument.md` vize, mechaniky, otevřené otázky
- `docs/roadmapa-kapitola-1.md` milníky M0 až M7 kapitoly 1 (doly)
- `docs/roadmapa-kapitola-2.md` milníky K2-M1 až K2-M8 kapitoly 2 (vesnice), rozhodnuté body a co zbývá rozhodnout
- `docs/denik-rozhodnuti.md` učiněná rozhodnutí a proč
- `docs/dalsi-plany.md` nápady uživatele; co se zapracuje, z něj Claude odebere a přepíše do ostatních dokumentů
- další: inventar-a-vyroba, mapa-tabora-a-dolu, pribeh-kapitola-1, postavy-a-nestvury, rozpis-dnu, mapa-vesnice a pribeh-kapitola-2 (kapitola 2)

Před prací na kódu si přečti relevantní dokument. Položky označené [OTEVŘENÉ] nejsou rozhodnuté, nerozhoduj je sám, zeptej se.

## Pravidla

- Komunikace s uživatelem česky, stručně.
- Právní rámec: žádné převzaté texty, jména ani grafika z cizích chráněných děl. Vlastní svět, jména a postavy. V repu (je veřejné) nezmiňovat žádné knižní ani jiné předlohy.
- Každý použitý asset (grafika, zvuk) zapiš do ASSETS.md se zdrojem a licencí. Preferuj CC0.
- Po každé změně hry aktualizuj dotčené dokumenty a rozhodnutí zapiš do deníku. Zastaralé části můžeš zkracovat, ale zachovej, co se rozhodlo a proč. `dalsi-plany.md` měň jen odebráním zapracovaných bodů (uživatel ho mezitím upravuje, vždy ho před úpravou znovu načti).
- Po každé změně textů nebo rozhraní pusť `tests/test_text_fit.gd` (hlídá v pixelech, že se texty vejdou). Novou obrazovku do něj přidej.
