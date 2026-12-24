`ifndef ahb_apb_scoreboard_1_INCLUDED_
`define ahb_apb_scoreboard_1_INCLUDED_

import uvm_pkg::*;
`include "uvm_macros.svh"

import AhbGlobalPackage::*;
import AhbMasterPackage::*;
import apb_global_pkg::*;
import apb_slave_pkg::*;

// Separate analysis implementation types for AHB and APB.
`uvm_analysis_imp_decl(_ahb)
`uvm_analysis_imp_decl(_apb)

class ahb_apb_scoreboard_1 extends uvm_scoreboard;

  `uvm_component_utils(ahb_apb_scoreboard_1)

  // Analysis implementation ports.
  uvm_analysis_imp_ahb #(AhbMasterTransaction, ahb_apb_scoreboard_1) ahb_export;
  uvm_analysis_imp_apb #(apb_slave_tx, ahb_apb_scoreboard_1) apb_export;

  // Store pending AHB transactions until APB completes.
  AhbMasterTransaction pending_ahb[$];

  int ahb_count;
  int apb_count;
  int pass_count;
  int fail_count;

  function new(string name = "ahb_apb_scoreboard_1",
               uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    ahb_export = new("ahb_export", this);
    apb_export = new("apb_export", this);

    ahb_count  = 0;
    apb_count  = 0;
    pass_count = 0;
    fail_count = 0;
  endfunction

  //====================================================
  // AHB monitor callback
  //====================================================
  function void write_ahb(AhbMasterTransaction ahb_pkt);

    // Consider only valid AHB transfers: NONSEQ and SEQ.
    if ((ahb_pkt.htrans != ahbTransferEnum'(2'b10)) &&
        (ahb_pkt.htrans != ahbTransferEnum'(2'b11))) begin
      return;
    end

    // Ignore transfers that have not completed their address phase.
    if (ahb_pkt.hready !== 1'b1) begin
      return;
    end

    // Only monitor transactions selecting slave 0 for this test.
    if (ahb_pkt.hselx[0] !== 1'b1) begin
      return;
    end

    pending_ahb.push_back(ahb_pkt);
    ahb_count++;

    `uvm_info("SCOREBOARD",
              $sformatf("AHB transaction received: ADDR=%08h WRITE=%0b",
                        ahb_pkt.haddr, bit'(ahb_pkt.hwrite)),
              UVM_MEDIUM)

  endfunction

  //====================================================
  // APB monitor callback
  //====================================================
  function void write_apb(apb_slave_tx apb_pkt);

    AhbMasterTransaction ahb_pkt;
    bit transaction_pass;

    apb_count++;

    `uvm_info("SCOREBOARD",
              $sformatf("APB transaction received: ADDR=%08h WRITE=%0b",
                        apb_pkt.paddr, bit'(apb_pkt.pwrite)),
              UVM_MEDIUM)

    // Check that an AHB transaction is waiting for comparison.
    if (pending_ahb.size() == 0) begin
      fail_count++;

      `uvm_error("SCOREBOARD",
                 "APB transaction received without a pending AHB transaction")
      return;
    end

    // Retrieve the oldest pending AHB transaction.
    ahb_pkt = pending_ahb.pop_front();

    transaction_pass = 1'b1;

    // Check APB slave selection.
    if (apb_pkt.psel !== 1'b1) begin
      `uvm_error("SCOREBOARD", "APB PSEL mismatch")
      transaction_pass = 1'b0;
    end

    // Compare addresses.
    if (ahb_pkt.haddr !== apb_pkt.paddr) begin
      `uvm_error("SCOREBOARD",
                 $sformatf("ADDRESS MISMATCH: AHB=%08h APB=%08h",
                           ahb_pkt.haddr, apb_pkt.paddr))
      transaction_pass = 1'b0;
    end

    // Compare read/write direction.
    if (bit'(ahb_pkt.hwrite) !== bit'(apb_pkt.pwrite)) begin
      `uvm_error("SCOREBOARD",
                 $sformatf("DIRECTION MISMATCH: AHB=%0b APB=%0b",
                           bit'(ahb_pkt.hwrite),
                           bit'(apb_pkt.pwrite)))
      transaction_pass = 1'b0;
    end

    // Compare write data or read data.
    if (bit'(ahb_pkt.hwrite) == 1'b1) begin

      if (ahb_pkt.hwdata.size() == 0) begin
        `uvm_error("SCOREBOARD", "AHB write data is empty")
        transaction_pass = 1'b0;
      end
      else if (ahb_pkt.hwdata[0] !== apb_pkt.pwdata) begin
        `uvm_error("SCOREBOARD",
                   $sformatf("WRITE DATA MISMATCH: AHB=%08h APB=%08h",
                             ahb_pkt.hwdata[0], apb_pkt.pwdata))
        transaction_pass = 1'b0;
      end

    end
    else begin

      if (ahb_pkt.hrdata.size() == 0) begin
        `uvm_error("SCOREBOARD", "AHB read data is empty")
        transaction_pass = 1'b0;
      end
      else if (ahb_pkt.hrdata[0] !== apb_pkt.prdata) begin
        `uvm_error("SCOREBOARD",
                   $sformatf("READ DATA MISMATCH: AHB=%08h APB=%08h",
                             ahb_pkt.hrdata[0], apb_pkt.prdata))
        transaction_pass = 1'b0;
      end

    end

    // Check APB error response.
    if (apb_pkt.pslverr === 1'b1) begin
      `uvm_error("SCOREBOARD", "APB slave reported an error")
      transaction_pass = 1'b0;
    end

    // Print comparison result.
    if (transaction_pass) begin
      pass_count++;

      `uvm_info("SCOREBOARD",
                $sformatf("PASS: AHB and APB matched for address %08h",
                          ahb_pkt.haddr),
                UVM_LOW)
    end
    else begin
      fail_count++;

      `uvm_error("SCOREBOARD", "FAIL: AHB-APB transaction mismatch")
    end

  endfunction

  //====================================================
  // Final report
  //====================================================
  function void report_phase(uvm_phase phase);
    super.report_phase(phase);

    `uvm_info("SCOREBOARD",
              "========== SCOREBOARD SUMMARY ==========",
              UVM_NONE)

    `uvm_info("SCOREBOARD",
              $sformatf("AHB transactions : %0d", ahb_count),
              UVM_NONE)

    `uvm_info("SCOREBOARD",
              $sformatf("APB transactions : %0d", apb_count),
              UVM_NONE)

    `uvm_info("SCOREBOARD",
              $sformatf("PASS             : %0d", pass_count),
              UVM_NONE)

    `uvm_info("SCOREBOARD",
              $sformatf("FAIL             : %0d", fail_count),
              UVM_NONE)

    if ((pass_count > 0) && (fail_count == 0) &&
        (pending_ahb.size() == 0)) begin
      `uvm_info("SCOREBOARD", "FINAL RESULT: PASS", UVM_NONE)
    end
    else begin
      `uvm_error("SCOREBOARD", "FINAL RESULT: FAIL")
    end

    `uvm_info("SCOREBOARD",
              "========================================",
              UVM_NONE)

  endfunction

endclass

`endif
