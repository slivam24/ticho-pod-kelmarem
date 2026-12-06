# Ticho pod Kelmarem

Příběhové RPG v pixel artu (pohled shora, styl původních Pokémonů a Stardew Valley), Godot 4, GDScript. Vše musí být zdarma (engine, nástroje, grafika, zvuk).

## Dokumenty

Složka `docs/` obsahuje aktuální kopie plánovacích dokumentů, které se vedou v Claude Projectu hry (tam je zdroj pravdy):

- `docs/design-dokument.md` vize, mechaniky, otevřené otázky
- `docs/roadmapa.md` milníky M0 až M7 kapitoly 1 (doly)
- `docs/denik-rozhodnuti.md` učiněná rozhodnutí

Před prací na kódu si přečti relevantní dokument. Položky označené [OTEVŘENÉ] nejsou rozhodnuté, nerozhoduj je sám, zeptej se.

## Pravidla

- Komunikace s uživatelem česky, stručně.
- Právní rámec: žádné převzaté texty, jména ani grafika z cizích chráněných děl. Vlastní svět, jména a postavy. V repu (je veřejné) nezmiňovat žádné knižní ani jiné předlohy.
- Každý použitý asset (grafika, zvuk) zapiš do ASSETS.md se zdrojem a licencí. Preferuj CC0.
- Docs neupravuj ručně bez dohody, mohou být přepsány z Projectu.
- Po každé změně textů nebo rozhraní pusť `tests/test_text_fit.gd` (hlídá v pixelech, že se texty vejdou). Novou obrazovku do něj přidej.
