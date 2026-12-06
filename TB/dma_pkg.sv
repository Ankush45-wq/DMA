package dma_pkg;

  import uvm_pkg::*;
  `include "uvm_macros.svh"

  // Step 2: Transaction
  `include "dma_seq_item.sv"

  // Step 3: Sequence
  `include "dma_sequence.sv"

  // Step 4: Sequencer
  `include "dma_sequencer.sv"

  // Step 5: Driver
  `include "dma_driver.sv"

  // Step 6: Monitor
  `include "dma_monitor.sv"

  // Step 7: Agent
  `include "dma_agent.sv"

  // Step 8: Scoreboard
  `include "dma_scoreboard.sv"

  // Step 9: Environment
  `include "dma_env.sv"

  // Step 10: Test
  `include "dma_test.sv"

endpackage