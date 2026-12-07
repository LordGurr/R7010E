function [globalPoints, numValid] = localToGlobalPointCloud(poseStart, poseEnd, angleIncrement, rangeMin, rangeMax, ranges, scanTime)
    % poseStart / poseEnd : [x y yaw] at the first / last beam of the scan
    %                       (e.g. odom at scan stamp and at stamp + scanTime)
    % scanTime            : duration of one full sweep [s] (LaserScan.scan_time)
    % angleMin            : angle of first beam (LaserScan.angle_min), default 0
    %
    % Returns fixed-size N-by-2 matrix; invalid beams are NaN.

    if nargin < 8, angleMin = 0; end

    r = double(ranges(:));
    n = numel(r);

    % --- validity ---
    valid = isfinite(r) & (r >= rangeMin) & (r <= rangeMax);
    r(~valid) = NaN;

    % --- beam angles in sensor frame ---
    angles = angleMin + (0:n-1)' * angleIncrement;
    localX = r .* cos(angles);
    localY = r .* sin(angles);

    % --- per-beam pose interpolation (the actual fix) ---
    if n > 1
        alpha = (0:n-1)' / (n-1);          % 0 at first beam, 1 at last beam
    else
        alpha = 0;
    end

    dYaw = atan2(sin(poseEnd(3) - poseStart(3)), ...
                 cos(poseEnd(3) - poseStart(3)));   % wrapped yaw difference
    yawI = poseStart(3) + alpha * dYaw;
    xI   = poseStart(1) + alpha * (poseEnd(1) - poseStart(1));
    yI   = poseStart(2) + alpha * (poseEnd(2) - poseStart(2));

    % --- element-wise rotation using each beam's own yaw ---
    c = cos(yawI);
    s = sin(yawI);
    globalX = xI + c .* localX - s .* localY;
    globalY = yI + s .* localX + c .* localY;

    globalPoints = [globalX, globalY];
    invalid = globalPoints(:,1) == 0 & globalPoints(:,2) == 0;
    globalPoints(invalid,:) = NaN;
    numValid = 360-sum(invalid);
end