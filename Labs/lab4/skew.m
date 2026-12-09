function [corrected, theta, score0, scoreBest, nSeg] = derotateScan(prevPts, currPts, currPosition, dYaw, maxAngleDeg)
% Translation-invariant slip estimate from local edge directions.
%
%   prevPts, currPts : 360x2 [x y] world space
%   currPosition     : [x y] centre of rotation
%   maxAngleDeg      : search range +/- this (e.g. 5)
%
%   theta     : estimated rotation of currPts relative to prevPts (rad); correction is -theta
%   score0    : direction agreement with no correction (debug)
%   scoreBest : direction agreement at best angle (debug)
%   nSeg      : number of segments used from the current scan (debug)

    corrected = currPts;
    theta = 0;  score0 = 0;  scoreBest = 0;  nSeg = 0;
    if (abs(dYaw) < 0.01)
        return
    end
    p0 = double(currPosition(1:2)');
    P  = double(prevPts);
    C  = double(currPts);

    K  = 3;                 % segment spans K steps (suppresses point noise)
    nB = 720;               % histogram bins over 180 deg (0.25 deg each)

    [angP, wP, nP] = segAngles(P, K);
    [angC, wC, nC] = segAngles(C, K);
    nSeg = nC;
    if nP < 10 || nC < 10
        return;
    end

    % Smoothed, normalised direction histogram of the previous scan
    H = zeros(nB,1);
    for i = 1:nP
        b = mod(round(angP(i)/pi*nB), nB) + 1;
        H(b) = H(b) + wP(i);
    end
    sig = 4;  hw = 12;                      % 1 deg sigma
    g = zeros(2*hw+1,1);
    for k = -hw:hw
        g(k+hw+1) = exp(-0.5*(k/sig)^2);
    end
    Hs = zeros(nB,1);
    for b = 1:nB
        acc = 0;
        for k = -hw:hw
            bb = mod(b-1+k, nB) + 1;
            acc = acc + g(k+hw+1)*H(bb);
        end
        Hs(b) = acc;
    end
    Hs = Hs / max(sum(wP), eps);

    % Scan candidate rotations of the current scan
    maxA  = maxAngleDeg*pi/180;
    nG    = 201;
    stepG = 2*maxA/(nG-1);
    sc    = zeros(nG,1);
    for j = 1:nG
        phi = -maxA + (j-1)*stepG;
        s = 0;
        for i = 1:nC
            a = mod(angC(i) - phi, pi);
            b = mod(round(a/pi*nB), nB) + 1;
            s = s + wC(i)*Hs(b);
        end
        sc(j) = s / max(sum(wC), eps);
    end

    [scoreBest, jb] = max(sc);
    score0 = sc(round((nG+1)/2));           % phi = 0 (grid centre)
    phi = -maxA + (jb-1)*stepG;

    % Parabolic sub-step refinement
    if jb > 1 && jb < nG
        y1 = sc(jb-1);  y2 = sc(jb);  y3 = sc(jb+1);
        den = y1 - 2*y2 + y3;
        if den < 0
            phi = phi + 0.5*(y1 - y3)/den*stepG;
        end
    end

    % Apply only if it is a clear improvement
    if scoreBest <= 1.05*score0
        return;
    end

    theta = phi;                            % current is rotated by +phi vs previous
    c = cos(-phi);  s = sin(-phi);          % correction = -phi
    rx = C(:,1) - p0(1);
    ry = C(:,2) - p0(2);
    corrected(:,1) = c*rx - s*ry + p0(1);
    corrected(:,2) = s*rx + c*ry + p0(2);
end

function [ang, w, n] = segAngles(P, K)
% Direction (mod pi) and length of segments spanning K consecutive points.
% Segments across range jumps or NaNs are rejected.
    N = size(P,1);
    d = zeros(N-1,1);
    for i = 1:N-1
        d(i) = hypot(P(i+1,1)-P(i,1), P(i+1,2)-P(i,2));   % NaN if invalid
    end
    ok = isfinite(d);
    if any(ok)
        dm = median(d(ok));
    else
        dm = 0;
    end
    lim = 2.5*dm;

    ang = zeros(N,1);  w = zeros(N,1);  n = 0;
    for i = 1:N-K
        seg = d(i:i+K-1);
        if all(isfinite(seg)) && max(seg) < lim
            dx = P(i+K,1) - P(i,1);
            dy = P(i+K,2) - P(i,2);
            L  = hypot(dx, dy);
            if L > 0
                n = n + 1;
                ang(n) = mod(atan2(dy,dx), pi);
                w(n)   = L;
            end
        end
    end
    ang = ang(1:n);  w = w(1:n);
end