module clk_mux #(
    parameter RESET_SEL   = 1'b0,
    parameter SYNC_STAGES = 1
)(
    input  wire clk_fast,
    input  wire clk_slow,
    input  wire rstn,
    input  wire sel,
    output wire clk_out
);
    reg s_d1, s_d2;
    wire sel_f = (SYNC_STAGES==2) ? s_d2 : s_d1;
    always @(posedge clk_fast or negedge rstn) begin
        if (!rstn) {s_d1,s_d2} <= {RESET_SEL,RESET_SEL};
        else        {s_d1,s_d2} <= {sel, s_d1};
    end

    reg en_fast, en_slow;

    always @(negedge clk_fast or negedge rstn) begin
        if (!rstn) en_fast <= (RESET_SEL==1'b0);
        else       en_fast <= (~sel_f) & (~en_slow);
    end

    wire slow_can_open_now = (~en_fast) & (~clk_slow) & sel_f;

    always @(negedge clk_slow or negedge rstn) begin
        if (!rstn) en_slow <= (RESET_SEL==1'b1);
        else       en_slow <= (sel_f & ~en_fast) | slow_can_open_now;
    end

    (* keep = "true" *) wire clk_fast_g = clk_fast & en_fast;
    (* keep = "true" *) wire clk_slow_g = clk_slow & en_slow;
    assign clk_out = clk_fast_g | clk_slow_g;

endmodule
