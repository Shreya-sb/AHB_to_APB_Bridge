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

/*  task run_phase(uvm_phase phase);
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
  endtask*/


task run_phase(uvm_phase phase);

  apb_slave_32b_write_seq apb_slv_seq;

  AhbMasterSequence ahb_write_seq;
  AhbMasterSequence ahb_read_seq;

  phase.raise_objection(this);

  // ------------------------------------------------
  // 1. Start APB Slave Responder
  // ------------------------------------------------
  fork : apb_responder
    forever begin
      apb_slv_seq =
        apb_slave_32b_write_seq::type_id::create("apb_slv_seq");

      apb_slv_seq.start(env.apb_slave_agent_h.apb_slave_seqr_h);
    end
  join_none

  // ------------------------------------------------
  // 2. AHB WRITE TRANSACTION
  // ------------------------------------------------
  `uvm_info(get_type_name(), "STARTING AHB WRITE", UVM_LOW)

  ahb_write_seq =
    AhbMasterSequence::type_id::create("ahb_write_seq");

  if (!ahb_write_seq.randomize() with {
    hselxSeq  == 1;
    haddrSeq  == 32'h00089DF0;
    hsizeSeq  == WORD;
    hwriteSeq == 1;
    htransSeq == NONSEQ;
    hburstSeq == SINGLE;

    foreach (busyControlSeq[i])
      busyControlSeq[i] == 0;
  }) begin
    `uvm_fatal(get_type_name(), "AHB WRITE randomization failed")
  end

  ahb_write_seq.start(env.ahb_master_agent_h.ahbMasterSequencer);

  `uvm_info(get_type_name(), "AHB WRITE COMPLETED", UVM_LOW)

  // Allow write transaction to complete through APB
  #100;

  // ------------------------------------------------
  // 3. AHB READ TRANSACTION
  // ------------------------------------------------
  `uvm_info(get_type_name(), "STARTING AHB READ", UVM_LOW)

  ahb_read_seq =
    AhbMasterSequence::type_id::create("ahb_read_seq");

  if (!ahb_read_seq.randomize() with {
    hselxSeq  == 1;
    haddrSeq  == 32'h00089DF0;
    hsizeSeq  == WORD;
    hwriteSeq == 0;
    htransSeq == NONSEQ;
    hburstSeq == SINGLE;

    foreach (busyControlSeq[i])
      busyControlSeq[i] == 0;
  }) begin
    `uvm_fatal(get_type_name(), "AHB READ randomization failed")
  end

  ahb_read_seq.start(env.ahb_master_agent_h.ahbMasterSequencer);

  `uvm_info(get_type_name(), "AHB READ COMPLETED", UVM_LOW)

  // Allow APB response and monitor capture to finish
  #100;

  disable apb_responder;

  phase.drop_objection(this);

endtask

endclass : bridge_base_test

`endif
