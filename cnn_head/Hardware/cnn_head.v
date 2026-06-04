module cnn_head (

input  clk, rst,
input  signed [31:0] in ,
output signed [31:0] out,
output [0:0] req_in,
output [0:0] out_en);

/* verilator tracing_off */

wire itr = 1'b0;
wire cheguei;
wire proc_req_in, proc_out_en;
wire [0:0] addr_in;
wire [0:0] addr_out;

`ifdef __ICARUS__
 `ifndef YANC_SIM_VIS
  `define YANC_SIM_VIS
 `endif
`endif
`ifdef YANC_TRACE
 `ifndef YANC_SIM_VIS
  `define YANC_SIM_VIS
 `endif
`endif

`ifdef YANC_SIM_VIS
wire mem_wr;
wire [13:0] mem_addr_wr;
wire [6:0] pc_sim_val;
`endif

processor#(.NUBITS(32),
.NBMANT(23),
.NBEXPO(8),
.NBOPER(14),
.NUGAIN(128),
.MDATAS(9563),
.MINSTS(119),
.SDEPTH(16),
.DDEPTH(64),
.NBIOIN(1),
.NBIOOU(1),
.FFTSIZ(8),
.LOD(1),
.SET(1),
.LES(1),
.JIZ(1),
.LDI(1),
.P_LOD(1),
.MLT(1),
.ADD(1),
.SF_MLT(1),
.F_ADD(1),
.PF_PST_M(1),
.STI(1),
.PF_INN(1),
.CAL(1),
.F2I_M(1),
.OUT(1),
.DFILE("C:/Users/LCOM/Documents/Github/sapho_cnn/cnn_head/Hardware/cnn_head_data.mif"),
.IFILE("C:/Users/LCOM/Documents/Github/sapho_cnn/cnn_head/Hardware/cnn_head_inst.mif"))

`ifdef YANC_SIM_VIS
p_cnn_head (clk, rst, in, out, addr_in, addr_out, proc_req_in, proc_out_en, itr, cheguei, mem_wr, mem_addr_wr,pc_sim_val);
`else
p_cnn_head (clk, rst, in, out, addr_in, addr_out, proc_req_in, proc_out_en, itr, cheguei);
`endif

assign req_in = proc_req_in;
assign out_en = proc_out_en;

/* verilator tracing_on */

// ----------------------------------------------------------------------------
// Simulation -----------------------------------------------------------------
// ----------------------------------------------------------------------------

`ifdef YANC_SIM_VIS

// I/O ------------------------------------------------------------------------

reg signed [31:0] in_sim_0 = 0;
reg req_in_sim_0 = 0;

reg signed [31:0] out_sig_0 = 0;
reg out_en_sim_0 = 0;

always @ (posedge clk) begin
   if (req_in == 1) in_sim_0 <= in;
end
always @ (*) begin
   req_in_sim_0 = req_in == 1;
end

always @ (posedge clk) begin
   if (out_en == 1) out_sig_0 <= out;
end
always @ (*) begin
   out_en_sim_0 = out_en == 1;
end

// variables ------------------------------------------------------------------

/* verilator tracing_off */  // float decode helpers (not traced)
reg signed [23:0] sm_me2; always @ (*) sm_me2 = (out[31]) ? -$signed({1'b0, out[22:0]}) : $signed({1'b0, out[22:0]});
reg signed [7:0] e_me2; always @ (*)  e_me2 = $signed(out[30:23]);
/* verilator tracing_on */

reg [31:0] me1_f_global_v_jx_e_ = 0;
real me2_f_global_v_acc_e_ = 0.0;
reg [31:0] me1_f_global_v_ii_e_ = 0;
real me2_f_global_v_tmp_e_ = 0.0;
real me2_f_global_v_pred_e_ = 0.0;

always @ (posedge clk) begin
   if (mem_addr_wr == 9554 && mem_wr) me1_f_global_v_jx_e_ <= out;
   if (mem_addr_wr == 9556 && mem_wr) me2_f_global_v_acc_e_ <= sm_me2*$pow(2.0,e_me2);
   if (mem_addr_wr == 9557 && mem_wr) me1_f_global_v_ii_e_ <= out;
   if (mem_addr_wr == 9559 && mem_wr) me2_f_global_v_tmp_e_ <= sm_me2*$pow(2.0,e_me2);
   if (mem_addr_wr == 9562 && mem_wr) me2_f_global_v_pred_e_ <= sm_me2*$pow(2.0,e_me2);
end

// instructions ---------------------------------------------------------------

reg [31:0] valr2=0;
/* verilator tracing_off */
reg [31:0] valr1 /* verilator public_flat */=0;
reg [31:0] valr3 /* verilator public_flat */=0;
reg [31:0] valr4 /* verilator public_flat */=0;
reg [31:0] valr5 /* verilator public_flat */=0;
reg [31:0] valr6 /* verilator public_flat */=0;
reg [31:0] valr7 /* verilator public_flat */=0;
reg [31:0] valr8 /* verilator public_flat */=0;
reg [31:0] valr9 /* verilator public_flat */=0;
reg [31:0] valr10 /* verilator public_flat */=0;
/* verilator tracing_on */

reg [19:0] min [0:119-1];

/* verilator tracing_off */ reg signed [19:0] linetab /* verilator public_flat */ =-1; /* verilator tracing_on */
reg signed [19:0] linetabs=-1;

initial	$readmemb("pc_cnn_head_mem.txt",min);

always @ (posedge clk) begin
if (pc_sim_val < 119) linetab <= min[pc_sim_val];
linetabs <= linetab;   
valr1    <= {{(25){1'b0}}, pc_sim_val};
valr2    <= valr1;
valr3    <= valr2;
valr4    <= valr3;
valr5    <= valr4;
valr6    <= valr5;
valr7    <= valr6;
valr8    <= valr7;
valr9    <= valr8;
valr10   <= valr9;
end

`endif

endmodule