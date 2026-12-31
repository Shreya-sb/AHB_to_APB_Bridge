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
wvSetPosition -win $_nWave2 {("G1" 3)}
wvSetPosition -win $_nWave2 {("G1" 3)}
wvAddSignal -win $_nWave2 -clear
wvAddSignal -win $_nWave2 -group {"G1" \
{/tb_top/ahb_if/haddr\[31:0\]} \
{/tb_top/ahb_if/hrdata\[31:0\]} \
{/tb_top/ahb_if/hwdata\[31:0\]} \
}
wvAddSignal -win $_nWave2 -group {"G2" \
}
wvSelectSignal -win $_nWave2 {( "G1" 1 2 3 )} 
wvSetPosition -win $_nWave2 {("G1" 3)}
wvGetSignalSetScope -win $_nWave2 "/tb_top/apb_if_inst"
wvSetPosition -win $_nWave2 {("G1" 6)}
wvSetPosition -win $_nWave2 {("G1" 6)}
wvAddSignal -win $_nWave2 -clear
wvAddSignal -win $_nWave2 -group {"G1" \
{/tb_top/ahb_if/haddr\[31:0\]} \
{/tb_top/ahb_if/hrdata\[31:0\]} \
{/tb_top/ahb_if/hwdata\[31:0\]} \
{/tb_top/apb_if_inst/paddr\[31:0\]} \
{/tb_top/apb_if_inst/prdata\[31:0\]} \
{/tb_top/apb_if_inst/pwdata\[31:0\]} \
}
wvAddSignal -win $_nWave2 -group {"G2" \
}
wvSelectSignal -win $_nWave2 {( "G1" 4 5 6 )} 
wvSetPosition -win $_nWave2 {("G1" 6)}
wvSetPosition -win $_nWave2 {("G1" 6)}
wvSetPosition -win $_nWave2 {("G1" 6)}
wvAddSignal -win $_nWave2 -clear
wvAddSignal -win $_nWave2 -group {"G1" \
{/tb_top/ahb_if/haddr\[31:0\]} \
{/tb_top/ahb_if/hrdata\[31:0\]} \
{/tb_top/ahb_if/hwdata\[31:0\]} \
{/tb_top/apb_if_inst/paddr\[31:0\]} \
{/tb_top/apb_if_inst/prdata\[31:0\]} \
{/tb_top/apb_if_inst/pwdata\[31:0\]} \
}
wvAddSignal -win $_nWave2 -group {"G2" \
}
wvSelectSignal -win $_nWave2 {( "G1" 4 5 6 )} 
wvSetPosition -win $_nWave2 {("G1" 6)}
wvGetSignalClose -win $_nWave2
wvZoomAll -win $_nWave2
wvSelectSignal -win $_nWave2 {( "G1" 5 )} 
wvSelectSignal -win $_nWave2 {( "G1" 3 )} 
wvSetPosition -win $_nWave2 {("G1" 3)}
wvSetPosition -win $_nWave2 {("G1" 2)}
wvSetPosition -win $_nWave2 {("G1" 1)}
wvMoveSelected -win $_nWave2
wvSetPosition -win $_nWave2 {("G1" 1)}
wvSetPosition -win $_nWave2 {("G1" 2)}
wvSelectSignal -win $_nWave2 {( "G1" 6 )} 
wvSetPosition -win $_nWave2 {("G1" 6)}
wvSetPosition -win $_nWave2 {("G1" 5)}
wvSetPosition -win $_nWave2 {("G1" 4)}
wvMoveSelected -win $_nWave2
wvSetPosition -win $_nWave2 {("G1" 4)}
wvSetPosition -win $_nWave2 {("G1" 5)}
debExit
