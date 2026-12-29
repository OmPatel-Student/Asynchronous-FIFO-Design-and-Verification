`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// 
// Create Date: 12.12.2026 15:00:49
// Design Name: Asynchrnous FIFO Design
// Module Name: Top_fifo
// Project Name: Asynchrnous FIFO
// Engineer : Om Patel
//
//////////////////////////////////////////////////////////////////////////////////

module Top_fifo #(
    parameter W = 8,
    parameter D = 8,
    parameter P = $clog2(D)+1
)(
    input logic wr_clk,
    input logic rd_clk,
    input logic wr_en,
    input logic rd_en,
    input logic reset,
    input logic [W-1:0] data_in,
    
    output logic full,
    output logic empty,
    output logic [W-1:0] data_out
);

logic [P-1:0] wr_gray_ptr;
logic [P-1:0] rd_gray_ptr;

logic [P-1:0] wr_sync_out;
logic [P-1:0] rd_sync_out;

logic [P-2:0] wr_addr;
logic [P-2:0] rd_addr;

write_control #(
    .P(P)
) WC(
    .wr_clk(wr_clk),
    .reset(reset),
    .wr_en(wr_en),
    .rd_sync_out(rd_sync_out),
    .full(full),
    .wr_addr(wr_addr),
    .wr_gray_ptr(wr_gray_ptr)
);

read_control #(
    .P(P)
) RC(
    .rd_clk(rd_clk),
    .reset(reset),
    .rd_en(rd_en),
    .wr_sync_out(wr_sync_out),
    .empty(empty),
    .rd_addr(rd_addr),
    .rd_gray_ptr(rd_gray_ptr)
);

synchronizer #(
    .P(P)
) S1(
    .clk(rd_clk),
    .reset(reset),
    .asyn_in(wr_gray_ptr),
    .syn_out(wr_sync_out)
);

synchronizer #(
    .P(P)
) S2(
    .clk(wr_clk),
    .reset(reset),
    .asyn_in(rd_gray_ptr),
    .syn_out(rd_sync_out)
);

memory #(
    .W(W),
    .D(D),
    .P(P)
) Mem(
    .wr_clk(wr_clk),
    .rd_clk(rd_clk),
    .wr_en(wr_en),
    .rd_en(rd_en),
    .reset(reset),
    .full(full),
    .empty(empty),
    .wr_addr(wr_addr),
    .rd_addr(rd_addr),
    .data_in(data_in),
    .data_out(data_out)
);

endmodule