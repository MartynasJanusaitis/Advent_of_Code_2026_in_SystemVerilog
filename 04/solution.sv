module solution;
  string path, line;
  int fd;
  longint answer1 = 0, answer2 = 0;
  
  string combined_string;

  function automatic string strip_line_ending(input string s);
    int n;
    n = s.len();

    if (n > 0 && s[n-1] == 8'h0a) n--; // LF
    if (n > 0 && s[n-1] == 8'h0d) n--; // CR

    if (n == 0) return "";
    return s.substr(0, n-1);
  endfunction

  function automatic longint solve_line(input string s);
    int guess_n = 1;
    int n;
    string guess;
    bit found;
    byte ch;

    n = s.len();

    while (guess_n <= n) begin
      guess = s.substr(0, guess_n - 1);
      found = 1;

      for (int i = guess_n; i < n && found; i += guess_n) begin
        for (int j = 0; j < guess_n && i + j < n; j++) begin
          ch = s[i + j];

          if (ch == byte'("?")) continue;

          if (guess[j] == byte'("?")) begin
            guess[j] = ch;
          end else if (guess[j] != ch) begin
            found = 0;
            break;
          end
        end
      end

      if (found) begin
        return longint'(guess_n);
      end

      guess_n++;
    end

    return 0; 
  endfunction

  initial begin
    if (!$value$plusargs("input=%s", path))
      path = "sample.txt";

    fd = $fopen(path, "r");
    if (fd == 0) $fatal(1, "Cannot open %s", path);

    // Part 1
    while ($fgets(line, fd) > 0) begin
      answer1 += solve_line(strip_line_ending(line));
    end
    $fclose(fd);

    // Part 2
    combined_string = "";
    fd = $fopen(path, "r");
    while ($fgets(line, fd) > 0) begin
      combined_string = {combined_string, strip_line_ending(line)};
    end
    $fclose(fd);
    answer2 = solve_line(combined_string);

    $display("part 1 answer=%0d", answer1);
    $display("part 2 answer=%0d", answer2);
    $finish;
  end
endmodule
