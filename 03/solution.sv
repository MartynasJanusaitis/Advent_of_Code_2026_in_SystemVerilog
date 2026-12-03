module solution;
  string path, line;
  int fd;
  longint answer1 = 0, answer2 = 0;

  int size = -1;
  logic grid [][];
  
  int i = 0;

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
    
    $fgets(line, fd);
    line = strip_line_ending(line);
    size = line.len();
    if (size <= 0) $fatal(1, "Could parse the grid size, first line was: %s", line);
    grid = new[size];

    $display("Grid size is %0d", size);

    $fclose(fd);
    fd = $fopen(path, "r");
    if (fd == 0) $fatal(1, "Cannot open %s", path);

    // Creating the grid
    i = 0;
    while ($fgets(line, fd) > 0) begin
      line = strip_line_ending(line);
      if (line.len() == 0) break; 
      grid[i] = new[size];
      foreach (line[j]) begin
        grid[i][j] = line[j] == byte'("#") ? 1 : 0;
      end
      i++;
    end
    $fclose(fd);

    // Part 1
    foreach (grid[i,j]) begin
      if (!grid[i][j]) continue;
      for (int k = 1; k < size - ((i > j) ? i : j); k++) begin
        answer1 += grid[i + k][j] && grid[i][j + k] && grid[i + k][j + k] ? 1 : 0;
      end
    end

    // Part 2
    foreach (grid[i,j]) begin
      for (int k = 1; k < size - ((i > j) ? i : j); k++) begin
        for (int r = 0; r < k; r++) begin // Rotation
          answer2 += grid[i + r][j] && grid[i + k][j + r] && grid[i][j + k - r] && grid[i + k - r][j + k] ? 1 : 0;
        end
      end
    end
    
    $display("part 1 answer=%0d", answer1);
    $display("part 2 answer=%0d", answer2);
    $finish;
  end
endmodule
