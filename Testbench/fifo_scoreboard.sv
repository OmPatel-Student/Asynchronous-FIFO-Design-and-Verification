
`timescale 1ns / 1ps

class fifo_scoreboard;

tb_obs_trans trans;
mailbox #(tb_obs_trans) mon2scb;

bit [7:0] ref_queue[$];
bit [7:0] expected_data;
bit done = 0;
int total_accepted_writes = 0;
int total_accepted_reads = 0;
int blocked_writes = 0;
int blocked_reads = 0;
int pass_count = 0;
int error_count = 0;
int total_checks = 0;
int passed_checks = 0;

function new(mailbox #(tb_obs_trans) mon2scb);
    this.mon2scb = mon2scb;
endfunction

task run();
    forever
    begin
        mon2scb.get(trans);
        if(trans.stop)
            break;
            
        // Reset check
        if(trans.is_reset)
        begin
            total_checks=total_checks +1;

            if(trans.empty == 1)
            begin
                passed_checks = passed_checks+1;
                $display("PASS:empty after reset");
            end
            else
            begin
                error_count= error_count +1;
                $error("FAIL: not empty after reset");
            end

            total_checks = total_checks +1;

            if(trans.full == 0)
            begin
                passed_checks = passed_checks +1;
                $display("PASS: Full removed after reset");
            end
            else
            begin
                error_count= error_count +1;
                $error("FAIL: Full not removed after reset");
            end
        end

        // Write check
        else if(trans.is_wr)
        begin
            if(trans.wr_accepted)
            begin
                total_checks=total_checks +1;

                if(ref_queue.size() < 8)
                begin
                    passed_checks = passed_checks +1;
                    ref_queue.push_back(trans.data);
                    total_accepted_writes =total_accepted_writes +1;

                    $display("Write accepted: Data=%0h,  Queue=%0d",trans.data, ref_queue.size());
                end
                else
                begin
                    error_count= error_count +1;
                    $error("FAIL : Write accepted beyond FIFO capacity");
                end
            end

            else
            begin
                blocked_writes = blocked_writes +1;
                total_checks=total_checks +1;
                
                if(trans.full)
                begin
                    passed_checks = passed_checks +1;
                    $display("PASS: Write blocked when FIFO full");
                end
                else
                begin
                    error_count= error_count +1;
                    $error("FAIL: Write blocked when FIFO not full");
                end
            end

            if(ref_queue.size() == 8 && trans.full)
            begin
                total_checks++;
                passed_checks++;
                $display("PASS: Full flag observed at full boundary");
            end
        end

        else if(trans.is_rd)
        begin
            if(trans.rd_accepted)
            begin
                total_accepted_reads++;
                total_checks++;

                if(ref_queue.size() > 0)
                begin
                    passed_checks++;
                    expected_data = ref_queue.pop_front();
                    total_checks++;

                    if(expected_data == trans.data)
                    begin
                        pass_count++;
                        passed_checks++;
                        $display("PASS: Expected=%0h Actual=%0h",
                                 expected_data, trans.data);
                    end
                    else
                    begin
                        error_count++;
                        $error("FAIL: Expected=%0h Actual=%0h",
                               expected_data, trans.data);
                    end
                end
                else
                begin
                    error_count++;
                    $error("FAIL: Read accepted when reference queue empty");
                end
            end

            else
            begin
                blocked_reads++;
                total_checks++;

                if(trans.empty)
                begin
                    passed_checks++;
                    $display("PASS: Read blocked when FIFO empty");
                end
                else
                begin
                    error_count++;
                    $error("FAIL: Read blocked when FIFO not empty");
                end
            end
            if(ref_queue.size() == 0 && trans.empty)
            begin
                total_checks++;
                passed_checks++;
                $display("PASS: Empty flag observed at empty boundary");
            end
        end
    end

    $display("\nAsynchronous FIFO Scoreboard Report");
    $display("-----------------------------------");
    $display("Accepted Writes : %0d", total_accepted_writes);
    $display("Accepted Reads  : %0d", total_accepted_reads);
    $display("Blocked Writes  : %0d", blocked_writes);
    $display("Blocked Reads   : %0d", blocked_reads);
    $display("Successful Data Comparisons : %0d", pass_count);
    $display("Remaining FIFO Entries      : %0d", ref_queue.size());
    $display("-----------------------------------");
    $display("Total Verification Checks : %0d", total_checks);
    $display("Passed Checks             : %0d", passed_checks);
    $display("Failed Checks             : %0d", total_checks-passed_checks);

    if(total_checks > 0 &&
       passed_checks == total_checks &&
       error_count == 0)
        $display("FINAL RESULT: TEST PASSED");
    else
        $display("FINAL RESULT: TEST FAILED");
    $display("-----------------------------------");

    done = 1;

endtask
endclass