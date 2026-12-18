module usb_68013_ctrl (
    input                   clk,
    input                   rst_n,

    output			        USB_IFCLK,
    output reg              SLV_WR,
    output reg              SLV_RD,
    output reg              SLV_OE,
    output                  SLV_CS,
    output reg              SLV_ADD0,
    output reg              SLV_ADD1,
    input                   SLV_FLAGA,
    input                   SLV_FLAGB,
    output reg              SLV_RST,

    output reg [15:0]       USB_DATA_OUT,
    input [15:0]            USB_DATA_IN,

    output reg [15:0]       adc_sample_period,
    output reg [ 2:0]       adc_trigger_mode,
    output reg [ 2:0]       adc_trigger_source,
    output reg [31:0]       adc_trigger_delay,
    output reg [31:0]       adc_trigger_length,
    output reg [11:0]       adc_trigger_level,
    output reg              adc_sample_en_usb,

    input                   adc_initiate_complete,
    input [ 7:0]            adc_switch_dl_rsp_num,
    input                   impedance_trigger_switch,
    input                   i2c_byte_out_en,
    input [ 7:0]            i2c_byte_out,
    input [31:0]            batarry_protocol,
    output reg              usb_repeater_supply,
    input [31:0]            USB_WR_DATA_ADC,
    input                   fifo_2_usb_empty,
    input [15:0]            fifo_2_usb_usedw,
    output reg              fifo_2_usb_rdreq_usb,

    output reg              usb_trigger_value_valid,
    output reg [127:0]      usb_cfg_bus,
    output reg              usb_impedance_valid,
    
    output reg              adc_switch_dl_req_en,
    output reg [ 7:0]       adc_switch_dl_req_num,

    input [31:0]            real_max_value_1,
    input [31:0]            real_max_value_2,
    input [31:0]            real_max_value_3,
    input [31:0]            real_max_value_4,
    input [31:0]            real_max_value_5,
    input [31:0]            real_max_value_6,
    input [31:0]            real_max_value_7,
    input [31:0]            real_max_value_8,
    input [31:0]            real_max_value_9,
    input [31:0]            real_max_value_10,
    input [31:0]            real_max_value_11,
    input [31:0]            real_max_value_12,
    input [31:0]            real_max_value_13,
    input [31:0]            real_max_value_14,
    input [31:0]            real_max_value_15,
    input [31:0]            real_max_value_16,
    input [31:0]            real_max_value_17,
    input [31:0]            real_max_value_18,
    input [31:0]            real_max_value_19,
    input [31:0]            real_max_value_20,
    input [31:0]            real_max_value_21,
    input [31:0]            real_max_value_22,
    input [31:0]            real_max_value_23,
    input [31:0]            real_max_value_24,
    input [31:0]            real_max_value_25,
    input [31:0]            real_max_value_26,
    input [31:0]            real_max_value_27,
    input [31:0]            real_max_value_28,
    input [31:0]            real_max_value_29,
    input [31:0]            real_max_value_30,
    input [31:0]            real_max_value_31,
    input [31:0]            real_max_value_32,
    input [31:0]            real_max_value_33,
    input [31:0]            real_max_value_34,
    input [31:0]            real_max_value_35,
    input [31:0]            real_max_value_36
);

parameter           MAIN_CLK_FREQ = 48000000;

reg   [15:0]        pc_cmd_data;
reg   [ 7:0]        pc_cmd_word_cnt;
wire                usb_read_sample_point;
reg                 usb_read_sample_point_d;
wire                pc_cmd_start = usb_read_sample_point_d & (pc_cmd_data[7:0] == "@");
wire                pc_cmd_stop  = usb_read_sample_point_d & ((pc_cmd_data[15:8] == "#")|(pc_cmd_data[7:0] == "#"));
reg   [ 7:0]        pc_cur_cmd;
reg                 bulk_out_trigger_pre;
reg                 bulk_out_trigger_pre_1;
reg                 bulk_out_trigger_pre_2;
reg                 bulk_out_trigger;
reg                 bulk_out_state;
reg   [ 8:0]        bulk_out_state_cnt;
reg                 bulk_out_state_d;
reg                 adc_start_point_org;
reg   [15:0]        USB_DATA_OUT_CMD;

reg   [15:0]        shift_adc_sample_period;
reg   [ 2:0]        shift_adc_trigger_mode;
reg   [ 2:0]        shift_adc_trigger_source;
reg   [23:0]        shift_adc_trigger_delay;
reg   [31:0]        shift_adc_trigger_length;
reg   [11:0]        shift_adc_trigger_level;
wire  [ 3:0]        pc_cmd_data_hex_l;
wire  [ 3:0]        pc_cmd_data_hex_h;
reg                 cmd_data_capture_point;

reg   [23:0]        delay_cnt_100ms;
wire  [23:0]        delay_cnt_100ms_val = MAIN_CLK_FREQ/10 - 1;

