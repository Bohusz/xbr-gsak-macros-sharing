# PRD – Sdílená stránka GSAK maker

## Přehled

Jednoduchá webová stránka sloužící ke sdílení osobních GSAK maker autora.  
Stránka je generována lokálně PowerShell skriptem a výsledný statický web se nahraje na PHP shared hosting.

---

## Cíl

Poskytnout veřejně přístupnou stránku, kde si ostatní geocacheři mohou stáhnout GSAK makra autora bez nutnosti sdílet soubory přes e-mail nebo jiné kanály.

---

## Uživatelé

| Role | Popis |
|------|-------|
| **Autor** | Spravuje makra lokálně, generuje a nahrává stránku na hosting |
| **Návštěvník** | Přichází na stránku, prohlíží seznam maker a stahuje je |

---

## Funkční požadavky

### Stránka (index.html)

| ID | Požadavek |
|----|-----------|
| F1 | Stránka zobrazuje fotografii autora |
| F2 | Stránka zobrazuje seznam souborů maker ve formě přehledné tabulky |
| F3 | Tabulka obsahuje: název makra, typ souboru, velikost, tlačítko ke stažení |
| F4 | Každý soubor je ke stažení přímým odkazem (HTML atribut `download`) |
| F5 | Stránka je v českém jazyce |
| F6 | Zápatí zobrazuje datum a čas poslední aktualizace stránky |
| F7 | Stránka je responzivní (použitelná na mobilu i desktopu) |

### Výběr souborů

| ID | Požadavek |
|----|-----------|
| F8 | Zobrazují se pouze soubory, jejichž název začíná `XBR_` nebo `BR_` |
| F9 | Zdrojová složka: `C:\Users\roztocil\AppData\Roaming\gsak\Macros` |

### Generátor (generate.ps1)

| ID | Požadavek |
|----|-----------|
| F10 | PowerShell skript spustitelný na Windows bez instalace dalších závislostí |
| F11 | Skript vymaže a znovu vytvoří výstupní složku `dist/` |
| F12 | Skript zkopíruje vybrané soubory maker do `dist/macros/` |
| F13 | Skript zkopíruje fotografii autora do `dist/photo.jpg` |
| F14 | Skript vygeneruje `dist/index.html` |
| F15 | Konfigurovatelné parametry jsou přehledně na začátku skriptu (cesty, jméno autora, popis) |

---

## Nefunkční požadavky

| ID | Požadavek |
|----|-----------|
| NF1 | Stránka nepoužívá žádné externí závislosti (CDN, JavaScript frameworky) – funguje i offline/lokálně |
| NF2 | Výstup je čistý statický HTML/CSS – nevyžaduje PHP ani jiný server-side runtime na hostingu |
| NF3 | Výstupní HTML soubor je kódován v UTF-8 |
| NF4 | Skript je kompatibilní s Windows PowerShell 5 (bez PS7) |

---

## Struktura výstupu

```
dist/
├── index.html          ← vygenerovaná stránka
├── photo.jpg           ← fotografie autora
└── macros/
    ├── BR_xxx.gsk      ← makra ke stažení
    └── XBR_yyy.gsk
```

---

## Vstupní data

| Položka | Hodnota |
|---------|---------|
| Složka s makry | `C:\Users\roztocil\AppData\Roaming\gsak\Macros` |
| Fotografie autora | `G:\Můj disk\Bob\já - profilovky, avatáry, atd\IMG_20250704_152537.jpg` |
| Autor | Roztočil Bob |
| Hosting | Klasický PHP shared hosting |

---

## Workflow nasazení

1. Přidej/uprav makra v GSAK (soubory se automaticky ukládají do zdrojové složky)
2. Spusť generátor: `powershell -ExecutionPolicy Bypass -File generate.ps1`
3. Nahraj obsah složky `dist/` na hosting

---

## Mimo rozsah (out of scope)

- Automatické nahrávání na hosting (FTP/SFTP sync)
- Vyhledávání nebo filtrování maker na stránce
- Zobrazení obsahu / náhledu makra
- Verzování nebo changelog maker
- Uživatelské komentáře nebo hodnocení
