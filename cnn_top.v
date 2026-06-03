// ============================================================================
//  cnn_top.v  --  Top-level sintetizavel da CNN
// ----------------------------------------------------------------------------
//  Encadeia cnn_features -> FIFO (256 palavras) -> cnn_head.
//  Versao sem $clog2 / parameters para evitar crash do iverilog no Windows.
// ============================================================================

module cnn_top (
    input  wire        clk,
    input  wire        rst,
    input  wire signed [31:0] in,
    output wire        req_in,
    output wire signed [31:0] out,
    output wire        out_en
);

    // --- sinais entre os blocos ---------------------------------------------
    wire signed [31:0] feat_out;
    wire               feat_out_en;
    wire               feat_req_in;

    wire signed [31:0] head_in;
    wire               head_req_in;

    assign req_in = feat_req_in;

    // --- FIFO -----------------------------------------------------------------
    wire fifo_full, fifo_empty;
    wire fifo_wr = feat_out_en & ~fifo_full;
    wire fifo_rd = head_req_in & ~fifo_empty;

    fifo_256x32 fifo_inst (
        .clk    (clk),
        .rst    (rst),
        .wr_en  (fifo_wr),
        .wr_data(feat_out),
        .rd_en  (fifo_rd),
        .rd_data(head_in),
        .full   (fifo_full),
        .empty  (fifo_empty)
    );

    // --- Conv1+Conv2 ---------------------------------------------------------
    cnn_features features_inst (
        .clk    (clk),
        .rst    (rst),
        .in     (in),
        .out    (feat_out),
        .req_in (feat_req_in),
        .out_en (feat_out_en)
    );

    // --- Dense1+Dense2+Dense3 ------------------------------------------------
    cnn_head head_inst (
        .clk    (clk),
        .rst    (rst),
        .in     (head_in),
        .out    (out),
        .req_in (head_req_in),
        .out_en (out_en)
    );

endmodule


// ============================================================================
//  fifo_256x32 -- FIFO sincrono de 256 palavras x 32 bits
//  Buffer circular, ponteiros com 9 bits (1 bit extra p/ distinguir full/empty)
// ============================================================================
module fifo_256x32 (
    input  wire             clk,
    input  wire             rst,
    input  wire             wr_en,
    input  wire signed [31:0] wr_data,
    input  wire             rd_en,
    output wire signed [31:0] rd_data,
    output wire             full,
    output wire             empty
);

    reg [31:0] mem [0:255];
    reg [8:0]  wr_ptr;
    reg [8:0]  rd_ptr;

    wire [7:0] wr_idx = wr_ptr[7:0];
    wire [7:0] rd_idx = rd_ptr[7:0];

    assign empty = (wr_ptr == rd_ptr);
    assign full  = (wr_ptr[8] != rd_ptr[8]) && (wr_ptr[7:0] == rd_ptr[7:0]);

    assign rd_data = mem[rd_idx];

    always @(posedge clk) begin
        if (rst) begin
            wr_ptr <= 9'd0;
            rd_ptr <= 9'd0;
        end else begin
            if (wr_en && !full) begin
                mem[wr_idx] <= wr_data;
                wr_ptr      <= wr_ptr + 1'b1;
            end
            if (rd_en && !empty) begin
                rd_ptr <= rd_ptr + 1'b1;
            end
        end
    end

endmodule
