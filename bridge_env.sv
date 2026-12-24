//==================================================================
// 1. Bridge Environment (AHB Master + APB Slave 0)
//==================================================================
class bridge_env extends uvm_env;
   `uvm_component_utils(bridge_env)

    AhbMasterAgent         ahb_master_agent_h;
    AhbMasterAgentConfig   ahb_master_cfg_h;

    apb_slave_agent        apb_slave_agent_h;
    apb_slave_agent_config apb_slave_cfg_h;
    ahb_apb_scoreboard ahb_apb_scoreboard_h;
   //ahb_apb_scoreboard_1 ahb_apb_scoreboard_h;

    function new(string name = "bridge_env", uvm_component parent = null);
      super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
      super.build_phase(phase);

      // 1. Configure AHB Master Agent
      ahb_master_cfg_h = AhbMasterAgentConfig::type_id::create("ahb_master_cfg_h");
      ahb_master_cfg_h.is_active   = UVM_ACTIVE;
      ahb_master_cfg_h.hasCoverage = 1;

      ahb_master_agent_h = AhbMasterAgent::type_id::create("ahb_master_agent_h", this);
      // Direct handle assignment required by mbits AhbMasterAgent
      ahb_master_agent_h.ahbMasterAgentConfig = ahb_master_cfg_h;

      // 2. Configure APB Slave 0 Agent (Matches addr_decoder Slave 0: 0x0000_0000 - 0x000F_FFFF)
      apb_slave_cfg_h = apb_slave_agent_config::type_id::create("apb_slave_cfg_h");
      apb_slave_cfg_h.is_active    = UVM_ACTIVE;
      apb_slave_cfg_h.has_coverage = 1; // Required by apb_slave_agent::connect_phase
      apb_slave_cfg_h.slave_id     = 0;
      apb_slave_cfg_h.min_address  = 32'h0000_0000;
      apb_slave_cfg_h.max_address  = 32'h000F_FFFF;

      apb_slave_agent_h = apb_slave_agent::type_id::create("apb_slave_agent_h", this);
      // Direct handle assignment required by mbits apb_slave_agent
      apb_slave_agent_h.apb_slave_agent_cfg_h = apb_slave_cfg_h;

    // 3. Create AHB-APB scoreboard
    ahb_apb_scoreboard_h =ahb_apb_scoreboard::type_id::create("ahb_apb_scoreboard_h", this);
    endfunction

/*   function void connect_phase(uvm_phase phase);
     super.connect_phase(phase);

    // Connect AHB master monitor to AHB scoreboard FIFO.
    ahb_master_agent_h.ahbMasterMonitorProxy.ahbMasterAnalysisPort.connect(ahb_apb_scoreboard_h.ahb_fifo.analysis_export);

    // Connect APB slave monitor to APB scoreboard FIFO.
    apb_slave_agent_h.apb_slave_mon_proxy_h.apb_slave_analysis_port.connect(ahb_apb_scoreboard_h.apb_fifo.analysis_export ) ;

  endfunction : connect_phase*/


  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    // AHB monitor -> Scoreboard
    ahb_master_agent_h.ahbMasterMonitorProxy.ahbMasterAnalysisPort.connect(ahb_apb_scoreboard_h.ahb_export);
    // APB monitor -> Scoreboard
    apb_slave_agent_h.apb_slave_mon_proxy_h.apb_slave_analysis_port.connect(ahb_apb_scoreboard_h.apb_export);
  endfunction

endclass : bridge_env
