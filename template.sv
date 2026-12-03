module solution;
  string path, line;
  int fd;
  longint answer1 = 0, answer2 = 0;

  function automatic string strip_line_ending(input string s);
    int n;
    n = s.len();

    if (n > 0 && s[n-1] == 8'h0a) n--; // LF
    if (n > 0 && s[n-1] == 8'h0d) n--; // CR

    if (n == 0) return "";
    return s.substr(0, n-1);
  endfunction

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
