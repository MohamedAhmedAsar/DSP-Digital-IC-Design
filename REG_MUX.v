module REG_MUX(D,clk,E,rst,out);
parameter R=1;
parameter width=18;
parameter RSTTYPE="SYNC";
input [width-1:0] D;
input clk,E,rst;
output [width-1:0] out;

reg [width-1:0] temp;

generate
	if (R) begin
		if(RSTTYPE == "SYNC") begin
			always @(posedge clk) begin
				if (rst) begin
					temp<=0;
				end
				else if(E) begin
					temp<=D;
				end
			end
		end
		else begin
			always @(posedge clk or posedge rst) begin
				if(rst) begin
					temp<=0;
				end
				else if(E) begin
					temp<=D;
				end
			end
		end
		assign out = temp ;
	end
	else begin
		assign out = D;
	end
endgenerate

endmodule