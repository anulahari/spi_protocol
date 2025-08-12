module spitb;
    reg clk,rst,start;
    reg [7:0] master_data_in;
    wire [7:0] master_data_out;
    wire mosi, sclk, cs, miso;
    wire busy, done;
// Slave signals
    reg [7:0] slave_data_in;
    reg data_ready;
    wire [7:0] slave_data_out;
    wire data_valid;
 spimaster m1(
        .clk(clk),
        .rst(rst),
        .start(start),
        .data_in(master_data_in),
        .miso(miso),
        .mosi(mosi),
        .sclk(sclk),
        .cs(cs),
        .data_out(master_data_out),
        .busy(busy),
        .done(done)
    );
 spislave s1(
        .clk(clk),
        .rst(rst),
        .sclk(sclk),
        .mosi(mosi),
        .cs(cs),
        .data_in(slave_data_in),
        .data_ready(data_ready),
        .miso(miso),
        .data_out(slave_data_out),
        .data_valid(data_valid)
    );
     initial clk = 0;
    always #4 clk = ~clk; 
 initial begin
        rst = 1;start=0;
         master_data_in = 8'hAA; 
        slave_data_in = 8'hCC;  
        data_ready = 1;

       #10 start = 1;
       

        #10 rst = 0;  // release reset

        #50 data_ready =0;
        
        #8  start = 0;  // pulse start for 1 clk cycle
        wait(done);
        wait(data_valid);
        $display("Master received: %h slave sent: %h " , master_data_out,slave_data_in);
        $display("Slave received:  0x%0h Master sent: %h", slave_data_out,master_data_in);
        if(slave_data_in == master_data_out)
           $display ("master received crct data");
        if( master_data_in == slave_data_out)
           $display ("slave recieved crct data");
        
        #500;
        $finish;
    end
endmodule

