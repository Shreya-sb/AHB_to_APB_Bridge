`ifndef BRIDGE_BASE_TEST_INCLUDED_
`define BRIDGE_BASE_TEST_INCLUDED_

class bridge_base_test extends uvm_test;
  `uvm_component_utils(bridge_base_test)

  bridge_env env;

  function new(string name = "bridge_base_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    env = bridge_env::type_id::create("env", this);
  endfunction

  task run_phase(uvm_phase phase);
    apb_slave_32b_write_seq apb_slv_seq;
    AhbMasterSequence       ahb_seq;

    phase.raise_objection(this);

    // 1. APB Slave Responder
    fork : apb_responder
      forever begin
        apb_slv_seq = apb_slave_32b_write_seq::type_id::create("apb_slv_seq");
        apb_slv_seq.start(env.apb_slave_agent_h.apb_slave_seqr_h);
      end
    join_none

    // 2. Drive Single AHB Write to Slave 0 (following AhbVirtualSingleWriteSequence pattern)
    ahb_seq = AhbMasterSequence::type_id::create("ahb_seq");
    if (!ahb_seq.randomize() with {
      hselxSeq  == 1;
      haddrSeq  inside {[32'h0000_0000 : 32'h000F_FFFF]};
      hsizeSeq  == WORD;
      hwriteSeq == 1; //
      htransSeq == NONSEQ;
      hburstSeq == SINGLE;
      foreach (busyControlSeq[i]) busyControlSeq[i] == 0;
    }) begin
      `uvm_fatal(get_type_name(), "Randomization failed for AhbMasterSequence")
    end
    ahb_seq.start(env.ahb_master_agent_h.ahbMasterSequencer);

    // Allow APB CDC handshake and monitor capture to finish
    #100;
    disable apb_responder;
    phase.drop_objection(this);
  endtask

endclass : bridge_base_test

`endif
