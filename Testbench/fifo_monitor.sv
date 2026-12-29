`timescale 1ns / 1ps

class fifo_monitor;

tb_obs_trans wr_trans;
tb_obs_trans rd_trans;
tb_obs_trans reset_trans;

virtual fifo_if.monitor vintf;
mailbox #(tb_obs_trans) mon2scb;
fifo_coverage cov;

function new(virtual fifo_if.monitor vintf,mailbox #(tb_obs_trans) mon2scb,fifo_coverage cov);
    this.vintf = vintf;
    this.mon2scb = mon2scb;
    this.cov = cov;
endfunction

task run();

        if(vintf.reset)
        begin
            #1ps;
            reset_trans = new();
            reset_trans.is_reset = 1;
            reset_trans.full = vintf.full;
            reset_trans.empty = vintf.empty;
            mon2scb.put(reset_trans);
        end

        wait(vintf.reset == 0);

        fork
            begin
                forever
                begin
                    @(posedge vintf.wr_clk);
                    cov.sample_write(vintf.wr_en, vintf.full);
                    if(vintf.wr_en)
                    begin
                        wr_trans = new();
                        wr_trans.is_wr = 1;
                        wr_trans.data = vintf.data_in;
                        wr_trans.full = vintf.full;
                        wr_trans.wr_accepted = !vintf.full;
                        mon2scb.put(wr_trans);
                    end
                end
            end

            begin
                forever
                begin
                    @(posedge vintf.rd_clk);
                    cov.sample_read(vintf.rd_en, vintf.empty);
                    if(vintf.rd_en)
                    begin
                        rd_trans = new();
                        rd_trans.is_rd = 1;
                        rd_trans.empty = vintf.empty;
                        rd_trans.rd_accepted = !vintf.empty;
                        if(!vintf.empty)
                        begin
                            #1ps;
                            rd_trans.data = vintf.data_out;
                        end
                        mon2scb.put(rd_trans);
                    end
                end
            end
        join
endtask
endclass