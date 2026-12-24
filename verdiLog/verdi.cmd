wvCreateWindow
wvConvertFile -win $_nWave2 -o \
           "/home/shreyasb/Desktop/project/AHB_APB/ahb-to-apb/bridge.vcd.fsdb" \
           "/home/shreyasb/Desktop/project/AHB_APB/ahb-to-apb/bridge.vcd"
wvSetPosition -win $_nWave2 {("G1" 0)}
wvOpenFile -win $_nWave2 \
           {/home/shreyasb/Desktop/project/AHB_APB/ahb-to-apb/bridge.vcd.fsdb}
wvGetSignalOpen -win $_nWave2
wvGetSignalSetScope -win $_nWave2 "/tb_top"
wvGetSignalSetScope -win $_nWave2 "/tb_top/ahb_if"
wvGetSignalSetScope -win $_nWave2 "/tb_top/apb_if_inst"
wvSetPosition -win $_nWave2 {("G1" 5)}
wvSetPosition -win $_nWave2 {("G1" 5)}
wvAddSignal -win $_nWave2 -clear
wvAddSignal -win $_nWave2 -group {"G1" \
{/tb_top/apb_if_inst/paddr\[31:0\]} \
{/tb_top/apb_if_inst/penable} \
{/tb_top/apb_if_inst/pready} \
{/tb_top/apb_if_inst/pselx\[0:0\]} \
{/tb_top/apb_if_inst/pwdata\[31:0\]} \
}
wvAddSignal -win $_nWave2 -group {"G2" \
}
wvSelectSignal -win $_nWave2 {( "G1" 1 2 3 4 5 )} 
wvSetPosition -win $_nWave2 {("G1" 5)}
wvGetSignalSetScope -win $_nWave2 "/tb_top/DUT"
wvSetPosition -win $_nWave2 {("G1" 9)}
wvSetPosition -win $_nWave2 {("G1" 9)}
wvAddSignal -win $_nWave2 -clear
wvAddSignal -win $_nWave2 -group {"G1" \
{/tb_top/apb_if_inst/paddr\[31:0\]} \
{/tb_top/apb_if_inst/penable} \
{/tb_top/apb_if_inst/pready} \
{/tb_top/apb_if_inst/pselx\[0:0\]} \
{/tb_top/apb_if_inst/pwdata\[31:0\]} \
{/tb_top/DUT/PCLK} \
{/tb_top/DUT/PENABLE} \
{/tb_top/DUT/PREADY} \
{/tb_top/DUT/PSEL\[7:0\]} \
}
wvAddSignal -win $_nWave2 -group {"G2" \
}
wvSelectSignal -win $_nWave2 {( "G1" 6 7 8 9 )} 
wvSetPosition -win $_nWave2 {("G1" 9)}
wvSetPosition -win $_nWave2 {("G1" 9)}
wvSetPosition -win $_nWave2 {("G1" 9)}
wvAddSignal -win $_nWave2 -clear
wvAddSignal -win $_nWave2 -group {"G1" \
{/tb_top/apb_if_inst/paddr\[31:0\]} \
{/tb_top/apb_if_inst/penable} \
{/tb_top/apb_if_inst/pready} \
{/tb_top/apb_if_inst/pselx\[0:0\]} \
{/tb_top/apb_if_inst/pwdata\[31:0\]} \
{/tb_top/DUT/PCLK} \
{/tb_top/DUT/PENABLE} \
{/tb_top/DUT/PREADY} \
{/tb_top/DUT/PSEL\[7:0\]} \
}
wvAddSignal -win $_nWave2 -group {"G2" \
}
wvSelectSignal -win $_nWave2 {( "G1" 6 7 8 9 )} 
wvSetPosition -win $_nWave2 {("G1" 9)}
wvGetSignalClose -win $_nWave2
wvZoomAll -win $_nWave2
wvZoomAll -win $_nWave2
wvSetCursor -win $_nWave2 55313.617021 -snap {("G1" 6)}
wvSetCursor -win $_nWave2 52618.851064 -snap {("G1" 3)}
wvSelectSignal -win $_nWave2 {( "G1" 3 )} 
wvSelectSignal -win $_nWave2 {( "G1" 8 )} 
wvSetCursor -win $_nWave2 67085.489362 -snap {("G1" 7)}
wvSetCursor -win $_nWave2 70773.063830 -snap {("G1" 8)}
wvSetCursor -win $_nWave2 121689.957447 -snap {("G1" 8)}
debExit
