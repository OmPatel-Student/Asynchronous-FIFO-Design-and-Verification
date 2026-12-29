`timescale 1ns / 1ps

class tb_transaction;

bit wr_en;
bit rd_en;
bit stop;
rand bit [1:0] operation;
rand bit [7:0] data_in;

constraint c_operation_mix {
    operation dist {
        2'b00 := 1,
        2'b01 := 3,
        2'b10 := 3,
        2'b11 := 5
    };
}

function new();
    wr_en = 0;
    rd_en = 0;
    data_in = 0;
    stop = 0;
endfunction

function void post_randomize();
    wr_en = operation[1];
    rd_en = operation[0];
endfunction

function void display();
    $display(" values of wr_en = %0b , rd_en = %0b, data_in = %0h ", wr_en, rd_en, data_in);
endfunction

endclass