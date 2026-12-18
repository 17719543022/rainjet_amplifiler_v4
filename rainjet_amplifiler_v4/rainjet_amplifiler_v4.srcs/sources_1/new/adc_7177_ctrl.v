`timescale 1ns / 1ps
module adc_7177_ctrl(
    input                   clk,
    input                   rst_n,

    output reg              ad7177_cs,
    output reg              ad7177_sck,
    output reg              ad7177_din,
    output reg              ad7177_sync,

    input                   ad7177_dout_18,
    input                   ad7177_dout_17,
    input                   ad7177_dout_16,
    input                   ad7177_dout_15,
    input                   ad7177_dout_14,
    input                   ad7177_dout_13,
    input                   ad7177_dout_12,
    input                   ad7177_dout_11,
    input                   ad7177_dout_10,
    input                   ad7177_dout_9,
    input                   ad7177_dout_8,
    input                   ad7177_dout_7,
    input                   ad7177_dout_6,
    input                   ad7177_dout_5,
    input                   ad7177_dout_4,
    input                   ad7177_dout_3,
    input                   ad7177_dout_2,
    input                   ad7177_dout_1,
    input                   ad7177_dout_0,

    input                   adc_sample_en_usb,
    input [15:0]            usb_cfg_bus_usb,
    input [31:0]            usb_sample_period,
    input [ 7:0]            uart_trig_data,
    input [ 7:0]            usb_trigger_value,
    input                   usb_trigger_value_valid,
    input                   usb_impedance_valid,
    input                   uart_ri,
    input                   adc_switch_dl_req_en,
    input [ 7:0]            adc_switch_dl_req_num,

    output reg              adc_initiate_complete,
    output reg [ 7:0]       adc_switch_dl_rsp_num,
    output reg              impedance_trigger_switch,
    output                  result_write_trigger,
    output reg              adc_wren,
    output reg [31:0]       adc_data,

    output                  FPGA_DOUT_OE,
    output                  FPGA_DOUT_LCK,
    output                  FPGA_DOUT_RST,
    output                  FPGA_DOUT_SCK,
    output                  FPGA_DOUT_SIN,
    output reg [31:0]       real_max_value_1,
    output reg [31:0]       real_max_value_2,
    output reg [31:0]       real_max_value_3,
    output reg [31:0]       real_max_value_4,
    output reg [31:0]       real_max_value_5,
    output reg [31:0]       real_max_value_6,
    output reg [31:0]       real_max_value_7,
    output reg [31:0]       real_max_value_8,
    output reg [31:0]       real_max_value_9,
    output reg [31:0]       real_max_value_10,
    output reg [31:0]       real_max_value_11,
    output reg [31:0]       real_max_value_12,
    output reg [31:0]       real_max_value_13,
    output reg [31:0]       real_max_value_14,
    output reg [31:0]       real_max_value_15,
    output reg [31:0]       real_max_value_16,
    output reg [31:0]       real_max_value_17,
    output reg [31:0]       real_max_value_18,
    output reg [31:0]       real_max_value_19,
    output reg [31:0]       real_max_value_20,
    output reg [31:0]       real_max_value_21,
    output reg [31:0]       real_max_value_22,
    output reg [31:0]       real_max_value_23,
    output reg [31:0]       real_max_value_24,
    output reg [31:0]       real_max_value_25,
    output reg [31:0]       real_max_value_26,
    output reg [31:0]       real_max_value_27,
    output reg [31:0]       real_max_value_28,
    output reg [31:0]       real_max_value_29,
    output reg [31:0]       real_max_value_30,
    output reg [31:0]       real_max_value_31,
    output reg [31:0]       real_max_value_32,
    output reg [31:0]       real_max_value_33,
    output reg [31:0]       real_max_value_34,
    output reg [31:0]       real_max_value_35,
    output reg [31:0]       real_max_value_36
);

parameter           ONE_CFG_BIT = 14;
parameter           ONE_CFG_TIME = 32768;
parameter           CFG_NUMBER = 10;
parameter           INITIAL_WAIT_TIME = 96000000; //100ms
parameter           TOTAL_DL_NUM_18 = 18;
parameter           TOTAL_DL_NUM_36 = 36;

reg                 initial_period;

wire                adc_sample_en;
wire   [15:0]       usb_cfg_bus;
wire   [31:0]       adc_sample_period;

reg                 ad7177_dout_18_d1, ad7177_dout_18_d2;
reg                 ad7177_dout_17_d1, ad7177_dout_17_d2;
reg                 ad7177_dout_16_d1, ad7177_dout_16_d2;
reg                 ad7177_dout_15_d1, ad7177_dout_15_d2;
reg                 ad7177_dout_14_d1, ad7177_dout_14_d2;
reg                 ad7177_dout_13_d1, ad7177_dout_13_d2;
reg                 ad7177_dout_12_d1, ad7177_dout_12_d2;
reg                 ad7177_dout_11_d1, ad7177_dout_11_d2;
reg                 ad7177_dout_10_d1, ad7177_dout_10_d2;
reg                 ad7177_dout_9_d1,  ad7177_dout_9_d2 ;
reg                 ad7177_dout_8_d1,  ad7177_dout_8_d2 ;
reg                 ad7177_dout_7_d1,  ad7177_dout_7_d2 ;
reg                 ad7177_dout_6_d1,  ad7177_dout_6_d2 ;
reg                 ad7177_dout_5_d1,  ad7177_dout_5_d2 ;
reg                 ad7177_dout_4_d1,  ad7177_dout_4_d2 ;
reg                 ad7177_dout_3_d1,  ad7177_dout_3_d2 ;
reg                 ad7177_dout_2_d1,  ad7177_dout_2_d2 ;
reg                 ad7177_dout_1_d1,  ad7177_dout_1_d2 ;
reg                 ad7177_dout_0_d1,  ad7177_dout_0_d2 ;

reg    [14:0]       adc_len_cnt;

reg                 ad7177_cs_initial;
reg                 ad7177_sck_initial; 

reg    [31:0]       initial_wait_cnt;
reg    [31:0]       initial_time_cnt;
wire   [ 4:0]       initial_index = initial_time_cnt[31 : ONE_CFG_BIT+1 ];

wire                initial_spi_trigger = (initial_time_cnt[ONE_CFG_BIT :0] == 'd5);
reg    [15:0]       spi_state_cnt; 

wire   [ 4:0]       spi_bit_cnt = spi_state_cnt[9:5];
reg    [23:0]       initial_cfg_word;
reg    [23:0]       initial_shfit_word;
reg                 ad7177_din_initial;

wire                valid_initial_cycle = (initial_index < 10);
wire                reset_adc_cycle = (initial_index == 'd0) & initial_period;

reg                 initial_period_d;
reg                 adc_result_read_period;
reg                 adc_data_read_trigger;

wire   [27:0]       adc_result_chip_9_ch0, adc_result_chip_9_ch1;
wire   [27:0]       adc_result_chip_8_ch0, adc_result_chip_8_ch1, adc_result_chip_8_ch2, adc_result_chip_8_ch3;
wire   [27:0]       adc_result_chip_7_ch0, adc_result_chip_7_ch1, adc_result_chip_7_ch2, adc_result_chip_7_ch3;
wire   [27:0]       adc_result_chip_6_ch0, adc_result_chip_6_ch1, adc_result_chip_6_ch2, adc_result_chip_6_ch3;
wire   [27:0]       adc_result_chip_5_ch0, adc_result_chip_5_ch1, adc_result_chip_5_ch2, adc_result_chip_5_ch3;
wire   [27:0]       adc_result_chip_4_ch0, adc_result_chip_4_ch1, adc_result_chip_4_ch2, adc_result_chip_4_ch3;
wire   [27:0]       adc_result_chip_3_ch0, adc_result_chip_3_ch1, adc_result_chip_3_ch2, adc_result_chip_3_ch3;
wire   [27:0]       adc_result_chip_2_ch0, adc_result_chip_2_ch1, adc_result_chip_2_ch2, adc_result_chip_2_ch3;
wire   [27:0]       adc_result_chip_1_ch0, adc_result_chip_1_ch1, adc_result_chip_1_ch2, adc_result_chip_1_ch3;
wire   [27:0]       adc_result_chip_0_ch0, adc_result_chip_0_ch1, adc_result_chip_0_ch2, adc_result_chip_0_ch3;

//default: 48,000,000/19,200 = 2500hz;
wire   [31:0]       sample_period_clk_number_muxed = usb_cfg_bus[12] ? 19200 : adc_sample_period[31:1];
wire                result_write_trigger_pre;
reg                 ad7177_switch_dl_hd;
reg                 ad7177_switch_dl_hd_ex;
reg  [ 7:0]         ad7177_switch_dl_total;
reg                 ad7177_switch_dl_level;

assign result_write_trigger = result_write_trigger_pre & (~ad7177_switch_dl_level);

always @(posedge clk)
if(~rst_n)
    ad7177_din_initial <= 1'b0;
else
    ad7177_din_initial <= reset_adc_cycle ? 1'b1 : initial_shfit_word[23];

always @(posedge clk)
if(~rst_n)
    ad7177_cs_initial <= 1'b1;
else if ((initial_time_cnt[ONE_CFG_BIT:0] == 'd1)&valid_initial_cycle)
    ad7177_cs_initial <= 1'b0;
else if ((((initial_time_cnt[ONE_CFG_BIT:0] == 'd780)&(~reset_adc_cycle)&valid_initial_cycle)|((initial_time_cnt[ONE_CFG_BIT:0] == 'd2060)&reset_adc_cycle)) & (initial_cfg_word != 24'h0210c2))
    ad7177_cs_initial <= 1'b1;

always @(posedge clk)
if(~rst_n)
    initial_shfit_word <= 'd0;
else if (initial_spi_trigger & valid_initial_cycle)
    initial_shfit_word <= initial_cfg_word;
else if ((spi_state_cnt[4:0] == 'd31)&(spi_bit_cnt <23)&valid_initial_cycle)
    initial_shfit_word <= {initial_shfit_word[22:0],1'b0};

always @(posedge clk)
begin
    if (adc_switch_dl_req_num == TOTAL_DL_NUM_36)
    begin
        case(initial_index)
        //'d1 : initial_cfg_word <= {8'h10, 16'h8004};
        //'d2 : initial_cfg_word <= {8'h11, 16'h8024};
        //'d3 : initial_cfg_word <= {8'h12, 16'h0044};
        //'d4 : initial_cfg_word <= {8'h13, 16'h0064};

        'd1: initial_cfg_word <= {8'h10, 16'h8001};
        'd2: initial_cfg_word <= {8'h11, 16'h8043};
        'd3: initial_cfg_word <= {8'h12, 16'h0044};
        'd4: initial_cfg_word <= {8'h13, 16'h0064};

        'd5: initial_cfg_word <= {8'h20, 16'h1f00};
        'd6: initial_cfg_word <= {8'h21, 16'h1f00};
        'd7: initial_cfg_word <= {8'h22, 16'h1f00};
        'd8: initial_cfg_word <= {8'h23, 16'h1f00};

        //'d5 : initial_cfg_word <= {8'h20, 16'h1320}; /****************************/
        //'d6 : initial_cfg_word <= {8'h21, 16'h1320}; /*******     config   *******/
        //'d7 : initial_cfg_word <= {8'h22, 16'h1320}; /*******    register  *******/
        //'d8 : initial_cfg_word <= {8'h23, 16'h1320}; /****************************/
        'd9: initial_cfg_word <= {8'h02, 16'h10c2}; /****************************/
        default: initial_cfg_word <= {8'h0, 16'h0};
        endcase
    end
    if (adc_switch_dl_req_num == TOTAL_DL_NUM_18)
    begin
        case(initial_index)
        //'d1 : initial_cfg_word <= {8'h10, 16'h8004};
        //'d2 : initial_cfg_word <= {8'h11, 16'h8024};
        //'d3 : initial_cfg_word <= {8'h12, 16'h0044};
        //'d4 : initial_cfg_word <= {8'h13, 16'h0064};

        'd1: initial_cfg_word <= {8'h10, 16'h8001};
        'd2: initial_cfg_word <= {8'h11, 16'h0043};
        'd3: initial_cfg_word <= {8'h12, 16'h0044};
        'd4: initial_cfg_word <= {8'h13, 16'h0064};

        'd5: initial_cfg_word <= {8'h20, 16'h1f00};
        'd6: initial_cfg_word <= {8'h21, 16'h1f00};
        'd7: initial_cfg_word <= {8'h22, 16'h1f00};
        'd8: initial_cfg_word <= {8'h23, 16'h1f00};

        //'d5 : initial_cfg_word <= {8'h20, 16'h1320}; /****************************/
        //'d6 : initial_cfg_word <= {8'h21, 16'h1320}; /*******     config   *******/
        //'d7 : initial_cfg_word <= {8'h22, 16'h1320}; /*******    register  *******/
        //'d8 : initial_cfg_word <= {8'h23, 16'h1320}; /****************************/
        'd9: initial_cfg_word <= {8'h02, 16'h10c2}; /****************************/
        default: initial_cfg_word <= {8'h0, 16'h0};
        endcase
    end
end

always @(posedge clk)
begin
    if(~rst_n)
        ad7177_sck_initial <= 1'b1;
    else if(valid_initial_cycle)
    begin
        case(spi_state_cnt[4:0])
        'd31: ad7177_sck_initial <= 1'b0;
        'd15: ad7177_sck_initial <= 1'b1;
        default: ;
        endcase
    end
end

always @(posedge clk)
if(~rst_n)
    spi_state_cnt <= 'd0;
else if (initial_spi_trigger)
    spi_state_cnt <= reset_adc_cycle ? 32*64 : 32*24;
else if (adc_data_read_trigger)
    spi_state_cnt <= 32 * 32;
else if (spi_state_cnt != 'd0)
    spi_state_cnt <= spi_state_cnt - 'd1;

always @(posedge clk)
if(~rst_n)
    initial_wait_cnt <= INITIAL_WAIT_TIME;
else if (initial_wait_cnt != 'd0)
    initial_wait_cnt <= initial_wait_cnt - 'd1;

always @(posedge clk)
if(~rst_n)
    initial_time_cnt <= 'd0;
else if (initial_period)
begin
    if (initial_time_cnt == CFG_NUMBER * ONE_CFG_TIME)
        initial_time_cnt <= 'd0;
    else 
        initial_time_cnt <= initial_time_cnt + 'd1;
end

always @(posedge clk)
if (~rst_n)
    initial_period <= 'd0;
else if ((initial_wait_cnt == 'd1) | ad7177_switch_dl_hd_ex)
    initial_period <= 1'b1;
else if(initial_time_cnt == CFG_NUMBER * ONE_CFG_TIME)
    initial_period <= 'd0;

always @(posedge clk)
if (~rst_n)
    ad7177_switch_dl_total <= TOTAL_DL_NUM_36;
else if (initial_period_d & (~initial_period))
    ad7177_switch_dl_total <= adc_switch_dl_req_num;
else
    ad7177_switch_dl_total <= ad7177_switch_dl_total;

always @(posedge clk)
if (~rst_n)
    ad7177_switch_dl_hd <= 1'b0;
else if (initial_period)
    ad7177_switch_dl_hd <= 1'b0;
else
    ad7177_switch_dl_hd <= adc_switch_dl_req_en;

always @(posedge clk)
if (~rst_n)
    ad7177_switch_dl_hd_ex <= 1'b0;
else if (ad7177_switch_dl_level & result_write_trigger_pre)
    ad7177_switch_dl_hd_ex <= 1'b1;
else
    ad7177_switch_dl_hd_ex <= 1'b0;

always @(posedge clk)
if (~rst_n)
    ad7177_switch_dl_level <= 1'b0;
else if (ad7177_switch_dl_hd)
    ad7177_switch_dl_level <= 1'b1;
else if (initial_period_d & (~initial_period))
    ad7177_switch_dl_level <= 1'b0;
else
    ad7177_switch_dl_level <= ad7177_switch_dl_level;

always @(posedge clk)
begin
    ad7177_dout_18_d2 <= ad7177_dout_18_d1; ad7177_dout_18_d1 <= ad7177_dout_18;
    ad7177_dout_17_d2 <= ad7177_dout_17_d1; ad7177_dout_17_d1 <= ad7177_dout_17;
    ad7177_dout_16_d2 <= ad7177_dout_16_d1; ad7177_dout_16_d1 <= ad7177_dout_16;
    ad7177_dout_15_d2 <= ad7177_dout_15_d1; ad7177_dout_15_d1 <= ad7177_dout_15;
    ad7177_dout_14_d2 <= ad7177_dout_14_d1; ad7177_dout_14_d1 <= ad7177_dout_14;
    ad7177_dout_13_d2 <= ad7177_dout_13_d1; ad7177_dout_13_d1 <= ad7177_dout_13;
    ad7177_dout_12_d2 <= ad7177_dout_12_d1; ad7177_dout_12_d1 <= ad7177_dout_12;
    ad7177_dout_11_d2 <= ad7177_dout_11_d1; ad7177_dout_11_d1 <= ad7177_dout_11;
    ad7177_dout_10_d2 <= ad7177_dout_10_d1; ad7177_dout_10_d1 <= ad7177_dout_10;
    ad7177_dout_9_d2  <= ad7177_dout_9_d1;  ad7177_dout_9_d1  <= ad7177_dout_9;
    ad7177_dout_8_d2  <= ad7177_dout_8_d1;  ad7177_dout_8_d1  <= ad7177_dout_8;
    ad7177_dout_7_d2  <= ad7177_dout_7_d1;  ad7177_dout_7_d1  <= ad7177_dout_7;
    ad7177_dout_6_d2  <= ad7177_dout_6_d1;  ad7177_dout_6_d1  <= ad7177_dout_6;
    ad7177_dout_5_d2  <= ad7177_dout_5_d1;  ad7177_dout_5_d1  <= ad7177_dout_5;
    ad7177_dout_4_d2  <= ad7177_dout_4_d1;  ad7177_dout_4_d1  <= ad7177_dout_4;
    ad7177_dout_3_d2  <= ad7177_dout_3_d1;  ad7177_dout_3_d1  <= ad7177_dout_3;
    ad7177_dout_2_d2  <= ad7177_dout_2_d1;  ad7177_dout_2_d1  <= ad7177_dout_2;
    ad7177_dout_1_d2  <= ad7177_dout_1_d1;  ad7177_dout_1_d1  <= ad7177_dout_1;
    ad7177_dout_0_d2  <= ad7177_dout_0_d1;  ad7177_dout_0_d1  <= ad7177_dout_0;

    initial_period_d <= initial_period;
end

reg    [ 7:0]       trigger_wait_cnt;

always @(posedge clk)
if (~rst_n)
    trigger_wait_cnt <= 'd0;
else if (ad7177_dout_7_d2 & (~ad7177_dout_7_d1) & adc_initiate_complete & (spi_state_cnt == 16'd0))
    trigger_wait_cnt <= 'd32;
else if (trigger_wait_cnt != 'd0)
    trigger_wait_cnt <= trigger_wait_cnt - 'd1;

always @(posedge clk)
    adc_data_read_trigger <= (trigger_wait_cnt == 'd1);

always @(posedge clk)
if(~rst_n)
    adc_result_read_period <= 1'b0;
else if(adc_initiate_complete)
begin
    if(adc_data_read_trigger)
        adc_result_read_period <= 1'b1;
    else if (spi_state_cnt == 'd1)
        adc_result_read_period <= 1'b0;
end

always @(posedge clk)
if (~rst_n)
    adc_initiate_complete <= 1'b0;
else if (ad7177_switch_dl_hd_ex)
    adc_initiate_complete <= 1'b0;
else if (initial_period_d & (~initial_period))
    adc_initiate_complete <= 1'b1;
else
    adc_initiate_complete <= adc_initiate_complete;

always @(posedge clk)
if (~rst_n)
    adc_switch_dl_rsp_num <= 8'd36;
else if (ad7177_switch_dl_hd)
    adc_switch_dl_rsp_num <= adc_switch_dl_req_num;
else
    adc_switch_dl_rsp_num <= adc_switch_dl_rsp_num;

reg  [ 7:0]             trigger_value_send;
reg  [ 7:0]             uart_trig_data_reg;
reg  [ 3:0]             trigger_value_cnt;

always @(*)
    trigger_value_send <= (trigger_value_cnt == 'd0) ? 'd0 : uart_trig_data_reg;

always @(posedge clk)
if(~rst_n)
    trigger_value_cnt <= 'd0;
else if (uart_ri | usb_trigger_value_valid)
    trigger_value_cnt <= 'd11;
else if (result_write_trigger & (trigger_value_cnt != 'd0))
    trigger_value_cnt <= trigger_value_cnt - 'd1;

always @(posedge clk)
if(~rst_n)
    uart_trig_data_reg <= 1'b0;
else if (uart_ri)
    uart_trig_data_reg <= uart_trig_data;  
else if (usb_trigger_value_valid)  
    uart_trig_data_reg <= usb_trigger_value;  

adc_7177_result_process result_proc_18(.clk(clk), .rst_n(rst_n), .ad7177_switch_dl_total(ad7177_switch_dl_total), .read_trigger(adc_data_read_trigger), .read_period(adc_result_read_period), .spi_state_cnt(spi_state_cnt), .ad7177_dout(ad7177_dout_18_d2), .adc_result_ch0(adc_result_chip_9_ch0), .adc_result_ch1(adc_result_chip_9_ch1), .adc_result_ch2(), .adc_result_ch3(), .result_write_trigger());
adc_7177_result_process result_proc_17(.clk(clk), .rst_n(rst_n), .ad7177_switch_dl_total(ad7177_switch_dl_total), .read_trigger(adc_data_read_trigger), .read_period(adc_result_read_period), .spi_state_cnt(spi_state_cnt), .ad7177_dout(ad7177_dout_17_d2), .adc_result_ch0(adc_result_chip_8_ch2), .adc_result_ch1(adc_result_chip_8_ch3), .adc_result_ch2(), .adc_result_ch3(), .result_write_trigger());
adc_7177_result_process result_proc_16(.clk(clk), .rst_n(rst_n), .ad7177_switch_dl_total(ad7177_switch_dl_total), .read_trigger(adc_data_read_trigger), .read_period(adc_result_read_period), .spi_state_cnt(spi_state_cnt), .ad7177_dout(ad7177_dout_16_d2), .adc_result_ch0(adc_result_chip_8_ch0), .adc_result_ch1(adc_result_chip_8_ch1), .adc_result_ch2(), .adc_result_ch3(), .result_write_trigger());
adc_7177_result_process result_proc_15(.clk(clk), .rst_n(rst_n), .ad7177_switch_dl_total(ad7177_switch_dl_total), .read_trigger(adc_data_read_trigger), .read_period(adc_result_read_period), .spi_state_cnt(spi_state_cnt), .ad7177_dout(ad7177_dout_15_d2), .adc_result_ch0(adc_result_chip_7_ch2), .adc_result_ch1(adc_result_chip_7_ch3), .adc_result_ch2(), .adc_result_ch3(), .result_write_trigger());
adc_7177_result_process result_proc_14(.clk(clk), .rst_n(rst_n), .ad7177_switch_dl_total(ad7177_switch_dl_total), .read_trigger(adc_data_read_trigger), .read_period(adc_result_read_period), .spi_state_cnt(spi_state_cnt), .ad7177_dout(ad7177_dout_14_d2), .adc_result_ch0(adc_result_chip_7_ch0), .adc_result_ch1(adc_result_chip_7_ch1), .adc_result_ch2(), .adc_result_ch3(), .result_write_trigger());
adc_7177_result_process result_proc_13(.clk(clk), .rst_n(rst_n), .ad7177_switch_dl_total(ad7177_switch_dl_total), .read_trigger(adc_data_read_trigger), .read_period(adc_result_read_period), .spi_state_cnt(spi_state_cnt), .ad7177_dout(ad7177_dout_13_d2), .adc_result_ch0(adc_result_chip_6_ch2), .adc_result_ch1(adc_result_chip_6_ch3), .adc_result_ch2(), .adc_result_ch3(), .result_write_trigger());
adc_7177_result_process result_proc_12(.clk(clk), .rst_n(rst_n), .ad7177_switch_dl_total(ad7177_switch_dl_total), .read_trigger(adc_data_read_trigger), .read_period(adc_result_read_period), .spi_state_cnt(spi_state_cnt), .ad7177_dout(ad7177_dout_12_d2), .adc_result_ch0(adc_result_chip_6_ch0), .adc_result_ch1(adc_result_chip_6_ch1), .adc_result_ch2(), .adc_result_ch3(), .result_write_trigger());
adc_7177_result_process result_proc_11(.clk(clk), .rst_n(rst_n), .ad7177_switch_dl_total(ad7177_switch_dl_total), .read_trigger(adc_data_read_trigger), .read_period(adc_result_read_period), .spi_state_cnt(spi_state_cnt), .ad7177_dout(ad7177_dout_11_d2), .adc_result_ch0(adc_result_chip_5_ch2), .adc_result_ch1(adc_result_chip_5_ch3), .adc_result_ch2(), .adc_result_ch3(), .result_write_trigger());
adc_7177_result_process result_proc_10(.clk(clk), .rst_n(rst_n), .ad7177_switch_dl_total(ad7177_switch_dl_total), .read_trigger(adc_data_read_trigger), .read_period(adc_result_read_period), .spi_state_cnt(spi_state_cnt), .ad7177_dout(ad7177_dout_10_d2), .adc_result_ch0(adc_result_chip_5_ch0), .adc_result_ch1(adc_result_chip_5_ch1), .adc_result_ch2(), .adc_result_ch3(), .result_write_trigger());
adc_7177_result_process result_proc_9 (.clk(clk), .rst_n(rst_n), .ad7177_switch_dl_total(ad7177_switch_dl_total), .read_trigger(adc_data_read_trigger), .read_period(adc_result_read_period), .spi_state_cnt(spi_state_cnt), .ad7177_dout( ad7177_dout_9_d2), .adc_result_ch0(adc_result_chip_4_ch2), .adc_result_ch1(adc_result_chip_4_ch3), .adc_result_ch2(), .adc_result_ch3(), .result_write_trigger());
adc_7177_result_process result_proc_8 (.clk(clk), .rst_n(rst_n), .ad7177_switch_dl_total(ad7177_switch_dl_total), .read_trigger(adc_data_read_trigger), .read_period(adc_result_read_period), .spi_state_cnt(spi_state_cnt), .ad7177_dout( ad7177_dout_8_d2), .adc_result_ch0(adc_result_chip_4_ch0), .adc_result_ch1(adc_result_chip_4_ch1), .adc_result_ch2(), .adc_result_ch3(), .result_write_trigger());
adc_7177_result_process result_proc_7 (.clk(clk), .rst_n(rst_n), .ad7177_switch_dl_total(ad7177_switch_dl_total), .read_trigger(adc_data_read_trigger), .read_period(adc_result_read_period), .spi_state_cnt(spi_state_cnt), .ad7177_dout( ad7177_dout_7_d2), .adc_result_ch0(adc_result_chip_3_ch2), .adc_result_ch1(adc_result_chip_3_ch3), .adc_result_ch2(), .adc_result_ch3(), .result_write_trigger(result_write_trigger_pre));
adc_7177_result_process result_proc_6 (.clk(clk), .rst_n(rst_n), .ad7177_switch_dl_total(ad7177_switch_dl_total), .read_trigger(adc_data_read_trigger), .read_period(adc_result_read_period), .spi_state_cnt(spi_state_cnt), .ad7177_dout( ad7177_dout_6_d2), .adc_result_ch0(adc_result_chip_3_ch0), .adc_result_ch1(adc_result_chip_3_ch1), .adc_result_ch2(), .adc_result_ch3(), .result_write_trigger());
adc_7177_result_process result_proc_5 (.clk(clk), .rst_n(rst_n), .ad7177_switch_dl_total(ad7177_switch_dl_total), .read_trigger(adc_data_read_trigger), .read_period(adc_result_read_period), .spi_state_cnt(spi_state_cnt), .ad7177_dout( ad7177_dout_5_d2), .adc_result_ch0(adc_result_chip_2_ch2), .adc_result_ch1(adc_result_chip_2_ch3), .adc_result_ch2(), .adc_result_ch3(), .result_write_trigger());
adc_7177_result_process result_proc_4 (.clk(clk), .rst_n(rst_n), .ad7177_switch_dl_total(ad7177_switch_dl_total), .read_trigger(adc_data_read_trigger), .read_period(adc_result_read_period), .spi_state_cnt(spi_state_cnt), .ad7177_dout( ad7177_dout_4_d2), .adc_result_ch0(adc_result_chip_2_ch0), .adc_result_ch1(adc_result_chip_2_ch1), .adc_result_ch2(), .adc_result_ch3(), .result_write_trigger());
adc_7177_result_process result_proc_3 (.clk(clk), .rst_n(rst_n), .ad7177_switch_dl_total(ad7177_switch_dl_total), .read_trigger(adc_data_read_trigger), .read_period(adc_result_read_period), .spi_state_cnt(spi_state_cnt), .ad7177_dout( ad7177_dout_3_d2), .adc_result_ch0(adc_result_chip_1_ch2), .adc_result_ch1(adc_result_chip_1_ch3), .adc_result_ch2(), .adc_result_ch3(), .result_write_trigger());
adc_7177_result_process result_proc_2 (.clk(clk), .rst_n(rst_n), .ad7177_switch_dl_total(ad7177_switch_dl_total), .read_trigger(adc_data_read_trigger), .read_period(adc_result_read_period), .spi_state_cnt(spi_state_cnt), .ad7177_dout( ad7177_dout_2_d2), .adc_result_ch0(adc_result_chip_1_ch0), .adc_result_ch1(adc_result_chip_1_ch1), .adc_result_ch2(), .adc_result_ch3(), .result_write_trigger());
adc_7177_result_process result_proc_1 (.clk(clk), .rst_n(rst_n), .ad7177_switch_dl_total(ad7177_switch_dl_total), .read_trigger(adc_data_read_trigger), .read_period(adc_result_read_period), .spi_state_cnt(spi_state_cnt), .ad7177_dout( ad7177_dout_1_d2), .adc_result_ch0(adc_result_chip_0_ch2), .adc_result_ch1(adc_result_chip_0_ch3), .adc_result_ch2(), .adc_result_ch3(), .result_write_trigger());
adc_7177_result_process result_proc_0 (.clk(clk), .rst_n(rst_n), .ad7177_switch_dl_total(ad7177_switch_dl_total), .read_trigger(adc_data_read_trigger), .read_period(adc_result_read_period), .spi_state_cnt(spi_state_cnt), .ad7177_dout( ad7177_dout_0_d2), .adc_result_ch0(adc_result_chip_0_ch0), .adc_result_ch1(adc_result_chip_0_ch1), .adc_result_ch2(), .adc_result_ch3(), .result_write_trigger());

always @(posedge clk)
begin
    ad7177_cs  <= ad7177_cs_initial;
    ad7177_sck <= ad7177_sck_initial;
    ad7177_din <= ad7177_din_initial;
end

reg    [31:0]    sync_timer_cnt;
reg    [31:0]    sync_timer_cycle_lat;
wire             sync_timer_cnt_ov = (sync_timer_cnt == sync_timer_cycle_lat);

always @(posedge clk)
if(~rst_n)
    sync_timer_cycle_lat <= 1263;
else if (sync_timer_cnt_ov)
    sync_timer_cycle_lat <= sample_period_clk_number_muxed;

always @(posedge clk)
if((~rst_n) | (~adc_initiate_complete))
    ad7177_sync <= 1'b0;
else if (sync_timer_cnt == 'd200)
    ad7177_sync <= 1'b1;
else if (sync_timer_cnt == 'd1000)
    ad7177_sync <= 1'b0;

always @(posedge clk)
if((~rst_n) | (~adc_initiate_complete))
    sync_timer_cnt <= 'd1;
else
begin
    if (sync_timer_cnt_ov)
        sync_timer_cnt <= 'd0;
    else 
        sync_timer_cnt <= sync_timer_cnt + 'd1;
end

reg                 adc_wren_cnt_done;
reg                 result_mux_period;
reg    [ 8:0]       result_mux_cnt;
reg    [31:0]       adc_result_muxed_pre;
reg    [31:0]       adc_result_muxed;
reg    [15:0]       adc_wren_cnt;

always @(posedge clk)
    adc_result_muxed <= adc_result_muxed_pre;
    
always @(posedge clk)
begin
    case(result_mux_cnt)
        9'd0  : adc_result_muxed_pre <= {24'hAA0000, trigger_value_send};
        9'd1  : adc_result_muxed_pre <= {16'h0000, 1'b0, adc_len_cnt};
        9'd2  : adc_result_muxed_pre <= {adc_result_chip_9_ch0, 4'b0};
        9'd3  : adc_result_muxed_pre <= 32'hFFFFFFFF;
        9'd4  : adc_result_muxed_pre <= {adc_result_chip_0_ch0, 4'b0};
        9'd5  : adc_result_muxed_pre <= {adc_result_chip_0_ch1, 4'b0};
        9'd6  : adc_result_muxed_pre <= {adc_result_chip_0_ch2, 4'b0};
        9'd7  : adc_result_muxed_pre <= {adc_result_chip_0_ch3, 4'b0};
        9'd8  : adc_result_muxed_pre <= {adc_result_chip_1_ch0, 4'b0};
        9'd9  : adc_result_muxed_pre <= {adc_result_chip_1_ch1, 4'b0};
        9'd10 : adc_result_muxed_pre <= {adc_result_chip_1_ch2, 4'b0};
        9'd11 : adc_result_muxed_pre <= {adc_result_chip_1_ch3, 4'b0};
        9'd12 : adc_result_muxed_pre <= {adc_result_chip_2_ch0, 4'b0};
        9'd13 : adc_result_muxed_pre <= {adc_result_chip_2_ch1, 4'b0};
        9'd14 : adc_result_muxed_pre <= {adc_result_chip_2_ch2, 4'b0};
        9'd15 : adc_result_muxed_pre <= {adc_result_chip_2_ch3, 4'b0};
        9'd16 : adc_result_muxed_pre <= {adc_result_chip_3_ch0, 4'b0};
        9'd17 : adc_result_muxed_pre <= {adc_result_chip_3_ch1, 4'b0};
        9'd18 : adc_result_muxed_pre <= {adc_result_chip_3_ch2, 4'b0};
        9'd19 : adc_result_muxed_pre <= {adc_result_chip_3_ch3, 4'b0};
        9'd20 : adc_result_muxed_pre <= {adc_result_chip_4_ch0, 4'b0};
        9'd21 : adc_result_muxed_pre <= {adc_result_chip_4_ch1, 4'b0};
        9'd22 : adc_result_muxed_pre <= {adc_result_chip_4_ch2, 4'b0};
        9'd23 : adc_result_muxed_pre <= {adc_result_chip_4_ch3, 4'b0};
        9'd24 : adc_result_muxed_pre <= {adc_result_chip_5_ch0, 4'b0};
        9'd25 : adc_result_muxed_pre <= {adc_result_chip_5_ch1, 4'b0};
        9'd26 : adc_result_muxed_pre <= {adc_result_chip_5_ch2, 4'b0};
        9'd27 : adc_result_muxed_pre <= {adc_result_chip_5_ch3, 4'b0};
        9'd28 : adc_result_muxed_pre <= {adc_result_chip_6_ch0, 4'b0};
        9'd29 : adc_result_muxed_pre <= {adc_result_chip_6_ch1, 4'b0};
        9'd30 : adc_result_muxed_pre <= {adc_result_chip_6_ch2, 4'b0};
        9'd31 : adc_result_muxed_pre <= {adc_result_chip_6_ch3, 4'b0};
        9'd32 : adc_result_muxed_pre <= {adc_result_chip_7_ch0, 4'b0};
        9'd33 : adc_result_muxed_pre <= {adc_result_chip_7_ch1, 4'b0};
        9'd34 : adc_result_muxed_pre <= {adc_result_chip_7_ch2, 4'b0};
        9'd35 : adc_result_muxed_pre <= {adc_result_chip_7_ch3, 4'b0};
        9'd36 : adc_result_muxed_pre <= {adc_result_chip_8_ch0, 4'b0};
        9'd37 : adc_result_muxed_pre <= {adc_result_chip_8_ch1, 4'b0};
        9'd38 : adc_result_muxed_pre <= {adc_result_chip_8_ch2, 4'b0};
        9'd39 : adc_result_muxed_pre <= {adc_result_chip_8_ch3, 4'b0};
        9'd255: adc_result_muxed_pre <= 32'h000000CC;
    default: 
        adc_result_muxed_pre <= 32'h00000000;
    endcase
end

always @(*)
    adc_data <= {adc_result_muxed[7:0], adc_result_muxed[15:8], adc_result_muxed[23:16], adc_result_muxed[31:24]};

always @(posedge clk)
if ((~rst_n) | result_write_trigger)
    result_mux_cnt <= 'd0;
else if (result_mux_period)
    result_mux_cnt <= result_mux_cnt + 'd1;
  
always @(posedge clk)
if ((~rst_n) | result_write_trigger)
    result_mux_period <= 1'b0;
else if (adc_wren_cnt == 'd285)
    result_mux_period <= 1'b1;
else if (adc_wren_cnt == 'd285 - 'd257)
    result_mux_period <= 1'b0;

always @(posedge clk)
    adc_wren_cnt_done <= (adc_wren_cnt == 'd1);

always @(posedge clk)
if ((~rst_n) | (~adc_sample_en))
    adc_len_cnt <= 'd0;
else if (adc_wren_cnt_done)
    adc_len_cnt <= adc_len_cnt + 15'd1;

always @(posedge clk)
if (~rst_n)
    adc_wren_cnt <= 'd0;
else if (result_write_trigger)
    adc_wren_cnt <= 'd286;
else if (adc_wren_cnt != 'd0)
    adc_wren_cnt <= adc_wren_cnt - 'd1;

always @(posedge clk)
if (~rst_n)
    adc_wren <= 1'b0;
else if (adc_wren_cnt == 'd283)
    adc_wren <= 1'b1;
else if (adc_wren_cnt == 'd283 - 'd256)
    adc_wren <= 1'b0;

reg                 impedance_trigger_switch_pre;

assign adc_sample_en      = adc_sample_en_usb;
assign usb_cfg_bus        = usb_cfg_bus_usb;
assign adc_sample_period  = usb_sample_period;

/*--------------IMPEDANCE SPECIAL--------------*/
parameter           TIME_1ms = 48000;
parameter           TIME_DLx = 75;
parameter           IMPEDANCE_WIN_LEN = 64;
reg  [ 7:0]         dl_num_instruction_pre3;
reg  [ 7:0]         dl_num_instruction_pre2;
reg  [ 7:0]         dl_num_instruction_pre1;
reg  [ 7:0]         dl_num_instruction;
reg  [ 7:0]         dl_num_595_loop;
reg  [ 7:0]         dl_num_adc_loop;
reg                 trigger_595_loop;
reg                 trigger_adc_loop;
reg  [31:0]         counter_clk;
reg  [ 7:0]         counter_ms;
reg  [ 7:0]         counter_dl;

reg                 adc_wren_d;
reg  [ 9:0]         counter_adc_wren;
reg  [38:0]         real_sum_value_1;
reg  [38:0]         real_sum_value_2;
reg  [38:0]         real_sum_value_3;
reg  [38:0]         real_sum_value_4;
reg  [38:0]         real_sum_value_5;
reg  [38:0]         real_sum_value_6;
reg  [38:0]         real_sum_value_7;
reg  [38:0]         real_sum_value_8;
reg  [38:0]         real_sum_value_9;
reg  [38:0]         real_sum_value_10;
reg  [38:0]         real_sum_value_11;
reg  [38:0]         real_sum_value_12;
reg  [38:0]         real_sum_value_13;
reg  [38:0]         real_sum_value_14;
reg  [38:0]         real_sum_value_15;
reg  [38:0]         real_sum_value_16;
reg  [38:0]         real_sum_value_17;
reg  [38:0]         real_sum_value_18;
reg  [38:0]         real_sum_value_19;
reg  [38:0]         real_sum_value_20;
reg  [38:0]         real_sum_value_21;
reg  [38:0]         real_sum_value_22;
reg  [38:0]         real_sum_value_23;
reg  [38:0]         real_sum_value_24;
reg  [38:0]         real_sum_value_25;
reg  [38:0]         real_sum_value_26;
reg  [38:0]         real_sum_value_27;
reg  [38:0]         real_sum_value_28;
reg  [38:0]         real_sum_value_29;
reg  [38:0]         real_sum_value_30;
reg  [38:0]         real_sum_value_31;
reg  [38:0]         real_sum_value_32;
reg  [38:0]         real_sum_value_33;
reg  [38:0]         real_sum_value_34;
reg  [38:0]         real_sum_value_35;
reg  [38:0]         real_sum_value_36;

reg                 usb_impedance_valid_1d;
reg                 usb_impedance_valid_2d;
reg                 usb_impedance_valid_3d;
reg                 usb_impedance_valid_4d;

always @(posedge clk or negedge rst_n)
if (~rst_n)
begin
    dl_num_instruction_pre3 <= 8'd0;
    dl_num_instruction_pre2 <= 8'd0;
    dl_num_instruction_pre1 <= 8'd0;
    dl_num_instruction      <= 8'd0;
    usb_impedance_valid_4d  <= 1'b0;
    usb_impedance_valid_3d  <= 1'b0;
    usb_impedance_valid_2d  <= 1'b0;
    usb_impedance_valid_1d  <= 1'b0;
end
else
begin
    dl_num_instruction_pre3 <= usb_cfg_bus[8] * 8'd100 + usb_cfg_bus[ 7:4] * 8'd10 + usb_cfg_bus[ 3:0];
    dl_num_instruction_pre2 <= (dl_num_instruction_pre3 > 8'd36) ? (dl_num_instruction_pre3 - 8'd36) : dl_num_instruction_pre3;
    dl_num_instruction_pre1 <= (dl_num_instruction_pre2 > 8'd36) ? (dl_num_instruction_pre2 - 8'd36) : dl_num_instruction_pre2;
    dl_num_instruction      <= (dl_num_instruction_pre1 > 8'd36) ? (dl_num_instruction_pre1 - 8'd36) : dl_num_instruction_pre1;
    usb_impedance_valid_4d  <= usb_impedance_valid_3d;
    usb_impedance_valid_3d  <= usb_impedance_valid_2d;
    usb_impedance_valid_2d  <= usb_impedance_valid_1d;
    usb_impedance_valid_1d  <= usb_impedance_valid;
end

sipo_595_ctrl sipo_595_ctrl (
    .clk                            (clk),
    .rst_n                          (rst_n),
    .trigger_595                    (trigger_595_loop),
    .dl_num                         (dl_num_595_loop),
    .FPGA_DOUT_OE                   (FPGA_DOUT_OE ),
    .FPGA_DOUT_LCK                  (FPGA_DOUT_LCK),
    .FPGA_DOUT_RST                  (FPGA_DOUT_RST),
    .FPGA_DOUT_SCK                  (FPGA_DOUT_SCK),
    .FPGA_DOUT_SIN                  (FPGA_DOUT_SIN)
);

always @(posedge clk or negedge rst_n)
if (~rst_n)
    impedance_trigger_switch_pre <= 1'b0;
else if (usb_impedance_valid_4d & (dl_num_instruction > 0))
    impedance_trigger_switch_pre <= 1'b1;
else if (usb_impedance_valid_4d & (dl_num_instruction == 0))
    impedance_trigger_switch_pre <= 1'b0;
else
    impedance_trigger_switch_pre <= impedance_trigger_switch_pre;

always @(posedge clk)
    impedance_trigger_switch <= impedance_trigger_switch_pre | usb_cfg_bus[12];

always @(posedge clk or negedge rst_n)
if (~rst_n)
    counter_clk <= 32'hFFFF;
else if ((counter_clk < TIME_1ms - 'd1) | (&counter_clk))
    counter_clk <= counter_clk + 1'b1;
else
    counter_clk <= 32'd0;

always @(posedge clk or negedge rst_n)
if (~rst_n)
    counter_ms <= 8'hFF;
else if ((counter_ms < TIME_DLx - 'd1) | (&counter_ms))
    counter_ms <= (counter_clk == TIME_1ms - 1) ? (counter_ms + 1'b1) : counter_ms;
else
    counter_ms <= (counter_clk == TIME_1ms - 1) ? 8'd0 : counter_ms;

always @(posedge clk or negedge rst_n)
if (~rst_n)
    counter_dl <= 8'hFF;
else if ((counter_dl < TOTAL_DL_NUM_36 - 'd1) | (&counter_dl))
begin
    if (((counter_ms == TIME_DLx - 1) | (&counter_dl)) & (counter_clk == TIME_1ms - 1))
        counter_dl <= counter_dl + 1;
    else
        counter_dl <= counter_dl;
end
else
    counter_dl <= ((counter_ms == TIME_DLx - 1) & (counter_clk == TIME_1ms - 1)) ? 8'd0 : counter_dl;

always @(posedge clk or negedge rst_n)
if (~rst_n)
    trigger_595_loop <= 1'b0;
else
    trigger_595_loop <= ((counter_clk == 32'd1) & (counter_ms == 8'd0));

always @(posedge clk or negedge rst_n)
if (~rst_n)
    trigger_adc_loop <= 1'b0;
else
    trigger_adc_loop <= ((counter_clk == 32'd1) & (counter_ms == 8'd10));

always @(*)
begin
    case (dl_num_adc_loop)
        8'd1 : dl_num_595_loop <= impedance_trigger_switch ? 8'd20 : 8'd0;
        8'd2 : dl_num_595_loop <= impedance_trigger_switch ? 8'd19 : 8'd0;
        8'd3 : dl_num_595_loop <= impedance_trigger_switch ? 8'd18 : 8'd0;
        8'd4 : dl_num_595_loop <= impedance_trigger_switch ? 8'd17 : 8'd0;
        8'd5 : dl_num_595_loop <= impedance_trigger_switch ? 8'd32 : 8'd0;
        8'd6 : dl_num_595_loop <= impedance_trigger_switch ? 8'd31 : 8'd0;
        8'd7 : dl_num_595_loop <= impedance_trigger_switch ? 8'd30 : 8'd0;
        8'd8 : dl_num_595_loop <= impedance_trigger_switch ? 8'd29 : 8'd0;
        8'd9 : dl_num_595_loop <= impedance_trigger_switch ? 8'd28 : 8'd0;
        8'd10: dl_num_595_loop <= impedance_trigger_switch ? 8'd27 : 8'd0;
        8'd11: dl_num_595_loop <= impedance_trigger_switch ? 8'd26 : 8'd0;
        8'd12: dl_num_595_loop <= impedance_trigger_switch ? 8'd25 : 8'd0;
        8'd13: dl_num_595_loop <= impedance_trigger_switch ? 8'd8  : 8'd0;
        8'd14: dl_num_595_loop <= impedance_trigger_switch ? 8'd7  : 8'd0;
        8'd15: dl_num_595_loop <= impedance_trigger_switch ? 8'd6  : 8'd0;
        8'd16: dl_num_595_loop <= impedance_trigger_switch ? 8'd21 : 8'd0;
        8'd17: dl_num_595_loop <= impedance_trigger_switch ? 8'd36 : 8'd0;
        8'd18: dl_num_595_loop <= impedance_trigger_switch ? 8'd35 : 8'd0;
        8'd19: dl_num_595_loop <= impedance_trigger_switch ? 8'd34 : 8'd0;
        8'd20: dl_num_595_loop <= impedance_trigger_switch ? 8'd33 : 8'd0;
        8'd21: dl_num_595_loop <= impedance_trigger_switch ? 8'd5  : 8'd0;
        8'd22: dl_num_595_loop <= impedance_trigger_switch ? 8'd4  : 8'd0;
        8'd23: dl_num_595_loop <= impedance_trigger_switch ? 8'd3  : 8'd0;
        8'd24: dl_num_595_loop <= impedance_trigger_switch ? 8'd2  : 8'd0;
        8'd25: dl_num_595_loop <= impedance_trigger_switch ? 8'd1  : 8'd0;
        8'd26: dl_num_595_loop <= impedance_trigger_switch ? 8'd16 : 8'd0;
        8'd27: dl_num_595_loop <= impedance_trigger_switch ? 8'd15 : 8'd0;
        8'd28: dl_num_595_loop <= impedance_trigger_switch ? 8'd14 : 8'd0;
        8'd29: dl_num_595_loop <= impedance_trigger_switch ? 8'd13 : 8'd0;
        8'd30: dl_num_595_loop <= impedance_trigger_switch ? 8'd12 : 8'd0;
        8'd31: dl_num_595_loop <= impedance_trigger_switch ? 8'd11 : 8'd0;
        8'd32: dl_num_595_loop <= impedance_trigger_switch ? 8'd10 : 8'd0;
        8'd33: dl_num_595_loop <= impedance_trigger_switch ? 8'd9  : 8'd0;
        8'd34: dl_num_595_loop <= impedance_trigger_switch ? 8'd24 : 8'd0;
        8'd35: dl_num_595_loop <= impedance_trigger_switch ? 8'd23 : 8'd0;
        8'd36: dl_num_595_loop <= impedance_trigger_switch ? 8'd22 : 8'd0;
    default:
        dl_num_595_loop <= 8'd0;
    endcase
end

always @(posedge clk or negedge rst_n)
if (~rst_n)
    dl_num_adc_loop <= 8'd0;
else
    dl_num_adc_loop <= counter_dl + 1'b1;

always @(posedge clk)
    adc_wren_d <= adc_wren;

always @(posedge clk)
if (trigger_adc_loop)
    counter_adc_wren <= 10'h3FF;
else if ((adc_wren == 1'b1) & (adc_wren_d == 1'b0))
    counter_adc_wren <= counter_adc_wren + 10'd1;
else
    counter_adc_wren <= counter_adc_wren;

always @(posedge clk)
if (adc_wren)
begin
    real_sum_value_1  <= ((result_mux_cnt == 9'd6 ) & (dl_num_adc_loop == 8'd1 ) & (counter_adc_wren < IMPEDANCE_WIN_LEN)) ? ((counter_adc_wren == 10'd0) ? adc_result_muxed : (real_sum_value_1  + adc_result_muxed)) : real_sum_value_1;
    real_sum_value_2  <= ((result_mux_cnt == 9'd7 ) & (dl_num_adc_loop == 8'd2 ) & (counter_adc_wren < IMPEDANCE_WIN_LEN)) ? ((counter_adc_wren == 10'd0) ? adc_result_muxed : (real_sum_value_2  + adc_result_muxed)) : real_sum_value_2;
    real_sum_value_3  <= ((result_mux_cnt == 9'd8 ) & (dl_num_adc_loop == 8'd3 ) & (counter_adc_wren < IMPEDANCE_WIN_LEN)) ? ((counter_adc_wren == 10'd0) ? adc_result_muxed : (real_sum_value_3  + adc_result_muxed)) : real_sum_value_3;
    real_sum_value_4  <= ((result_mux_cnt == 9'd9 ) & (dl_num_adc_loop == 8'd4 ) & (counter_adc_wren < IMPEDANCE_WIN_LEN)) ? ((counter_adc_wren == 10'd0) ? adc_result_muxed : (real_sum_value_4  + adc_result_muxed)) : real_sum_value_4;
    real_sum_value_5  <= ((result_mux_cnt == 9'd10) & (dl_num_adc_loop == 8'd5 ) & (counter_adc_wren < IMPEDANCE_WIN_LEN)) ? ((counter_adc_wren == 10'd0) ? adc_result_muxed : (real_sum_value_5  + adc_result_muxed)) : real_sum_value_5;
    real_sum_value_6  <= ((result_mux_cnt == 9'd11) & (dl_num_adc_loop == 8'd6 ) & (counter_adc_wren < IMPEDANCE_WIN_LEN)) ? ((counter_adc_wren == 10'd0) ? adc_result_muxed : (real_sum_value_6  + adc_result_muxed)) : real_sum_value_6;
    real_sum_value_7  <= ((result_mux_cnt == 9'd12) & (dl_num_adc_loop == 8'd7 ) & (counter_adc_wren < IMPEDANCE_WIN_LEN)) ? ((counter_adc_wren == 10'd0) ? adc_result_muxed : (real_sum_value_7  + adc_result_muxed)) : real_sum_value_7;
    real_sum_value_8  <= ((result_mux_cnt == 9'd13) & (dl_num_adc_loop == 8'd8 ) & (counter_adc_wren < IMPEDANCE_WIN_LEN)) ? ((counter_adc_wren == 10'd0) ? adc_result_muxed : (real_sum_value_8  + adc_result_muxed)) : real_sum_value_8;
    real_sum_value_9  <= ((result_mux_cnt == 9'd14) & (dl_num_adc_loop == 8'd9 ) & (counter_adc_wren < IMPEDANCE_WIN_LEN)) ? ((counter_adc_wren == 10'd0) ? adc_result_muxed : (real_sum_value_9  + adc_result_muxed)) : real_sum_value_9;
    real_sum_value_10 <= ((result_mux_cnt == 9'd15) & (dl_num_adc_loop == 8'd10) & (counter_adc_wren < IMPEDANCE_WIN_LEN)) ? ((counter_adc_wren == 10'd0) ? adc_result_muxed : (real_sum_value_10 + adc_result_muxed)) : real_sum_value_10;
    real_sum_value_11 <= ((result_mux_cnt == 9'd16) & (dl_num_adc_loop == 8'd11) & (counter_adc_wren < IMPEDANCE_WIN_LEN)) ? ((counter_adc_wren == 10'd0) ? adc_result_muxed : (real_sum_value_11 + adc_result_muxed)) : real_sum_value_11;
    real_sum_value_12 <= ((result_mux_cnt == 9'd17) & (dl_num_adc_loop == 8'd12) & (counter_adc_wren < IMPEDANCE_WIN_LEN)) ? ((counter_adc_wren == 10'd0) ? adc_result_muxed : (real_sum_value_12 + adc_result_muxed)) : real_sum_value_12;
    real_sum_value_13 <= ((result_mux_cnt == 9'd18) & (dl_num_adc_loop == 8'd13) & (counter_adc_wren < IMPEDANCE_WIN_LEN)) ? ((counter_adc_wren == 10'd0) ? adc_result_muxed : (real_sum_value_13 + adc_result_muxed)) : real_sum_value_13;
    real_sum_value_14 <= ((result_mux_cnt == 9'd19) & (dl_num_adc_loop == 8'd14) & (counter_adc_wren < IMPEDANCE_WIN_LEN)) ? ((counter_adc_wren == 10'd0) ? adc_result_muxed : (real_sum_value_14 + adc_result_muxed)) : real_sum_value_14;
    real_sum_value_15 <= ((result_mux_cnt == 9'd20) & (dl_num_adc_loop == 8'd15) & (counter_adc_wren < IMPEDANCE_WIN_LEN)) ? ((counter_adc_wren == 10'd0) ? adc_result_muxed : (real_sum_value_15 + adc_result_muxed)) : real_sum_value_15;
    real_sum_value_16 <= ((result_mux_cnt == 9'd21) & (dl_num_adc_loop == 8'd16) & (counter_adc_wren < IMPEDANCE_WIN_LEN)) ? ((counter_adc_wren == 10'd0) ? adc_result_muxed : (real_sum_value_16 + adc_result_muxed)) : real_sum_value_16;
    real_sum_value_17 <= ((result_mux_cnt == 9'd22) & (dl_num_adc_loop == 8'd17) & (counter_adc_wren < IMPEDANCE_WIN_LEN)) ? ((counter_adc_wren == 10'd0) ? adc_result_muxed : (real_sum_value_17 + adc_result_muxed)) : real_sum_value_17;
    real_sum_value_18 <= ((result_mux_cnt == 9'd23) & (dl_num_adc_loop == 8'd18) & (counter_adc_wren < IMPEDANCE_WIN_LEN)) ? ((counter_adc_wren == 10'd0) ? adc_result_muxed : (real_sum_value_18 + adc_result_muxed)) : real_sum_value_18;
    real_sum_value_19 <= ((result_mux_cnt == 9'd24) & (dl_num_adc_loop == 8'd19) & (counter_adc_wren < IMPEDANCE_WIN_LEN)) ? ((counter_adc_wren == 10'd0) ? adc_result_muxed : (real_sum_value_19 + adc_result_muxed)) : real_sum_value_19;
    real_sum_value_20 <= ((result_mux_cnt == 9'd25) & (dl_num_adc_loop == 8'd20) & (counter_adc_wren < IMPEDANCE_WIN_LEN)) ? ((counter_adc_wren == 10'd0) ? adc_result_muxed : (real_sum_value_20 + adc_result_muxed)) : real_sum_value_20;
    real_sum_value_21 <= ((result_mux_cnt == 9'd26) & (dl_num_adc_loop == 8'd21) & (counter_adc_wren < IMPEDANCE_WIN_LEN)) ? ((counter_adc_wren == 10'd0) ? adc_result_muxed : (real_sum_value_21 + adc_result_muxed)) : real_sum_value_21;
    real_sum_value_22 <= ((result_mux_cnt == 9'd27) & (dl_num_adc_loop == 8'd22) & (counter_adc_wren < IMPEDANCE_WIN_LEN)) ? ((counter_adc_wren == 10'd0) ? adc_result_muxed : (real_sum_value_22 + adc_result_muxed)) : real_sum_value_22;
    real_sum_value_23 <= ((result_mux_cnt == 9'd28) & (dl_num_adc_loop == 8'd23) & (counter_adc_wren < IMPEDANCE_WIN_LEN)) ? ((counter_adc_wren == 10'd0) ? adc_result_muxed : (real_sum_value_23 + adc_result_muxed)) : real_sum_value_23;
    real_sum_value_24 <= ((result_mux_cnt == 9'd29) & (dl_num_adc_loop == 8'd24) & (counter_adc_wren < IMPEDANCE_WIN_LEN)) ? ((counter_adc_wren == 10'd0) ? adc_result_muxed : (real_sum_value_24 + adc_result_muxed)) : real_sum_value_24;
    real_sum_value_25 <= ((result_mux_cnt == 9'd30) & (dl_num_adc_loop == 8'd25) & (counter_adc_wren < IMPEDANCE_WIN_LEN)) ? ((counter_adc_wren == 10'd0) ? adc_result_muxed : (real_sum_value_25 + adc_result_muxed)) : real_sum_value_25;
    real_sum_value_26 <= ((result_mux_cnt == 9'd31) & (dl_num_adc_loop == 8'd26) & (counter_adc_wren < IMPEDANCE_WIN_LEN)) ? ((counter_adc_wren == 10'd0) ? adc_result_muxed : (real_sum_value_26 + adc_result_muxed)) : real_sum_value_26;
    real_sum_value_27 <= ((result_mux_cnt == 9'd32) & (dl_num_adc_loop == 8'd27) & (counter_adc_wren < IMPEDANCE_WIN_LEN)) ? ((counter_adc_wren == 10'd0) ? adc_result_muxed : (real_sum_value_27 + adc_result_muxed)) : real_sum_value_27;
    real_sum_value_28 <= ((result_mux_cnt == 9'd33) & (dl_num_adc_loop == 8'd28) & (counter_adc_wren < IMPEDANCE_WIN_LEN)) ? ((counter_adc_wren == 10'd0) ? adc_result_muxed : (real_sum_value_28 + adc_result_muxed)) : real_sum_value_28;
    real_sum_value_29 <= ((result_mux_cnt == 9'd34) & (dl_num_adc_loop == 8'd29) & (counter_adc_wren < IMPEDANCE_WIN_LEN)) ? ((counter_adc_wren == 10'd0) ? adc_result_muxed : (real_sum_value_29 + adc_result_muxed)) : real_sum_value_29;
    real_sum_value_30 <= ((result_mux_cnt == 9'd35) & (dl_num_adc_loop == 8'd30) & (counter_adc_wren < IMPEDANCE_WIN_LEN)) ? ((counter_adc_wren == 10'd0) ? adc_result_muxed : (real_sum_value_30 + adc_result_muxed)) : real_sum_value_30;
    real_sum_value_31 <= ((result_mux_cnt == 9'd36) & (dl_num_adc_loop == 8'd31) & (counter_adc_wren < IMPEDANCE_WIN_LEN)) ? ((counter_adc_wren == 10'd0) ? adc_result_muxed : (real_sum_value_31 + adc_result_muxed)) : real_sum_value_31;
    real_sum_value_32 <= ((result_mux_cnt == 9'd37) & (dl_num_adc_loop == 8'd32) & (counter_adc_wren < IMPEDANCE_WIN_LEN)) ? ((counter_adc_wren == 10'd0) ? adc_result_muxed : (real_sum_value_32 + adc_result_muxed)) : real_sum_value_32;
    real_sum_value_33 <= ((result_mux_cnt == 9'd38) & (dl_num_adc_loop == 8'd33) & (counter_adc_wren < IMPEDANCE_WIN_LEN)) ? ((counter_adc_wren == 10'd0) ? adc_result_muxed : (real_sum_value_33 + adc_result_muxed)) : real_sum_value_33;
    real_sum_value_34 <= ((result_mux_cnt == 9'd39) & (dl_num_adc_loop == 8'd34) & (counter_adc_wren < IMPEDANCE_WIN_LEN)) ? ((counter_adc_wren == 10'd0) ? adc_result_muxed : (real_sum_value_34 + adc_result_muxed)) : real_sum_value_34;
    real_sum_value_35 <= ((result_mux_cnt == 9'd40) & (dl_num_adc_loop == 8'd35) & (counter_adc_wren < IMPEDANCE_WIN_LEN)) ? ((counter_adc_wren == 10'd0) ? adc_result_muxed : (real_sum_value_35 + adc_result_muxed)) : real_sum_value_35;
    real_sum_value_36 <= ((result_mux_cnt == 9'd41) & (dl_num_adc_loop == 8'd36) & (counter_adc_wren < IMPEDANCE_WIN_LEN)) ? ((counter_adc_wren == 10'd0) ? adc_result_muxed : (real_sum_value_36 + adc_result_muxed)) : real_sum_value_36;
end

always @(posedge clk)
if ((counter_adc_wren == IMPEDANCE_WIN_LEN) & adc_wren)
begin
    case (result_mux_cnt)
        9'd6  : real_max_value_1  <= {real_sum_value_1[37:6] };
        9'd7  : real_max_value_2  <= {real_sum_value_2[37:6] };
        9'd8  : real_max_value_3  <= {real_sum_value_3[37:6] };
        9'd9  : real_max_value_4  <= {real_sum_value_4[37:6] };
        9'd10 : real_max_value_5  <= {real_sum_value_5[37:6] };
        9'd11 : real_max_value_6  <= {real_sum_value_6[37:6] };
        9'd12 : real_max_value_7  <= {real_sum_value_7[37:6] };
        9'd13 : real_max_value_8  <= {real_sum_value_8[37:6] };
        9'd14 : real_max_value_9  <= {real_sum_value_9[37:6] };
        9'd15 : real_max_value_10 <= {real_sum_value_10[37:6]};
        9'd16 : real_max_value_11 <= {real_sum_value_11[37:6]};
        9'd17 : real_max_value_12 <= {real_sum_value_12[37:6]};
        9'd18 : real_max_value_13 <= {real_sum_value_13[37:6]};
        9'd19 : real_max_value_14 <= {real_sum_value_14[37:6]};
        9'd20 : real_max_value_15 <= {real_sum_value_15[37:6]};
        9'd21 : real_max_value_16 <= {real_sum_value_16[37:6]};
        9'd22 : real_max_value_17 <= {real_sum_value_17[37:6]};
        9'd23 : real_max_value_18 <= {real_sum_value_18[37:6]};
        9'd24 : real_max_value_19 <= {real_sum_value_19[37:6]};
        9'd25 : real_max_value_20 <= {real_sum_value_20[37:6]};
        9'd26 : real_max_value_21 <= {real_sum_value_21[37:6]};
        9'd27 : real_max_value_22 <= {real_sum_value_22[37:6]};
        9'd28 : real_max_value_23 <= {real_sum_value_23[37:6]};
        9'd29 : real_max_value_24 <= {real_sum_value_24[37:6]};
        9'd30 : real_max_value_25 <= {real_sum_value_25[37:6]};
        9'd31 : real_max_value_26 <= {real_sum_value_26[37:6]};
        9'd32 : real_max_value_27 <= {real_sum_value_27[37:6]};
        9'd33 : real_max_value_28 <= {real_sum_value_28[37:6]};
        9'd34 : real_max_value_29 <= {real_sum_value_29[37:6]};
        9'd35 : real_max_value_30 <= {real_sum_value_30[37:6]};
        9'd36 : real_max_value_31 <= {real_sum_value_31[37:6]};
        9'd37 : real_max_value_32 <= {real_sum_value_32[37:6]};
        9'd38 : real_max_value_33 <= {real_sum_value_33[37:6]};
        9'd39 : real_max_value_34 <= {real_sum_value_34[37:6]};
        9'd40 : real_max_value_35 <= {real_sum_value_35[37:6]};
        9'd41 : real_max_value_36 <= {real_sum_value_36[37:6]};
    default:
    begin
        real_max_value_1  <= real_max_value_1;
        real_max_value_2  <= real_max_value_2;
        real_max_value_3  <= real_max_value_3;
        real_max_value_4  <= real_max_value_4;
        real_max_value_5  <= real_max_value_5;
        real_max_value_6  <= real_max_value_6;
        real_max_value_7  <= real_max_value_7;
        real_max_value_8  <= real_max_value_8;
        real_max_value_9  <= real_max_value_9;
        real_max_value_10 <= real_max_value_10;
        real_max_value_11 <= real_max_value_11;
        real_max_value_12 <= real_max_value_12;
        real_max_value_13 <= real_max_value_13;
        real_max_value_14 <= real_max_value_14;
        real_max_value_15 <= real_max_value_15;
        real_max_value_16 <= real_max_value_16;
        real_max_value_17 <= real_max_value_17;
        real_max_value_18 <= real_max_value_18;
        real_max_value_19 <= real_max_value_19;
        real_max_value_20 <= real_max_value_20;
        real_max_value_21 <= real_max_value_21;
        real_max_value_22 <= real_max_value_22;
        real_max_value_23 <= real_max_value_23;
        real_max_value_24 <= real_max_value_24;
        real_max_value_25 <= real_max_value_25;
        real_max_value_26 <= real_max_value_26;
        real_max_value_27 <= real_max_value_27;
        real_max_value_28 <= real_max_value_28;
        real_max_value_29 <= real_max_value_29;
        real_max_value_30 <= real_max_value_30;
        real_max_value_31 <= real_max_value_31;
        real_max_value_32 <= real_max_value_32;
        real_max_value_33 <= real_max_value_33;
        real_max_value_34 <= real_max_value_34;
        real_max_value_35 <= real_max_value_35;
        real_max_value_36 <= real_max_value_36;
    end
    endcase
end







endmodule
 
