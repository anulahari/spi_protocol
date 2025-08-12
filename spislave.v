module spislave (
    input wire clk,              // System clock
    input wire rst,              // System reset
    input wire sclk,             // SPI clock from master (Mode 0)
    input wire mosi,             // Master Out Slave In
    input wire cs,               // Chip Select (active low)

    input wire [7:0] data_in,    // Byte to transmit to master
    input wire data_ready,       // High when data_in is valid

    output reg miso,             // Master In Slave Out
    output reg [7:0] data_out,   // Received byte from master
    output reg data_valid        // High when data_out is valid
);

    reg [7:0] shift_reg_tx = 8'h00;   // Transmit shift register
    reg [7:0] shift_reg_rx = 8'h00;   // Receive shift register
    reg [2:0] bit_cnt = 3'd7;         // Bit counter

    reg [1:0] state;
    parameter IDLE = 2'b00,
              TRANSFER = 2'b01,
              COMPLETE = 2'b10;

    reg prev_sclk = 1'b0;
    reg prev_cs = 1'b1;

    wire sclk_posedge = (sclk == 1'b1) && (prev_sclk == 1'b0);
    wire sclk_negedge = (sclk == 1'b0) && (prev_sclk == 1'b1);
    wire cs_negedge = (cs == 1'b0) && (prev_cs == 1'b1);
    wire cs_posedge = (cs == 1'b1) && (prev_cs == 1'b0);

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            prev_sclk   <= 1'b0;
            prev_cs     <= 1'b1;
            state       <= IDLE;
            shift_reg_tx<= 8'h00;
            shift_reg_rx<= 8'h00;
            miso        <= 1'b0;
            bit_cnt     <= 3'd7;
            data_out    <= 8'h00;
            data_valid  <= 1'b0;
        end else begin
            prev_sclk <= sclk;
            prev_cs   <= cs;
            data_valid <= 1'b0;  // Cleared unless set below

            case (state)
                IDLE: begin
                    if (~cs) begin
                        bit_cnt <= 3'd7;
                        if (data_ready) begin
                            shift_reg_tx <= data_in;
                        end
                        state <= TRANSFER;
                    end
                end

             TRANSFER: begin
    if (cs) begin
        state <= COMPLETE;
    end 
    else begin
        if (sclk_posedge) begin  // Sample on rising edge
            shift_reg_rx <= {shift_reg_rx[6:0], mosi};  // Shift-left implementation
        end
        if (sclk_negedge) begin  // Change on falling edge
            miso <= shift_reg_tx[7];  // Always output MSB
            shift_reg_tx <= {shift_reg_tx[6:0], 1'b0};  // Shift left
        end
    end
end

                COMPLETE: begin
                    data_out <= shift_reg_rx;
                    data_valid <= 1'b1;
                    state <= IDLE;
                end
            endcase
        end
    end
endmodule
