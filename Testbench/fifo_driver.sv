`timescale 1ns / 1ps

class fifo_driver;

tb_transaction trans;
virtual fifo_if.driver vintf;
mailbox #(tb_transaction) gen2drv;
fifo_coverage cov;

function new(virtual fifo_if.driver vintf, mailbox #(tb_transaction) gen2drv,fifo_coverage cov);
    this.gen2drv = gen2drv;
    this.vintf = vintf;
    this.cov = cov;
endfunction 

task run();

    wait(vintf.reset == 0);
    
    forever 
        begin
        gen2drv.get(trans);
        
        if (trans.stop)
        begin
            break;
        end
        
        fork
            begin
                @(negedge vintf.wr_clk);
                vintf.wr_en = trans.wr_en;
                vintf.data_in = trans.data_in;
                
                @(posedge vintf.wr_clk);
                @(negedge vintf.wr_clk);
                
                vintf.wr_en = 0;
            end

            begin
                @(negedge vintf.rd_clk);
                vintf.rd_en = trans.rd_en;
                @(posedge vintf.rd_clk);
                @(negedge vintf.rd_clk);
                vintf.rd_en = 0;
            end
        join
            cov.sample_operation(trans.wr_en, trans.rd_en);
        end
    
    $display("Driver: Stop transaction received");
    
endtask
endclass