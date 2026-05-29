function out = inversedynamic(in)
%INVERSEDYNAMIC 2D planar inverse dynamics for a 3-link chain (foot->shank->thigh)
%
% Input format: 13 x 3 numeric matrix
%   Columns = [Foot, Shank, Thigh] (your naming: foot, "knee"/leg, hip/thigh)
%
% Rows (per segment column):
%   1  m      (kg)
%   2  Izz    (kg*m^2)
%   3  ax     (m/s^2)
%   4  ay     (m/s^2)
%   5  alpha  (rad/s^2)
%   6  com_x  (m)
%   7  com_y  (m)
%   8  prox_x (m)   proximal joint position (ankle/knee/hip)
%   9  prox_y (m)
%  10  GRF_x  (N)   ONLY used for FOOT column (distal external at COP)
%  11  GRF_y  (N)
%  12  COP_x  (m)
%  13  COP_y  (m)
%
% Output: 1 x 9
%   [Fx_ankle Fy_ankle M_ankle Fx_knee Fy_knee M_knee Fx_hip Fy_hip M_hip]
%
% Sign convention:
%   +x forward, +y up, +z out of plane (CCW +)
%   Forces are forces acting ON the segment.

    validateattributes(in, {'numeric'}, {'size',[13,3]}, mfilename, 'in');

    g = 9.81;  % positive magnitude

    % ---- FOOT (distal = GRF at COP) ----
    foot = parseSeg(in(:,1));
    GRF  = [in(10,1); in(11,1)];
    COP  = [in(12,1); in(13,1)];
    Mdist = 0; % free moment at COP (if you have it, put it here)

    [Fankle, Mankle] = segID2D(foot, GRF, COP, Mdist, g);

    % ---- SHANK (distal = -ankle reaction) ----
    shank = parseSeg(in(:,2));
    % distal point for shank is its distal joint (ankle) = proximal of foot
    Pankle = foot.prox;
    [Fknee, Mknee] = segID2D(shank, -Fankle, Pankle, -Mankle, g);

    % ---- THIGH (distal = -knee reaction) ----
    thigh = parseSeg(in(:,3));
    Pknee = shank.prox;
    [Fhip, Mhip] = segID2D(thigh, -Fknee, Pknee, -Mknee, g);

    out = [Fankle.' Mankle Fknee.' Mknee Fhip.' Mhip];
end

%% ---------------- helpers ----------------

function seg = parseSeg(col)
    seg.m     = col(1);
    seg.Izz   = col(2);
    seg.a     = [col(3); col(4)];
    seg.alpha = col(5);
    seg.com   = [col(6); col(7)];
    seg.prox  = [col(8); col(9)];
end

function [Fprox, Mprox] = segID2D(seg, Fdist, Pdist, Mdist, g)
% Segment inverse dynamics in 2D about COM
% Fdist applied at Pdist, Mdist free moment about z (Nm)

    m   = seg.m;
    Izz = seg.Izz;
    acom = seg.a(:);
    alpha = seg.alpha;

    com  = seg.com(:);
    pProx = seg.prox(:);

    Fdist = Fdist(:);
    Pdist = Pdist(:);

    W = [0; -m*g];

    % Force balance: Fprox + Fdist + W = m*acom
    Fprox = m*acom - Fdist - W;

    % Moment arms from COM
    rProx = pProx - com;
    rDist = Pdist - com;

    % 2D cross product z-component
    tau = @(r,F) (r(1)*F(2) - r(2)*F(1));

    % Moment balance about COM:
    % Mprox + rProx×Fprox + Mdist + rDist×Fdist = Izz*alpha
    Mprox = Izz*alpha - tau(rProx, Fprox) - Mdist - tau(rDist, Fdist);
end