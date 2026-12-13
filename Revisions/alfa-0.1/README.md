# ECS VideoLink · ALFA 0.1

**Polski** · [English](README.en.md)

**Prototyp do testów** · Amiga 3000 Desktop

Adapter slotu wideo 36+36 pobiera cyfrowy obraz ECS RGB444 i zegar CDAC. Łączy się z ARTIX 68060 przez ten sam interfejs FPC 40, 0,5 mm i 17 linii I/O co wersja AGA.

## Pliki tej rewizji

- [Projekt KiCad](Source/A3000_ECS_VideoLink.kicad_pro)
- [Gerbery i wiercenia](Source/Produkcja/ECS_VideoLink_A3000D_ALFA01_Gerber_Drill.zip)
- [Pakiet źródłowy ZIP](https://github.com/zenek1963/ECS-VideoLink-A3000D/releases/download/alfa-0.1/ECS_VideoLink_A3000D_ALFA_01_MASTER.zip)
- [Przymiarka 1:1 (PDF)](Source/Przymiarka_A3000D_1do1.pdf)
- [Mapa złącza FPC](Source/ARTIX/FPC40_AC7200.csv)

## Przed testem

Przymierz oba języki do slotu A3000D i sprawdź kierunek taśmy na wydruku 1:1. Przy wyłączonym zasilaniu sprawdź ciągłość obu końców. Odbiornik aktywuje LINK_EN po konfiguracji i ustaleniu napięć, zanim zacznie czekać na CLK.

Otwórz projekt KiCad z katalogu `Source`, z zachowaniem układu podkatalogów i bibliotek. Do produkcji płytki wybierz plik Gerber/Excellon tej rewizji.

W zgłoszeniu podaj model Amigi, rewizję płytki, konfigurację i wynik próby. Dla VideoLink zanotuj wersję odbiornika ARTIX, długość taśmy i tryb wideo.

## Jak powtórzyć testy ECS

Wykonaj polecenia w katalogu `Source`. Symulacje wymagają Icarus Verilog i vvp.

```sh
kicad-cli sch erc --exit-code-violations A3000_ECS_VideoLink.kicad_sch
kicad-cli pcb drc --schematic-parity --exit-code-violations A3000_ECS_VideoLink.kicad_pcb

iverilog -g2012 -s tb_ecs -o /tmp/ecs_test ARTIX/ecs_link_rx.sv Sprawdzenie/ecs_board_model.sv Sprawdzenie/tb_ecs.sv
vvp /tmp/ecs_test

iverilog -g2012 -s tb_raster -o /tmp/ecs_raster ARTIX/ecs_link_rx.sv Sprawdzenie/tb_raster.sv
vvp /tmp/ecs_raster

iverilog -g2012 -s tb_clock -o /tmp/ecs_clk ARTIX/ecs_link_clock_7series.sv Sprawdzenie/clock_models.sv Sprawdzenie/tb_clock.sv
vvp /tmp/ecs_clk
```

Test rastra obejmuje cztery pola o długościach 312/313 i 262/263 linii, przesunięcie synchronizacji pionowej o pół linii i naprzemienne długości linii. Modele PLL i MMCM służą do symulacji logiki. Do syntezy w Vivado użyj plików z katalogu ARTIX i prymitywów AMD.

## Materiały źródłowe

[Oryginalna dokumentacja rewizji (PL)](Source/README.md) · [Wszystkie pliki źródłowe](Source) · [Wydanie i załączniki](https://github.com/zenek1963/ECS-VideoLink-A3000D/releases/tag/alfa-0.1)
