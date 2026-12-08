module solution;
  string path, line;
  int fd;

  function automatic string strip_line_ending(input string s);
    int n;
    n = s.len();

    if (n > 0 && s[n-1] == 8'h0a) n--; // LF
    if (n > 0 && s[n-1] == 8'h0d) n--; // CR

    if (n == 0) return "";
    return s.substr(0, n-1);
  endfunction

  function automatic string reverse_string(input string s);
    string r;
    foreach (s[i]) begin
      r = {s[i], r};
    end
    return r;
  endfunction

  function automatic string extend_seed(input string seed, input int length);
    int i = 0;
    while (seed.len() <= length) begin
      string sub = seed.substr(i, 2 * i);
      seed = {seed, reverse_string(sub)};
      i++;
    end
    return seed;
  endfunction

  function automatic string solve_part1(input string path);
    string seed;
    int start, length;

    fd = $fopen(path, "r");
    if (fd == 0) $fatal(1, "Cannot open %s", path);

    $fgets(line, fd);
    if ($sscanf(line, "Seed: %s", seed) != 1) $fatal("Failed parsing input");
    $fgets(line, fd);
    if ($sscanf(line, "Password start: %d", start) != 1) $fatal("Failed parsing input");
    $fgets(line, fd);
    if ($sscanf(line, "Password length: %d", length) != 1) $fatal("Failed parsing input");
    $fclose(fd);

    seed = extend_seed(seed, start + length);

    return seed.substr(start - 1, start + length - 2);
  endfunction

  function automatic longint length_after_step(input longint seed_length, step);
    return seed_length + step * (step + 1) / 2;
  endfunction

  function automatic longint first_step_reaching(input longint seed_length, position);
    longint low = 1, high = 1, mid;

    while (length_after_step(seed_length, high) < position) begin
      high = 2 * high;
    end

    while (low < high) begin
      mid = low + (high - low) / 2;
      if (length_after_step(seed_length, mid) < position) 
        low = mid + 1;
      else high = mid;
    end

    return low;
  endfunction

  function automatic string letter_at(input string seed, input longint position);
    longint seed_length, n, previous_length, offset;
    int index;

    seed_length = longint'(seed.len());

    while (position > seed_length) begin
      n = first_step_reaching(seed_length, position);
      previous_length = length_after_step(seed_length, n - 1);

      offset = position - previous_length - 1;
      position = 2 * n - 1 - offset;
    end

    index = int'(position - 1);
    return seed.substr(index, index);
  endfunction

  function automatic string solve_part2(input string path);
    string seed, password = "";
    longint start, length;

    fd = $fopen(path, "r");
    if (fd == 0) $fatal(1, "Cannot open %s", path);

    $fgets(line, fd);
    if ($sscanf(line, "Seed: %s", seed) != 1) $fatal("Failed parsing input");
    $fgets(line, fd);
    if ($sscanf(line, "Password start: %d", start) != 1) $fatal("Failed parsing input");
    $fgets(line, fd);
    if ($sscanf(line, "Password length: %d", length) != 1) $fatal("Failed parsing input");
    $fclose(fd);

    start += 64'd100000000000000;

    for (longint i = 0; i < length; i++) begin
      password = {password, letter_at(seed, start + i)};
    end    

    return password;
  endfunction

  initial begin
    if (!$value$plusargs("input=%s", path))
      path = "sample.txt";

    $display("part 1 answer=%s", solve_part1(path));
    $display("part 2 answer=%s", solve_part2(path));
    $finish;
  end
endmodule
