`timescale 1ns / 1ps

module read_control #(
    parameter P
)(  input logic rd_clk,
    input logic reset,
    input logic rd_en,
    input logic [(P-1):0] wr_sync_out,
    
    output logic empty,
    output logic [(P-2):0] rd_addr,
    output logic [(P-1):0] rd_gray_ptr
    );
    
logic [(P-1):0] rd_bin_ptr;
logic [(P-1):0] next_rd_bin_ptr;
logic [(P-1):0] next_rd_gray_ptr;
logic empty_next;


always_comb
    begin
        next_rd_bin_ptr = rd_bin_ptr;
        
        if( rd_en && !empty )
            next_rd_bin_ptr = rd_bin_ptr + 1'b1;
    end
    
always_comb
    begin
        next_rd_gray_ptr = next_rd_bin_ptr ^ (next_rd_bin_ptr >> 1);
    end
    
always_comb
    begin
        empty_next = (next_rd_gray_ptr == wr_sync_out);
    end
    
always_ff @(posedge rd_clk or posedge reset )
    begin
        if(reset)
            begin
                empty <= 1'b1;
                rd_bin_ptr <= 0;
                rd_gray_ptr <= 0;
            end
        else
            begin
                empty <= empty_next;
                rd_bin_ptr <= next_rd_bin_ptr;
                rd_gray_ptr <= next_rd_gray_ptr;
            end
     end

assign rd_addr = rd_bin_ptr[(P-2):0];

endmodule