module DSP48A1_gold(A,B,D,C,CLK,CARRYIN,OPMODE,BCIN,RSTA,RSTB,RSTM,RSTP,RSTC,RSTD,RSTCARRYIN,RSTOPMODE,CEA,CEB,CEM,CEP,CEC,CED,CECARRYIN,CEOPMODE,PCIN,BCOUT,PCOUT,P,M,CARRYOUT,CARRYOUTF);

//parameters
parameter A0REG = 0; 
parameter A1REG = 1;
parameter B0REG = 0;
parameter B1REG = 1;
parameter CREG = 1;
parameter DREG = 1;
parameter MREG = 1;
parameter PREG = 1;
parameter CARRYINREG = 1;
parameter CARRYOUTREG = 1;
parameter OPMODEREG = 1;
parameter CARRYINSEL = "OPMODE5";
parameter B_INPUT = "DIRECT";
parameter RSTTYPE = "SYNC";

//inputs
input [17:0] A;
input [17:0] B;
input [17:0] D;
input [47:0] C;
input CARRYIN;
input [17:0] BCIN;

//ouputs
output [35:0] M;
output [47:0] P;
output CARRYOUT;
output CARRYOUTF;

//Control inputs
input CLK;
input [7:0] OPMODE;


//CLock Enable input
input CEA;
input CEB;
input CEC;
input CED;
input CEM;
input CEP;
input CECARRYIN;
input CEOPMODE;

//Reset inputs (activ high reset (SYNC OR ASYNC Depend on RSTTYPE))
input RSTA;
input RSTB;
input RSTC;
input RSTD;
input RSTM;
input RSTP;
input RSTCARRYIN;
input RSTOPMODE;

//cascade ports
output [17:0] BCOUT;
output [47:0] PCOUT;
input [47:0] PCIN;


//wires
wire [17:0] A0REG_out,DREG_out,B0REG_out,BMUX_out,Pre_add_sub_1,OPFour_mux,B1REG_out,A1REG_out;
wire [35:0] Mul_out,MREG_out;
wire [47:0] CREG_out;
wire carry_out,CYI_out,carrytwo_out;
wire [47:0] X_Mux,Z_Mux,adder_sub_two;
wire [7:0]OPMODEREG_out;

reg [47:0] X_reg,Z_reg;

//design
assign BMUX_out = (B_INPUT == "DIRECT")? B : (B_INPUT=="CASCADE")? BCIN:0 ;

REG_MUX #(A0REG,18,RSTTYPE) _A0REG(A,CLK,CEA,RSTA,A0REG_out);
REG_MUX #(DREG,18,RSTTYPE) _DREG(D,CLK,CED,RSTD,DREG_out);
REG_MUX #(CREG,48,RSTTYPE) _CREG(C,CLK,CEC,RSTC,CREG_out);
REG_MUX #(B0REG,18,RSTTYPE) _B0REG(BMUX_out,CLK,CEB,RSTB,B0REG_out);
REG_MUX #(OPMODEREG,8,RSTTYPE)_OPMODEREG(OPMODE,CLK,CEOPMODE,RSTOPMODE,OPMODEREG_out);

assign Pre_add_sub_1 = (OPMODEREG_out[6])? (DREG_out - B0REG_out) : (DREG_out + B0REG_out);
assign OPFour_mux = (OPMODEREG_out[4])? Pre_add_sub_1 : B0REG_out ;

REG_MUX #(B1REG,18,RSTTYPE) _B1REG(OPFour_mux,CLK,CEB,RSTB,B1REG_out);
REG_MUX #(A1REG,18,RSTTYPE) _A1REG(A0REG_out,CLK,CEA,RSTA,A1REG_out);

assign BCOUT = B1REG_out ;
assign Mul_out = B1REG_out*A1REG_out;

REG_MUX #(MREG,36,RSTTYPE) _MREG(Mul_out,CLK,CEM,RSTM,MREG_out);
assign M = MREG_out;
//assign M = M ;

assign carry_out = (CARRYINSEL == "OPMODE5")? OPMODEREG_out[5] : (CARRYINSEL == "CARRYIN")? CARRYIN:0 ;

REG_MUX #(CARRYINREG,1,RSTTYPE) _CYI(carry_out,CLK,CECARRYIN,RSTCARRYIN,CYI_out);

always @(*) begin
	case(OPMODEREG_out[1:0]) 
		0:X_reg=0;
		1:X_reg={12'b0,MREG_out};
		2:X_reg=PCOUT;
		3:X_reg={DREG_out[11:0],A1REG_out,B1REG_out};
	endcase
end

assign X_Mux = X_reg;

always @(*) begin
	case(OPMODEREG_out[3:2]) 
		0:Z_reg=0;
		1:Z_reg=PCIN;
		2:Z_reg=PCOUT;
		3:Z_reg=CREG_out;
	endcase
end

assign Z_Mux = Z_reg ;
assign PCOUT=P;

assign {carrytwo_out,adder_sub_two} = (OPMODEREG_out[7])? (Z_Mux-(X_Mux+CARRYIN)) : (Z_Mux+X_Mux+CARRYIN) ;

REG_MUX #(CARRYOUTREG,1,RSTTYPE) _CYO(carrytwo_out,CLK,CECARRYIN,RSTCARRYIN,CARRYOUT);
assign CARRYOUTF = CARRYOUT ;

REG_MUX #(PREG,48,RSTTYPE) _PREG(adder_sub_two,CLK,CEP,RSTP,P);

endmodule