reg   [ 7:0]        usb_state;
reg   [ 7:0]        usb_state_next;
reg   [ 3:0]        usb_read_state_cnt;
reg   [ 9:0]        usb_ack_state_cnt;
reg   [ 9:0]        usb_adc_wr_state_cnt;
reg                 fifo_2_usb_rdreq_period;

reg   [15:0]        usb_wr_address;
reg   [31:0]        usb_wr_data;
reg                 usb_wren;

parameter           USB_IDLE           = 8'd0;
parameter           USB_READ_BEGIN     = 8'd1;
parameter           USB_READ_STATE     = 8'd2;
parameter           USB_ACK_BEGIN      = 8'd3;
parameter           USB_ACK_STATE      = 8'd4;
parameter           USB_ADC_WR_BEGIN   = 8'd5;
parameter           USB_ADC_WR_STATE   = 8'd6;

wire  [31:0]        adc_sample_period_32 = usb_cfg_bus[127:96];

always@(posedge clk)  
if (~rst_n)
    adc_sample_en_usb <= 1'b0;
else if (delay_cnt_100ms == 24'd1)
    adc_sample_en_usb <= 1'b1;
else if (bulk_out_trigger & (pc_cur_cmd == "M"))
    adc_sample_en_usb <= 1'b0;

always@(posedge clk)  
if (~rst_n)
    delay_cnt_100ms <= 24'd0;
else if (adc_start_point_org)
    delay_cnt_100ms <= delay_cnt_100ms_val;
else if (delay_cnt_100ms != 24'd0)
    delay_cnt_100ms <= delay_cnt_100ms - 24'd1;

always@(posedge clk)  
    adc_start_point_org <= (bulk_out_trigger & (pc_cur_cmd == "K"));

always@(posedge clk)  
if (~rst_n)
begin
    adc_sample_period  <= 'd9500;
    adc_trigger_mode   <= 'd0;
    adc_trigger_source <= 'd0;
    adc_trigger_delay  <= 'd0;
    adc_trigger_length <= 'd0;
    adc_trigger_level  <= 'd0;
end
else if (bulk_out_trigger & (pc_cur_cmd == "K"))
begin
    adc_sample_period  <= (shift_adc_sample_period >= 'd9500) ? 'd9500: shift_adc_sample_period;
    adc_trigger_mode   <= shift_adc_trigger_mode;  
    adc_trigger_source <= shift_adc_trigger_source;
    adc_trigger_delay  <= shift_adc_trigger_delay; 
    adc_trigger_length <= shift_adc_trigger_length;
    adc_trigger_level  <= shift_adc_trigger_level; 
end

always@(posedge clk)  
if (~rst_n)
    shift_adc_trigger_level <= 12'd0;
else if ((pc_cur_cmd == "K") & cmd_data_capture_point)
    case (pc_cmd_word_cnt)
    8'd11: shift_adc_trigger_level[11: 4] <= {pc_cmd_data_hex_l, pc_cmd_data_hex_h};
    8'd12: shift_adc_trigger_level[ 3: 0] <= pc_cmd_data_hex_l;
    default: ;
    endcase

always@(posedge clk)  
if (~rst_n)
    shift_adc_trigger_length <= 32'd0;
else if ((pc_cur_cmd == "K") & cmd_data_capture_point)
    case (pc_cmd_word_cnt)
    8'd7 : shift_adc_trigger_length[31:24] <= {pc_cmd_data_hex_l, pc_cmd_data_hex_h};
    8'd8 : shift_adc_trigger_length[23:16] <= {pc_cmd_data_hex_l, pc_cmd_data_hex_h};
    8'd9 : shift_adc_trigger_length[15: 8] <= {pc_cmd_data_hex_l, pc_cmd_data_hex_h};
    8'd10: shift_adc_trigger_length[ 7: 0] <= {pc_cmd_data_hex_l, pc_cmd_data_hex_h};
    default: ;
    endcase

always@(posedge clk)  
if (~rst_n)
    shift_adc_trigger_delay <= 32'd0;
else if ((pc_cur_cmd == "K") & cmd_data_capture_point)
    case (pc_cmd_word_cnt)
    8'd4: shift_adc_trigger_delay[23:16] <= {pc_cmd_data_hex_l, pc_cmd_data_hex_h};
    8'd5: shift_adc_trigger_delay[15: 8] <= {pc_cmd_data_hex_l, pc_cmd_data_hex_h};
    8'd6: shift_adc_trigger_delay[ 7: 0] <= {pc_cmd_data_hex_l, pc_cmd_data_hex_h};
    default: ;
    endcase

always @(posedge clk)
if (~rst_n)
begin
    adc_switch_dl_req_en  <= 1'b0;
    adc_switch_dl_req_num <= 8'd36;
end
else if ((pc_cur_cmd == "S") & cmd_data_capture_point)
    case (pc_cmd_word_cnt)
    8'd1: 
    begin
        adc_switch_dl_req_en        <= 1'b1;
        adc_switch_dl_req_num[ 7:0] <= {pc_cmd_data_hex_l, pc_cmd_data_hex_h};
    end
    default: 
    begin
        adc_switch_dl_req_en        <= 1'b0;
        adc_switch_dl_req_num[ 7:0] <= adc_switch_dl_req_num[ 7:0];
    end
    endcase

always@(posedge clk)
begin  
    cmd_data_capture_point  <= usb_read_sample_point_d;
    usb_read_sample_point_d <= usb_read_sample_point;
end

always@(posedge clk)  
if (~rst_n)
begin
    shift_adc_trigger_source <= 8'd0;
    shift_adc_trigger_mode   <= 8'd0;
end
else if ((pc_cur_cmd == "K") & cmd_data_capture_point & (pc_cmd_word_cnt == 3))
begin
    shift_adc_trigger_source <= pc_cmd_data_hex_h;
    shift_adc_trigger_mode   <= pc_cmd_data_hex_l;
end

always@(posedge clk)  
if (~rst_n)
    shift_adc_sample_period <= 16'd0;
else if ((pc_cur_cmd == "K") & cmd_data_capture_point & (pc_cmd_word_cnt == 1))
    shift_adc_sample_period[7:0] <= {pc_cmd_data_hex_l, pc_cmd_data_hex_h};
else if ((pc_cur_cmd == "K") & cmd_data_capture_point & (pc_cmd_word_cnt == 2))
    shift_adc_sample_period[15:8] <= {pc_cmd_data_hex_l, pc_cmd_data_hex_h};

ascii_2_hex ascii_2_hex_low (.clk(clk), .hex_out(pc_cmd_data_hex_l), .asiic_in(pc_cmd_data[7:0] ));
ascii_2_hex ascii_2_hex_high(.clk(clk), .hex_out(pc_cmd_data_hex_h), .asiic_in(pc_cmd_data[15:8]));

always@(posedge clk)  
if(~rst_n)  
    bulk_out_state_cnt <= 'd0;
else if (bulk_out_trigger)
    bulk_out_state_cnt <= 9'd256;
else if (bulk_out_state_cnt != 9'd0)
    bulk_out_state_cnt <= bulk_out_state_cnt - 9'd1;

always@(posedge clk)  
if(~rst_n)  
    bulk_out_state <= 1'b0;
else 
    bulk_out_state <= (bulk_out_state_cnt != 9'd0);

always@(posedge clk)  
begin
    bulk_out_trigger <= bulk_out_trigger_pre_2;
    bulk_out_trigger_pre_2 <= bulk_out_trigger_pre_1;
    bulk_out_trigger_pre_1 <= bulk_out_trigger_pre;
end

always@(posedge clk)  
if(~rst_n)  
    bulk_out_trigger_pre <= 1'b0;
else 
    bulk_out_trigger_pre <= pc_cmd_stop;

always@(posedge clk)  
if(~rst_n)  
    pc_cmd_word_cnt <= 'd0;
else if(pc_cmd_start)
    pc_cmd_word_cnt <= 'd0;
else if (usb_read_sample_point_d)
    pc_cmd_word_cnt <= pc_cmd_word_cnt + 8'd1;

always@(posedge clk)  
  bulk_out_state_d <= bulk_out_state;

always@(posedge clk)  
if(~rst_n)  
    pc_cur_cmd <= "0";
else if (pc_cmd_start)
    pc_cur_cmd <= pc_cmd_data[15:8];
else if (bulk_out_state_d & (~bulk_out_state))
    pc_cur_cmd <= "0";

always@(posedge clk)  
if(~rst_n)  
    pc_cmd_data <= 16'd0;
else if (usb_read_sample_point & adc_initiate_complete)
    pc_cmd_data <= USB_DATA_IN;
else
    pc_cmd_data <= pc_cmd_data;

// read eeprom once after rst_ctrl.rst_n and return it from
// m_strEndPointEnumerate0x88
reg   [ 3:0]        i2c_byte_out_counter;
parameter [ 7:0]    SEQUENTIAL_WRITE = 8'd12;
reg   [ 7:0]        i2c_byte_out_array[SEQUENTIAL_WRITE - 1 : 0];
wire  [ 3:0]        i2c_byte_out_ascii[SEQUENTIAL_WRITE - 1 : 0];

ascii_2_hex ascii_2_hex_0 (.clk(clk), .hex_out(i2c_byte_out_ascii[0]),  .asiic_in(i2c_byte_out_array[0]));
ascii_2_hex ascii_2_hex_1 (.clk(clk), .hex_out(i2c_byte_out_ascii[1]),  .asiic_in(i2c_byte_out_array[1]));
ascii_2_hex ascii_2_hex_2 (.clk(clk), .hex_out(i2c_byte_out_ascii[2]),  .asiic_in(i2c_byte_out_array[2]));
ascii_2_hex ascii_2_hex_3 (.clk(clk), .hex_out(i2c_byte_out_ascii[3]),  .asiic_in(i2c_byte_out_array[3]));
ascii_2_hex ascii_2_hex_4 (.clk(clk), .hex_out(i2c_byte_out_ascii[4]),  .asiic_in(i2c_byte_out_array[4]));
ascii_2_hex ascii_2_hex_5 (.clk(clk), .hex_out(i2c_byte_out_ascii[5]),  .asiic_in(i2c_byte_out_array[5]));
ascii_2_hex ascii_2_hex_6 (.clk(clk), .hex_out(i2c_byte_out_ascii[6]),  .asiic_in(i2c_byte_out_array[6]));
ascii_2_hex ascii_2_hex_7 (.clk(clk), .hex_out(i2c_byte_out_ascii[7]),  .asiic_in(i2c_byte_out_array[7]));
ascii_2_hex ascii_2_hex_8 (.clk(clk), .hex_out(i2c_byte_out_ascii[8]),  .asiic_in(i2c_byte_out_array[8]));
ascii_2_hex ascii_2_hex_9 (.clk(clk), .hex_out(i2c_byte_out_ascii[9]),  .asiic_in(i2c_byte_out_array[9]));
ascii_2_hex ascii_2_hex_10(.clk(clk), .hex_out(i2c_byte_out_ascii[10]), .asiic_in(i2c_byte_out_array[10]));
ascii_2_hex ascii_2_hex_11(.clk(clk), .hex_out(i2c_byte_out_ascii[11]), .asiic_in(i2c_byte_out_array[11]));

always @(posedge clk)
begin
    if (~rst_n)
        i2c_byte_out_counter <= 4'd0;
    else if (i2c_byte_out_en)
    begin
        i2c_byte_out_array[i2c_byte_out_counter] <= i2c_byte_out;
        i2c_byte_out_counter <= (i2c_byte_out_counter == SEQUENTIAL_WRITE - 1) ? 4'd0 : (i2c_byte_out_counter + 4'd1);
    end
    else
        i2c_byte_out_counter <= i2c_byte_out_counter;
end

assign USB_IFCLK = ~clk ;
assign SLV_CS = 1'b0;

always@(posedge clk)
begin
    case (usb_state)
    USB_IDLE: {SLV_ADD1, SLV_ADD0} <= 2'b10;
    USB_ADC_WR_BEGIN: {SLV_ADD1, SLV_ADD0} <= 2'b10;
    USB_ADC_WR_STATE: {SLV_ADD1, SLV_ADD0} <= 2'b10;
    USB_ACK_STATE: {SLV_ADD1, SLV_ADD0} <= 2'b11;
    default: {SLV_ADD1, SLV_ADD0} <= 2'b00;
    endcase
end

wire [15:0] usb_wr_data_adc_short = usb_adc_wr_state_cnt[0] ? USB_WR_DATA_ADC[15:0] : USB_WR_DATA_ADC[31:16];
wire [31:0] len_in_beat = {adc_trigger_length,2'b00} + {adc_trigger_length,1'b0};

always@(posedge clk)
    USB_DATA_OUT <= (usb_state == USB_ACK_STATE) ? USB_DATA_OUT_CMD: usb_wr_data_adc_short;

always@(*)
begin
    case (usb_ack_state_cnt)
    10'd514: USB_DATA_OUT_CMD <= {pc_cur_cmd, "@"};
    10'd513: USB_DATA_OUT_CMD <= {pc_cur_cmd, "@"};
    10'd512: USB_DATA_OUT_CMD <= {16'h0000};
    10'd511: USB_DATA_OUT_CMD <= {7'h0, adc_initiate_complete, 8'h0};
    10'd510: USB_DATA_OUT_CMD <= {i2c_byte_out_ascii[2], i2c_byte_out_ascii[3], i2c_byte_out_ascii[0], i2c_byte_out_ascii[1]}; // Product Date
    10'd509: USB_DATA_OUT_CMD <= {i2c_byte_out_ascii[7], i2c_byte_out_ascii[7], i2c_byte_out_ascii[4], i2c_byte_out_ascii[5]};
    10'd508: USB_DATA_OUT_CMD <= {16'h0000}; // Serial Number
    10'd507: USB_DATA_OUT_CMD <= {i2c_byte_out_ascii[10], i2c_byte_out_ascii[11], i2c_byte_out_ascii[8], i2c_byte_out_ascii[9]};
    10'd506: USB_DATA_OUT_CMD <= {16'h2620}; // Version
    10'd505: USB_DATA_OUT_CMD <= {16'h1812};
    10'd504: USB_DATA_OUT_CMD <= {16'h0000}; // Channel
    10'd503: USB_DATA_OUT_CMD <= {adc_switch_dl_rsp_num, 8'h00};
    10'd502: USB_DATA_OUT_CMD <= {adc_sample_period_32[23:16], adc_sample_period_32[31:24]}; // lADFreq
    10'd501: USB_DATA_OUT_CMD <= {adc_sample_period_32[7:0], adc_sample_period_32[15:8]};
    10'd500: USB_DATA_OUT_CMD <= {16'h0000};
    10'd499: USB_DATA_OUT_CMD <= {adc_sample_period[7:0], adc_sample_period[15:8]}; // 48M/lADFreq
    10'd498: USB_DATA_OUT_CMD <= {adc_trigger_length[23:16], adc_trigger_length[31:24]}; // TriggerLength
    10'd497: USB_DATA_OUT_CMD <= {adc_trigger_length[7:0], adc_trigger_length[15:8]};
    10'd496: USB_DATA_OUT_CMD <= {batarry_protocol[23:16], batarry_protocol[31:24]}; // batarry_cells & batarry_state
    10'd495: USB_DATA_OUT_CMD <= {batarry_protocol[7:0], batarry_protocol[15:8]}; // batarry_protocol_volt
    10'd494: USB_DATA_OUT_CMD <= {16'h0000};
    10'd493: USB_DATA_OUT_CMD <= {7'h0, adc_sample_en_usb, 8'h0};
    10'd492: USB_DATA_OUT_CMD <= {16'h0000};
    10'd491: USB_DATA_OUT_CMD <= {7'h0, impedance_trigger_switch, 8'h0};
    10'd490: USB_DATA_OUT_CMD <= {real_max_value_1[23:16],  real_max_value_1[31:24] };
    10'd489: USB_DATA_OUT_CMD <= {real_max_value_1[ 7: 0],  real_max_value_1[15: 8] };
    10'd488: USB_DATA_OUT_CMD <= {real_max_value_2[23:16],  real_max_value_2[31:24] };
    10'd487: USB_DATA_OUT_CMD <= {real_max_value_2[ 7: 0],  real_max_value_2[15: 8] };
    10'd486: USB_DATA_OUT_CMD <= {real_max_value_3[23:16],  real_max_value_3[31:24] };
    10'd485: USB_DATA_OUT_CMD <= {real_max_value_3[ 7: 0],  real_max_value_3[15: 8] };
    10'd484: USB_DATA_OUT_CMD <= {real_max_value_4[23:16],  real_max_value_4[31:24] };
    10'd483: USB_DATA_OUT_CMD <= {real_max_value_4[ 7: 0],  real_max_value_4[15: 8] };
    10'd482: USB_DATA_OUT_CMD <= {real_max_value_5[23:16],  real_max_value_5[31:24] };
    10'd481: USB_DATA_OUT_CMD <= {real_max_value_5[ 7: 0],  real_max_value_5[15: 8] };
    10'd480: USB_DATA_OUT_CMD <= {real_max_value_6[23:16],  real_max_value_6[31:24] };
    10'd479: USB_DATA_OUT_CMD <= {real_max_value_6[ 7: 0],  real_max_value_6[15: 8] };
    10'd478: USB_DATA_OUT_CMD <= {real_max_value_7[23:16],  real_max_value_7[31:24] };
    10'd477: USB_DATA_OUT_CMD <= {real_max_value_7[ 7: 0],  real_max_value_7[15: 8] };
    10'd476: USB_DATA_OUT_CMD <= {real_max_value_8[23:16],  real_max_value_8[31:24] };
    10'd475: USB_DATA_OUT_CMD <= {real_max_value_8[ 7: 0],  real_max_value_8[15: 8] };
    10'd474: USB_DATA_OUT_CMD <= {real_max_value_9[23:16],  real_max_value_9[31:24] };
    10'd473: USB_DATA_OUT_CMD <= {real_max_value_9[ 7: 0],  real_max_value_9[15: 8] };
    10'd472: USB_DATA_OUT_CMD <= {real_max_value_10[23:16], real_max_value_10[31:24]};
    10'd471: USB_DATA_OUT_CMD <= {real_max_value_10[ 7: 0], real_max_value_10[15: 8]};
    10'd470: USB_DATA_OUT_CMD <= {real_max_value_11[23:16], real_max_value_11[31:24]};
    10'd469: USB_DATA_OUT_CMD <= {real_max_value_11[ 7: 0], real_max_value_11[15: 8]};
    10'd468: USB_DATA_OUT_CMD <= {real_max_value_12[23:16], real_max_value_12[31:24]};
    10'd467: USB_DATA_OUT_CMD <= {real_max_value_12[ 7: 0], real_max_value_12[15: 8]};
    10'd466: USB_DATA_OUT_CMD <= {real_max_value_13[23:16], real_max_value_13[31:24]};
    10'd465: USB_DATA_OUT_CMD <= {real_max_value_13[ 7: 0], real_max_value_13[15: 8]};
    10'd464: USB_DATA_OUT_CMD <= {real_max_value_14[23:16], real_max_value_14[31:24]};
    10'd463: USB_DATA_OUT_CMD <= {real_max_value_14[ 7: 0], real_max_value_14[15: 8]};
    10'd462: USB_DATA_OUT_CMD <= {real_max_value_15[23:16], real_max_value_15[31:24]};
    10'd461: USB_DATA_OUT_CMD <= {real_max_value_15[ 7: 0], real_max_value_15[15: 8]};
    10'd460: USB_DATA_OUT_CMD <= {real_max_value_16[23:16], real_max_value_16[31:24]};
    10'd459: USB_DATA_OUT_CMD <= {real_max_value_16[ 7: 0], real_max_value_16[15: 8]};
    10'd458: USB_DATA_OUT_CMD <= {real_max_value_17[23:16], real_max_value_17[31:24]};
    10'd457: USB_DATA_OUT_CMD <= {real_max_value_17[ 7: 0], real_max_value_17[15: 8]};
    10'd456: USB_DATA_OUT_CMD <= {real_max_value_18[23:16], real_max_value_18[31:24]};
    10'd455: USB_DATA_OUT_CMD <= {real_max_value_18[ 7: 0], real_max_value_18[15: 8]};
    10'd454: USB_DATA_OUT_CMD <= {real_max_value_19[23:16], real_max_value_19[31:24]};
    10'd453: USB_DATA_OUT_CMD <= {real_max_value_19[ 7: 0], real_max_value_19[15: 8]};
    10'd452: USB_DATA_OUT_CMD <= {real_max_value_20[23:16], real_max_value_20[31:24]};
    10'd451: USB_DATA_OUT_CMD <= {real_max_value_20[ 7: 0], real_max_value_20[15: 8]};
    10'd450: USB_DATA_OUT_CMD <= {real_max_value_21[23:16], real_max_value_21[31:24]};
    10'd449: USB_DATA_OUT_CMD <= {real_max_value_21[ 7: 0], real_max_value_21[15: 8]};
    10'd448: USB_DATA_OUT_CMD <= {real_max_value_22[23:16], real_max_value_22[31:24]};
    10'd447: USB_DATA_OUT_CMD <= {real_max_value_22[ 7: 0], real_max_value_22[15: 8]};
    10'd446: USB_DATA_OUT_CMD <= {real_max_value_23[23:16], real_max_value_23[31:24]};
    10'd445: USB_DATA_OUT_CMD <= {real_max_value_23[ 7: 0], real_max_value_23[15: 8]};
    10'd444: USB_DATA_OUT_CMD <= {real_max_value_24[23:16], real_max_value_24[31:24]};
    10'd443: USB_DATA_OUT_CMD <= {real_max_value_24[ 7: 0], real_max_value_24[15: 8]};
    10'd442: USB_DATA_OUT_CMD <= {real_max_value_25[23:16], real_max_value_25[31:24]};
    10'd441: USB_DATA_OUT_CMD <= {real_max_value_25[ 7: 0], real_max_value_25[15: 8]};
    10'd440: USB_DATA_OUT_CMD <= {real_max_value_26[23:16], real_max_value_26[31:24]};
    10'd439: USB_DATA_OUT_CMD <= {real_max_value_26[ 7: 0], real_max_value_26[15: 8]};
    10'd438: USB_DATA_OUT_CMD <= {real_max_value_27[23:16], real_max_value_27[31:24]};
    10'd437: USB_DATA_OUT_CMD <= {real_max_value_27[ 7: 0], real_max_value_27[15: 8]};
    10'd436: USB_DATA_OUT_CMD <= {real_max_value_28[23:16], real_max_value_28[31:24]};
    10'd435: USB_DATA_OUT_CMD <= {real_max_value_28[ 7: 0], real_max_value_28[15: 8]};
    10'd434: USB_DATA_OUT_CMD <= {real_max_value_29[23:16], real_max_value_29[31:24]};
    10'd433: USB_DATA_OUT_CMD <= {real_max_value_29[ 7: 0], real_max_value_29[15: 8]};
    10'd432: USB_DATA_OUT_CMD <= {real_max_value_30[23:16], real_max_value_30[31:24]};
    10'd431: USB_DATA_OUT_CMD <= {real_max_value_30[ 7: 0], real_max_value_30[15: 8]};
    10'd430: USB_DATA_OUT_CMD <= {real_max_value_31[23:16], real_max_value_31[31:24]};
    10'd429: USB_DATA_OUT_CMD <= {real_max_value_31[ 7: 0], real_max_value_31[15: 8]};
    10'd428: USB_DATA_OUT_CMD <= {real_max_value_32[23:16], real_max_value_32[31:24]};
    10'd427: USB_DATA_OUT_CMD <= {real_max_value_32[ 7: 0], real_max_value_32[15: 8]};
    10'd426: USB_DATA_OUT_CMD <= {real_max_value_33[23:16], real_max_value_33[31:24]};
    10'd425: USB_DATA_OUT_CMD <= {real_max_value_33[ 7: 0], real_max_value_33[15: 8]};
    10'd424: USB_DATA_OUT_CMD <= {real_max_value_34[23:16], real_max_value_34[31:24]};
    10'd423: USB_DATA_OUT_CMD <= {real_max_value_34[ 7: 0], real_max_value_34[15: 8]};
    10'd422: USB_DATA_OUT_CMD <= {real_max_value_35[23:16], real_max_value_35[31:24]};
    10'd421: USB_DATA_OUT_CMD <= {real_max_value_35[ 7: 0], real_max_value_35[15: 8]};
    10'd420: USB_DATA_OUT_CMD <= {real_max_value_36[23:16], real_max_value_36[31:24]};
    10'd419: USB_DATA_OUT_CMD <= {real_max_value_36[ 7: 0], real_max_value_36[15: 8]};
    10'd202: USB_DATA_OUT_CMD <= {16'hAAAA};
    10'd201: USB_DATA_OUT_CMD <= {16'h3333};
    10'd200: USB_DATA_OUT_CMD <= {16'hCCCC};
    10'd196: USB_DATA_OUT_CMD <= {16'hCCCC};
    
    default: USB_DATA_OUT_CMD <= {16'h0000};
    endcase
end

assign usb_read_sample_point = (usb_read_state_cnt == 'd5); 

always @(posedge clk)
    fifo_2_usb_rdreq_usb <= (usb_state == USB_ADC_WR_STATE) & fifo_2_usb_rdreq_period & usb_adc_wr_state_cnt[0];

always @(posedge clk)
if(~rst_n)  
    fifo_2_usb_rdreq_period <= 1'b0;
else if (usb_state == USB_ADC_WR_STATE)
begin
    if (usb_adc_wr_state_cnt == 'd260)
        fifo_2_usb_rdreq_period <= 1'b1;
    else if (usb_adc_wr_state_cnt == 'd4)
        fifo_2_usb_rdreq_period <= 1'b0;
end

always @(posedge clk)
if(~rst_n)  
    SLV_WR <= 1'b1;
else if (usb_state == USB_ACK_STATE)
begin
    if (usb_ack_state_cnt == 'd514)
        SLV_WR <= 1'b0;
    else if (usb_ack_state_cnt == 'd2)
        SLV_WR <= 1'b1;
end
else if (usb_state == USB_ADC_WR_STATE)
begin
    if (usb_adc_wr_state_cnt == 'd257)
        SLV_WR <= 1'b0;
    else if (usb_adc_wr_state_cnt == 'd1)
        SLV_WR <= 1'b1;
end

always @(posedge clk)
if(~rst_n)  
    SLV_OE <= 1'b1;
else  
    SLV_OE <= ~((usb_state == USB_READ_STATE) & ((usb_read_state_cnt == 'd7)|(usb_read_state_cnt == 'd6)|(usb_read_state_cnt == 'd5)|(usb_read_state_cnt == 'd4)|(usb_read_state_cnt == 'd3)|(usb_read_state_cnt == 'd2)|(usb_read_state_cnt == 'd1)));   

always @(posedge clk)
if(~rst_n)  
    SLV_RD <= 1'b1;
else 
    SLV_RD <= ~((usb_state == USB_READ_STATE) & (usb_read_state_cnt == 'd4));

always @(posedge clk)
if(~rst_n)  
    usb_adc_wr_state_cnt <= 'd0;
else 
begin
    if (usb_state == USB_ADC_WR_BEGIN)
        usb_adc_wr_state_cnt <= 'd264;
    else if (usb_adc_wr_state_cnt != 'd0)
        usb_adc_wr_state_cnt <= usb_adc_wr_state_cnt - 'd1;
end

always @(posedge clk)
if(~rst_n)  
    usb_ack_state_cnt <= 'd0;
else  
begin
    if (usb_state == USB_ACK_BEGIN)
        usb_ack_state_cnt <= 'd516;
    else if (usb_ack_state_cnt != 'd0)
        usb_ack_state_cnt <= usb_ack_state_cnt - 'd1;
end

always @(posedge clk)
if(~rst_n)  
    usb_read_state_cnt <= 'd0;
else  
begin
    if (usb_state == USB_READ_BEGIN)
        usb_read_state_cnt <= 'd7;
    else if (usb_read_state_cnt != 'd0)
        usb_read_state_cnt <= usb_read_state_cnt - 'd1;
end

always @(posedge clk)
if(~rst_n)  
    usb_state <= USB_IDLE;
else 
    usb_state <= usb_state_next;   

always @(*)
begin
    case(usb_state)
    USB_IDLE: 
    begin
        if (SLV_FLAGA)
            usb_state_next <= USB_READ_BEGIN;
        else if (adc_sample_en_usb & SLV_FLAGB & ((fifo_2_usb_usedw > 16'd130) | ((fifo_2_usb_usedw == 0) & (~fifo_2_usb_empty))))
            usb_state_next <= USB_ADC_WR_BEGIN;
        else
            usb_state_next <= USB_IDLE;
    end
    USB_ADC_WR_BEGIN: 
    begin
        usb_state_next <= USB_ADC_WR_STATE;
    end
    USB_ADC_WR_STATE: 
    begin
        if (usb_adc_wr_state_cnt == 'd0)
            usb_state_next <= USB_IDLE;
        else
            usb_state_next <= USB_ADC_WR_STATE;
    end
    USB_READ_BEGIN: 
    begin
        usb_state_next <= USB_READ_STATE;
    end
    USB_READ_STATE: 
    begin
        if (usb_read_state_cnt == 'd0)
        begin
            if (SLV_FLAGA)
                usb_state_next <= USB_READ_BEGIN;
            else
            begin
                if (pc_cur_cmd == "R")
                    usb_state_next <= USB_ACK_BEGIN;
                else
                    usb_state_next <= USB_IDLE;
            end
        end
        else
            usb_state_next <= USB_READ_STATE;
    end
    USB_ACK_BEGIN: 
    begin
        usb_state_next <= USB_ACK_STATE;
    end
    USB_ACK_STATE: 
    begin
        if (usb_ack_state_cnt == 'd0)
            usb_state_next <= USB_IDLE;
        else
            usb_state_next <= USB_ACK_STATE;
    end
    default: usb_state_next <= USB_IDLE;
    endcase
end

reg [7:0] usb_rst_cnt;	

always @(posedge clk)
    SLV_RST <= (usb_rst_cnt == 8'hff);

always @(posedge clk)
if(~rst_n)  
    usb_rst_cnt <= 'd0;
else if (usb_rst_cnt != 8'hff)
    usb_rst_cnt <= usb_rst_cnt + 'd1;

always@(posedge clk)  
if (~rst_n)
begin
    usb_wr_address <= 16'd0;
    usb_wr_data    <= 32'd0;
end
else if ((pc_cur_cmd == "Z") & cmd_data_capture_point )
    case (pc_cmd_word_cnt)
    'd1:  usb_wr_address[15: 8]  <= {pc_cmd_data_hex_l, pc_cmd_data_hex_h};
    'd2:  usb_wr_address[ 7: 0]  <= {pc_cmd_data_hex_l, pc_cmd_data_hex_h};
    'd3:  usb_wr_data[31:24]     <= {pc_cmd_data_hex_l, pc_cmd_data_hex_h};
    'd4:  usb_wr_data[23:16]     <= {pc_cmd_data_hex_l, pc_cmd_data_hex_h};
    'd5:  usb_wr_data[15: 8]     <= {pc_cmd_data_hex_l, pc_cmd_data_hex_h};
    'd6:  usb_wr_data[ 7: 0]     <= {pc_cmd_data_hex_l, pc_cmd_data_hex_h};
    default:;
    endcase

always@(posedge clk)  
    usb_wren <= ((pc_cur_cmd == "Z") & cmd_data_capture_point & (pc_cmd_word_cnt == 'd6));

always@(posedge clk)  
if (~rst_n)
  usb_cfg_bus <= {32'd40000, 96'd0};
else if (usb_wren)
    case (usb_wr_address)
    'd2: usb_cfg_bus[127:96] <= (usb_wr_data[31:0] >= 6000) ? usb_wr_data[31:0]: 'd6000;
    'd3: usb_cfg_bus[95:64]  <= usb_wr_data[31:0];
    'd4: usb_cfg_bus[63:32]  <= usb_wr_data[31:0];
    'd5: usb_cfg_bus[31:0]   <= usb_wr_data[31:0];
    default:;
    endcase

reg      usb_impedance_valid_pre1;
reg      usb_impedance_valid_pre2;

always@(posedge clk)  
begin
    usb_impedance_valid_pre1 <= usb_wren & (usb_wr_address == 'd5); //& usb_wr_data[12];
    usb_impedance_valid_pre2 <= usb_impedance_valid_pre1;
    usb_impedance_valid      <= usb_impedance_valid_pre2;
end

always@(posedge clk)  
    usb_trigger_value_valid <= usb_wren & (usb_wr_address == 'd3);





reg   [15:0]        URS_clk_counter;
reg   [11:0]        URS_ms_heartbeat_counter;
reg   [ 9:0]        URS_ms_supply_counter;
reg                 usb_repeater_supply_i;

always@(posedge clk)
if (~rst_n)
    URS_clk_counter <= 'd0;
else if (URS_clk_counter == 16'd47999)
    URS_clk_counter <= 'd0;
else
    URS_clk_counter <= URS_clk_counter + 16'd1;

always@(posedge clk)
if (~rst_n)
    URS_ms_heartbeat_counter <= 'd0;
else if (adc_sample_en_usb == 'b1)
    begin
        if (pc_cmd_stop == 'b1)
            URS_ms_heartbeat_counter <= 'd0;
        else if ((URS_clk_counter == 16'd47999) & (URS_ms_heartbeat_counter < 12'd1000))
            URS_ms_heartbeat_counter <= URS_ms_heartbeat_counter + 'd1;
        else
            URS_ms_heartbeat_counter <= URS_ms_heartbeat_counter;
    end
else
    URS_ms_heartbeat_counter <= 'd0;

always@(posedge clk)
if (URS_clk_counter == 16'd47999)
    begin
        if (URS_ms_heartbeat_counter == 12'd1000)
            URS_ms_supply_counter <= URS_ms_supply_counter + 'd1;
        else
            URS_ms_supply_counter <= 10'd1023;
    end

always@(posedge clk)
if (~rst_n)
    usb_repeater_supply_i <= 'b1;
else if (URS_ms_supply_counter < 10'd512)
    usb_repeater_supply_i <= 'b0;
else
    usb_repeater_supply_i <= 'b1;

always@(posedge clk)
    usb_repeater_supply <= usb_repeater_supply_i;




endmodule
