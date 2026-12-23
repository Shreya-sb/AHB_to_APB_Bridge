import uvm_pkg::*;
`include "uvm_macros.svh"

import AhbGlobalPackage::*;
import AhbMasterPackage::*;
import AhbMasterSequencePackage::*;

import apb_global_pkg::*;
import apb_slave_pkg::*;
import apb_slave_seq_pkg::*;
`include "ahb_apb_scb.sv"
`include "bridge_env.sv"
`include "bridge_base_test.sv"

module tb_top;

  //====================================================
  // 1. Clock and Reset Signals
  //====================================================

  logic hclk;
  logic pclk;

  logic hresetn;
  logic preset_n;

  // AHB clock
  initial hclk = 0;
  always #5 hclk = ~hclk;

  // APB clock (independent from HCLK)
  initial pclk = 0;
  always #7 pclk = ~pclk;


  //====================================================
  // 2. Interface Instances
  //====================================================



  AhbInterface ahb_if (
    .hclk    (hclk),
    .hresetn (hresetn)
  );

  apb_if apb_if_inst (
    .pclk     (pclk),
    .preset_n (preset_n)
  );

   assign ahb_if.hready = ahb_if.hreadyout;
   assign apb_if_inst.pprot = 3'b000;
  //====================================================
  // 3. Bridge APB Select Signal
  //====================================================

  logic [7:0] bridge_psel;

  // First sanity test uses only APB slave 0.
  // The bridge has 8 PSEL bits, while the APB VIP
  // currently supports one slave.

  always_comb begin
    apb_if_inst.pselx = bridge_psel[0];
  end


  //====================================================
  // 4. DUT: AHB-Lite to APB4 Bridge
  //====================================================

  bridge #(
    .ADDR_WIDTH   (32),
    .DATA_WIDTH   (32),
    .NUM_SLAVES   (8),
    .TIMEOUT_COUNT(10)
  ) DUT (

    // Clock and Reset
    .HCLK       (hclk),
    .HRESETn    (hresetn),
    .PCLK       (pclk),
    .PRESETn    (preset_n),

    // AHB Inputs
    .HSEL       (ahb_if.hselx[0]),
    .HADDR      (ahb_if.haddr),
    .HTRANS     (ahb_if.htrans),
    .HWRITE     (ahb_if.hwrite),
    .HWDATA     (ahb_if.hwdata),
    .HSIZE      (ahb_if.hsize),
    .HBURST     (ahb_if.hburst),

    // AHB Outputs
    .HRDATA     (ahb_if.hrdata),
    .HREADYOUT  (ahb_if.hreadyout),
    .HRESP      (ahb_if.hresp),

    // APB Outputs
    .PADDR      (apb_if_inst.paddr),
    .PSEL       (bridge_psel),
    .PENABLE    (apb_if_inst.penable),
    .PWRITE     (apb_if_inst.pwrite),
    .PWDATA     (apb_if_inst.pwdata),
    .PSTRB      (apb_if_inst.pstrb),

    // APB Inputs
    .PRDATA     (apb_if_inst.prdata),
    .PREADY     (apb_if_inst.pready),
    .PSLVERR    (apb_if_inst.pslverr)
  );


  //====================================================
  // 5. AHB Master Agent BFM
  //====================================================

  AhbMasterAgentBFM ahb_master_agent_bfm (
    ahb_if
  );


  //====================================================
  // 6. APB Slave Agent BFM
  //====================================================

  apb_slave_agent_bfm #(
    .SLAVE_ID(0)
  ) apb_slave_agent_bfm_h (
    apb_if_inst
  );


  //====================================================
  // 7. Reset Generation
  //====================================================

initial begin
  hresetn  = 1;
  preset_n = 1;
  #2;
  hresetn  = 0;
  preset_n = 0;
  repeat(5) @(posedge hclk);
  hresetn = 1;
  repeat(3) @(posedge pclk);
  preset_n = 1;
end


  //====================================================
  // 8. Waveform Dump
  //====================================================

  initial begin
    $dumpfile("bridge.vcd");
    $dumpvars(0, tb_top);
  end

//====================================================
// 9. Start test
//====================================================

  initial begin
    run_test(); // Or run_test(); if passing +UVM_TESTNAME on command line
  end

  //====================================================
  // 10. Simulation Timeout
  //====================================================

  initial begin
    #1000;
    $display("SIMULATION TIMEOUT");
    $finish;
  end

endmodule
