module spimaster (
    input wire clk,          
    input wire rst,           
    input wire start,         
    input wire [7:0] data_in,
    input wire miso,         

    output reg mosi,          
    output reg sclk,last_sclk,
            
    output reg cs,           
    output reg [7:0] data_out,
    output reg busy,          
    output reg done          
);

    reg [7:0] shift_reg;     
    reg [2:0] bit_cnt;        
    reg [1:0] state;         
    parameter IDLE = 2'b00,
               LOAD = 2'b01,
               TRANSFER = 2'b10,
               FINISH = 2'b11;

    reg [7:0] clk_div_cnt;    
    reg clk_en;               
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            clk_div_cnt <= 0;
            clk_en <= 0;
            sclk <= 0;
            last_sclk=0;
        end 
        else begin
            if (clk_div_cnt == 3) begin 
                clk_div_cnt <= 0;
                 last_sclk =sclk;
                sclk <= ~sclk;
               // last_sclk <=sclk;
                clk_en <= 1;
            end  
            else begin
                clk_div_cnt <= clk_div_cnt + 1;
                clk_en <= 0;
            end
        end
    end
  
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state <= IDLE;
            sclk <= 0;
            mosi <= 0;
            cs <= 1;
            busy <= 0;
            done <= 0;
            bit_cnt <= 0;
            data_out <= 8'b0;
        end 
      else if (clk_en) begin
            case (state)
                IDLE: begin
                    cs <= 0;
                    sclk <= 0;
                    done <= 0;
                    busy <= 0;
                    if (start) begin
                        state <= LOAD;
                    end
                end

                LOAD: begin
                    cs <= 0; 
                    shift_reg <= data_in;
                    bit_cnt <= 3'd7;
                    busy <= 1;
                    state <= TRANSFER;
                end

               TRANSFER: begin
    if (last_sclk == 1 && sclk == 0) begin  // Falling edge - prepare data
        mosi <= shift_reg[bit_cnt];
    end 
    if (last_sclk == 0 && sclk == 1) begin  // Rising edge - sample data
        shift_reg[bit_cnt] <= miso;
        if (bit_cnt == 0)
            state <= FINISH;
        else
            bit_cnt <= bit_cnt - 1;
    end
end
               FINISH: begin
                    cs <= 1;
                    busy <= 0;
                    done <= 1;
                    data_out <= shift_reg;
                    
                    sclk <= 0;
                    state <= IDLE;
                end
            endcase
        end
    end
endmodule

