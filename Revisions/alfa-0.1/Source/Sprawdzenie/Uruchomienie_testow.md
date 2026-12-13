# Powtórzenie testów

Poniższe polecenia należy wykonać z głównego katalogu rozpakowanego projektu. Do symulacji potrzebne są Icarus Verilog i vvp.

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

Test rastra obejmuje cztery pola o długościach 312/313 i 262/263 linii, przesunięcie synchronizacji pionowej o pół linii i naprzemienne długości linii. Model PLL i model MMCM są przeznaczone wyłącznie do symulacji logiki. Do syntezy w Vivado użyj plików z folderu ARTIX i prymitywów AMD.
