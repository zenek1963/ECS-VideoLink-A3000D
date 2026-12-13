# Proposed ports of the future carrier. Select this only once for the shared AGA/ECS connector.
# K18 (MRCC) is also listed as optional /EBCLR in E43a. Resolve with the full carrier design.
set_property -dict {PACKAGE_PIN Y8 IOSTANDARD LVCMOS15} [get_ports {link_d[0]}]
set_property -dict {PACKAGE_PIN Y7 IOSTANDARD LVCMOS15} [get_ports {link_d[1]}]
set_property -dict {PACKAGE_PIN AB7 IOSTANDARD LVCMOS15} [get_ports {link_d[2]}]
set_property -dict {PACKAGE_PIN AB6 IOSTANDARD LVCMOS15} [get_ports {link_d[3]}]
set_property -dict {PACKAGE_PIN Y6 IOSTANDARD LVCMOS15} [get_ports {link_d[4]}]
set_property -dict {PACKAGE_PIN AA6 IOSTANDARD LVCMOS15} [get_ports {link_d[5]}]
set_property -dict {PACKAGE_PIN V9 IOSTANDARD LVCMOS15} [get_ports {link_d[6]}]
set_property -dict {PACKAGE_PIN V8 IOSTANDARD LVCMOS15} [get_ports {link_d[7]}]
set_property -dict {PACKAGE_PIN V7 IOSTANDARD LVCMOS15} [get_ports {link_d[8]}]
set_property -dict {PACKAGE_PIN AA8 IOSTANDARD LVCMOS15} [get_ports {link_d[9]}]
set_property -dict {PACKAGE_PIN AB8 IOSTANDARD LVCMOS15} [get_ports {link_d[10]}]
set_property -dict {PACKAGE_PIN W9 IOSTANDARD LVCMOS15} [get_ports {link_d[11]}]
set_property -dict {PACKAGE_PIN K18 IOSTANDARD LVCMOS33} [get_ports {link_clk}]
set_property -dict {PACKAGE_PIN L14 IOSTANDARD LVCMOS33} [get_ports {link_hs}]
set_property -dict {PACKAGE_PIN N19 IOSTANDARD LVCMOS33} [get_ports {link_vs}]
set_property -dict {PACKAGE_PIN L15 IOSTANDARD LVCMOS33} [get_ports {link_bl}]
set_property -dict {PACKAGE_PIN N18 IOSTANDARD LVCMOS33} [get_ports {link_en}]
create_clock -name ecs_fpc_clk -period 34.920 [get_ports {link_clk}]
# Apply measured board-to-FPGA minimum and maximum input delays on link_d, HS, VS and BL.
# Their input delay is relative to the forwarded clock, including ECS/PLL phase and cable skew.
# Check both ends of the sampling window after phase tuning. No false path overrides.
