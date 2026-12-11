% 1. Flatten all scans (N x K) into single column vectors
all_x = reshape(points.Data(:, 1, 10:end), [], 1);
all_y = reshape(points.Data(:, 2, 10:end), [], 1);

% 2. Pick 50 random indices from the entire pool of points
total_points = numel(all_x);
idx = randperm(total_points, min(50000, total_points));

% Max som funkar utan att lagga för mycket: 500000

% 3. Plot the sampled points
axis equal
plot(all_x(idx), all_y(idx), 'o')
<<<<<<< HEAD
<<<<<<< HEAD
axis equal
=======
axis equal
>>>>>>> 0fae3d5b37dd33b6ebedfcaeeaeec69db55e39af
=======
axis equal
>>>>>>> 0fae3d5b37dd33b6ebedfcaeeaeec69db55e39af
