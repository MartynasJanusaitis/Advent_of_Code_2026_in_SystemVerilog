module solution;
  string path, line;
  int fd;
  longint answer1 = 0, answer2 = 0;

  string buttons[$];
  string word;
  logic found_numbers[int];

  function automatic int dec_to_oct(input int n);
    int new_n = 0;
    int pos = 1;
    while (n > 0) begin
      int r = n % 8;
      n /= 8;
      new_n += r * pos;
      pos *= 10;
    end
    return new_n;
  endfunction

  function automatic int replace_digits(input int n, input int a, input int b);
    string s;
    s.itoa(n);
    foreach (s[i]) begin
      if (int'(s[i] ) - 48 == a) s.putc(i, byte'(b + 48));
    end
    return s.atoi();
  endfunction

  function automatic int apply_button(input int n, input string s);
    if (s == "bksp") n = n / 10;
    else if (s == "oct") n = dec_to_oct(n);
    else if (s[0] == byte'("*")) n *= int'(s[1]) - 48;
    else if (s[0] == byte'("/")) n /= int'(s[1]) - 48;
    else if (s[1] == byte'("-")) 
      n = replace_digits(n, int'(s[0]) - 48, int'(s[3]) - 48);
    else if (int'(s[0]) - 48 >= 0 && int'(s[0]) - 48 <= 9) 
      n = n * 10 + int'(s[0]) - 48;
    else $fatal("Unsupported button input: %s", s);

    return n;
  endfunction

  function automatic int find_all_possible(input string buttons[]);
    logic visited[int];
    int total = 0;
    int pending[$];

    visited[0] = 1;
    pending.push_back(0);

    while (pending.size() != 0) begin
      int current = pending.pop_front();

      foreach (buttons[i]) begin
        int next_value;

        next_value = apply_button(current, buttons[i]);

        if (next_value < 0 || next_value > 9999) continue;
        if (visited[next_value]) continue;

        visited[next_value] = 1;
        pending.push_back(next_value);

        total += next_value;
      end
    end
    
    return total;
  endfunction

  initial begin
    if (!$value$plusargs("input=%s", path))
      path = "sample.txt";

    fd = $fopen(path, "r");
    if (fd == 0) $fatal(1, "Cannot open %s", path);

    while ($fscanf(fd, "%s", word) == 1) begin
      buttons.push_back(word.substr(1, word.len() - 2));
    end
    $fclose(fd);

    // Part 1
    foreach (buttons[i]) begin
      found_numbers[apply_button(0, buttons[i])] = 1;
      foreach (buttons[j]) begin
        found_numbers[apply_button(
                      apply_button(0, buttons[i]), buttons[j])] = 1;
        foreach (buttons[k]) begin
          found_numbers[apply_button(
                        apply_button(
                        apply_button(0, buttons[i]), buttons[j]), buttons[k])] = 1;
        end
      end
    end

    foreach (found_numbers[i]) begin
      answer1 += longint'(i);
    end

    // Part 2
    answer2 = longint'(find_all_possible(buttons));

    $display("part 1 answer=%0d", answer1);
    $display("part 2 answer=%0d", answer2);
    $finish;
  end
endmodule
