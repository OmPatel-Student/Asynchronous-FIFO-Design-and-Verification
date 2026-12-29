`timescale 1ns / 1ps

module synchronizer #(
    parameter P
)(
    input logic clk,
    input logic reset,
    input logic [(P-1):0] asyn_in,
    output logic [(P-1):0] syn_out
    );
    
logic [P-1:0] transition;

always_ff @(posedge clk or posedge reset)
    begin
        if(reset)
            begin
                transition <= 0;
                syn_out <= 0;
            end
        else
            begin
                transition <= asyn_in ;
                syn_out <= transition ;
            end
    end
endmodule