module fsm_moore(
    input wire clk,
    input wire reset,
    input wire ce,       // Trigger tiap 2 detik dari clock_divider
    input wire w,        // Input dari SW0
    output reg y,        // Output Moore
    output wire [1:0] state_display
);
    // =============================================
    // State Encoding
    // S0 = IDLE    (00) -> y = 0, stopwatch berhenti, counter = 0
    // S1 = RUNNING (01) -> y = 1, stopwatch berjalan
    // S2 = PAUSED  (10) -> y = 1, stopwatch pause
    // S3 = RESET   (11) -> y = 0, counter direset
    // =============================================
    parameter S0 = 2'b00,   // IDLE
              S1 = 2'b01,   // RUNNING
              S2 = 2'b10,   // PAUSED
              S3 = 2'b11;   // RESET

    reg [1:0] curr, next;
    reg [5:0] counter;      // Hitungan 0-59 detik

    assign state_display = curr;

    // =============================================
    // Sequential: Update state & counter tiap ce
    // =============================================
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            curr    <= S0;
            counter <= 6'd0;
        end else if (ce) begin
            curr <= next;
            // Counter logic
            if (curr == S1) begin
                if (counter == 6'd59)
                    counter <= 6'd0;
                else
                    counter <= counter + 1;
            end else if (curr == S3) begin
                counter <= 6'd0;
            end
        end
    end

    // =============================================
    // Combinational: Next State Logic
    // Berdasarkan K-Map hasil penyederhanaan:
    // N1 = ~w想1 + w想2業Q0  (tidak dipakai langsung, pakai case)
    // N0 = w業Q1業Q0 + ~w想0
    // y  = Q1 XOR Q0 (aktif saat RUNNING dan PAUSED)
    // =============================================
    always @(*) begin
        // Output Moore: hanya bergantung current state
        case (curr)
            S0: y = 1'b0;   // IDLE   -> y = 0
            S1: y = 1'b1;   // RUNNING-> y = 1
            S2: y = 1'b1;   // PAUSED -> y = 1
            S3: y = 1'b0;   // RESET  -> y = 0
            default: y = 1'b0;
        endcase

        // Next State
        case (curr)
            S0: next = (w) ? S1 : S0;  // IDLE: w=1 -> RUNNING
            S1: next = (w) ? S2 : S1;  // RUNNING: w=1 -> PAUSED
            S2: next = (w) ? S3 : S2;  // PAUSED: w=1 -> RESET
            S3: next = S0;              // RESET: otomatis -> IDLE
            default: next = S0;
        endcase
    end
endmodule