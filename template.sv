module solution;
  string path, line;
  int fd;
  longint answer1 = 0, answer2 = 0;

  initial begin
    if (!$value$plusargs("input=%s", path))
      path = "sample.txt";

    fd = $fopen(path, "r");
    if (fd == 0) $fatal(1, "Cannot open %s", path);

    while ($fgets(line, fd) > 0) begin
      
    end
    $fclose(fd);

    $display("part 1 answer=%0d", answer1);
    $display("part 2 answer=%0d", answer2);
    $finish;
  end
endmodule
