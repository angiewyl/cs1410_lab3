`timescale 0.1 ns /10 ps
`include "tlc.svh"

module tlc_tb;

    // TODO: Your testbench here!
    
    // PART 1: inputs
    logic clk_rst = 0;
    logic clk = 0;
    logic timer_rst, timer_en, load;
    logic [3:0] init;

    logic clk_slow = 0;
    logic [3:0] timer_out;
    
    logic car_ns, car_ew;
    logic [2:0] light_ns, light_ew;
    logic [3:0] ped_sigs;
    
    // PART 2: instantiate modules to test
        // clk_divider
    clk_divider #(.div_amt(3)) UUT_divider (.clk_in(clk), .clk_out(clk_slow), .rst(clk_rst));
       // timer
    timer UUT_timer (.clk(clk), .clk_slow(clk_slow), .rst(timer_rst), .en(timer_en), .load, .init, .out(timer_out));
       // tlc
    tlc tlc_uut (.clk(clk), .clk_slow(clk_slow), .rst(timer_rst), .timer_en(timer_en),
                .timer_load(load), .timer_init(init), .timer_out(timer_out),
                .car_ns(car_ns), .car_ew(car_ew), .light_ns(light_ns),
                .light_ew(light_ew), .ped_sigs(ped_sigs));
    
    // PART 3: create clk
    always #1 clk = ~clk;
    
    // PART 4: test cases
    initial begin
    // TODO
    // hint: to test how your FSM responds under the RST button, alternate it!
    // clk_rst = 1; <= pressed at some point (starts as 0 by default on tkinker)
    // #10          <= some time passes
    // clk_rst = 0; <= pressed again
        timer_en  = 0;
        load      = 0;
        init      = 4'd0;
        car_ns    = 0;
        car_ew    = 0;
        $display("Starting TLC testbench...");
        
        
        timer_rst = 1; clk_rst   = 1;
        #10; timer_rst = 0; clk_rst   = 0;
        #600;
        
        
        timer_rst = 1; clk_rst   = 1;
        #10; timer_rst = 0; clk_rst   = 0;
        
        #150;  car_ew = 1;   
        #120;  car_ew = 0;
        #330; 
        
        
        timer_rst = 1; clk_rst   = 1;
        #10; timer_rst = 0; clk_rst   = 0;
        
        #390;  car_ns = 1;   
        #120;  car_ns = 0;
        #90;
        
        timer_rst = 1; clk_rst   = 1;
        #10; timer_rst = 0; clk_rst   = 0;
        
        #90;  car_ns = 1;  car_ew = 1; 
        #450; car_ns = 0;  car_ew = 0;
        #60;
        
        
        timer_rst = 1; clk_rst   = 1;
        #10; timer_rst = 0; clk_rst   = 0;
        
        #150;  clk_rst = 1'b1;  // pulse divider reset
        #10;  clk_rst = 1'b0;
        #300; clk_rst = 1'b1;  // pulse divider reset
        #10;  clk_rst = 1'b0;
        #600;
    end
endmodule
