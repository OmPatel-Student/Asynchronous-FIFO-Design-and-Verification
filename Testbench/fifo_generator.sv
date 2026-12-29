`timescale 1ns / 1ps

class fifo_generator;

tb_transaction trans;
mailbox #(tb_transaction) gen2drv;
virtual fifo_if.monitor vintf;

function new(mailbox #(tb_transaction) gen2drv, virtual fifo_if.monitor vintf);
    this.gen2drv = gen2drv;
    this.vintf = vintf;
endfunction 
    
task run_all_cases();
    idle();
    fill_fifo();
    test_full_wr();
    full_rd_wr();
    empty_fifo();
    test_empty_rd();
    empty_wr_rd();
    read_after_empty_wr_rd();
    run_random();
    trans = new();
    trans.stop = 1;
    gen2drv.put(trans);
endtask

task run_random();   
    for(int i = 0 ; i<20 ; i++)
        begin 
            trans = new();
            
            if (!trans.randomize()) begin
                $error("Transaction randomization is failed!");
            end
            else begin
                trans.display();
                gen2drv.put(trans);
            end
        end
endtask

task idle();
    trans = new();
    trans.wr_en=0;
    trans.rd_en = 0;
    trans.data_in = 8'hB1;
    trans.display();
    gen2drv.put(trans);
endtask

task fill_fifo();
    for(int i = 0 ; i<8 ; i++)
        begin 
            trans = new();
            trans.wr_en = 1;
            trans.rd_en = 0;
            trans.data_in = i + 8'hA1;
            trans.display();
            gen2drv.put(trans);
        end
    wait(vintf.full == 1);
endtask

task test_full_wr();
    wait(vintf.full == 1);
    trans = new();
    trans.wr_en = 1;
    trans.rd_en = 0;
    trans.data_in = 8'hC9;
    trans.display();
    gen2drv.put(trans);
endtask

task full_rd_wr();
    wait(vintf.full == 1);
    trans = new();
    trans.rd_en = 1;
    trans.wr_en = 1;
    trans.data_in = 8'hB5;
    trans.display();
    gen2drv.put(trans);
    wait(vintf.full == 0);
endtask

task empty_fifo();
    for(int i = 0 ; i<8 ; i++)
        begin 
            trans = new();
            trans.wr_en = 0;
            trans.rd_en = 1;
            trans.display();
            gen2drv.put(trans);
        end
    wait(vintf.empty == 1);
endtask

task test_empty_rd();
    wait(vintf.empty == 1);
    trans = new();
    trans.rd_en = 1;
    trans.wr_en = 0;
    trans.display();
    gen2drv.put(trans);
endtask

task empty_wr_rd();
    wait(vintf.empty == 1);
    trans = new();
    trans.wr_en = 1;
    trans.rd_en = 1;
    trans.display();
    gen2drv.put(trans);
    wait(vintf.empty == 0);
endtask

task read_after_empty_wr_rd();
    trans = new();
    trans.wr_en = 0;
    trans.rd_en = 1;
    trans.display();
    gen2drv.put(trans);
    wait(vintf.empty == 1);
endtask

endclass