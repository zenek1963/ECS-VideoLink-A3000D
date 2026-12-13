# ECS VideoLink · ALFA 0.1

[Polski](README.md) · **English**

**Prototype for testing** · Amiga 3000 Desktop

The 36+36-contact video-slot adapter captures digital ECS RGB444 and the CDAC clock. It uses the same 40-contact, 0.5 mm pitch FPC and 17 I/O signals on the ARTIX 68060 as the AGA version.

## Files for this revision

- [KiCad project](Source/A3000_ECS_VideoLink.kicad_pro)
- [Gerbers and drill files](Source/Produkcja/ECS_VideoLink_A3000D_ALFA01_Gerber_Drill.zip)
- [Original release ZIP](https://github.com/zenek1963/ECS-VideoLink-A3000D/releases/download/alfa-0.1/ECS_VideoLink_A3000D_ALFA_01_MASTER.zip)
- [1:1 fit template (PDF)](Source/Przymiarka_A3000D_1do1.pdf)
- [FPC connector map](Source/ARTIX/FPC40_AC7200.csv)

## Before testing

Trial-fit both edge sections in the A3000D slot and check the cable orientation on the 1:1 print. With power off, verify continuity between the two ends. After configuration and power stabilization, the receiver asserts LINK_EN before waiting for CLK.

Open the KiCad project in `Source`, keeping its folder structure and local libraries together. For board fabrication, select this revision’s Gerber/Excellon file.

In your test report, include the Amiga model, board revision, configuration and observed result. For VideoLink, record the ARTIX receiver version, ribbon length and video mode.

## Reproducing the ECS tests

Run these commands from the `Source` directory. The simulations require Icarus Verilog and vvp.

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

The raster test covers four fields of 312/313 and 262/263 lines, a half-line vertical sync offset and alternating line lengths. The PLL and MMCM models are for logic simulation. For synthesis in Vivado, use the files in the ARTIX folder and the AMD primitives.

## Source material

[Original revision documentation (Polish)](Source/README.md) · [Browse all original files](Source) · [Release and assets](https://github.com/zenek1963/ECS-VideoLink-A3000D/releases/tag/alfa-0.1)
