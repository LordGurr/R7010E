function globalPoints  = localToGlobalPointCloud(position, yaw, angleIncrement, rangeMin, rangeMax, ranges)
    % Returns a fixed-size N-by-2 matrix (N = numel(ranges)).
    % Invalid beams (NaN, Inf, out of range) are set to NaN instead of removed.
    
    robotX = position(1);
    robotY = position(2);
    
    r = double(ranges(:));
    n = numel(r);
    
    
    
    angles = (0:n-1)' * angleIncrement;
    
    valid = isfinite(r) & (r >= rangeMin) & (r <= rangeMax);
    r(~valid) = NaN;
    
    localX = r .* cos(angles);
    localY = r .* sin(angles);
    
    globalX = robotX + cos(yaw)*localX - sin(yaw)*localY;
    globalY = robotY + sin(yaw)*localX + cos(yaw)*localY;
    
    globalPoints = [globalX, globalY];   % n-by-2, fixed size
    invalid = globalPoints(:,1) == 0 & globalPoints(:,2) == 0;
    globalPoints(invalid,:) = NaN;
end