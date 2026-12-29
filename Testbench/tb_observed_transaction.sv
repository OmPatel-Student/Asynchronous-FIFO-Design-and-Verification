
`timescale 1ns / 1ps

class tb_obs_trans;

bit is_wr;
bit is_rd;
bit stop;
bit is_reset;
bit [7:0] data;
bit full;
bit empty;
bit wr_accepted;
bit rd_accepted;

function new();
    is_wr = 0;
    is_rd = 0;
    stop = 0;
    is_reset = 0;
    data = 0;
    full = 0;
    empty = 0;
    wr_accepted = 0;
    rd_accepted = 0;
endfunction

function void display();
    $display("WR=%0b RD=%0b DATA=%0h FULL=%0b EMPTY=%0b",
             is_wr, is_rd, data, full, empty);
endfunction

endclass