module solution;
  string path, line;
  int fd;
  int n;
  longint answer1 = 0;
  int answer2_x = 0, answer2_y = 0;

  typedef int neighbors_t[$];
  neighbors_t grid[int];

  function automatic string strip_line_ending(input string s);
    int len;
    len = s.len();

    if (len > 0 && s[len-1] == 8'h0a) len--; // LF
    if (len > 0 && s[len-1] == 8'h0d) len--; // CR

    if (len == 0) return "";
    return s.substr(0, len-1);
  endfunction

  task automatic add_neighbor(input int id, input int neighbor);
    neighbors_t current;

    if (grid.exists(id)) current = grid[id];
    else current = {};

    if (id == neighbor) begin
      if (!grid.exists(id)) grid[id] = {};
      return;
    end

    foreach (current[k]) begin
      if (current[k] == neighbor) return;
    end

    current.push_back(neighbor);
    grid[id] = current;
  endtask

  function automatic longint solve_part1();
    int distance[int];
    logic visited[int];
    int queue[$];
    int max_distance = -1, max_id = -1;

    foreach (grid[i]) begin
      if (grid[i].size() <= 3) begin
        distance[i] = 1;
        queue.push_back(i);
        visited[i] = 1;
      end
    end

    while (queue.size() > 0) begin
      int p = queue.pop_front();
      neighbors_t neighbors = grid[p];
      foreach (neighbors[i]) begin
        if (visited[neighbors[i]] == 1) continue;
        visited[neighbors[i]] = 1;
        
        if (!distance.exists(neighbors[i])) distance[neighbors[i]] = distance[p] + 1;
        queue.push_back(neighbors[i]);
      end
    end

    foreach (grid[i]) begin
      if (distance[i] > max_distance) begin
        max_distance = distance[i];
        max_id = i;
      end
    end
    
    return longint'(max_id);
  endfunction

  task automatic bfs_dist(input int start, ref int d[int]);
    int queue[$];

    d.delete();
    d[start] = 0;
    queue.push_back(start);

    while (queue.size() > 0) begin
      int p = queue.pop_front();
      neighbors_t neighbors = grid[p];

      foreach (neighbors[i]) begin
        int v = neighbors[i];
        if (d.exists(v)) continue;

        d[v] = d[p] + 1;
        queue.push_back(v);
      end
    end
  endtask

  task automatic solve_part2();
    int da[int], db[int];
    int a, b, side;
    int ids[0:3];
    int want_x[0:2], want_y[0:2];
    int x[0:3], y[0:3];
    int dx[0:3], dy[0:3];

    ids    = '{1, 2, 3, 2026};
    want_x = '{47, 29, 56};
    want_y = '{30, 59, 35};

    a = -1;
    foreach (grid[id]) begin
      if (grid[id].size() == 2) begin
        a = id;
        break;
      end
    end
    if (a == -1) $fatal(1, "No grid corner found");

    bfs_dist(a, da);

    b = -1;
    foreach (grid[id]) begin
      if (id != a && grid[id].size() == 2 && da.exists(id)) begin
        if (b == -1 || da[id] < da[b])
          b = id;
      end
    end
    if (b == -1) $fatal(1, "No second grid corner found");

    side = da[b];
    bfs_dist(b, db);

    foreach (ids[i]) begin
      if (!da.exists(ids[i]) || !db.exists(ids[i]))
        $fatal(1, "Light %0d not found", ids[i]);

      x[i] = (da[ids[i]] - db[ids[i]] + side) / 2;
      y[i] = da[ids[i]] - x[i];
    end

    for (int axes = 0; axes < 2; axes++) begin
      for (int sx = -1; sx <= 1; sx += 2) begin
        for (int sy = -1; sy <= 1; sy += 2) begin
          foreach (ids[i]) begin
            dx[i] = sx * ((axes != 0) ? y[i] - y[0] : x[i] - x[0]);
            dy[i] = sy * ((axes != 0) ? x[i] - x[0] : y[i] - y[0]);
          end

          if (want_x[0] + dx[1] == want_x[1] &&
              want_y[0] + dy[1] == want_y[1] &&
              want_x[0] + dx[2] == want_x[2] &&
              want_y[0] + dy[2] == want_y[2]) begin
            answer2_x = want_x[0] + dx[3];
            answer2_y = want_y[0] + dy[3];
            return;
          end
        end
      end
    end

    $fatal(1, "No orientation matches the three anchors");
  endtask

  initial begin
    if (!$value$plusargs("input=%s", path))
      path = "sample.txt";

    fd = $fopen(path, "r");
    if (fd == 0)
      $fatal(1, "Cannot open %s", path);

    while ($fgets(line, fd) > 0) begin
      int ids[0:4];

      line = strip_line_ending(line);
      for (int i = 1; i < line.len(); i++) begin
        if (line[i] == "-") begin
          line[i] = ",";
          break;
        end
      end
      n = $sscanf({line, ";"}, "%d,%d,%d,%d,%d", ids[0], ids[1], ids[2], ids[3], ids[4]);

      if (n < 2) $fatal(1, "Expected an ID and at least one neighbor: %s", line);

      for (int j = 1; j < n; j++) begin
        add_neighbor(ids[0], ids[j]);
        add_neighbor(ids[j], ids[0]);
      end
    end
    $fclose(fd);

    answer1 = solve_part1();
    solve_part2();

    $display("part 1 answer=%0d", answer1);
    $display("part 2 answer=%0d,%0d", answer2_x, answer2_y);
    $finish;
  end
endmodule
