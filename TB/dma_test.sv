class dma_test extends uvm_test;

  `uvm_component_utils(dma_test)

  // Declare environment
  dma_env env;


  // Constructor
  function new(string name = "dma_test",
               uvm_component parent = null);

    super.new(name, parent);

  endfunction


  // Build phase
  function void build_phase(uvm_phase phase);

    super.build_phase(phase);

    env = dma_env::type_id::create("env", this);

  endfunction


  // Run phase
  task run_phase(uvm_phase phase);

    dma_sequence seq;

    phase.raise_objection(this);

    seq = dma_sequence::type_id::create("seq");

    seq.start(env.agent.sequencer);
    
    #50;

    phase.drop_objection(this);

  endtask

endclass