// ============================================================================
//  cnn_test.v
// ----------------------------------------------------------------------------
//  Testbench top de simulacao para o pipeline cnn_top
//  (cnn_features -> FIFO -> cnn_head).
//
//  Fluxo:
//    - Le test_input_sapho.txt (140 inteiros decimais de 32 bits, sendo cada um
//      uma janela de 7 amostras no formato float-SAPHO).
//    - Alimenta o cnn_top quando req_in vai alto.
//    - Captura cada saida em test_output_sapho.txt (inteiro bruto) e tambem
//      decodifica em test_output_float.txt para conferencia rapida.
// ============================================================================

`timescale 1ns/1ps

module cnn_test ();

    reg clk = 0;
    reg rst = 1;
    initial begin
        #20 rst = 0;
    end
    always #5 clk = ~clk;              // 100 MHz

    reg  signed [31:0] in_data = 0;
    wire signed [31:0] out_data;
    wire               req_in;
    wire               out_en;

    cnn_top dut (
        .clk    (clk),
        .rst    (rst),
        .in     (in_data),
        .req_in (req_in),
        .out    (out_data),
        .out_en (out_en)
    );

    integer fin_fp;
    integer fout_int_fp;
    integer fout_float_fp;
    integer scan_status;
    reg signed [31:0] sample_buf = 0;

    initial begin
        fin_fp        = $fopen("C:/Users/LCOM/Documents/Github/sapho_cnn/test_input_sapho.txt",  "r");
        fout_int_fp   = $fopen("C:/Users/LCOM/Documents/Github/sapho_cnn/test_output_sapho.txt", "w");
        fout_float_fp = $fopen("C:/Users/LCOM/Documents/Github/sapho_cnn/test_output_float.txt", "w");
        if (fin_fp == 0) begin
            $display("ERRO: nao consegui abrir test_input_sapho.txt");
            $finish;
        end
    end

    always @(negedge clk) begin
        if (!rst && req_in == 1'b1) begin
            scan_status = $fscanf(fin_fp, "%d", sample_buf);
            if (scan_status != 1) begin
                sample_buf <= 0;
            end
        end
    end

    always @(*) begin
        in_data = (req_in == 1'b1) ? sample_buf : 32'sd0;
    end

    reg signed [23:0] sm_dec;
    reg signed [7:0]  e_dec;
    real              v_dec;
    integer           n_out;
    initial n_out = 0;

    always @(posedge clk) begin
        if (out_en == 1'b1) begin
            $fdisplay(fout_int_fp, "%0d", out_data);
            $fflush(fout_int_fp);

            sm_dec = out_data[31] ? -$signed({1'b0, out_data[22:0]})
                                  :  $signed({1'b0, out_data[22:0]});
            e_dec  = $signed(out_data[30:23]);
            v_dec  = sm_dec * $pow(2.0, e_dec);
            $fdisplay(fout_float_fp, "%f", v_dec);
            $fflush(fout_float_fp);

            n_out = n_out + 1;
            $display("[OUT #%0d] raw=%0d  float=%f", n_out, out_data, v_dec);

            if (n_out >= 20) begin
                $display("Info: 20 predicoes capturadas. Encerrando.");
                $finish;
            end
        end
    end

    initial begin
        $dumpfile("cnn_test.vcd");
        $dumpvars(0, cnn_test);
        #80000000;
        $display("TIMEOUT: simulacao excedeu 80 ms. Capturadas %0d/20.", n_out);
        $finish;
    end

endmodule
