% Select some random points
all_x = reshape(points.Data(:, 1, 10:end), [], 1);
all_y = reshape(points.Data(:, 2, 10:end), [], 1);
total_points = numel(all_x);
<<<<<<< HEAD
<<<<<<< HEAD
idx = randperm(total_points, min(100000, total_points));
=======
idx = randperm(total_points, min(50000, total_points));
>>>>>>> 0fae3d5b37dd33b6ebedfcaeeaeec69db55e39af
=======
idx = randperm(total_points, min(50000, total_points));
>>>>>>> 0fae3d5b37dd33b6ebedfcaeeaeec69db55e39af
ptCloud = [all_x(idx) all_y(idx)];

% Do KNN to clear out noise
ptCloud = [ptCloud, zeros(size(ptCloud, 1), 1)];   % Pad Z with zeros
ptCloud = pointCloud(ptCloud);

% Remove stray points (adjust NumNeighbors and Threshold as needed)
ptCloud = pcdenoise(ptCloud, 'NumNeighbors', 6, 'Threshold', 1.0);

% Convert back to an N-by-2 array
ptCloud = ptCloud.Location(:, 1:2);
ptCloud = ptCloud(~any(isnan(ptCloud), 2), :); % Remove any NaNs

% Auto-size the occupancyMap to fit your 2D points
margin = 1.0; % 1-meter padding
xMin = floor(min(ptCloud(:,1)) - margin);
xMax = ceil(max(ptCloud(:,1)) + margin);
yMin = floor(min(ptCloud(:,2)) - margin);
yMax = ceil(max(ptCloud(:,2)) + margin);

resolution = 20; % Cells per meter (20 = 5 cm per cell)
occGrid = occupancyMap(xMax - xMin, yMax - yMin, resolution);
occGrid.GridLocationInWorld = [xMin, yMin];

% Mark points as occupied
setOccupancy(occGrid, ptCloud, 1);

% Mark all others as free
occStatus = checkOccupancy(occGrid);          % 0 = free, 1 = occupied, -1 = unknown
[rows, cols] = find(occStatus == -1);
<<<<<<< HEAD
<<<<<<< HEAD
removeOutsideBounds=false;
if(removeOutsideBounds)
    xy = grid2world(occGrid, [rows, cols]);

    % Keep only points where y <= 3 (leaving y > 3 as unknown)
    validIdx = xy(:, 2) <= 3;
    setOccupancy(occGrid, xy(validIdx, :), 0);
else
    setOccupancy(occGrid, [rows, cols], 0, 'grid'); % set unknown cells to free (0)
end
=======
=======
>>>>>>> 0fae3d5b37dd33b6ebedfcaeeaeec69db55e39af
% Convert grid indices to world [x, y] coordinates
xy = grid2world(occGrid, [rows, cols]);

% Keep only points where y <= 3 (leaving y > 3 as unknown)
validIdx = xy(:, 2) <= 3;
setOccupancy(occGrid, xy(validIdx, :), 0);

<<<<<<< HEAD
>>>>>>> 0fae3d5b37dd33b6ebedfcaeeaeec69db55e39af
=======
>>>>>>> 0fae3d5b37dd33b6ebedfcaeeaeec69db55e39af
% Visualize
figure;
show(occGrid);
