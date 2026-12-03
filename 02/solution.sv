module solution;
  string path, line;
  int fd;
  longint answer1 = 0, answer2 = 0;

  byte current, previous; // Robot instructions
  int distance [byte]; // Distance from 'r' to byte command 

  // int instruction_counts[byte];
  // int longest_step;

  byte instruction_queue [$];


  function automatic longint step_distance(input byte previous, input byte current);
    if (distance[current] > distance[previous]) begin
      return longint'(distance[current]) - longint'(distance[previous]);
    end else if (current == previous) begin
      return 6;
    end else begin
      return 6 - longint'(distance[previous]) + longint'(distance[current]);
    end
  endfunction

  initial begin
    if (!$value$plusargs("input=%s", path))
      path = "sample.txt";

    fd = $fopen(path, "r");
    if (fd == 0) $fatal(1, "Cannot open %s", path);

    if ($fgets(line, fd) == 0) begin
      $display("Input file is empty");
      $fclose(fd);
      $finish;
    end
    $fclose(fd);


    distance["r"] = 0;
    distance["o"] = 1;
    distance["y"] = 2;
    distance["g"] = 3;
    distance["b"] = 4;
    distance["v"] = 5;

    previous = byte'("r");

    // Part 1
    foreach (line[i]) begin
      current = line[i];
      if (!distance.exists(current)) break;

      answer1 += step_distance(previous, current);
      
      previous = current;
    end

    // Part 2
    foreach (line[i]) begin
      if (!distance.exists(line[i])) break;
      instruction_queue.push_back(line[i]);
    end

    previous = byte'("r");

    while (instruction_queue.size() > 0) begin
      int best_idx;
      longint best_distance;

      best_idx = 0;
      best_distance = step_distance(previous, instruction_queue[0]);

      for (int i = 1; i < instruction_queue.size(); i++) begin
        longint d;
        d = step_distance(previous, instruction_queue[i]);
        if (d > best_distance) begin
          best_idx = i;
          best_distance = d;
        end
      end

      current = instruction_queue[best_idx];
      instruction_queue.delete(best_idx);
      answer2 += best_distance;
      previous = current;
    end

    $display("part 1 answer=%0d", answer1);
    $display("part 2 answer=%0d", answer2);
    $finish;
  end
endmodule
