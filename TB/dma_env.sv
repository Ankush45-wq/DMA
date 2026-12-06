class dma_env extends uvm_env;

  `uvm_component_utils(dma_env)

  // Declare components
  dma_agent      agent;
  dma_scoreboard scoreboard;


  // Constructor
  function new(string name = "dma_env",
               uvm_component parent = null);

    super.new(name, parent);

  endfunction


  // Build phase
  function void build_phase(uvm_phase phase);

    super.build_phase(phase);

    agent = dma_agent::type_id::create("agent", this);

    scoreboard = dma_scoreboard::type_id::create("scoreboard", this);

  endfunction


  // Connect phase
  function void connect_phase(uvm_phase phase);

    super.connect_phase(phase);

    agent.monitor.ap.connect(scoreboard.bus_imp);

  endfunction

endclass