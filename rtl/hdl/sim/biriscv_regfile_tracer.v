//-----------------------------------------------------------------
// biriscv_regfile_tracer
//
// Logs a snapshot of the biRISC-V register file (x0-x31) to a
// text log file, in the format:
//
//   @time, on_temporary, val0, val1, ..., val31
//
// - "on_temporary" is the On_Tmporary_i control signal (1 when
//   the hardware content-switching temporary bank is selected).
// - Each val is printed as an 8-digit (32-bit) hex number.
//
// A line is only written when something actually changes:
//   - a register write is issued (rd0_i != 0 or rd1_i != 0), or
//   - On_Tmporary_i toggles (switching into/out of the temporary
//     bank), which changes the register view even with no write.
//
// Non-intrusive: it does NOT touch biriscv_regfile.v. Instead it
// taps the same write-back ports that feed u_regfile inside
// biriscv_issue.v (rd0_i/rd0_value_i, rd1_i/rd1_value_i) plus the
// On_Tmporary_i / Clear_Tmporary_i control signals, and mirrors
// the exact bank-switching behaviour of biriscv_regfile.v in a
// local shadow copy of both the main bank and the temporary bank.
//-----------------------------------------------------------------
module biriscv_regfile_tracer
(
    // List of input ports
     input           clk
    ,input           rst
    ,input           On_Tmporary_i
    ,input           Clear_Tmporary_i
    ,input  [  4:0]  rd0_i
    ,input  [ 31:0]  rd0_value_i
    ,input  [  4:0]  rd1_i
    ,input  [ 31:0]  rd1_value_i
);



endmodule