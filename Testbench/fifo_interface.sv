`timescale 1ns / 1ps

interface fifo_if;

logic wr_clk;
logic rd_clk;
logic wr_en;
logic rd_en;
logic reset;
logic [7:0] data_in;

logic full;
logic empty;
logic [7:0] data_out;

modport driver(
    input wr_clk, rd_clk, reset,
    input full, empty, data_out,
    output wr_en, rd_en, data_in     
    );

modport monitor(
    input wr_clk, rd_clk, reset,
    input full, empty, data_out,
    input wr_en, rd_en, data_in
    );

endinterface