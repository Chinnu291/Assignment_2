`timescale 1ns/1ps

module tb_ram_dp();
    reg         clk = 0;
    reg         rst; 
    reg         write_en;
    reg  [7:0]  write_addr;
    reg  [31:0] write_data;
    reg  [31:0] write_mask;
    reg         read_en;
    reg  [7:0]  read_addr;
    wire [31:0] read_data;

    integer     i;
    integer     errors;
    integer     latency;    
    integer     fd;          
    reg  [31:0] rdata;        


    always #5 clk = ~clk;

 
    ram_dp #(
        .DataWidth  (32),
        .DataDepth  (256),
        .AddrWidth  (8),
        .MaskEnable (0),
        .InitFile   (""),
        .InitValue  (0),
        .InitCount  (0),
        .VendorImpl (""),
        .VendorDebug(0)
    ) ram_dp_0 (
        .clk (clk),
      .rst(rst),  
        .write_en  (write_en),
        .write_addr(write_addr),
        .write_data(write_data),
        .read_en   (read_en),
        .read_addr (read_addr),
        .read_data (read_data)
    );

    // ---------- Port A: write one location ----------
    task write_a(input [7:0] a, input [31:0] d);
        begin
            @(negedge clk);
            write_en   = 1;
            write_addr = a;
            write_data = d;
            @(posedge clk);       
            #1 write_en = 0;
        end
    endtask
    task read_b(input [7:0] a, output [31:0] d);
        begin
            @(negedge clk);
            read_addr = a;
            repeat (latency) @(posedge clk);  
            #1 d = read_data;
        end
    endtask

    task measure_latency;
        integer cycles;
        reg     found;
        begin
            write_a(8'd10, 32'hDEADBEEF);
            write_a(8'd11, 32'h12345678);

            
            @(negedge clk);
            read_addr = 8'd11;
            repeat (4) @(posedge clk);

      
            @(negedge clk);
            read_addr = 8'd10;
            cycles = 0;
            found  = (read_data === 32'hDEADBEEF);
            while (!found && cycles < 5) begin
                @(posedge clk);
                #1;
                cycles = cycles + 1;
                found  = (read_data === 32'hDEADBEEF);
            end
            latency = cycles;
            $display("Read latency = %0d clock cycle(s) after the address is applied", latency);
        end
    endtask


    initial begin
        $dumpfile("tb_ram_dp.vcd");
        $dumpvars(0, tb_ram_dp);
        fd = $fopen("ram_test_report.txt", "w");

      
        write_en   = 0;
        write_addr = 0;
        write_data = 0;
        read_en    = 1;            // read_data only updates while read_en = 1
        read_addr  = 0;
        errors     = 0;
        latency    = 1;          
        #20;

       
        $display("--- 3.1 Basic test ---");

        write_a(8'd5, 32'hAAAA5555);
        read_b (8'd5, rdata);
        $display("Addr 5   : wrote AAAA5555, read %h", rdata);

        write_a(8'd200, 32'h0BADF00D);
        read_b (8'd200, rdata);
        $display("Addr 200 : wrote 0BADF00D, read %h", rdata);

      
        @(negedge clk);
        write_en   = 1;
        write_addr = 8'd20;
        write_data = 32'h11111111;
        read_addr  = 8'd5;
        @(posedge clk);
        #1 write_en = 0;
        repeat (2) @(posedge clk);
        #1 $display("Same cycle: Port A wrote addr 20, Port B read addr 5 -> %h (expected AAAA5555)", read_data);

        read_b (8'd20, rdata);
        $display("Addr 20  : read back %h (expected 11111111)", rdata);

        measure_latency;    

       
        $display("--- 3.2 Automatic memory test ---");

        for (i = 0; i < 256; i = i + 1)
            write_a(i, i);
        for (i = 0; i < 256; i = i + 1) begin
            read_b(i, rdata);
            if (rdata !== i) begin
                errors = errors + 1;
                $display("MISMATCH addr=%0d expected=%h received=%h", i, i, rdata);
                $fdisplay(fd, "MISMATCH addr=%0d expected=%h received=%h", i, i, rdata);
            end
        end

        
        $display("---------------------------------");
        $display("MEMORY TEST COMPLETE");
        $display("Addresses tested : %0d", 256);
        $display("Errors           : %0d", errors);
        if (errors == 0) $display("RESULT           : PASS");
        else             $display("RESULT           : FAIL");

        $fdisplay(fd, "---------------------------------");
        $fdisplay(fd, "MEMORY TEST COMPLETE");
        $fdisplay(fd, "Addresses tested : %0d", 256);
        $fdisplay(fd, "Errors           : %0d", errors);
        if (errors == 0) $fdisplay(fd, "RESULT           : PASS");
        else             $fdisplay(fd, "RESULT           : FAIL");
        $fclose(fd);

        #20 $finish;
    end

endmodule