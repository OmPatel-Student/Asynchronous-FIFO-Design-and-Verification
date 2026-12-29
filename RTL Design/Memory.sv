`timescale 1ns / 1ps

module memory #( 
    parameter W ,
    parameter D ,
    parameter P
)(  input logic wr_clk,
    input logic rd_clk,
    input logic wr_en,
    input logic rd_en,
    input logic reset,
    input logic full,
    input logic empty,
    input logic [(P-2):0] wr_addr,
    input logic [(P-2):0] rd_addr,
    input logic [(W-1):0] data_in,
    output logic [(W-1):0] data_out
    );
    
logic [(W-1):0] mem[(D-1):0];

always_ff @(posedge wr_clk)
    begin
        if(wr_en && !full)
            begin
                mem[wr_addr] <= data_in;
            end
    end
    
always_ff @(posedge rd_clk or posedge reset)
    begin
        if(reset)
            begin
                data_out <= 0;
            end
        else if(rd_en && !empty)
            begin
                data_out <= mem[rd_addr];
            end
    end

endmodule