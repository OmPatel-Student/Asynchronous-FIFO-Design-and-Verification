`timescale 1ns / 1ps

class fifo_coverage;

    covergroup operation_cg with function sample(
        input bit wr_en,
        input bit rd_en );
        
        cp_operation: coverpoint {wr_en, rd_en} {
            bins idle         = {2'b00};
            bins write_only   = {2'b10};
            bins read_only    = {2'b01};
            bins simultaneous = {2'b11};
        }
    endgroup
    
    covergroup write_full_cg with function sample(
        input bit wr_en,
        input bit full );
        
            cp_wr_en: coverpoint wr_en {
                bins write_on = {1};
                bins write_off = {0};  }
        
            cp_full: coverpoint full {
                bins its_full = {1};
                bins not_full = {0}; }
                
            write_full_cross: cross cp_wr_en, cp_full;
    endgroup
    
    covergroup rd_empty_cg with function sample(
        input bit rd_en,
        input bit empty );
        
            cp_rd_en: coverpoint rd_en {
                bins rd_on = {1};
                bins rd_off = {0};  }
        
            cp_empty: coverpoint empty {
                bins its_empty = {1};
                bins not_empty = {0}; }
                
            rd_empty_cross: cross cp_rd_en, cp_empty;
    endgroup
    
    function new();
        operation_cg = new();
        write_full_cg = new();
        rd_empty_cg = new();
    endfunction
    
    function void sample_operation(input bit wr_en, input bit rd_en);
        operation_cg.sample(wr_en, rd_en);
    endfunction
    
    function real get_operation_coverage();
        return operation_cg.get_inst_coverage();
    endfunction 
    
    function void sample_write(input bit wr_en, input bit full);
        write_full_cg.sample(wr_en, full);
    endfunction

    function real get_wr_full_coverage();
        return write_full_cg.get_inst_coverage();
    endfunction 
    
    function void sample_read(input bit rd_en, input bit empty);
        rd_empty_cg.sample(rd_en, empty);
    endfunction
    
    function real get_rd_empty_coverage();
        return rd_empty_cg.get_inst_coverage();
    endfunction 
    
endclass
