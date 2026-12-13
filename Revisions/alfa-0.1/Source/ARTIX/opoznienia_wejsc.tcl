# Run after propozycja_FPC40_E43a.xdc when measured or bounded delay figures
# are available. Each pair is {minimum maximum} in ns at the FPGA package,
# relative to the rising edge of ecs_fpc_clk, in one consistent clock cycle.
proc ecs_input_delays {rgb_range hs_range vs_range bl_range} {
    set clk [get_clocks ecs_fpc_clk]
    foreach {pattern expected limits} [list {link_d[*]} 12 $rgb_range link_hs 1 $hs_range link_vs 1 $vs_range link_bl 1 $bl_range] {
        lassign $limits lower upper
        if {[llength $limits] != 2 || ![string is double -strict $lower] || ![string is double -strict $upper] || $lower > $upper} {
            error "Invalid minimum/maximum input delays for $pattern"
        }
        set pins [get_ports $pattern]
        if {[llength $pins] != $expected} { error "Unexpected top-level ports for $pattern" }
        set_input_delay -clock $clk -min $lower $pins
        set_input_delay -clock $clk -max $upper $pins
    }
}
