# Advent of Game Dev 2026

> **Dungeon Descent** — 24 dní, jeden projekt, jedna dokončená hra.
>
> 1.–24. prosince 2026 · Odin + Raylib · 2D top-down action roguelike · obtížnost vývoje: střední · Windows x64, Linux jako bonus

## Obsah

- [Rozsah a pravidla hry](#rozsah)
- [Technické konvence a architektura](#architektura)
- [Denní plán](#denni-plan)
  - [Den 1 –  1. prosince](#den-1)
  - [Den 2 –  2. prosince](#den-2)
  - [Den 3 –  3. prosince](#den-3)
  - [Den 4 –  4. prosince](#den-4)
  - [Den 5 –  5. prosince](#den-5)
  - [Den 6 –  6. prosince](#den-6)
  - [Den 7 –  7. prosince](#den-7)
  - [Den 8 –  8. prosince](#den-8)
  - [Den 9 –  9. prosince](#den-9)
  - [Den 10 –  10. prosince](#den-10)
  - [Den 11 –  11. prosince](#den-11)
  - [Den 12 –  12. prosince](#den-12)
  - [Den 13 –  13. prosince](#den-13)
  - [Den 14 –  14. prosince](#den-14)
  - [Den 15 –  15. prosince](#den-15)
  - [Den 16 –  16. prosince](#den-16)
  - [Den 17 –  17. prosince](#den-17)
  - [Den 18 –  18. prosince](#den-18)
  - [Den 19 –  19. prosince](#den-19)
  - [Den 20 –  20. prosince](#den-20)
  - [Den 21 –  21. prosince](#den-21)
  - [Den 22 –  22. prosince](#den-22)
  - [Den 23 –  23. prosince](#den-23)
  - [Den 24 –  24. prosince](#den-24)
- [Finální funkce a checklist 1.0.0](#finalni-kontrola)
- [Integrační testy](#integracni-testy)
- [Release a bonusy](#release)
- [Tabulka postupu](#postup)
- [Definice dokončené hry](#definition-of-done)
- [Technické zdroje](#zdroje)

<a id="rozsah"></a>
## 1. Rozsah a pravidla hry

Hráč sestupuje třemi patry dungeonu, bojuje v uzavřených arénách a získává XP a léčení. Po porážce bosse vyhrává; při smrti končí celý běh. Nový běh resetuje veškerý postup. Cílem je krátká hra na 8–15 minut, nikoli velký RPG systém. Každý den rozšiřuje stejný repozitář a musí skončit spustitelným mezivýsledkem.

### Rozsah MVP (povinný)

| Oblast | Návrhová hodnota |
|---|---|
| Obraz | 1280 × 720, pevné okno, cílových 60 FPS |
| Výtvarný styl | Dark fantasy, 16px pixel art zvětšený 2×, dlaždice 32 světových pixelů |
| Dungeon | 3 patra; v každém 3 běžné místnosti za sebou, poslední patro navíc boss aréna; celkem 10 místností |
| Generování | Náhodné vnitřní překážky a spawny v každé místnosti; lineární propojení dveřmi, bez nutnosti větvení |
| Pohyb | WASD, 220 px/s, normalizovaná diagonála |
| Útok | Levé tlačítko myši, směrový melee útok, dosah 75 px, výseč 120°, cooldown 0,40 s, základní poškození 20 |
| Hráč | 100 HP, nezranitelnost po zásahu 0,65 s, hitbox 22 × 22 px |
| Nepřátelé | Slime (30 HP, 90 px/s, 10 dmg), Skeleton (45 HP, 130 px/s, 15 dmg), Brute (90 HP, 65 px/s, 25 dmg) |
| Boss | 350 HP, dva telegraphované útoky, od 50 % HP kratší pauza mezi útoky |
| XP | Slime 10, Skeleton 15, Brute 25; první práh 30, každý další o 15 vyšší |
| Vylepšení | +5 poškození, +20 max HP a aktuální HP, +20 px/s (strop 340) |
| Loot | Léčivá lahvička +20 HP, 25 % šance po běžném nepříteli; při plném HP zůstává na zemi |
| Ovládání | WASD, LMB útok, E interakce, Esc pauza/zpět, 1–3 výběr upgradu, F3 debug |
| Konec | Game Over při HP = 0, Victory při smrti bosse a přežití hráče |

Hodnoty jsou startovní návrh, nikoli garantovaný balance; upravují se až 22. den. V 1. patře 2–3 nepřátelé na místnost, ve 2. patře 3–4, ve 3. patře 4–5. Všechny typy musí být garantovaně zastoupeny alespoň jednou za běh. XP nejsou předmět na zemi; přidělují se za potvrzené zabití. Loot je samostatný pickup. Útok nepřátel je kontaktní s cooldownem a krátkým varováním; žádné střely ani složitý pathfinding nejsou povinné. Dveře přenášejí hráče do další místnosti (bez fyzických chodeb), po vyčištění není návrat nutný. Jeden seed reprodukuje layout a spawny, nikoli celý průběh vstupů a boje.

### Pracovní režim

Plán počítá orientačně s 2–4 hodinami denně, obtížné dny mohou vyžadovat více. Nejdřív splň MVP a testy, potom případné bonusy. Při skluzu odstraň dekorace, nikoli podmínky výhry, testování nebo povinné mechaniky. Každý den: načti poslední funkční commit, implementuj, sestav, proveď denní testy a krátký regresní smoke test; zaznamenej výsledky do `docs/test-log.md` (datum, seed, build, očekávání, skutečnost, PASS/FAIL, reprodukce). Commit až po kontrole, např. `day-03: implement player movement`. Neoznačuj den jako hotový při neprovedeném povinném testu. Výchozí stavy v tabulce jsou Nezahájeno.

<a id="architektura"></a>
## 2. Technické konvence a architektura

Používej jeden Odin package `main` ve `src/`, rozdělený do souborů podle odpovědnosti; každý soubor má vlastní importy. Žádné ECS, fyzikální engine, editor ani síťová vrstva. V den 1 zaznamenej přesnou verzi Odin (`odin version`), platformu a identifikaci dodaného Raylib bindingu do README; po zbytek výzvy neměň toolchain bez důvodu. API níže vychází z veřejné dokumentace `vendor:raylib`; rozhodující je soubor bindingu v konkrétní instalaci. Ukázky jsou dílčí Odin kód, názvy vlastních procedur jsou návrhové kontrakty, nikoli funkce knihovny.

### Souřadnice, čas a pořadí simulace

- Svět má počátek vlevo nahoře, X doprava, Y dolů; pozice entity je střed, hitbox je AABB odvozený od středu. Tile index = `y * width + x`; mimo mapu je zeď. Místnost 48 × 32 dlaždic (1536 × 1024 px), vstup u levé strany a výstup vpravo. Kamera má zoom 1, rotaci 0; HUD je v obrazovkových souřadnicích.
- `GetFrameTime()` vrací sekundy jako `f32`; omez simulační krok na nejvýše 0,05 s, aby po ztrátě focusu nedošlo k velkému skoku. Pohyb = rychlost × dt, cooldowny a animace odečítají dt pouze v aktivní hře. Kolize dělí pohyb na podkroky nejvýše 8 px. Při 30/60/120 FPS má běžný pohyb za stejný simulační čas stejnou vzdálenost; při dlouhém záseku se hra úmyslně zpomalí.
- Jednou za frame načti vstupy; aktualizuj režim, cooldowny, pohyb hráče, kameru pro míření, nepřátele, útoky a poškození, odměny za smrt, pickupy, stav místnosti, přechody. Smrt hráče má přednost před výhrou, výhra před upgradem, upgrade před dveřmi. Přechody proveď až mimo iterace polí. Render pouze čte stav; žádné spawnování při kreslení.
- `Game` vlastní aktuální `Room`, `Player`, pole nepřátel, pickupů a efektů; `Assets` vlastní GPU/audio prostředky a přežívá restart. Místnost vlastní tiles; před výměnou je uvolni (`delete`) a vynuluj vlastníka. Dynamická pole inicializuj `make([dynamic]T)`, přidávej `append(&array, value)`, prázdni `clear(&array)` nebo uvolni `delete(array)` právě jednou. Nepoužívej kopie vlastníků ani pointery na prvky přes `append`/odstranění. Při iteraci znač mrtvé a po průchodu je odstraň zezadu nebo použij `unordered_remove`. Žádné alokace každý frame pro běžný render. Zdroje uvolni před zavřením audio zařízení a okna.

```odin
package main
import rl "vendor:raylib"

Game_Mode :: enum { Main_Menu, Playing, Paused, Level_Up, Game_Over, Victory }
Player :: struct {
    pos, facing: rl.Vector2,
    speed: f32,
    hp, max_hp, damage: int,
    attack_cd, hurt_cd: f32,
    xp, level, xp_needed: int,
}
```

Tento typ Player vznikne postupně; nepřidávej všechna pole předem. Pro persistentní nastavení a verzi lze později přidat konstanty. Režimy se zavádějí podle dnů, ne všechny najednou.

### Cílová struktura

```text
DungeonDescent/
├── src/
│   ├── main.odin          # den 1: bootstrap
│   ├── game.odin          # den 2: stav, životní cyklus
│   ├── input.odin         # den 2: vstupy
│   ├── player.odin        # den 3: postava
│   ├── camera.odin        # den 4
│   ├── dungeon.odin       # den 5, generování a postup později
│   ├── collision.odin     # den 6
│   ├── rng.odin           # den 7
│   ├── enemy.odin         # den 9–10
│   ├── combat.odin        # den 11–12
│   ├── loot.odin          # den 13
│   ├── progression.odin   # den 14
│   ├── ui.odin            # den 15, menu den 20–21
│   ├── boss.odin          # den 17
│   ├── assets.odin        # den 18
│   ├── effects.odin       # den 18
│   └── audio.odin         # den 19
├── assets/{textures,sounds,music}/
├── docs/{test-log.md,asset-credits.md}
├── build/                 # ignorováno Gitem
├── README.md
├── CHANGELOG.md           # den 24
└── .gitignore
```

Build z kořene: `odin run src` (vývoj), `odin build src -out:build/DungeonDescent.exe` (Windows). Složku build vytvoř předem. Release: `odin build src -o:speed -out:build/DungeonDescent.exe`. Přesné flagy ověř pomocí `odin help build`. Pro čisté testy lze použít `@(test)` procedury a `odin test src` po ověření podpory instalace; alternativou jsou samostatné deterministické debug testy bez inicializace grafiky. Produkční soubory mohou obsahovat vlastní funkce pro testování, ale testovací scénáře nesmějí být aktivní v release.

<a id="denni-plan"></a>
## 3. Denní plán

## Týden 1 – Základy hry

---

<a id="den-1"></a>
### Den 1 – Založení projektu, Odin a Raylib

**Datum:** 1. prosince 2026

#### B. Cíl dne

Vytvořit opakovatelný vývojový postup a první okno 1280 × 720, které se vykresluje a korektně zavírá.

#### C. Vysvětlení

Game loop je základ všech dalších dní. Nejprve ověř samotný toolchain, aby pozdější chyby nebyly zaměněny za chyby instalace. Zatím žádná herní logika.

#### D. Konkrétní úkoly

- [ ] Nainstaluj Odin podle oficiálního návodu a ověř `odin version` v novém terminálu.
- [ ] Vytvoř Git repozitář, složky `src`, `build`, `assets` a `docs`; ignoruj build a lokální konfiguraci editoru.
- [ ] V `src/main.odin` importuj `vendor:raylib`, inicializuj okno a nastav 60 FPS.
- [ ] V cyklu vykresli tmavé pozadí, název hry a počítadlo FPS; ukonči cyklus přes `WindowShouldClose`.
- [ ] Přidej README s příkazy spuštění, verzí toolchainu a pracovním adresářem; založ test-log.
- [ ] Sestav EXE a spusť jej mimo editor.

#### E. Technická specifikace

- Datové struktury: zatím konstanty `SCREEN_WIDTH`, `SCREEN_HEIGHT`, `TARGET_FPS`.
- Systém: bootstrap a jediná smyčka, `main :: proc()`.
- API: `InitWindow`, `SetTargetFPS`, `WindowShouldClose`, `BeginDrawing`, `ClearBackground`, `DrawText`, `DrawFPS`, `EndDrawing`, `CloseWindow`.
- Vstup: zavření okna nebo výchozí Esc; výstup: vykreslený frame a ukončený proces. Závislosti: Odin a dodaný binding; žádná herní data.

#### F. Očekávaný výsledek

Tmavé okno s titulkem Dungeon Descent a viditelným FPS počítadlem, které lze otevřít z terminálu i jako EXE.

#### G. Testování

- [ ] Spusť `odin run src` dvakrát; oba starty bez chyb.
- [ ] Nech okno běžet 60 sekund; zkontroluj, že reaguje na přesun a FPS se stabilizuje kolem 60 na vývojovém PC.
- [ ] Zavři přes křížek a ověř návrat do terminálu bez pádu; opakuj s Esc.
- [ ] Sestav z čistého checkoutu podle README a spusť EXE.

#### H. Kritéria dokončení

- [ ] Vývojový i samostatný build fungují.
- [ ] Okno má přesně 1280 × 720 klientských pixelů a cílových 60 FPS.
- [ ] Po ukončení nezůstává visící proces; návod reprodukuje build.

- [ ] Všechny povinné denní testy jsou PASS, regresní smoke test prošel, build funguje a neexistuje známá kritická chyba.

#### I. Výstupy dne

`src/main.odin`, `.gitignore`, `README.md`, `docs/test-log.md`, lokální EXE.


---

<a id="den-2"></a>
### Den 2 – Architektura, GameState a delta time

**Datum:** 2. prosince 2026

#### B. Cíl dne

Oddělit inicializaci, aktualizaci a vykreslení a zavést jediný vlastněný stav hry; ověřit, že simulace používá sekundy.

#### C. Vysvětlení

V dalších dnech se budou měnit systémy nezávisle. Centralizovaný Game brání rozptýleným globálním proměnným a umožní pozdější restart. Raylib čte vstupy jednou za frame.

#### D. Konkrétní úkoly

- [ ] Přesuň herní smyčku do `main.odin` a stav do `game.odin`; ponech jeden package.
- [ ] Vytvoř `Game_Mode` pro Playing a Paused a `Game` s režimem, debug časem a pozicí testovacího čtverce.
- [ ] V `input.odin` definuj `Input_State` a načti stisk F3; přepíná debug, ne herní mechaniku.
- [ ] Přidej `game_init`, `game_update`, `game_render`, `game_shutdown`; main je volá v daném pořadí.
- [ ] Načti dt přes `GetFrameTime`, omez jej na 0,05; posouvej testovací čtverec 100 px/s, po 1000 px jej vrať na začátek.
- [ ] Přidej do debug výpisu raw dt, sim dt a simulační čas; odstraň vývojové alokace ze smyčky.

#### E. Technická specifikace

- Datové struktury: `Game_Mode :: enum { Playing, Paused }`, `Game :: struct` a `Input_State :: struct` s bool hodnotami.
- Procedury: `game_init :: proc(g: ^Game)`, `game_update :: proc(g: ^Game, input: Input_State, dt: f32)`, `game_render :: proc(g: ^Game)`, `game_shutdown :: proc(g: ^Game)`, `read_input :: proc() -> Input_State`.
- API: `GetFrameTime`, `IsKeyPressed(.F3)`. Render čte data, update je mění. Vstupy: klávesy a dt; výstupy: stav a obraz. Navazuje na cyklus dne 1.

#### F. Očekávaný výsledek

Čtverec se plynule posouvá, debug lze přepnout a main neobsahuje herní mechaniky.

#### G. Testování

- [ ] Na 30/60/120 FPS změř posun za 2 simulační sekundy: 200 px ± 2 px mimo okamžik resetu.
- [ ] Při breakpointu nebo dlouhém záseku ověř, že dt nepřekročí 0,05 a čtverec neskočí o více než 5 px.
- [ ] Stiskni F3 jednou a drž jej: pouze jedno přepnutí.
- [ ] Ověř, že render nemění pozici ani čas; zavření stále funguje.

#### H. Kritéria dokončení

- [ ] Update a render mají oddělené procedury.
- [ ] Pohyb odpovídá simulačnímu času a debug stisk je jednorázový.
- [ ] Game se inicializuje i uklízí bez chyb.

- [ ] Všechny povinné denní testy jsou PASS, regresní smoke test prošel, build funguje a neexistuje známá kritická chyba.

#### I. Výstupy dne

`src/game.odin`, `src/input.odin`, upravený `main.odin`, záznam dt testu.


---

<a id="den-3"></a>
### Den 3 – Player systém a WASD

**Datum:** 3. prosince 2026

#### B. Cíl dne

Nahradit testovací čtverec skutečným hráčem s pozicí, směrem a rychlostí. Pohyb funguje stejně v osách i diagonále.

#### C. Vysvětlení

Hráč je střed každého herního systému. Vstup vyjadřuje záměr pohybu, nikoli změnu pixelů; normalizace zajišťuje férové diagonály. Kolize a kamera přijdou později.

#### D. Konkrétní úkoly

- [ ] Definuj `Player` s `pos`, `facing`, `speed`; inicializuj jej na (640,360) a 220 px/s.
- [ ] Rozšiř Input_State o `move: rl.Vector2`; z WASD slož osu z hodnot −1, 0, +1.
- [ ] Normalizuj nenulový vektor; při protichůdných klávesách se příslušná osa vyruší.
- [ ] Implementuj `player_update` a změnu pozice pomocí dt; při klidu zachovej poslední směr.
- [ ] Vykresli hráče jako barevný 24 × 24 čtverec a krátkou čáru směru; v debug zobraz střed a hitbox.
- [ ] Dočasně omez střed na hranice obrazovky s rezervou 11 px; označ omezení k odstranění v den 4–6.

#### E. Technická specifikace

- Datové struktury: `Player` a rozšířený `Input_State`; Game vlastní Player.
- Procedury: `player_init`, `player_update(p: ^Player, input: Input_State, dt: f32)`, `player_render`, `player_bounds(p: ^Player) -> rl.Rectangle`.
- API: `IsKeyDown(.W/.A/.S/.D)` (jednotlivé enum hodnoty), `Vector2Length`, `Vector2Normalize`, `DrawRectangleRec`, `DrawLineV`.
- Vstup: WASD; výstup: pozice a facing v jednotkách světa. Navazuje na dt a update dne 2.

#### F. Očekávaný výsledek

Hráč se pohybuje všemi osmi směry, při uvolnění zastaví a debug zobrazuje správný střed.

#### G. Testování

- [ ] Drž D 1 simulační sekundu mimo okraj: 220 px ± 2.
- [ ] Drž W+D stejnou dobu: délka posunu 220 px ± 2, složky přibližně ±155,6 px.
- [ ] Drž A+D: X se nemění; při nulovém vstupu nevzniká NaN.
- [ ] Opakuj při 30/60/120 FPS; zkontroluj okraje a správné vykreslení hitboxu.

#### H. Kritéria dokončení

- [ ] WASD a diagonály splňují měření.
- [ ] Nulový vstup nemění pozici; facing zůstává poslední platný.
- [ ] Hráč je vlastněn Game a vykreslován na aktuální pozici.

- [ ] Všechny povinné denní testy jsou PASS, regresní smoke test prošel, build funguje a neexistuje známá kritická chyba.

#### I. Výstupy dne

`src/player.odin`, rozšíření Game a Input_State, výsledky měření.


---

<a id="den-4"></a>
### Den 4 – Kamera sledující hráče

**Datum:** 4. prosince 2026

#### B. Cíl dne

Převést herní scénu do světových souřadnic a udržet hráče ve středu obrazovky mimo okraje mapy; připravit správné míření myší.

#### C. Vysvětlení

Camera2D transformuje svět na obraz, HUD transformaci nesmí používat. Přímé sledování je jednodušší než smoothing a eliminuje zpoždění míření.

#### D. Konkrétní úkoly

- [ ] Založ `camera.odin` s inicializací Camera2D (`offset={640,360}`, `target=player.pos`, rotation 0, zoom 1).
- [ ] Přidej do Game kameru; aktualizuj target po pohybu hráče a před výpočtem míření.
- [ ] Nahraď dočasný limit obrazovky limitem testovacího světa 1536 × 1024.
- [ ] Omez target na interval poloviny viewportu až rozměr světa minus polovina viewportu; u menší mapy vycentruj osu.
- [ ] Obal světové kreslení `BeginMode2D` a `EndMode2D`; debug text nech mimo.
- [ ] Vykresli testovací mřížku a kurzor ve světě přes `GetScreenToWorld2D`; při vstupu do místnosti později kameru přesuň okamžitě.

#### E. Technická specifikace

- Struktury: `rl.Camera2D` v Game, `Input_State.mouse_screen: rl.Vector2`, `aim_world: rl.Vector2` jako odvozená hodnota.
- Procedury: `camera_init`, `camera_update(camera: ^rl.Camera2D, pos: rl.Vector2, world_size: rl.Vector2)`, `screen_to_world` (vlastní wrapper, nepovinný).
- API: `BeginMode2D`, `EndMode2D`, `GetMousePosition`, `GetScreenToWorld2D`, `GetWorldToScreen2D`.
- Vstup: pozice hráče a kurzoru; výstup: transformace světa a míření. Navazuje na Player, později Tilemap.

#### F. Očekávaný výsledek

Hráč běhá po větším světě a kamera jej sleduje, mřížka se posouvá, debug zůstává na místě.

#### G. Testování

- [ ] Uprostřed světa porovnej screen pozici hráče s (640,360) s tolerancí 1 px.
- [ ] Dojdi ke všem čtyřem hranám; kamera neukazuje mimo mapu.
- [ ] Při pohybu myši ověř, že světový marker leží pod kurzorem i u krajů.
- [ ] Ověř převod screen→world→screen s odchylkou nejvýše 1 px.

#### H. Kritéria dokončení

- [ ] Kamera sleduje hráče a respektuje hranice.
- [ ] HUD/debug se nepohybuje se světem.
- [ ] Míření odpovídá aktuální kameře.

- [ ] Všechny povinné denní testy jsou PASS, regresní smoke test prošel, build funguje a neexistuje známá kritická chyba.

#### I. Výstupy dne

`src/camera.odin`, kamera v Game, diagnostická scéna.


---

<a id="den-5"></a>
### Den 5 – Tilemap a první místnost

**Datum:** 5. prosince 2026

#### B. Cíl dne

Zobrazit první pevně definovanou dungeonovou místnost s podlahou, zdmi, vstupem a výstupem; vytvořit společný zdroj dat pro kolize a generátor.

#### C. Vysvětlení

Tilemap je logická mřížka, ne pouze grafika. Stejná data rozhodují o průchodnosti, vykreslení a spawnování. Zatím nejsou zdi fyzické.

#### D. Konkrétní úkoly

- [ ] Definuj `Tile` jako Floor, Wall a `Room` s width, height, tiles, spawn, exit_pos.
- [ ] Alokuj 48 × 32 prvků, vyplň podlahu, obvodové zdi a dvě vnitřní překážky mimo hlavní koridor.
- [ ] Vstup umísti do středu buňky (2,16), výstup do (45,16); vyznač je barvou, dveře zatím nepřenášejí.
- [ ] Implementuj bezpečné čtení tile a převod world↔tile; zápis pouze uvnitř rozměrů.
- [ ] Vykresli dlaždice v režimu kamery, odliš Floor/Wall kontrastní tmavou paletou.
- [ ] Při inicializaci umísti hráče na spawn, při ukončení uvolni pole tiles; kamera čte skutečný rozměr místnosti.

#### E. Technická specifikace

- Struktury: `Tile :: enum { Floor, Wall }`, `Room :: struct { width, height: int; tiles: [dynamic]Tile; spawn, exit_pos: rl.Vector2 }` (pole v reálném kódu odděl čárkami nebo řádky).
- Procedury: `room_init_fixed`, `room_destroy`, `tile_at(room: ^Room, x,y: int) -> Tile`, `world_to_tile`, `tile_center`, `room_render`.
- API: `DrawRectangle`, `DrawRectangleRec`; pro převod záporných souřadnic použij matematické zaokrouhlení dolů, nikoli truncation.
- Vstup: souřadnice světa a rozměry; výstup: tile data a obraz. Navazuje na kameru.

#### F. Očekávaný výsledek

Viditelná místnost s jasnými stěnami, podlahou a značkami dveří; hráč prozatím zdmi projde.

#### G. Testování

- [ ] Ověř `len(tiles)==1536`, rohy Wall, spawn a exit Floor.
- [ ] Převeď střed buněk (0,0), (47,31), (2,16) tam i zpět bez změny indexu.
- [ ] Záporné a mimo-mapové čtení vrací Wall bez index error.
- [ ] Zavři a znovu spusť hru; ověř správnou počáteční pozici.

#### H. Kritéria dokončení

- [ ] Celá mapa je vykreslená z jednoho pole.
- [ ] Převody souřadnic a hraniční čtení jsou správné.
- [ ] Tiles mají jednoho vlastníka a uvolní se při ukončení.

- [ ] Všechny povinné denní testy jsou PASS, regresní smoke test prošel, build funguje a neexistuje známá kritická chyba.

#### I. Výstupy dne

`src/dungeon.odin`, Tile a Room, pevná testovací mapa.


---

<a id="den-6"></a>
### Den 6 – Kolize hráče se zdmi

**Datum:** 6. prosince 2026

#### B. Cíl dne

Zabránit průchodu zdmi a mimo mapu, umožnit přirozené klouzání podél překážek a připravit stejný pohyb pro nepřátele.

#### C. Vysvětlení

Pohyb bez kolizí rozbíjí dungeon i boj. AABB proti tilemapě a oddělené osy jsou pro tuto hru dostatečné; podkroky omezí tunelování.

#### D. Konkrétní úkoly

- [ ] Vytvoř `collision.odin` a `entity_bounds` ze středu a poloviční velikosti.
- [ ] V `aabb_hits_wall` vypočti rozsah potenciálně překrytých buněk; pravý/dolní okraj je exkluzivní (malý epsilon).
- [ ] Implementuj `move_with_collision`: rozděl delta na N kroků podle největší osové složky, max 8 px; nejprve zkus X, potom Y a odmítni kolidující osu.
- [ ] Při blokovaném kroku lze volitelně najít nejbližší bezpečnou pozici binárním půlením; pro MVP stačí odmítnutí kroku.
- [ ] Připoj player_update k Room, odstraň redundantní hranice obrazovky a světa.
- [ ] V debug vykresli AABB a kolidující dlaždice; ověř volný spawn.

#### E. Technická specifikace

- Struktury: `rl.Rectangle` jako AABB, poloviční rozměr hráče 11 px; žádný nový vlastník mapy.
- Procedury: `entity_bounds(pos, half: rl.Vector2) -> rl.Rectangle`, `aabb_hits_wall(room: ^Room, bounds: rl.Rectangle) -> bool`, `move_with_collision(room: ^Room, pos, half, delta: rl.Vector2) -> rl.Vector2`.
- Vstup: původní pozice, zamýšlený posun, tiles; výstup: bezpečný střed. API pro vizualizaci: `DrawRectangleLinesEx`. Navazuje na Player a Tilemap.

#### F. Očekávaný výsledek

Hráč narazí na zeď, může podél ní klouzat a neprojde ven ani při rychlém pohybu.

#### G. Testování

- [ ] Drž pohyb do každé strany stěny 5 s; žádná AABB nepřekryje Wall.
- [ ] Zkus diagonální pohyb podél dlouhé zdi; volná osa se pohybuje.
- [ ] Zavolej kolizní funkci s delta 200 px proti zdi; nesmí ji přeskočit.
- [ ] Zkus dotyk hranice bez překrytí, roh dvou zdí a úzký průchod; ověř bez NaN a mimo-mapového indexu.

#### H. Kritéria dokončení

- [ ] Kolize platí pro obvod i vnitřní zdi.
- [ ] Diagonální klouzání funguje a velké delta netuneluje.
- [ ] Player používá obecný kolizní systém, ne vlastní duplicitu.

- [ ] Všechny povinné denní testy jsou PASS, regresní smoke test prošel, build funguje a neexistuje známá kritická chyba.

#### I. Výstupy dne

`src/collision.odin`, zapojení Player a testy AABB.


---

<a id="den-7"></a>
### Den 7 – Procedurální generování místností

**Datum:** 7. prosince 2026

#### B. Cíl dne

Nahradit pevnou mapu reprodukovatelně generovanými místnostmi, které mají vždy dostupný vstup, výstup a bezpečné spawny.

#### C. Vysvětlení

Náhodná mapa musí být hratelná pro každý seed. Pro jednoduchost generuj obdélníkové překážky okolo garantovaného horizontálního koridoru a rezervovaných zón.

#### D. Konkrétní úkoly

- [ ] Zaveď `Rng` s vlastním u32 stavem (xorshift32; nenulový seed), `rng_next` a rozsah `rng_range` s jasně dokumentovaným inkluzivním intervalem.
- [ ] Vytvoř podlahu a obvod jako v den 5; rezervuj koridor y=14..18 a 3×3 zóny vstupu a výstupu.
- [ ] Vygeneruj 6–10 obdélníků zdí 2–5 × 2–4 tiles; odmítni překryv rezerv, případně omez pokusy na 100.
- [ ] Proveď BFS ze spawnu po čtyřech sousedech; nepřístupné Floor buňky vyplň Wall a ověř výstup i prostor pro spawn.
- [ ] V debug přidej R pro vygenerování dalšího seedu; před nahrazením místnosti uvolni staré tiles a resetuj kameru i hráče.
- [ ] Při chybě validace použij bezpečnou prázdnou místnost; zobraz seed a případný fallback v debug logu.

#### E. Technická specifikace

- Struktury: `Rng :: struct { state: u32 }`, `Room.seed: u32`, dočasné pole visited a fronta indexů s head indexem; dočasnou paměť po BFS uvolni.
- Procedury: `rng_next`, `rng_range`, `generate_room(seed: u32) -> Room`, `room_validate`, `reachable_tiles`. Xorshift: `x 
- = x << 13`, `x 
- = x >> 17`, `x 
- = x << 5` (u32).
- Vstup: seed; výstup: vlastněná validní Room. Pro běžný start použij seed odvozený z `GetRandomValue`; pro test explicitní seed. Navazuje na mapu, kolize a kameru.

#### F. Očekávaný výsledek

R mění tvar překážek, stejný seed vrací stejný layout; všechny mapy dovolují dojít k výstupu.

#### G. Testování

- [ ] Vygeneruj seed 1..100; každý má validní obvod, bezpečný spawn a dostupný exit.
- [ ] Vygeneruj seed 42 dvakrát a porovnej všech 1536 tiles.
- [ ] Vyzkoušej seed 0 (normalizuj na nenulový), extrémní seed a vynucený fallback.
- [ ] Proveď 100 regenerací, zkontroluj stabilitu a ručně projdi alespoň 5 map.

#### H. Kritéria dokončení

- [ ] Generátor je reprodukovatelný a ukončuje se v omezeném počtu pokusů.
- [ ] 100/100 map projde validací.
- [ ] Pevná mapa zůstává fallbackem; žádná ztráta vlastnictví tiles.

- [ ] Všechny povinné denní testy jsou PASS, regresní smoke test prošel, build funguje a neexistuje známá kritická chyba.

#### I. Výstupy dne

`src/rng.odin`, generátor, BFS validace, test 100 seedů.


## Týden 2 – Gameplay

---

<a id="den-8"></a>
### Den 8 – Propojené místnosti a postup

**Datum:** 8. prosince 2026

#### B. Cíl dne

Vytvořit datový plán celého běhu a bezpečný přechod mezi 9 běžnými místnostmi a 1 boss arénou bez resetu hráčova postupu.

#### C. Vysvětlení

Lineární graf je nejmenší funkční dungeon. Místnosti se generují až při vstupu; paměť drží jen aktuální scénu. Pozdější combat pouze doplní podmínku odemčení dveří.

#### D. Konkrétní úkoly

- [ ] Definuj `Run_State` s run_seed, floor_index, room_index a `Room_Kind` Normal/Boss; indexy používej od nuly.
- [ ] Odvoď 10 seedů z run seedu předem a ulož je do pevného pole; nemíchej RNG layoutu a lootu.
- [ ] Vytvoř `Door` nebo pole exit_pos s příznakem unlocked; zatím je každá místnost průchozí.
- [ ] Na E v dosahu 48 px od výstupu nastav požadavek přechodu; prováděj jej až po update, nikoli při renderu.
- [ ] Při přechodu zvyš room index, odvoď patro (0–2), uvolni starou mapu, načti novou, přesuň hráče na spawn a resetuj kameru.
- [ ] Na indexu 9 vytvoř prázdnou boss arénu bez výstupu; zatím zobraz debug konec, nikoli Victory.
- [ ] Odstraň běžnou debug regeneraci R nebo ji ponech výhradně v odděleném testovacím režimu.

#### E. Technická specifikace

- Struktury: `Run_State`, `Room_Kind`, `Room.exit_unlocked: bool`, `room_seeds: [10]u32`.
- Procedury: `run_init`, `enter_room(g: ^Game, index: int)`, `try_use_exit`, `advance_room`, `floor_for_room`. Běžné indexy 0..8, boss 9, patro `min(index/3,2)`.
- Vstup: jednorázové E, vzdálenost, unlocked; výstup: změna indexu a scény. Závislosti: RNG, mapy, kamera, Player. Trvalé atributy hráče se při přechodu nesmějí resetovat.

#### F. Očekávaný výsledek

E u výstupu přesune hráče do další mapy; debug ukazuje patro 1/3 a místnost; desátá je boss aréna.

#### G. Testování

- [ ] Projdi všech 10 map a ověř posloupnost 1–3, 4–6, 7–9, boss.
- [ ] Stiskni E mimo dosah a drž E během přechodu: žádný neoprávněný nebo dvojitý přechod.
- [ ] Zkus E v boss aréně; index se nezvýší nad 9.
- [ ] Porovnej mapy stejného run seedu při dvou průchodech; zkontroluj zachování rychlosti hráče.

#### H. Kritéria dokončení

- [ ] Existuje přesně 10 dostupných scén v pořadí.
- [ ] Přechod funguje jen u odemčených dveří a v dosahu.
- [ ] Staré mapy se uvolňují a hráčovy trvalé atributy zůstávají.

- [ ] Všechny povinné denní testy jsou PASS, regresní smoke test prošel, build funguje a neexistuje známá kritická chyba.

#### I. Výstupy dne

Rozšířený `dungeon.odin`, Run_State v Game, test úplného průchodu.


---

<a id="den-9"></a>
### Den 9 – Enemy systém a první nepřítel

**Datum:** 9. prosince 2026

#### B. Cíl dne

Zavést správu nepřátel, vytvořit Slime a deterministické bezpečné spawnování v místnosti. Nepřítel zatím stojí.

#### C. Vysvětlení

Nejdřív se oddělí data nepřátel od AI a combat logiky. Typové statistiky umožní později přidat variace bez kopírování celého systému.

#### D. Konkrétní úkoly

- [ ] Založ `enemy.odin` a `Enemy_Kind`, `Enemy` s id, pos, half_size, hp, max_hp, speed, damage a alive.
- [ ] Vytvoř konfiguraci Slime (30 HP, 90 px/s, hitbox 24 × 24), další typy přijdou zítra.
- [ ] Game vlastní `[dynamic]Enemy`; inicializuj a uvolni jej spolu s během, při přechodu jej vyprázdni.
- [ ] Vyber spawn z dosažitelných Floor buněk; vyžaduj AABB bez zdi, vzdálenost od hráče nejméně 160 px a od jiných spawnů 48 px.
- [ ] Přidej 2–3 Slime v běžné místnosti; omez náhodné pokusy, při neúspěchu projdi kandidáty lineárně.
- [ ] Vykresli nepřátele zeleně s debug id a hitboxem; nepřidávej zatím poškození ani zamykání dveří.

#### E. Technická specifikace

- Struktury: `Enemy_Kind :: enum { Slime, Skeleton, Brute }`, `Enemy`, `Game.enemies: [dynamic]Enemy`, `next_enemy_id: int`.
- Procedury: `enemy_make(kind: Enemy_Kind, pos: rl.Vector2, id: int) -> Enemy`, `spawn_room_enemies`, `enemy_render`, `enemy_clear`.
- Vstup: místnost, oddělený spawn RNG, počet; výstup: pole validních nepřátel. Navazuje na Room, BFS a kolize. ID jsou unikátní v rámci běhu.

#### F. Očekávaný výsledek

V každé běžné místnosti stojí viditelní nepřátelé na bezpečných pozicích, po přechodu zmizí stará skupina.

#### G. Testování

- [ ] Ověř 100 seedů a počet 2–3; každý AABB je mimo zeď a 160 px od spawnu hráče.
- [ ] Zkontroluj unikátní ID a vzdálenosti mezi nepřáteli.
- [ ] Přejdi 9 místností; pole obsahuje jen aktuální skupinu.
- [ ] Stejný seed dává stejné spawny; zkus vynucený neúspěch spawn pokusu.

#### H. Kritéria dokončení

- [ ] Všechny Slime mají správné statistiky a render.
- [ ] Spawn nikdy nekoliduje se zdí nebo hráčovým startem.
- [ ] Pole se čistí bez duplicit nebo neplatných pointerů.

- [ ] Všechny povinné denní testy jsou PASS, regresní smoke test prošel, build funguje a neexistuje známá kritická chyba.

#### I. Výstupy dne

`src/enemy.odin`, Enemy model, spawn systém a testy.


---

<a id="den-10"></a>
### Den 10 – Enemy AI a pronásledování

**Datum:** 10. prosince 2026

#### B. Cíl dne

Zprovoznit tři typy nepřátel s jednoduchým pronásledováním, kolizemi a omezenou schopností obejít překážky.

#### C. Vysvětlení

Přímé pronásledování přes zdi není použitelné. Levné řešení je sdílené BFS pole vzdáleností od hráčovy buňky, které nepřátelé použijí jen při blokaci přímé cesty. Nevyžaduje samostatné A* pro každého.

#### D. Konkrétní úkoly

- [ ] Doplň Skeleton a Brute se statistikami z MVP, hitboxy 22 × 22 a 28 × 28.
- [ ] Uprav spawn podle patra a garantuj typy: místnost 0 Slime, 3 Skeleton, 6 Brute; ostatní náhodně z odemčených typů.
- [ ] Každý frame spočítej směrový vektor k hráči; zastav při vzdálenosti 30 px a používej `move_with_collision`.
- [ ] Pokud se nepřítel blokuje déle než 0,3 s nebo je mimo přímou cestu, zvol sousední Floor s nižší BFS vzdáleností a jdi ke středu buňky; nedělej náhodné změny každý frame.
- [ ] Přepočítej BFS při změně hráčovy buňky, nejvýše 5× za sekundu; nepřístupné označ −1.
- [ ] Přidej jemné oddělení nepřátel jako omezený odpudivý vektor, aplikovaný také přes kolizi; pokud uvíznou, preferuj navigaci před separací.
- [ ] Vykresli typy odlišnou barvou/siluetou a v debug směr pohybu.

#### E. Technická specifikace

- Struktury: Enemy rozšiř o `blocked_time: f32`, `waypoint: rl.Vector2`, `has_waypoint: bool`; Room nebo Game drží opakovaně použitelné `[dynamic]int` distance a queue.
- Procedury: `enemy_update_all`, `enemy_update`, `build_distance_field`, `choose_neighbor`, `separation_vector`.
- Vstupy: dt, Player.pos, mapová průchodnost; výstup: bezpečné pozice a směry. BFS používá průchodnost pro největší AABB, u 32px dlaždice je 28px hitbox při centrování bezpečný. Navazuje na dny 6–9.

#### F. Očekávaný výsledek

Tři rozlišitelní nepřátelé sledují hráče různými rychlostmi a většinu běžných překážek obejdou.

#### G. Testování

- [ ] Změř posun každého typu na volné podlaze za 1 s; odpovídá rychlostem ±2 px před kontaktem.
- [ ] Odděl hráče překážkou; nepřítel se dostane na druhou stranu v testovací mapě do 15 s.
- [ ] Zkontroluj 5 nepřátel v úzké části mapy; nikdo neprojde Wall.
- [ ] Nech AI běžet 2 minuty a sleduj FPS, NaN a uváznutí; zopakuj na 5 seedech.

#### H. Kritéria dokončení

- [ ] Všechny tři typy lze potkat v běhu.
- [ ] AI respektuje zdi, reaguje na pohyb hráče a zvládne testovací překážku.
- [ ] Přepočet navigace je omezený a debug umožňuje diagnostiku.

- [ ] Všechny povinné denní testy jsou PASS, regresní smoke test prošel, build funguje a neexistuje známá kritická chyba.

#### I. Výstupy dne

Rozšířený `enemy.odin`, BFS navigace v `dungeon.odin`, testy AI.


---

<a id="den-11"></a>
### Den 11 – Combat a útoky hráče

**Datum:** 11. prosince 2026

#### B. Cíl dne

Implementovat směrový melee útok s cooldownem a přesným výběrem cílů. Nepřátelé už mohou být zasaženi a zemřít; hráč dostane plné HP až zítra.

#### C. Vysvětlení

Útok je jednorázová akce s vizuálním feedbackem, ne poškození každý frame. Směr je odvozen od myši ve světě, výseč umožní zasáhnout více nepřátel.

#### D. Konkrétní úkoly

- [ ] Přidej Player.damage=20, attack_cd=0 a input `attack_pressed` z levého tlačítka myši.
- [ ] Při validním stisku a nulovém cooldownu spočítej normalizovaný směr k world kurzoru; při nulové vzdálenosti použij facing.
- [ ] Pro každý živý cíl ověř vzdálenost středů ≤75 px a skalární součin směru s normalizovaným vektorem k cíli ≥0,5 (polovina 120°). Cíl přímo ve středu povol.
- [ ] Ověř viditelnost přes tilemapu vzorkováním úsečky po nejvýše 8 px; zeď mezi středy blokuje zásah.
- [ ] Aplikuj damage jednou na cíl, nastav cooldown 0,40 s, ukaž krátký efekt výseče nebo čáry po 0,12 s.
- [ ] Označ nepřátele s hp≤0 jako mrtvé, po iteraci je odstraň; XP a loot zatím nepřidávej.
- [ ] Zobraz HP nepřítele v debug a stav cooldownu; nezamykej dveře do dne 16.

#### E. Technická specifikace

- Struktury: `Attack_Config` (range, dot_min, cooldown, damage), Player attack_cd, `Attack_Visual` (origin, dir, remaining).
- Procedury: `try_player_attack`, `attack_hits_target`, `line_clear`, `damage_enemy`, `remove_dead_enemies`; `Vector2DotProduct` a `Vector2Normalize` jsou Raylib API.
- Vstup: `IsMouseButtonPressed(.LEFT)`, world kurzor, dt, enemies; výstup: HP, efekt, odstranění mrtvých. Navazuje na Camera2D, Enemy a mapu.

#### F. Očekávaný výsledek

Kliknutím zasáhneš nepřítele před hráčem, můžeš zlikvidovat skupinu a vidíš efekt útoku.

#### G. Testování

- [ ] Slime po prvním zásahu má 10 HP, po druhém zmizí.
- [ ] Cíl za hráčem, 76 px daleko nebo za zdí není zasažen; cíl v 75 px a na hranici 60° je zasažen s tolerancí float.
- [ ] Dva cíle ve výseči dostanou každý právě 20 dmg, třetí mimo nedostane nic.
- [ ] Klikni rychle 10× během 0,3 s: projde nejvýše jeden útok; při držení tlačítka se neopakuje.

#### H. Kritéria dokončení

- [ ] Směr útoku odpovídá kurzoru a respektuje dosah, úhel, zdi.
- [ ] Cooldown je časový a každý platný útok zasáhne cíl nejvýše jednou.
- [ ] Mrtví nepřátelé nepokračují v AI ani renderu.

- [ ] Všechny povinné denní testy jsou PASS, regresní smoke test prošel, build funguje a neexistuje známá kritická chyba.

#### I. Výstupy dne

`src/combat.odin`, Player combat data, debug efekt a testy zásahů.


---

<a id="den-12"></a>
### Den 12 – HP, poškození a smrt

**Datum:** 12. prosince 2026

#### B. Cíl dne

Přidat HP hráče, kontaktní útoky nepřátel, nezranitelnost, jednotné zpracování smrti a provizorní Game Over.

#### C. Vysvětlení

Poškození musí být předvídatelné a nesmí hráče zabít během jediného frame kvůli překryvu. Smrt je událost, ne opakovaný stav vyvolávající odměny.

#### D. Konkrétní úkoly

- [ ] Přidej Player.hp/max_hp=100, hurt_cd=0; centralizuj `damage_player`, `heal_player` a `damage_enemy` s clampem na 0..max_hp.
- [ ] Nepřítel v dosahu 32 px od hráče zahájí windup 0,25 s; po dokončení ověř stále platný dosah a volnou úsečku.
- [ ] Po pokusu nastav nepříteli cooldown 1,0 s; hráč při platném zásahu získá nezranitelnost 0,65 s a krátké bliknutí.
- [ ] V každém update zpracuj úmrtí nepřátel pouze jednou; před odstraněním vytvoř `Death_Event` s id, kind a pos pro budoucí odměny.
- [ ] Pokud player.hp==0, nastav Game_Over a zastav simulaci; R dočasně spustí nový běh přes společný reset.
- [ ] Zajisti, že restart resetuje mapu, enemy pole, Player, run index a časové příznaky, ale ne okno.
- [ ] Doplň debug ovládání pro odebrání HP jen ve vývojovém režimu, případně testuj přímo proceduru.

#### E. Technická specifikace

- Struktury: `Death_Event`, `Enemy.attack_cd`, `windup`, `attack_pending`, `Player.hurt_cd`, Game_Mode.Game_Over, dočasná `[dynamic]Death_Event`.
- Procedury: `damage_player(g: ^Game, amount: int) -> bool`, `heal_player`, `update_enemy_attack`, `collect_deaths`, `reset_run`. Bool indikuje skutečně přijatý zásah; neplatné záporné damage odmítni.
- Vstup: dt, dosah, HP a útok; výstup: clampnuté HP, death events a změna režimu. Navazuje na combat, AI, Run_State.

#### F. Očekávaný výsledek

Nepřátelé zraňují hráče, krátce bliká a po smrti vidí provizorní Game Over; R spustí nový běh.

#### G. Testování

- [ ] Slime po platném útoku sníží 100→90; další během 0,65 s HP nezmění.
- [ ] Uhni z dosahu během windupu: poškození 0, cooldown se spotřebuje.
- [ ] Aplikuj damage 999: HP=0, nikdy záporné; při léčení nad maximum zůstane max.
- [ ] Po smrti 10 s nehýbej ani neútoč: svět se nemění; restart 10× vrátí HP 100 a index 0.
- [ ] Zabij dva nepřátele ve stejném frame: dvě jedinečné události, příští frame žádné.

#### H. Kritéria dokončení

- [ ] HP, invulnerability a cooldowny splňují testy.
- [ ] Smrt zastaví simulaci a restart obnoví běh.
- [ ] Death event vznikne jednou pro každého mrtvého nepřítele.

- [ ] Všechny povinné denní testy jsou PASS, regresní smoke test prošel, build funguje a neexistuje známá kritická chyba.

#### I. Výstupy dne

Rozšířený `combat.odin`, Player/Enemy HP, `reset_run`, provizorní Game Over.


---

<a id="den-13"></a>
### Den 13 – Loot a drop systém

**Datum:** 13. prosince 2026

#### B. Cíl dne

Přidat léčivé předměty, které vznikají při smrti nepřítele a hráč je může sebrat, aniž by se léčba nebo odměna duplikovala.

#### C. Vysvětlení

Drop je oddělený od XP. Vzniká z jednorázové Death_Event, nikoli z každého frame s nulovým HP. Oddělený RNG stream zajistí, že loot nezmění generování budoucích map.

#### D. Konkrétní úkoly

- [ ] Vytvoř `Loot_Kind.Heal` a `Pickup` s pozicí, amount=20 a active.
- [ ] Přidej do Game `[dynamic]Pickup` a loot RNG odvozený z run seedu jiným konstantním mixem než layout.
- [ ] Při každé Death_Event běžného nepřítele vylosuj celé číslo 0..99; hodnoty pod 25 vytvoří pickup na místě smrti.
- [ ] Ověř, že pickup není ve zdi; pokud pozice není bezpečná, použij střed nejbližší dosažitelné Floor buňky.
- [ ] V update ověř vzdálenost hráče ≤24 px; při HP pod maximem aplikuj léčení a označ pickup neaktivní, jinak ponech na místě.
- [ ] Po iteraci odstraň neaktivní pickupy, při přechodu a restartu vyčisti pole; vykresli lahvičku odlišnou od nepřátel.
- [ ] Zobraz krátký text +20 HP (skutečně obnovenou hodnotu při clampu), zatím pomocí debug overlaye.

#### E. Technická specifikace

- Struktury: `Pickup :: struct { kind: Loot_Kind, pos: rl.Vector2, amount: int, active: bool }`, `Game.pickups`, `loot_rng`.
- Procedury: `spawn_loot_from_death`, `update_pickups`, `pickup_render`, `clear_pickups`, `heal_player` ze dne 12.
- Vstup: death event, RNG, pozice a HP hráče; výstup: nový pickup nebo změna HP a odstranění předmětu. Navazuje na eventy a vlastnictví polí.

#### F. Očekávaný výsledek

Po zabití nepřátel se občas objeví červená lahvička; při přiblížení vyléčí postavu a zmizí, pokud má hráč zranění.

#### G. Testování

- [ ] Vynuť RNG hodnoty 24 a 25: první vytvoří pickup, druhá nikoli.
- [ ] Při HP 50 seber lahvičku: 70 HP; při HP 95: 100 HP; při 100 zůstává pickup na zemi.
- [ ] Zůstaň stát na sebraném pickupu 2 s: HP se dále nemění.
- [ ] Přejdi místnost nebo restartuj: žádný starý loot; stejný loot seed a pořadí eventů reprodukuje dropy.
- [ ] Pro 1000 losování ověř orientační četnost 20–30 % (diagnostika; deterministické hranice jsou závazný test).

#### H. Kritéria dokončení

- [ ] Pickup vzniká pouze z jednorázového eventu.
- [ ] Léčení je clampnuté a sebrání jednorázové.
- [ ] Loot nemění layout RNG a nepřežívá přechod místnosti.

- [ ] Všechny povinné denní testy jsou PASS, regresní smoke test prošel, build funguje a neexistuje známá kritická chyba.

#### I. Výstupy dne

`src/loot.odin`, loot RNG, pickup systém, výsledky hraničních testů.


---

<a id="den-14"></a>
### Den 14 – XP, levelování a vylepšování

**Datum:** 14. prosince 2026

#### B. Cíl dne

Zavést progresi v rámci jednoho běhu a bezpečnou volbu jednoho ze tří upgradeů při každém levelu.

#### C. Vysvětlení

XP motivují k boji a dávají hráči rostoucí sílu. Upgrade volba zastaví simulaci, aby hráč nebyl trestán za čtení. Přebytečné XP se zachovávají.

#### D. Konkrétní úkoly

- [ ] Přidej Player.xp=0, level=1, xp_needed=30 a `pending_levels` v Game.
- [ ] Při Death_Event přidej XP podle typu; odečítej práh ve smyčce, zvyš level a další práh o 15, za každý level přidej čekající volbu.
- [ ] Po dokončení běžného update přejdi do Level_Up, pokud hráč žije a není konec hry.
- [ ] V režimu Level_Up zobraz tři textové volby; klávesy 1/2/3 jsou jednorázový vstup, ne držení.
- [ ] Implementuj +5 damage, +20 max_hp a heal +20, +20 speed do max 340; po dosažení stropu rychlosti volbu zakaž a vysvětli proč.
- [ ] Po volbě odečti jednu čekající volbu; pokud zbývá další, zůstaň v Level_Up, jinak pokračuj v Playing.
- [ ] Při restartu resetuj progresi; při přechodu místnosti ji zachovej. Vykresli XP/level zatím debug textem.

#### E. Technická specifikace

- Struktury: `Upgrade_Kind :: enum { Damage, Health, Speed }`, Player xp/level/xp_needed, Game.pending_levels, Game_Mode.Level_Up.
- Procedury: `grant_xp`, `xp_for_enemy`, `apply_upgrade(g: ^Game, kind: Upgrade_Kind) -> bool`, `update_level_up`, `render_level_up`.
- Vstupy: death events, `IsKeyPressed(.ONE/.TWO/.THREE)` (samostatné hodnoty enumu), aktuální mode; výstup: XP, úrovně, statistiky a návrat do hry. Navazuje na dny 11–13.

#### F. Očekávaný výsledek

Po dosažení 30 XP se hra zastaví a zobrazí nabídku; po volbě je změna okamžitě vidět v boji nebo pohybu.

#### G. Testování

- [ ] Přidej 29 XP: bez levelu; +1: level 2, xp 0, práh 45, jedna volba.
- [ ] Přidej 100 XP od začátku: level 3, xp 25, práh 60, dvě volby.
- [ ] Vyber HP při 50/100: 70/120; damage 20→25; speed 220→240; při 340 nelze zvolit speed.
- [ ] Drž klávesu při dvou volbách; jedna fyzická aktivace nesmí spotřebovat obě.
- [ ] Během nabídky se 5 s nepohybují nepřátelé a cooldowny stojí; po restartu level 1.

#### H. Kritéria dokončení

- [ ] XP vzniká právě jednou za smrt a přebytek se zachovává.
- [ ] Každý level poskytne právě jeden upgrade, všechny tři druhy fungují.
- [ ] Level_Up zastaví simulaci; přechod místnosti zachová a restart resetuje progresi.

- [ ] Všechny povinné denní testy jsou PASS, regresní smoke test prošel, build funguje a neexistuje známá kritická chyba.

#### I. Výstupy dne

`src/progression.odin`, Level_Up režim, tři upgrady, testy XP prahů.


## Týden 3 – Obsah hry

---

<a id="den-15"></a>
### Den 15 – HUD a uživatelské rozhraní

**Datum:** 15. prosince 2026

#### B. Cíl dne

Nahradit vývojové informace čitelným HUDem s HP, XP, levelem, patrem, počtem nepřátel a stavem útoku. Vylepšit volbu upgradu.

#### C. Vysvětlení

HUD musí sdělit stav bez potřeby debug režimu. Všechny obrazovkové prvky kresli po EndMode2D; UI odráží skutečný stav a nemění jej při renderu.

#### D. Konkrétní úkoly

- [ ] Vytvoř `ui.odin` a `draw_bar` pro poměr value/max s clampem 0..1 a ochranou nulového maxima.
- [ ] Vlevo nahoře zobraz HP jako bar a text, XP/level pod ním; vpravo patro, room a počet živých nepřátel.
- [ ] Dole zobraz stav útoku: připraven nebo poměr zbývajícího cooldownu, krátkou nápovědu WASD/LMB/E/Esc.
- [ ] U dveří zobraz E pouze v interakčním dosahu; skutečný stav locked/unlocked čti z Room.
- [ ] V Level_Up vykresli ztmavený svět a tři karty s přesnými hodnotami, klávesou a zakázaným speed upgradem při limitu.
- [ ] Ponech F3 overlay oddělený, vypnutý při běžném startu; statické texty nepřiděluj dynamicky každý frame.

#### E. Technická specifikace

- Struktury: `Ui_Layout` jako konstanty rectangle, volitelně `Ui_Colors`; UI čte Game, nevlastní kopii HP/XP.
- Procedury: `render_hud`, `draw_bar(rect: rl.Rectangle, value, maximum: f32, ...)` (doplň parametry barvy), `render_level_up`, `render_debug`.
- API: `DrawRectangleRec`, `DrawText`, `MeasureText`, `TextFormat` pro okamžitě spotřebovaný text; neukládej vrácený dočasný cstring. Vstupy: Game a screen rozměry; výstup: obraz. Navazuje na Player, Room, Combat a Progression.

#### F. Očekávaný výsledek

Hráč může hrát bez F3: vidí HP a progres, pozná připravený útok a umí vybrat upgrade.

#### G. Testování

- [ ] Ověř bary při 0, 50, 100 % a maximum=0; žádná záporná šířka nebo NaN.
- [ ] Pohybuj kamerou ve všech směrech: HUD zůstává na stejných pixelech.
- [ ] Způsob damage, heal, XP a level: hodnoty se aktualizují ve stejném vykreslení.
- [ ] Ověř 1280×720, dlouhé texty a kontrast; žádná karta mimo obraz ani přes důležité informace.

#### H. Kritéria dokončení

- [ ] HUD zobrazuje správné hodnoty v reálném čase.
- [ ] Upgrade nabídka je srozumitelná bez debug režimu.
- [ ] Všechny UI prvky jsou mimo kameru a render je bez vedlejších efektů.

- [ ] Všechny povinné denní testy jsou PASS, regresní smoke test prošel, build funguje a neexistuje známá kritická chyba.

#### I. Výstupy dne

`src/ui.odin`, HUD, karty upgradu, debug overlay.


---

<a id="den-16"></a>
### Den 16 – Room challenges a postup dungeonem

**Datum:** 16. prosince 2026

#### B. Cíl dne

Proměnit volný průchod v plnohodnotný herní cyklus: vstup, boj, vyčištění, odemčení dveří, další místnost a patro.

#### C. Vysvětlení

Uzamčené dveře dávají boji účel. MVP challenge je poražení všech nepřátel; nepotřebuje časované úkoly ani puzzle. Odměna je XP a loot, mezi patry navíc malé garantované léčení.

#### D. Konkrétní úkoly

- [ ] Přidej `Room_Phase` Active/Cleared a nastav Active až po úspěšném spawnu; exit je zamčený.
- [ ] Po zpracování death events a odstranění mrtvých spočítej živé; nula u běžné místnosti vyvolá clear právě jednou a odemkne exit.
- [ ] Při přechodu mezi patry aplikuj jednorázové léčení +20 HP; přechod do boss arény není nové patro.
- [ ] Pro indexy 0..2 spawn 2–3, 3..5 3–4, 6..8 4–5 nepřátel, garantuj typy podle dne 10.
- [ ] Pokud generátor nebo spawn validace selže, použij jednoduchou fallback místnost a předem známé bezpečné pozice; neodemkni prázdnou místnost omylem.
- [ ] Vykresli locked/clear dveře, stav challenge a krátké oznámení Room cleared; nápověda E pouze u odemčených dveří.
- [ ] Ověř, že level-up z posledního zabití musí být vyřešen před dalším přechodem.

#### E. Technická specifikace

- Struktury: `Room_Phase`, Room.phase, `Run_State.rooms_cleared: int`, příznak jednorázové odměny implicitně v přechodu Active→Cleared.
- Procedury: `update_room_challenge`, `on_room_cleared`, `try_use_exit`, `advance_room`, `spawn_room_enemies`.
- Vstupy: živí nepřátelé, E, mode, vzdálenost; výstup: unlock a další scéna. Závisí na AI, combat, XP, loot a HUD. Boss má vlastní pravidla dne 17.

#### F. Očekávaný výsledek

V každé místnosti musíš nejprve porazit celou skupinu, teprve poté se dveře odemknou; postup do dalšího patra zachová atributy.

#### G. Testování

- [ ] Stiskni E u zamčených dveří: index beze změny.
- [ ] Zabij všechny kromě jednoho: locked; posledního: cleared právě jednou a počitadlo +1.
- [ ] Zůstaň 5 s v prázdné místnosti: žádná další odměna ani změna počitadla.
- [ ] Přejdi z indexu 2 na 3 a 5 na 6: heal +20 s clampem; mezi běžnými místnostmi ne.
- [ ] Otestuj poslední kill s level-upem a E ve stejném frame; přechod až po volbě a novém E.

#### H. Kritéria dokončení

- [ ] Všech 9 běžných místností vyžaduje boj.
- [ ] Odemčení a mezifloor heal jsou jednorázové.
- [ ] Neexistuje známý softlock ve spawn/clear/exit toku.

- [ ] Všechny povinné denní testy jsou PASS, regresní smoke test prošel, build funguje a neexistuje známá kritická chyba.

#### I. Výstupy dne

Rozšířený `dungeon.odin`, Room_Phase, HUD challenge, integrační průchod.


---

<a id="den-17"></a>
### Den 17 – Boss fight

**Datum:** 17. prosince 2026

#### B. Cíl dne

Vytvořit samostatnou finální arénu a bosse s 350 HP, dvěma čitelnými útoky a druhou fází. Porážka bosse ukončí běh výhrou.

#### C. Vysvětlení

Boss je vrchol hry a musí být porazitelný učením vzorců, nikoli náhodou. Stavový automat s telegraphy je jednodušší než komplikovaný AI systém. Použij otevřenou arénu bez vnitřních stěn.

#### D. Konkrétní úkoly

- [ ] Vytvoř `boss.odin`, `Boss` a `Boss_Phase` (Chase, Windup_Slam, Windup_Charge, Charge, Recover, Dead); spawn ve středu arény, hráč u vstupu.
- [ ] Při Chase se přibližuj 85 px/s, dokud není hráč do 160 px nebo neuplyne 3 s; útoky střídej slam/charge.
- [ ] Slam: 0,8 s varování v kruhu 115 px kolem bosse, potom jednorázově 30 dmg, pokud je hráč uvnitř; následně recover 1,1 s.
- [ ] Charge: 0,7 s varování v zamčeném směru k hráči, potom pohyb 420 px/s max 0,45 s přes kolize; zásah při překryvu AABB za 25 dmg nejvýše jednou za charge, zastav u zdi.
- [ ] Při HP ≤175 zkrať recover na 0,65 s, varování ponech stejné; nepřepínej stav uprostřed útoku.
- [ ] Zapoj boss do `try_player_attack` stejnou výsečí, dosahem a line_clear (hitbox bosse 48×48; otevřená aréna umožní přístup).
- [ ] Při hp=0 deaktivuj boss AI a efekty, nastav Victory pouze pokud hráč žije; žádné běžné loot/XP z bosse.
- [ ] Vykresli telegraph kruh nebo pruh, odliš charge směr a přidej boss HP bar nahoře uprostřed.

#### E. Technická specifikace

- Struktury: `Boss`, `Boss_Phase`, timer, locked_dir, charge_hit, attack_index, HP; Game má `boss_active: bool` a Boss hodnotou.
- Procedury: `boss_init`, `boss_update`, `boss_damage`, `boss_render`, `render_boss_hud`; společný `damage_player`, `move_with_collision`, `attack_hits_target`.
- Vstupy: dt, Player, collision, attack; výstupy: stavy bosse, telegraph, damage, Victory. API: `CheckCollisionRecs`, `DrawCircleLines`, `DrawLineEx`. Navazuje na challenge a combat.

#### F. Očekávaný výsledek

V desáté místnosti je skutečný boss, hráč uhýbá varováním, útočí mezi nimi a po výhře vidí provizorní Victory.

#### G. Testování

- [ ] Sleduj dva celé cykly: slam a charge se střídají, varování předchází damage.
- [ ] Zůstaň v kruhu při dopadu a pak mimo: 30 dmg versus 0; charge při překryvu maximálně 25 dmg za útok.
- [ ] Zablokuj charge zdí: boss neprojde ven; otestuj velké dt v podkrocích a průběžný kontakt.
- [ ] Sniž HP z 176 na 175: další recover kratší, stávající telegraph nezrychlí.
- [ ] Zabij bosse a hráče ve stejném frame testovací událostí: Game Over má přednost.
- [ ] Vyhraj bez debug zásahu alespoň jednou a ověř, že boss po smrti neútočí.

#### H. Kritéria dokončení

- [ ] Dva útoky mají správné varování, damage a recovery.
- [ ] Boss lze porazit běžným útokem, má druhou fázi a nezpůsobí softlock.
- [ ] Victory se spustí jednou a ukončí simulaci.

- [ ] Všechny povinné denní testy jsou PASS, regresní smoke test prošel, build funguje a neexistuje známá kritická chyba.

#### I. Výstupy dne

`src/boss.odin`, boss HUD, aréna, provizorní Victory, testovací záznam výhry.


---

<a id="den-18"></a>
### Den 18 – Animace, particles a vizuální efekty

**Datum:** 18. prosince 2026

#### B. Cíl dne

Převést placeholdery na konzistentní pixel-art vzhled bez změny funkčních hitboxů; přidat čitelné efekty pohybu, útoku, zásahu a smrti.

#### C. Vysvětlení

Vizuální feedback pomáhá orientaci a vnímání boje. Animace je kosmetická: nesmí řídit damage. Použij vlastní jednoduché PNG nebo licencované assety, minimum snímků stačí.

#### D. Konkrétní úkoly

- [ ] Připrav 16px tileset, sprite hráče (idle 1–2, walk 2–4 framy), tři nepřátele a bosse, pickup; zapiš zdroj a licenci každého assetu.
- [ ] V `assets.odin` načti textury jednou po InitWindow, nastav point filtering; zkontroluj existenci a validitu, při chybě použij geometrický fallback.
- [ ] Implementuj `Animation` (frame, elapsed, frame_count, frame_duration) a update pouze v Playing; vykresluj frame pomocí source rect a destination rect se středem entity.
- [ ] Doplň attack slash, hit flash, death burst; částice mají pos, vel, remaining, color a jsou čistě kosmetické.
- [ ] Omez částice na 128, spawn max 8 na smrt a 4 na zásah, při dosažení limitu nové zahodit; nepoužívej nové alokace pro každý particle.
- [ ] Přidej tmavou paletu, světlé siluety a kontrast telegraphů; debug hitbox nech viditelný volitelně.
- [ ] Při změně místnosti a restartu vyčisti efekty, při shutdown uvolni každou validní texturu právě jednou.

#### E. Technická specifikace

- Struktury: `Assets` s `rl.Texture2D` a loaded flags, `Animation`, `Particle`, pevné pole 128 částic nebo dynamické s předalokací.
- Procedury: `assets_load`, `assets_unload`, `animation_update`, `draw_sprite`, `effects_update`, `effects_spawn`, `effects_render`. API: `LoadTexture`, `SetTextureFilter(texture, .POINT)`, `DrawTexturePro`, `UnloadTexture`.
- Vstupy: dt, pohyb a combat eventy; výstup: animace a obraz. Vizuální RNG oddělen od layout/spawn/loot. Navazuje na všechny entity a combat.

#### F. Očekávaný výsledek

Hra má dark fantasy pixel-art vzhled, viditelné útoky, záblesky a krátké částice, při chybě souboru zůstává hratelná.

#### G. Testování

- [ ] Porovnej F3 hitbox před/po výměně sprite; kolize a dosah stejné.
- [ ] Při pohybu se mění walk frame, v klidu idle; při pause/level-up animace a particles stojí.
- [ ] Vynuť 200 spawnů částic: počet nikdy >128 a efekt po čase zmizí.
- [ ] Dočasně přejmenuj texturu: hra nespadne a zobrazí fallback; poté obnov soubor.
- [ ] Restartuj 20×: textury se znovu nenačítají a staré efekty nezůstávají.

#### H. Kritéria dokončení

- [ ] Všechny povinné entity mají odlišný čitelný vzhled.
- [ ] Efekty neovlivňují gameplay ani RNG generování.
- [ ] Assety mají licenci, správný lifecycle a bounded particles.

- [ ] Všechny povinné denní testy jsou PASS, regresní smoke test prošel, build funguje a neexistuje známá kritická chyba.

#### I. Výstupy dne

`src/assets.odin`, `src/effects.odin`, PNG v `assets/textures`, `docs/asset-credits.md`.


---

<a id="den-19"></a>
### Den 19 – Zvuky a hudba

**Datum:** 19. prosince 2026

#### B. Cíl dne

Doplnit zvukovou odezvu útoku, zásahu, smrti, lootu a dveří a jednu smyčku dungeonové hudby. Hra musí fungovat i bez zvukového zařízení.

#### C. Vysvětlení

Audio se spouští z událostí, nikoli z renderu nebo trvalého stavu. Raylib music stream vyžaduje pravidelný update; prostředky mají vlastní životní cyklus mimo restart běhu.

#### D. Konkrétní úkoly

- [ ] Připrav krátké WAV pro swing, hit, player hurt, pickup, room clear a boss death; přidej OGG hudbu a zaznamenej licence.
- [ ] Po okně zavolej `InitAudioDevice` a ověř `IsAudioDeviceReady`; při selhání přepni audio do disabled.
- [ ] Načti zvuky přes LoadSound a hudbu přes LoadMusicStream pouze jednou; otestuj soubory a validitu podle bindingu, chybějící zvuk přeskoč.
- [ ] Připoj PlaySound k úspěšnému útoku a skutečným událostem damage/pickup/clear, ne každému frame; při více stejných eventech v jednom frame stačí jeden zvuk.
- [ ] Spusť hudbu jednou, v main smyčce volej UpdateMusicStream i v menu a pauze (hudba může hrát dál).
- [ ] Nastav music volume 0,35, SFX 0,65; přidej M jako mute toggle, zachovej nastavení přes restart.
- [ ] Při shutdown zastav stream, uvolni Music a Sound a teprve potom CloseAudioDevice; následně zavři okno.

#### E. Technická specifikace

- Struktury: `Audio` (sounds, music, ready flags, muted, music_started), vlastník v Game/Assets oddělený od Run_State.
- Procedury: `audio_init`, `audio_update`, `audio_play`, `audio_set_muted`, `audio_shutdown`. API: `LoadSound`, `PlaySound`, `SetSoundVolume`, `LoadMusicStream`, `PlayMusicStream`, `UpdateMusicStream`, `SetMusicVolume`, `StopMusicStream`, `UnloadMusicStream`, `UnloadSound`.
- Vstup: combat/loot/room eventy, M; výstup: přehrání a hlasitost. Navazuje na lifecycle a jednorázové události.

#### F. Očekávaný výsledek

Hudba hraje na pozadí, úspěšné akce mají odpovídající zvuk, mute okamžitě funguje a hratelnost není závislá na audiu.

#### G. Testování

- [ ] Drž útok nebo stůj na pickupu: zvuk se nespouští každý frame.
- [ ] Poslouchej alespoň dva cykly hudby, bez výpadků způsobených chybějícím stream update.
- [ ] Přepni mute dvakrát, restartuj: nastavení zůstává; hudba se nespustí podruhé paralelně.
- [ ] Přejmenuj jeden WAV a otestuj zařízení bez audia: hra běží bez pádu; obnov soubory.
- [ ] Ukonči hru během přehrávání a ověř čisté ukončení.

#### H. Kritéria dokončení

- [ ] Existuje hudba a základní SFX pro uvedené události.
- [ ] Audio lifecycle je správný a restart neduplikuje stream.
- [ ] Chybějící zařízení/asset nezablokuje gameplay.

- [ ] Všechny povinné denní testy jsou PASS, regresní smoke test prošel, build funguje a neexistuje známá kritická chyba.

#### I. Výstupy dne

`src/audio.odin`, `assets/sounds`, `assets/music`, licence a audio testy.


---

<a id="den-20"></a>
### Den 20 – Main menu, pause a restart

**Datum:** 20. prosince 2026

#### B. Cíl dne

Vytvořit plnohodnotné hlavní a pauzovací menu s konzistentním ovládáním a jediným resetem běhu.

#### C. Vysvětlení

Game_Mode je autoritativní stavový automat. Menu se nesmí překrývat s aktivní simulací. Restart vytvoří nový běh, ale nepřenačítá assety ani okno.

#### D. Konkrétní úkoly

- [ ] Rozšiř Game_Mode o Main_Menu; po inicializaci assetů startuj v menu bez běžící simulace.
- [ ] Zruš výchozí zavření přes Esc pomocí `SetExitKey` s nulovou hodnotou `rl.KeyboardKey(0)` (ověř podpis v instalovaném bindingu). Křížek okna zůstává aktivní.
- [ ] Vytvoř jednoduché tlačítko (rectangle, text, hover) a hit-test přes `CheckCollisionPointRec`; aktivuj jednorázovým LMB nebo Enter na hlavní akci.
- [ ] Main menu: New Game, Quit, krátké ovládání; New Game volá reset_run s novým seedem.
- [ ] Esc v Playing přepne Paused, Esc nebo Resume v Paused pokračuje; Restart vytvoří nový běh, Main Menu uvolní data běhu a vrátí menu.
- [ ] Při změně mode ukonči zpracování vstupu daného frame, aby stejný click nebyl útok; v Level_Up Esc nic nedělá.
- [ ] Přidej `quit_requested` pro tlačítko Quit, main loop testuje tento flag spolu s WindowShouldClose; F3 a M nejsou gameplay akce.

#### E. Technická specifikace

- Struktury: `Game_Mode`, `Game.quit_requested`, `Ui_Button` s bounds a label, Run_State životní cyklus.
- Procedury: `update_main_menu`, `update_pause`, `render_main_menu`, `render_pause`, `button_clicked`, `reset_run`, `destroy_run`. API: `SetExitKey`, `IsKeyPressed(.ESCAPE)`, `CheckCollisionPointRec`.
- Vstup: Esc, myš, Enter; výstup: přechody mode, nový běh, ukončení. Navazuje na Game, HUD, Audio, Assets.

#### F. Očekávaný výsledek

Po spuštění vidíš titulní obrazovku, můžeš začít, pozastavit, pokračovat, restartovat, vrátit se do menu a ukončit hru.

#### G. Testování

- [ ] Před New Game se neaktualizuje žádný nepřítel.
- [ ] Pauza 10 s zmrazí HP, pozice, cooldowny i windup; hudba smí pokračovat.
- [ ] Kliknutí Resume nezpůsobí útok a držení Esc nebliká mezi stavy.
- [ ] Restart z pauzy 20× vrátí HP 100, level 1 a room 0; assety zůstanou načtené.
- [ ] Main Menu → New Game funguje 10×; Quit i křížek korektně ukončí proces.

#### H. Kritéria dokončení

- [ ] Menu mají funkční akce a režimy se nepřekrývají.
- [ ] Esc funguje jako pauza, nikoli zavření hry.
- [ ] Reset i návrat do menu používají jednotný lifecycle.

- [ ] Všechny povinné denní testy jsou PASS, regresní smoke test prošel, build funguje a neexistuje známá kritická chyba.

#### I. Výstupy dne

Rozšířený `src/ui.odin`, `game.odin`, hlavní/pause menu, reset/destroy run.


---

<a id="den-21"></a>
### Den 21 – Game Over, Victory a celý herní cyklus

**Datum:** 21. prosince 2026

#### B. Cíl dne

Dokončit obě koncové obrazovky, statistiky běhu a kompletní cestu od menu přes dungeon až po smrt nebo výhru a nový běh.

#### C. Vysvětlení

Hra bez jasného konce není dokončená. Koncový režim uchová výsledky běhu, zastaví simulaci a nabídne opakování bez ručního restartu procesu.

#### D. Konkrétní úkoly

- [ ] Zaveď `Run_Stats` s elapsed_play_time, kills, rooms_cleared, seed a final_level; čas přičítej pouze v Playing.
- [ ] Po smrti hráče nebo bosse vytvoř konečný snapshot výsledků po zpracování eventů; přechod pouze jednou.
- [ ] Game Over vykresli s dosaženým patrem, počtem killů, časem a levelem; Victory zobraz obdobné statistiky a Dungeon conquered.
- [ ] Na obě obrazovky přidej Play Again a Main Menu; Enter může spustit Play Again, Esc vrátit menu.
- [ ] Zkontroluj prioritu Game Over > Victory > Level_Up > exit; zahoď nevyřízené volby na konci běhu.
- [ ] Odstraň dočasné R restarty a debug cheat z běžného ovládání; seed testování ponech jen v debug buildu.
- [ ] Proveď kompletní run bez cheatů a zapiš průběh, seed, čas a všechny chyby do logu.

#### E. Technická specifikace

- Struktury: `Run_Stats`, `Run_Result` (snapshot hodnotou, won: bool), Game_Mode.Game_Over/Victory.
- Procedury: `finish_run(g: ^Game, won: bool)`, `render_end_screen`, `update_end_screen`, `reset_run`.
- Vstup: HP, boss stav, eventy a tlačítka; výstup: stabilní koncový režim a statistiky. Navazuje na všechny gameplay a menu systémy.

#### F. Očekávaný výsledek

Hráč může odehrát celou hru od hlavního menu po porážku bosse, případně zemřít, vidět výsledek a zahájit nový běh.

#### G. Testování

- [ ] Zemři v první místnosti a ověř Game Over, správné statistiky a stop simulace.
- [ ] Vyhraj legitimně a ověř Victory, 9 cleared místností a správný kill count (boss započten právě jednou).
- [ ] Počkej na koncové obrazovce 10 s: čas a výsledky se nemění.
- [ ] Testuj současnou smrt hráče a bosse, level-up při smrti a kliknutí Play Again: priorita a reset jsou správné.
- [ ] Z obou obrazovek vyzkoušej všechny akce a nový run.

#### H. Kritéria dokončení

- [ ] Existují dvě jasné koncové obrazovky a obě cesty jsou ověřené.
- [ ] Statistiky se po konci nemění a restart je úplný.
- [ ] Hru lze dokončit bez debug ovládání nebo restartu procesu.

- [ ] Všechny povinné denní testy jsou PASS, regresní smoke test prošel, build funguje a neexistuje známá kritická chyba.

#### I. Výstupy dne

`Run_Stats`, `Run_Result`, finální Game Over/Victory, log kompletního běhu.


## Týden 4 – Dokončení

---

<a id="den-22"></a>
### Den 22 – Balancování, optimalizace a gameplay polish

**Datum:** 22. prosince 2026

#### B. Cíl dne

Zlepšit férovost, čitelnost a výkon bez rozšiřování scope. Zmrazit funkce před finálním testováním.

#### C. Vysvětlení

Změny musí vycházet z měření, nikoli dojmu z jedné hry. Nejprve řeš softlocky a nespravedlivé zásahy, potom čísla a grafické detaily.

#### D. Konkrétní úkoly

- [ ] Odehraj minimálně 3 kompletní běhy s různými seedy; zapisuj čas, HP na začátku/konci patra, počet smrtí, level a dobu boss fightu.
- [ ] Zhodnoť, zda běžný úspěšný run trvá zhruba 8–15 min; pokud výrazně kratší, nezvyšuj automaticky počet místností, raději uprav odolnost nebo rychlost boje jen pokud je zábavný.
- [ ] Uprav nejvýše jednu skupinu parametrů naráz (damage/HP, počet enemy, loot, boss recovery) a opakuj stejný seed pro porovnání.
- [ ] Zkontroluj čitelnost telegraphu, odezvu hitu, dveří a upgradu; oprav kontrast, nečitelný text a překrývající HUD.
- [ ] Změř FPS a dt ve scéně s 5 nepřáteli, efekty a bossem; zaznamenej hardware a rozlišení. Ověř opakované restarty a stabilitu počtu entit/paměti.
- [ ] Pokud je potřeba, vykresluj jen viditelné tiles, reuse BFS buffer, předalokuj pole; bez měření nepřidávej komplikované optimalizace.
- [ ] Zaveď feature freeze: po dnešku pouze opravy, build a dokumentace; ulož finální tuning hodnoty v jednom konfiguračním bloku.

#### E. Technická specifikace

- Struktury: `Balance_Config` nebo konstanty v příslušných modulech, `Perf_Sample` pouze debug (fps, dt, enemies, particles).
- Procedury: `render_debug`, volitelně `visible_tile_range`; API: `GetFPS`, `GetFrameTime`, `GetScreenToWorld2D`.
- Vstupy: naměřená data a feedback; výstup: konkrétní změny parametrů a report před/po. Všechny systémy musí zůstat kompatibilní. Cíl na zaznamenaném vývojovém PC: při 60 FPS limitu alespoň 55 FPS ve většině běžného boje, bez opakovaných propadů pod 45.

#### F. Očekávaný výsledek

Hra se hraje plynule, boss je čitelný, obtížnost roste po patrech a žádná běžná mechanika hráče zbytečně netrestá.

#### G. Testování

- [ ] Proveď 3 runy, alespoň 1 legitimní výhra; zaznamenej naměřené hodnoty a důvody změn.
- [ ] Změř 60 s aktivního boje a boss scénu; ulož min/typické FPS a identifikuj dlouhé záseky.
- [ ] Po 20 restartech a krátkém zahřátí zkontroluj paměť v Task Manageru a počty entit; žádný trvalý růst při identickém scénáři bez vysvětlení.
- [ ] Zopakuj damage, cooldown a kolize testy po balancování; při změně hodnot aktualizuj očekávání v test logu.
- [ ] Zkus záměrně nevybírat speed upgrade a ověř, že hra zůstává vyhratelná.

#### H. Kritéria dokončení

- [ ] Tuning je zaznamenaný a hlavní smyčka je hratelná bez cheatů.
- [ ] Výkon splní cíl na deklarovaném PC nebo má zdokumentovaný konkrétní blokující problém k opravě před release.
- [ ] Žádný nový systém po feature freeze; kritické chyby mají prioritu.

- [ ] Všechny povinné denní testy jsou PASS, regresní smoke test prošel, build funguje a neexistuje známá kritická chyba.

#### I. Výstupy dne

Finální konfigurace balancu, `docs/balance-report.md`, optimalizace a polish.


---

<a id="den-23"></a>
### Den 23 – Kompletní testování, opravy a release build

**Datum:** 23. prosince 2026

#### B. Cíl dne

Změnit feature-complete prototyp na ověřeného release kandidáta pro Windows x64. Všechny povinné funkce musí projít regresními a distribučními testy.

#### C. Vysvětlení

Build spuštěný v IDE není důkaz distribuovatelnosti. Release testuje přesně binárku a assety, které budou vydány. Priorita: pády, softlocky, ztracené vstupy, chybějící prostředky a nefunkční konec.

#### D. Konkrétní úkoly

- [ ] Proveď integrační matici na konci dokumentu; eviduj každý FAIL s postupem reprodukce, závažností a seedem.
- [ ] Proveď batch validaci 100 seedů všech běžných místností včetně spawnů (900 map); při chybě oprav generátor a opakuj celý batch.
- [ ] Oprav nejprve P0 crash/nelze spustit a P1 nelze dokončit/povinná funkce selže; po opravě opakuj dotčené testy.
- [ ] Zkontroluj resource lifecycle, pause, restart a přechody; proveď alespoň 30 restartů v jedné relaci.
- [ ] Sestav optimalizovaný EXE dle příkazů v architektuře, bez debug cheatů; zkopíruj assety, README, licence a případné DLL podle skutečného linkování do čistého release adresáře.
- [ ] Pro relativní cesty zajisti dokumentovaný start z release rootu; ideálně odvoď base path přes `GetApplicationDirectory` a před načtením assetů nastav adresář přes `ChangeDirectory` s kontrolou výsledku. Debug build z build/ může použít dokumentovaný fallback do rootu projektu.
- [ ] Spusť z cesty s mezerami a z čistého Windows účtu/VM bez Odinu; pokud není k dispozici, zaznamenej blokátor a neoznač čistou distribuci za ověřenou.
- [ ] Otestuj jeden celý run na release binárce, smrt, victory, quit; vytvoř ZIP RC1 a znovu testuj po rozbalení.

#### E. Technická specifikace

- Struktury: release manifest s toolchain verzí, seznamem assetů, známými chybami a test výsledky; Game log pouze debug, žádné runtime debug cheaty.
- Procedury: `assets_load`, `audio_init`, `game_shutdown` a všechny kritické přechody k revizi; `GetApplicationDirectory`, `ChangeDirectory` jsou Raylib API.
- Vstupy: čistý checkout, release příkaz, test seed a distribuční složka; výstup: EXE + potřebné soubory + PASS/FAIL evidence. Navazuje na feature freeze dne 22.

#### F. Očekávaný výsledek

Rozbalený RC funguje bez editoru a Odinu, má všechny assety, menu, boj a oba konce.

#### G. Testování

- [ ] Splň všechny povinné případy integrační matice, 900 map bez chyby.
- [ ] Spusť release na čistém Windows x64 prostředí, dvojklikem i z jiné pracovní složky (nebo dodrž dokumentovaný launcher).
- [ ] Proveď 30 restartů, 2 úplné runy (výhra a smrt), pause, mute a quit.
- [ ] Ověř že F3 debug cheat/seed override není dostupný v release, žádný P0/P1 nezůstává.
- [ ] Rozbal RC ZIP do jiného adresáře a zopakuj smoke test; ověř seznam souborů a licence.

#### H. Kritéria dokončení

- [ ] RC má funkční build, všechna povinná testovací kritéria a žádné otevřené P0/P1.
- [ ] Distribuce je skutečně otestovaná mimo vývojové prostředí.
- [ ] Výsledky jsou zaznamenané; nedostupný test není označen PASS.

- [ ] Všechny povinné denní testy jsou PASS, regresní smoke test prošel, build funguje a neexistuje známá kritická chyba.

#### I. Výstupy dne

`build/release/DungeonDescent-1.0.0-rc1-win64/`, RC ZIP, `docs/test-log.md`, seznam známých chyb.


---

<a id="den-24"></a>
### Den 24 – Finální vydání Dungeon Descent 1.0.0

**Datum:** 24. prosince 2026

#### B. Cíl dne

Uzavřít výzvu vydáním jedné skutečně hratelné, otestované a přenositelné hry s verzí 1.0.0, dokumentací a archivem zdrojů.

#### C. Vysvětlení

Poslední den není prostor pro nové mechaniky. Vydání je konkrétní, identifikovatelná verze s ověřeným obsahem. Veřejný upload je volitelný; lokální ZIP je povinný.

#### D. Konkrétní úkoly

- [ ] Projdi finální checklist; pokud RC selhává v P0/P1, oprav a znovu proveď dotčené a end-to-end testy, dokud nesplní gate.
- [ ] Nastav konstantu verze `GAME_VERSION :: "1.0.0"`, zobraz ji v menu a README; odstraň RC označení.
- [ ] Doplň README: popis, ovládání, požadavky, spuštění, build ze zdrojů, licence, známé nekritické chyby; vytvoř CHANGELOG a krátké shrnutí 24 dní.
- [ ] Vytvoř čistý finální release adresář, build ze stejného zdrojového commitu a ZIP; nekopíruj debug logy, testovací assety, klíče ani vývojové nástroje.
- [ ] Rozbal finální ZIP, ověř spuštění, audio, nový běh, smrt, výhru a ukončení; testuj finální artefakt, ne starší RC.
- [ ] Ulož SHA-256 ZIP pomocí PowerShell `Get-FileHash`, zaznamenej velikost a build příkaz do release notes.
- [ ] Commitni dokumentaci a finální zdroje, vytvoř Git tag `v1.0.0` až po PASS; archiv ulož mimo ignorovaný build, případně publikuj na itch.io/GitHub Releases podle vlastního rozhodnutí.
- [ ] Aktualizuj tabulku 24 dní podle skutečného stavu a napiš retrospektivu: co fungovalo, co zjednodušit příště a co patří do 1.1.

#### E. Technická specifikace

- Struktury: `GAME_VERSION`, finální release manifest, changelog a test evidence. Žádné nové herní systémy.
- Procedury: pouze případné cílené opravy a zobrazení verze v menu; použij stejný lifecycle a build proces jako den 23.
- Vstupy: ověřený RC, zdrojový commit a checklist; výstup: ZIP, SHA-256, Git tag, dokumentace a případný odkaz ke stažení. Závisí na všech předchozích dnech.

#### F. Očekávaný výsledek

Máš spustitelný DungeonDescent.exe v ZIPu, který lze předat jinému hráči. Hra má začátek, progresi, bosse a oba konce.

#### G. Testování

- [ ] Zkontroluj verzi 1.0.0 v menu, README, názvu archivu a tagu.
- [ ] Ověř SHA-256 uloženého ZIPu a obsah podle release manifestu.
- [ ] Na finálním rozbaleném buildu proveď smoke a kompletní výhru i smrt; ověř čisté ukončení.
- [ ] Porovnej seznam povinných funkcí s finálním buildem a zkontroluj nulový počet P0/P1.
- [ ] Ověř licence všech distribuovaných assetů a že README návod je reprodukovatelný.

#### H. Kritéria dokončení

- [ ] Všechny povinné funkce a finální release gate jsou PASS.
- [ ] Existuje ověřený ZIP a identifikovatelný Git commit/tag, verze je konzistentní.
- [ ] Hru lze spustit a dokončit bez Odinu a bez debug pomoci; pokud ne, stav dne zůstává Rozpracováno.

- [ ] Všechny povinné denní testy jsou PASS, regresní smoke test prošel, build funguje a neexistuje známá kritická chyba.

#### I. Výstupy dne

`DungeonDescent-1.0.0-win64.zip`, EXE, assety, README, CHANGELOG, licence, SHA-256, tag `v1.0.0`, retrospektiva.

---

<a id="finalni-kontrola"></a>
## 4. Finální funkce a checklist verze 1.0.0

### Povinné herní funkce

- [ ] Hratelná postava, WASD, plynulý pohyb a normalizovaná diagonála (3).
- [ ] Kamera sledující hráče a správné world-space míření (4).
- [ ] Tilemap, kolize se zdmi a bezpečné spawny (5–6).
- [ ] Seedované generování, propojených devět místností a boss aréna, tři patra (7–8, 16–17).
- [ ] Slime, Skeleton, Brute, odlišné statistiky a AI s kolizemi (9–10).
- [ ] Směrový melee útok, cooldown, dosah a damage (11).
- [ ] HP, nezranitelnost, útoky nepřátel a smrt hráče (12).
- [ ] Loot, léčivé lahvičky, jednorázové pickupy (13).
- [ ] XP, levelování a tři druhy upgradeů (14).
- [ ] HUD, zobrazení HP/XP, levelu, patra, nepřátel a cooldownu (15).
- [ ] Room challenges, odemykání dveří a postup mezi patry (16).
- [ ] Boss, dva útoky, telegraphy, druhá fáze a porážka (17).
- [ ] Pixel-art grafika, animace, částice a vizuální feedback (18).
- [ ] Základní hudba, zvuky a mute (19).
- [ ] Hlavní menu, pauza, pokračování, restart a quit (20).
- [ ] Game Over a Victory, statistiky běhu, nový běh (21).
- [ ] Funkční Windows x64 release build (23–24).

### Release gate

- [ ] Všechny položky výše jsou ověřené na finálním buildu.
- [ ] Žádná známá P0/P1 chyba. P0 = pád, nemožnost spustit; P1 = zablokování průchodu, nefunkční povinná mechanika. P2 = nekritický problém použitelnosti; P3 = kosmetika.
- [ ] Všechny povinné integrační testy jsou PASS; každý FAIL má opravu a retest. Nepoužívej N/A pro povinné testy.
- [ ] Hra běží v 1280 × 720 s cílem 60 FPS a splňuje výkonový cíl dne 22 na zaznamenaném hardwaru.
- [ ] Alespoň jedna legitimní výhra i smrt na finálním rozbaleném ZIPu.
- [ ] Čistý Windows x64 bez Odin SDK spustí hru; distribuované závislosti a assety jsou přítomné.
- [ ] README obsahuje ovládání, spuštění, build, požadavky a známé P2/P3 chyby.
- [ ] Licence, credits, verze 1.0.0, Git tag, SHA-256, finální ZIP a test evidence existují.

<a id="integracni-testy"></a>
## 5. Kontrolní seznam integračních testů

Každý řádek je povinný. Zaškrtni teprve po provedení; zaznamenej verzi, prostředí a seed. Testy T01–T17 proveď v RC, relevantní změny retestuj a na finálním ZIPu opakuj minimálně T01, T02, T08–T10, T13–T17. Pokud se mezi RC a finálním buildem změní gameplay, opakuj celou matici.

| Hotovo | ID | Postup | Očekávaný výsledek |
|---|---|---|---|
| [ ] | T01 | Čistý start z rozbaleného ZIPu na Windows x64 bez SDK | Menu a assety fungují |
| [ ] | T02 | New Game, WASD, diagonála, 30/60/120 FPS v debug buildu | Pohyb podle dt, správná kamera, bez skoků |
| [ ] | T03 | Zdi, rohy, velké delta | Žádné proniknutí AABB do Wall |
| [ ] | T04 | 100 run seedů × 9 běžných místností, validace layoutu a spawnů | 900 validních map, dosažitelný exit, správný počet nepřátel |
| [ ] | T05 | Stejný seed dvakrát, různé loot eventy | Stejný layout a spawny |
| [ ] | T06 | Všechny typy enemy, překážka, výseč útoku a zeď | Navigace a zásahy odpovídají pravidlům |
| [ ] | T07 | Damage, heal, cooldown, invulnerability, více killů v jednom frame | Clamp HP, žádné dvojité odměny |
| [ ] | T08 | Zámek dveří, poslední kill, přechod patra, boss | Žádné obejití boje, správný heal a indexy |
| [ ] | T09 | XP na hranici a více levelů, všechny upgrady | Správné prahy, strop rychlosti a pause simulace |
| [ ] | T10 | Boss slam, charge, fáze 2 a legitimní výhra | Čitelné telegraphy, Victory, stabilní statistiky |
| [ ] | T11 | HUD a UI u krajů mapy | Správné hodnoty, žádný clipping |
| [ ] | T12 | 60 s aktivního boje, boss a 128 particles | Výkon dle dne 22, stabilní počty |
| [ ] | T13 | Pause/resume, mute, audio a chybějící asset v testovací kopii | Simulace stojí, audio se neduplikuje, fallback nepadá |
| [ ] | T14 | Smrt hráče, současná smrt s bossem, obě koncové nabídky | Game Over má přednost, nový běh funguje |
| [ ] | T15 | 30 restartů v jedné relaci, návrat do menu | Bez starých entit, bez trvalého růstu paměti |
| [ ] | T16 | Quit, křížek okna, zavření během audio | Korektní ukončení procesu |
| [ ] | T17 | Finální ZIP, cesta s mezerami, kontrola verze a licence | Funkční distribuce, správné soubory a SHA-256 |

Příklad řádku `docs/test-log.md` (vyplň skutečnými hodnotami):

```text
ID: T04 | Build: <commit> | OS: <verze> | Seed: 1..100
Očekávání: 900 validních map | Skutečnost: <výsledek>
Stav: PASS / FAIL / NEPROVEDENO | Issue: <id nebo žádné>
```

<a id="release"></a>
## 6. Doporučená struktura release buildu

```text
DungeonDescent-1.0.0-win64/
├── DungeonDescent.exe
├── assets/
│   ├── textures/
│   ├── sounds/
│   └── music/
├── README.md
├── CHANGELOG.md
├── LICENSE                  # licence vlastního kódu podle rozhodnutí autora
├── THIRD_PARTY_NOTICES.md    # Raylib, assety a další distribuované komponenty
└── RELEASE_NOTES.md
```

Přidej DLL pouze pokud je konkrétní build vyžaduje; nehádej podle jiné instalace. Archivy zdrojů a Git metadata nejsou nutnou součástí herního ZIPu. Zdrojový commit a tag archivuj samostatně. Linux build sestavuj na odpovídajícím toolchainu až po úspěšném Windows release.

### Bonusy (až po splnění MVP)

| Bonus | Nejmenší užitečná verze |
|---|---|
| Linux | Nativní build a samostatný smoke test |
| Větvení dungeonu | Jedna volitelná vedlejší místnost a návrat |
| Minimap | Zobrazení aktuálního indexu a navštívených uzlů |
| Další zbraň | Odlišný cooldown a dosah, bez inventáře |
| Dash | Krátký posun přes kolize s cooldownem |
| Ranged enemy | Jedna pomalá střela s viditelným varováním |
| Trvalé výsledky | Lokální best time a počet výher |
| Nastavení | Hlasitost, fullscreen a přemapování kláves |
| Controller | Pohyb analogem a směrový útok |
| Procedurální dekorace | Neprůchozí vizuální ornamenty bez změny kolizí |

Nezačínej bonus, pokud není současný den hotový. Po feature freeze se bonusy přesouvají do 1.1, nikoli do rozpracované verze 1.0.0.

<a id="postup"></a>
## 7. Tabulka postupu všech 24 dní

Povolené stavy: **Nezahájeno** / **Rozpracováno** / **Hotovo**. Stav Hotovo vyžaduje implementaci, všechny povinné denní testy, kritéria dokončení, regresní smoke test a funkční commit. Při regresi vrať stav na Rozpracováno.

| Den | Datum | Kapitola | Stav | Commit / poznámka |
|---|---|---|---|---|
| 1 | 1. 12. 2026 | [Založení projektu, Odin a Raylib](#den-1) | Nezahájeno | — |
| 2 | 2. 12. 2026 | [Architektura, GameState a delta time](#den-2) | Nezahájeno | — |
| 3 | 3. 12. 2026 | [Player systém a WASD](#den-3) | Nezahájeno | — |
| 4 | 4. 12. 2026 | [Kamera sledující hráče](#den-4) | Nezahájeno | — |
| 5 | 5. 12. 2026 | [Tilemap a první místnost](#den-5) | Nezahájeno | — |
| 6 | 6. 12. 2026 | [Kolize hráče se zdmi](#den-6) | Nezahájeno | — |
| 7 | 7. 12. 2026 | [Procedurální generování místností](#den-7) | Nezahájeno | — |
| 8 | 8. 12. 2026 | [Propojené místnosti a postup](#den-8) | Nezahájeno | — |
| 9 | 9. 12. 2026 | [Enemy systém a první nepřítel](#den-9) | Nezahájeno | — |
| 10 | 10. 12. 2026 | [Enemy AI a pronásledování](#den-10) | Nezahájeno | — |
| 11 | 11. 12. 2026 | [Combat a útoky hráče](#den-11) | Nezahájeno | — |
| 12 | 12. 12. 2026 | [HP, poškození a smrt](#den-12) | Nezahájeno | — |
| 13 | 13. 12. 2026 | [Loot a drop systém](#den-13) | Nezahájeno | — |
| 14 | 14. 12. 2026 | [XP, levelování a vylepšování](#den-14) | Nezahájeno | — |
| 15 | 15. 12. 2026 | [HUD a uživatelské rozhraní](#den-15) | Nezahájeno | — |
| 16 | 16. 12. 2026 | [Room challenges a postup dungeonem](#den-16) | Nezahájeno | — |
| 17 | 17. 12. 2026 | [Boss fight](#den-17) | Nezahájeno | — |
| 18 | 18. 12. 2026 | [Animace, particles a vizuální efekty](#den-18) | Nezahájeno | — |
| 19 | 19. 12. 2026 | [Zvuky a hudba](#den-19) | Nezahájeno | — |
| 20 | 20. 12. 2026 | [Main menu, pause a restart](#den-20) | Nezahájeno | — |
| 21 | 21. 12. 2026 | [Game Over, Victory a celý herní cyklus](#den-21) | Nezahájeno | — |
| 22 | 22. 12. 2026 | [Balancování, optimalizace a gameplay polish](#den-22) | Nezahájeno | — |
| 23 | 23. 12. 2026 | [Kompletní testování, opravy a release build](#den-23) | Nezahájeno | — |
| 24 | 24. 12. 2026 | [Finální vydání Dungeon Descent 1.0.0](#den-24) | Nezahájeno | — |

<a id="definition-of-done"></a>
## 8. Definice dokončené hry (Definition of Done)

Dungeon Descent je dokončená, pokud jiný hráč může na čistém podporovaném Windows rozbalit finální ZIP, spustit hru bez vývojářských nástrojů, pochopit ovládání z menu nebo README, projít procedurálním dungeonem, bojovat, získávat loot a upgrady, porazit bosse nebo zemřít, vidět odpovídající konec a spustit nový běh. Všechny povinné funkce musí být implementované a prokazatelně otestované, bez známých P0/P1 chyb, s dokumentovaným výkonem a správnou distribucí prostředků. Musí existovat finální verze 1.0.0, ZIP, reprodukovatelný build a zdrojový tag. Samotné napsání kódu, funkční demo jedné místnosti nebo dosažení 24. prosince není splnění. Pokud některá podmínka chybí, jde o nedokončený release kandidát, nikoli hotovou 1.0.0.

<a id="zdroje"></a>
## 9. Technické zdroje a ověření

- [Odin – oficiální dokumentace](https://odin-lang.org/docs/overview/): syntax, struktury, dynamická pole a vlastnictví paměti.
- [Odin – vendor:raylib API](https://pkg.odin-lang.org/vendor/raylib/): názvy a podpisy bindingu.
- [Odin – Raylib README](https://github.com/odin-lang/Odin/blob/master/vendor/raylib/README.md): integrace a základní příklad.
- [Odin – příklady](https://pkg.odin-lang.org/examples/): Raylib porty a jazykové konstrukce.
- [Odin – dynamická pole](https://pkg.odin-lang.org/examples/dynamic_arrays/): append, delete a práce s poli.

Dokument je návrhová specifikace; žádný herní build ani test nebyl v rámci její tvorby spuštěn. Konkrétní verzi toolchainu je nutné zaznamenat první den. Návrhové hodnoty a vlastní procedury jsou součástí této specifikace, nikoli tvrzení, že již existují v knihovně.
