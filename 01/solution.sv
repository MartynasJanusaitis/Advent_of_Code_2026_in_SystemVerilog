module solution;
  string path, line;
  int fd;
  longint answer1 = 0, answer2 = 0;

  int counts [int];
  int topIds [3];
  int topCounts [3];
  int lowIds [3];
  int lowCounts [3];

  initial begin
    if (!$value$plusargs("input=%s", path))
      path = "sample.txt";

    fd = $fopen(path, "r");
    if (fd == 0) $fatal(1, "Cannot open %s", path);

    while ($fgets(line, fd) > 0) begin
      counts[line.atoi()] = counts[line.atoi()] + 1;
    end
    $fclose(fd);

    // Part 1
    foreach (counts[id]) begin
      $display("id=%0d\tcount=%0d", id, counts[id]);
      if (counts[id] > topCounts[0]) begin
        topCounts[2] = topCounts[1];
        topCounts[1] = topCounts[0];
        topIds[2] = topIds[1];
        topIds[1] = topIds[0];

        topIds[0] = id;
        topCounts[0] = counts[id];
      end else if (counts[id] > topCounts[1]) begin
        topCounts[2] = topCounts[1];
        topIds[2] = topIds[1];

        topIds[1] = id;
        topCounts[1] = counts[id];
      end else if (counts[id] > topCounts[2]) begin
        topIds[2] = id;
        topCounts[2] = counts[id];
      end
    end

    $display("most common ids: %0d, %0d, %0d", topIds[0], topIds[1], topIds[2]);
    answer1 = topIds[0] * topIds[1] * topIds[2];
    
    // Part 2
    
    lowCounts[0] = 32'sh7FFFFFFF;
    lowCounts[1] = 32'sh7FFFFFFF;
    lowCounts[2] = 32'sh7FFFFFFF;

    foreach (counts[id]) begin
      $display("id=%0d\tcount=%0d", id, counts[id]);
      if (counts[id] < lowCounts[0]) begin
        lowCounts[2] = lowCounts[1];
        lowCounts[1] = lowCounts[0];
        lowIds[2] = lowIds[1];
        lowIds[1] = lowIds[0];

        lowIds[0] = id;
        lowCounts[0] = counts[id];
      end else if (counts[id] < lowCounts[1]) begin
        lowCounts[2] = lowCounts[1];
        lowIds[2] = lowIds[1];

        lowIds[1] = id;
        lowCounts[1] = counts[id];
      end else if (counts[id] < lowCounts[2]) begin
        lowIds[2] = id;
        lowCounts[2] = counts[id];
      end
    end
    
    $display("most common ids: %0d, %0d, %0d", lowIds[0], lowIds[1], lowIds[2]);
    answer2 = lowIds[0] * lowIds[1] * lowIds[2];

    $display("part 1 answer=%0d", answer1);
    $display("part 2 answer=%0d", answer2);
    $finish;
  end
endmodule
