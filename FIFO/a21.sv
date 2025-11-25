/*
Add two independent tasks in the driver: 
one to perform write operations on the FIFO until it becomes full, 
and another to read back all the data from the FIFO.
*/
class driver;

  virtual fifo_if fif;     // Virtual interface to the FIFO
  mailbox #(transaction) mbx;  // Mailbox for communication
  transaction datac;       // Transaction object for communication

  function new(mailbox #(transaction) mbx);
    this.mbx = mbx;
  endfunction;

  // Reset the DUT
  task reset();
    fif.rst <= 1'b1;
    fif.rd <= 1'b0;
    fif.wr <= 1'b0;
    fif.data_in <= 0;
    repeat (5) @(posedge fif.clock);
    fif.rst <= 1'b0;
    $display("[DRV] : DUT Reset Done");
    $display("------------------------------------------");
  endtask

  // Write data to the FIFO until it is full
  task write_until_full();
    while (!fif.full) begin
      @(posedge fif.clock);
      fif.rst <= 1'b0;
      fif.rd <= 1'b0;
      fif.wr <= 1'b1;
      fif.data_in <= $urandom_range(1, 10);
      @(posedge fif.clock);
      fif.wr <= 1'b0;
      $display("[DRV] : DATA WRITE  data : %0d", fif.data_in);
      @(posedge fif.clock);
    end
    $display("[DRV] : FIFO is full, stopping write operations.");
  endtask

  // Read all data from the FIFO
  task read_all();
    while (!fif.empty) begin
      @(posedge fif.clock);
      fif.rst <= 1'b0;
      fif.rd <= 1'b1;
      fif.wr <= 1'b0;
      @(posedge fif.clock);
      fif.rd <= 1'b0;
      $display("[DRV] : DATA READ");
      @(posedge fif.clock);
    end
    $display("[DRV] : FIFO is empty, stopping read operations.");
  endtask

  // Apply random stimulus to the DUT
  task run();
    fork
      write_until_full(); // Start writing to FIFO
      read_all();         // Start reading from FIFO
    join
  endtask

endclass