`timescale 1ns / 1ps

module write_control #(
    parameter P
)(
    input logic wr_clk,
    input logic reset,
    input logic wr_en,
    input logic [(P-1):0] rd_sync_out,
    
    output logic full,
    output logic [(P-2):0] wr_addr,
    output logic [(P-1):0] wr_gray_ptr
    );
    
logic [(P-1):0] wr_ptr_bin;
logic [(P-1):0] wr_ptr_bin_next;
logic [(P-1):0] wr_gray_next;
logic full_next;

always_comb
    begin
        wr_ptr_bin_next = wr_ptr_bin ;
        
        if( wr_en && !full)
            wr_ptr_bin_next = wr_ptr_bin + 1'b1 ;
    end

always_comb
    begin
        wr_gray_next = wr_ptr_bin_next ^ ( wr_ptr_bin_next >> 1);
    end
    
always_comb
    begin
        full_next = ( wr_gray_next == {~rd_sync_out[(P-1):(P-2)],rd_sync_out[(P-3):0]});
    end
    
always_ff @(posedge wr_clk or posedge reset )
    begin
        if(reset)
            begin
                full <= 0;
                wr_ptr_bin <= 0;
                wr_gray_ptr <= 0;
            end
        else
            begin
                full <= full_next;
                wr_ptr_bin <= wr_ptr_bin_next;
                wr_gray_ptr <= wr_gray_next;
            end
     end
     
assign wr_addr = wr_ptr_bin[P-2:0];

endmodule