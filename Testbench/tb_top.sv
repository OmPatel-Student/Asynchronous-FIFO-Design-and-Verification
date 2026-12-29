`timescale 1ns / 1ps

module tb_top();

fifo_if intf();

initial 
    begin
        intf.wr_clk = 0;
        forever
            begin
                #5 intf.wr_clk = ~intf.wr_clk;
            end    
    end
    
initial
    begin
        intf.rd_clk = 0;
        forever
            begin
                #7 intf.rd_clk = ~intf.rd_clk;
            end
    end

initial 
    begin
        intf.reset = 1;
        #8;
        intf.reset = 0;
    end
    
initial 
    begin
        intf.wr_en = 0;
        intf.rd_en = 0;
        intf.data_in = 0;
    end

Top_fifo DUT( .wr_clk(intf.wr_clk),
              .rd_clk(intf.rd_clk),
              .wr_en(intf.wr_en),
              .rd_en(intf.rd_en),
              .reset(intf.reset),
              .data_in(intf.data_in),
              
              .full(intf.full),
              .empty(intf.empty),
              .data_out(intf.data_out)
              ); 
         
mailbox #(tb_transaction) gen2drv;
mailbox #(tb_obs_trans) mon2scb;

fifo_generator gen;
fifo_driver drv;
fifo_monitor mon;
fifo_scoreboard scb;
fifo_coverage cov;

initial
begin
    gen2drv = new();
    mon2scb = new();
    cov = new();
    gen = new(gen2drv, intf);
    drv = new(intf, gen2drv, cov);
    mon = new(intf, mon2scb, cov);
    scb = new(mon2scb);
    
    fork 
        mon.run();
        scb.run();
    join_none
    
    fork 
        gen.run_all_cases();
        drv.run();
    join
    
    begin 
        tb_obs_trans stop_trans;
        stop_trans =new();
        stop_trans.stop =1;
        mon2scb.put(stop_trans);
    end
    
    wait(scb.done == 1);
    
    $display("Operation Coverage = %0.2f%%", cov.get_operation_coverage());
    $display("Write Coverage = %0.2f%%", cov.get_wr_full_coverage());
    $display("Read Coverage = %0.2f%%", cov.get_rd_empty_coverage());
    $finish;
end
endmodule