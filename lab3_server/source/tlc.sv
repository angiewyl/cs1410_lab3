`include "tlc.svh"

module tlc
    (
        input logic clk, clk_slow,
        input logic rst, car_ns, car_ew, click_rst,
        input logic [3:0] timer_out,
        output logic [3:0] timer_init,
        output logic [1:0] light_ns, light_ew,
		output logic [3:0] ped_sigs,
        output logic timer_load, timer_en
    );

    typedef enum {
                // TODO: come up with some state names!
                // these are palceholders below: feel free to delete
                S_START_LOAD, S_START_EN, // starting all red for 5s
                S_NS_G_LOAD, S_NS_G_EN, // all NS green
                S_NS_PF_LOAD, S_NS_PF_EN, // NS pedestrian flashing
                S_NS_CY_LOAD, S_NS_CY_EN, // NS car yellow
				S_NS_PR_LOAD, S_NS_PR_EN, // NS pedestrian red
				S_NS_END_LOAD, S_NS_END_EN, // all red (2s)
                S_EW_G_LOAD, S_EW_G_EN, // all EW green
                S_EW_PF_LOAD, S_EW_PF_EN, // EW pedestrian flashing
                S_EW_CY_LOAD, S_EW_CY_EN, // EW car yellow
				S_EW_PR_LOAD, S_EW_PR_EN, // EW pedestrian red
				S_EW_END_LOAD, S_EW_END_EN, // all red (2s)
				S_NS_G_INT_LOAD, S_NS_G_INT_EN, S_EW_G_INT_LOAD, S_EW_G_INT_EN
				} state_t;

	state_t state, next_state;
    logic reset_road, reset_road_next;
    logic click_rst_prev;

    // TODO: write some other logic or state_t variables that can help you keep track of info you need!
    // TODO: complete the implementation of the traffic light controller
        // (1): synchronous logic
        // (2): combinational logic

    // synchronous logic (update the state on clock edge)
    always_ff @(posedge clk) begin
        if (rst) begin
            click_rst_prev <= 0;
            // TODO: upon starting up the GUI for the first time, see if some variables need to be set to some default state!
            state <= S_START_LOAD; 
            reset_road <= 0;
        end
		else if (clk_slow) begin
		    if (click_rst != click_rst_prev) begin
		        // TODO: this is when the tkinker "RST" button is hit
                    // update any variables you made to keep track of new info!
                state <= S_START_LOAD;
		    end else begin
		      state <= next_state;
		    end
            // TODO: use this space here for other variables if they need to be updated after each clock cycle!
		    click_rst_prev <= click_rst;
            reset_road <= reset_road_next;
        end
    end

    // combinational logic (determine what the next state is)
	always_comb begin
		timer_en = 0;
		timer_load = 0;
		timer_init = 4'd0;
		next_state = state;
		
		case (state)
			// TODO: come up with some states and then what values they have!
            S_START_LOAD:begin
            timer_en = 0;
            timer_load = 1;
            timer_init = 4'd5;
            light_ns = `LIGHT_RED;
            light_ew = `LIGHT_RED;
            ped_sigs = `PED_NS_AMBER_EW_AMBER;
            next_state = S_START_EN;
            end
            
            S_START_EN:begin
            timer_en = 1;
            timer_load = 0;
            light_ns = `LIGHT_RED;
            light_ew = `LIGHT_RED;
            ped_sigs = `PED_NS_AMBER_EW_AMBER;
            if (timer_out == 1) next_state = S_NS_G_INT_LOAD;
            end
            
            S_NS_G_INT_LOAD:begin
            timer_en = 0;
            timer_load = 1;
            timer_init = 4'd15;
            light_ns = `LIGHT_GREEN;
            light_ew = `LIGHT_RED;
            ped_sigs = `PED_NS_WHITE_EW_AMBER;
            next_state = S_NS_G_INT_EN;
            end
            
            S_NS_G_INT_EN:begin
            timer_en = 1;
            timer_load = 0;
            light_ns = `LIGHT_GREEN;
            light_ew = `LIGHT_RED;
            ped_sigs = `PED_NS_WHITE_EW_AMBER;
            if (timer_out == 1) next_state = S_NS_G_LOAD;
            if (timer_out == 1 && car_ew == 1) next_state = S_NS_PF_LOAD;
            end
            
            S_NS_G_LOAD:begin
            timer_en = 0;
            timer_load = 1;
            timer_init = 4'd9;
            light_ns = `LIGHT_GREEN;
            light_ew = `LIGHT_RED;
            ped_sigs = `PED_NS_WHITE_EW_AMBER;
            if (car_ew == 1) next_state = S_NS_PF_LOAD;
            else next_state = S_NS_G_EN;
            end
            
            S_NS_G_EN:begin
            timer_en = 1;
            timer_load = 0;
            light_ns = `LIGHT_GREEN;
            light_ew = `LIGHT_RED;
            ped_sigs = `PED_NS_WHITE_EW_AMBER;
            if (timer_out == 1 || car_ew == 1) next_state = S_NS_PF_LOAD;
            end
            
            S_NS_PF_LOAD:begin
            timer_en = 0;
            timer_load = 1;
            timer_init = 4'd6;
            light_ns = `LIGHT_GREEN;
            light_ew = `LIGHT_RED;
            ped_sigs = `PED_NS_ORANGE_EW_AMBER;
            next_state = S_NS_PF_EN;
            end
            
            S_NS_PF_EN:begin
            timer_en = 1;
            timer_load = 0;
            light_ns = `LIGHT_GREEN;
            light_ew = `LIGHT_RED;
            ped_sigs = `PED_NS_ORANGE_EW_AMBER;
            if (timer_out == 1) next_state = S_NS_CY_LOAD;
            end
            
            S_NS_CY_LOAD:begin
            timer_en = 0;
            timer_load = 1;
            timer_init = 4'd4;
            light_ns = `LIGHT_YELLOW;
            light_ew = `LIGHT_RED;
            ped_sigs = `PED_NS_ORANGE_EW_AMBER;
            next_state = S_NS_CY_EN;
            end
            
            S_NS_CY_EN:begin
            timer_en = 1;
            timer_load = 0;
            light_ns = `LIGHT_YELLOW;
            light_ew = `LIGHT_RED;
            ped_sigs = `PED_NS_ORANGE_EW_AMBER;
            if (timer_out == 1) next_state = S_NS_PR_LOAD;
            end
            
            S_NS_PR_LOAD:begin
            timer_en = 0;
            timer_load = 1;
            timer_init = 4'd1;
            light_ns = `LIGHT_YELLOW;
            light_ew = `LIGHT_RED;
            ped_sigs = `PED_NS_AMBER_EW_AMBER;
            next_state = S_NS_PR_EN;
            end
            
            S_NS_PR_EN:begin
            timer_en = 1;
            timer_load = 0;
            light_ns = `LIGHT_YELLOW;
            light_ew = `LIGHT_RED;
            ped_sigs = `PED_NS_AMBER_EW_AMBER;
            if (timer_out == 1) next_state = S_NS_END_LOAD;
            end
            
            S_NS_END_LOAD:begin
            timer_en = 0;
            timer_load = 1;
            timer_init = 4'd2;
            light_ns = `LIGHT_RED;
            light_ew = `LIGHT_RED;
            ped_sigs = `PED_NS_AMBER_EW_AMBER;
            next_state = S_NS_END_EN;
            end
            
            S_NS_END_EN:begin
            timer_en = 1;
            timer_load = 0;
            light_ns = `LIGHT_RED;
            light_ew = `LIGHT_RED;
            ped_sigs = `PED_NS_AMBER_EW_AMBER;
            if (timer_out == 1) next_state = S_EW_G_INT_LOAD;
            end
            
            S_EW_G_INT_LOAD:begin
            timer_en = 0;
            timer_load = 1;
            timer_init = 4'd15;
            light_ns = `LIGHT_RED;
            light_ew = `LIGHT_GREEN;
            ped_sigs = `PED_NS_AMBER_EW_WHITE;
            next_state = S_EW_G_INT_EN;
            end
            
            S_EW_G_INT_EN:begin
            timer_en = 1;
            timer_load = 0;
            light_ns = `LIGHT_RED;
            light_ew = `LIGHT_GREEN;
            ped_sigs = `PED_NS_AMBER_EW_WHITE;
            if (timer_out == 1) next_state = S_EW_G_LOAD;
            if (timer_out == 1 && car_ns == 1) next_state = S_EW_PF_LOAD;
            end

            
            S_EW_G_LOAD:begin
            timer_en = 0;
            timer_load = 1;
            timer_init = 4'd9;
            light_ns = `LIGHT_RED;
            light_ew = `LIGHT_GREEN;
            ped_sigs = `PED_NS_AMBER_EW_WHITE;
            if (car_ns == 1) next_state = S_EW_PF_LOAD;
            else next_state = S_EW_G_EN;
            end
            
            S_EW_G_EN:begin
            timer_en = 1;
            timer_load = 0;
            light_ns = `LIGHT_RED;
            light_ew = `LIGHT_GREEN;
            ped_sigs = `PED_NS_AMBER_EW_WHITE;
            if (timer_out == 1 || car_ns == 1) next_state = S_EW_PF_LOAD;
            end
            
            S_EW_PF_LOAD:begin
            timer_en = 0;
            timer_load = 1;
            timer_init = 4'd6;
            light_ns = `LIGHT_RED;
            light_ew = `LIGHT_GREEN;
            ped_sigs = `PED_NS_AMBER_EW_ORANGE;
            next_state = S_EW_PF_EN;
            end
            
            S_EW_PF_EN:begin
            timer_en = 1;
            timer_load = 0;
            light_ns = `LIGHT_RED;
            light_ew = `LIGHT_GREEN;
            ped_sigs = `PED_NS_AMBER_EW_ORANGE;
            if (timer_out == 1) next_state = S_EW_CY_LOAD;
            end
            
            S_EW_CY_LOAD:begin
            timer_en = 0;
            timer_load = 1;
            timer_init = 4'd4;
            light_ns = `LIGHT_RED;
            light_ew = `LIGHT_YELLOW;
            ped_sigs = `PED_NS_AMBER_EW_ORANGE;
            next_state = S_EW_CY_EN;
            end
            
            S_EW_CY_EN:begin
            timer_en = 1;
            timer_load = 0;
            light_ns = `LIGHT_RED;
            light_ew = `LIGHT_YELLOW;
            ped_sigs = `PED_NS_AMBER_EW_ORANGE;
            if (timer_out == 1) next_state = S_EW_PR_LOAD;
            end
            
            S_EW_PR_LOAD:begin
            timer_en = 0;
            timer_load = 1;
            timer_init = 4'd1;
            light_ns = `LIGHT_RED;
            light_ew = `LIGHT_YELLOW;
            ped_sigs = `PED_NS_AMBER_EW_AMBER;
            next_state = S_EW_PR_EN;
            end
            
            S_EW_PR_EN:begin
            timer_en = 1;
            timer_load = 0;
            light_ns = `LIGHT_RED;
            light_ew = `LIGHT_YELLOW;
            ped_sigs = `PED_NS_AMBER_EW_AMBER;
            if (timer_out == 1) next_state = S_EW_END_LOAD;
            end
            
            S_EW_END_LOAD:begin
            timer_en = 0;
            timer_load = 1;
            timer_init = 4'd2;
            light_ns = `LIGHT_RED;
            light_ew = `LIGHT_RED;
            ped_sigs = `PED_NS_AMBER_EW_AMBER;
            next_state = S_EW_END_EN;
            end
            
            S_EW_END_EN:begin
            timer_en = 1;
            timer_load = 0;
            light_ns = `LIGHT_RED;
            light_ew = `LIGHT_RED;
            ped_sigs = `PED_NS_AMBER_EW_AMBER;
            if (timer_out == 1) next_state = S_NS_G_INT_LOAD;
            end

			default: begin
            // TODO: set some default state!
	        next_state = S_START_LOAD; 
			end
		endcase
	end
		
endmodule
