
module top(
    input  clk,
    input  uart_rx,
    input  btn1,
    output uart_tx,
    output reg [5:0] led
);




    parameter delay =234;
    parameter half_delay_frame=delay/2;

    parameter ridle=0,rstart=1,rwait=2,rread=3,rstop=4;
    

    reg [3:0] state,next_state,tstate;


    reg [3:0] rstate;
    reg [12:0] rcount;
    reg[4:0] rbitcount;
    reg [7:0] rdata;
    reg rready;

    initial begin
    state = ridle;
end


    

     


    always @(posedge clk)begin
        
        case(state)
        
        ridle:begin
            if(uart_rx==0) begin
                state<=rstart;


            
            rcount<=1;
            rbitcount<=0;
            rready<=0;end
        end
        rstart:begin
            if(rcount==half_delay_frame)begin
            state<=rwait;
            rcount<=1;
            end
            else begin
                
            
                    rcount<=rcount+1;
                end
        end
                
        
        rwait:begin 
            if(rcount==delay)begin
                state<=rread;
                rcount<=1;
            end else begin
            
                    rcount<=rcount+1;
            end
                end
                
        

       rread: begin
    rdata <= {uart_rx, rdata[7:1]}; // Sample the current bit
    rcount <= 1;                   // Reset counter for the next wait period
    
    if (rbitcount == 7) begin
        state <= rstop;
        rbitcount <= 0;
    end else begin
        rbitcount <= rbitcount + 1;
        state <= rwait;            // Go back to waiting for the next bit
    end
end

        rstop:begin
           
            rcount<=rcount+1;

              if(rcount==delay)begin
                state<=ridle;
                 rbitcount<=0;
            rready<=1;
              end

        end

        default:state<=ridle;
        endcase
        end


        always @(posedge clk)begin
            if(rready)
            led<=~rdata[5:0];
        end


    parameter tidle=0,tstart=1,twrite=2,tstop=3,tdb=4;

    reg [24:0] tcount;
    reg txregister=1;
    reg [7:0] dataout;
    reg [2:0] tbitcount;
    reg [3:0] tbytecount;
    assign uart_tx=txregister;

    localparam MEMORY_LENGTH = 12;
reg [7:0] testMemory [MEMORY_LENGTH-1:0];

initial begin
    testMemory[0] = "L";
    testMemory[1] = "u";
    testMemory[2] = "s";
    testMemory[3] = "h";
    testMemory[4] = "a";
    testMemory[5] = "y";
    testMemory[6] = " ";
    testMemory[7] = "L";
    testMemory[8] = "a";
    testMemory[9] = "b";
    testMemory[10] = "s";
    testMemory[10] = " ";
end

always @(posedge clk) begin
    case(tstate) 
        tidle:begin
        if(btn1==0) begin
            tstate<=tstart;
            tcount<=0;
            tbytecount<=0;
        end else
        begin
            txregister<=1;
        end
        end
        tstart:begin
            txregister<=0;
            if(tcount==delay) begin
                tstate<=twrite;
                tbitcount<=0;
                dataout<=testMemory[tbytecount];
                tcount<=0;
            end else begin
                tcount<=tcount+1;
            end
        end
        twrite:begin
            txregister<=dataout[tbitcount];
            if(tcount==delay) begin
            if(tbitcount==8)begin
                tstate<=tstop;
            end else
            begin
                tstate<=twrite;
                tbitcount<=tbitcount+1;
            end
            tcount<=0;
            end else
            tcount<=tcount+1;
        end
        tstop:begin
            txregister<=1;
            if(tcount==delay) begin
                if(tbytecount==MEMORY_LENGTH-1) begin
                    tstate<=tdb;
                end else begin
                    tstate<=tstart;
                    tbytecount<=tbytecount+1;
                end
                tcount<=0;
            end else 
            tcount<=tcount+1;
        end
        tdb: begin
            if(tcount==23'b111111111111111111)  begin
                if(btn==1)
                tstate<=tidle;
            end else 
            tcount<=tcount+1;
        end
    endcase
end










                







endmodule