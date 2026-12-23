`ifndef AHB_APB_SCOREBOARD_INCLUDED_
`define AHB_APB_SCOREBOARD_INCLUDED_

import uvm_pkg::*;
`include "uvm_macros.svh"

import AhbGlobalPackage::*;
import AhbMasterPackage::*;
import apb_slave_pkg::*;

class ahb_apb_scoreboard extends uvm_scoreboard;

  `uvm_component_utils(ahb_apb_scoreboard)

  // Analysis FIFOs receive transactions from the monitor proxies.
  uvm_tlm_analysis_fifo #(AhbMasterTransaction) ahb_fifo;
  uvm_tlm_analysis_fifo #(apb_slave_tx)         apb_fifo;

  // Transaction handles.
  AhbMasterTransaction ahb_data_pkt;
  apb_slave_tx         apb_data_pkt;

  // Scoreboard counters.
  int ahb_pkt_count;
  int apb_pkt_count;
  int pass_count;
  int fail_count;

  function new(string name = "ahb_apb_scoreboard",
               uvm_component parent = null);
    super.new(name, parent);
  endfunction

  // Create the analysis FIFOs.
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    ahb_fifo = new("ahb_fifo", this);
    apb_fifo = new("apb_fifo", this);

    ahb_pkt_count = 0;
    apb_pkt_count = 0;
    pass_count    = 0;
    fail_count    = 0;
  endfunction

  task run_phase(uvm_phase phase);

    bit transaction_pass;

    forever begin

      // Wait for an AHB transaction from the master monitor.
      ahb_fifo.get(ahb_data_pkt);

      // Ignore IDLE and BUSY transfers.
      if ((ahb_data_pkt.htrans != ahbTransferEnum'(2'b10)) &&
          (ahb_data_pkt.htrans != ahbTransferEnum'(2'b11))) begin
        continue;
      end

      ahb_pkt_count++;

      `uvm_info(get_type_name(),
                "Valid AHB transfer received. Waiting for APB completion.",
                UVM_MEDIUM)

      // Wait for the corresponding completed APB transaction.
      apb_fifo.get(apb_data_pkt);
      apb_pkt_count++;
      transaction_pass = 1'b1;
      // Check whether AHB selected APB slave 0.
      if (ahb_data_pkt.hselx[0] !== 1'b1) begin
        `uvm_error("SCOREBOARD",
                   "AHB did not select slave 0")
        transaction_pass = 1'b0;
      end

      // Check APB slave selection.
      if (apb_data_pkt.psel !== 1'b1) begin
        `uvm_error("SCOREBOARD",
                   "APB PSEL is not asserted")
        transaction_pass = 1'b0;
      end

      // Compare address.
      if (ahb_data_pkt.haddr !== apb_data_pkt.paddr) begin
        `uvm_error("SCOREBOARD",
                   $sformatf("Address mismatch: AHB=0x%08h APB=0x%08h",
                             ahb_data_pkt.haddr,
                             apb_data_pkt.paddr))
        transaction_pass = 1'b0;
      end

      // Compare read/write direction.
      if (bit'(ahb_data_pkt.hwrite) !== bit'(apb_data_pkt.pwrite)) begin
        `uvm_error("SCOREBOARD",
                   $sformatf("Direction mismatch: AHB HWRITE=%0b APB PWRITE=%0b",
                             bit'(ahb_data_pkt.hwrite),
                             bit'(apb_data_pkt.pwrite)))
        transaction_pass = 1'b0;
      end

      // Write transaction: compare write data.
      if (bit'(ahb_data_pkt.hwrite) == 1'b1) begin

        if (ahb_data_pkt.hwdata.size() == 0) begin
          `uvm_error("SCOREBOARD",
                     "AHB write-data queue is empty")
          transaction_pass = 1'b0;
        end
        else if (ahb_data_pkt.hwdata[0] !== apb_data_pkt.pwdata) begin
          `uvm_error("SCOREBOARD",
                     $sformatf("Write data mismatch: AHB=0x%08h APB=0x%08h",
                               ahb_data_pkt.hwdata[0],
                               apb_data_pkt.pwdata))
          transaction_pass = 1'b0;
        end

      end
      else begin

        // Read transaction: compare read data.
        if (ahb_data_pkt.hrdata.size() == 0) begin
          `uvm_error("SCOREBOARD",
                     "AHB read-data queue is empty")
          transaction_pass = 1'b0;
        end
        else if (ahb_data_pkt.hrdata[0] !== apb_data_pkt.prdata) begin
          `uvm_error("SCOREBOARD",
                     $sformatf("Read data mismatch: AHB=0x%08h APB=0x%08h",
                               ahb_data_pkt.hrdata[0],
                               apb_data_pkt.prdata))
          transaction_pass = 1'b0;
        end

      end

      // Update scoreboard result.
      if (transaction_pass) begin
        pass_count++;

        `uvm_info("SCOREBOARD",
                  $sformatf("PASS: AHB to APB transaction matched. Address=0x%08h",
                            ahb_data_pkt.haddr),
                  UVM_LOW)
      end
      else begin
        fail_count++;

        `uvm_error("SCOREBOARD",
                   "FAIL: AHB to APB transaction mismatch")
      end

    end
  endtask

  // Print the final scoreboard summary.
  function void report_phase(uvm_phase phase);
    super.report_phase(phase);

    `uvm_info("SCOREBOARD",
              "========== AHB-APB SCOREBOARD SUMMARY ==========",
              UVM_NONE)

    `uvm_info("SCOREBOARD",
              $sformatf("AHB transactions checked : %0d", ahb_pkt_count),
              UVM_NONE)

    `uvm_info("SCOREBOARD",
              $sformatf("APB transactions received: %0d", apb_pkt_count),
              UVM_NONE)

    `uvm_info("SCOREBOARD",
              $sformatf("PASS count               : %0d", pass_count),
              UVM_NONE)

    `uvm_info("SCOREBOARD",
              $sformatf("FAIL count               : %0d", fail_count),
              UVM_NONE)

    if ((fail_count == 0)) begin
      `uvm_info("SCOREBOARD", "FINAL RESULT: TEST PASSED", UVM_NONE)
    end
    else begin
      `uvm_error("SCOREBOARD", "FINAL RESULT: TEST FAILED OR NO TRANSACTIONS CHECKED")
    end

    `uvm_info("SCOREBOARD",
              "================================================",
              UVM_NONE)

  endfunction

endclass : ahb_apb_scoreboard

`endif
