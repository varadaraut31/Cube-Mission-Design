%% ============================================================
%% CubeSat Orbital Mechanics & Coverage Analysis
%% Author: Varadaraut
%% ============================================================
clear; clc; close all;

fprintf('========================================\n');
fprintf(' Orbital Mechanics & Coverage Analysis\n');
fprintf('========================================\n\n');

%% --- CONSTANTS ---
mu   = 3.986e14;    % [m^3/s^2]
Re   = 6371e3;      % [m]
J2   = 1.08263e-3;  % Earth oblateness

%% --- ORBITAL ELEMENTS ---
h_orb = 500e3;           % Altitude [m]
a     = Re + h_orb;      % Semi-major axis [m]
e     = 0;               % Eccentricity (circular)
inc   = 97.4 * pi/180;   % Inclination [rad] (SSO)

T     = 2*pi * sqrt(a^3/mu);         % Period [s]
V_orb = sqrt(mu/a);                   % Orbital velocity [m/s]
n     = 2*pi/T;                       % Mean motion [rad/s]

%% --- J2 PRECESSION (SSO condition) ---
RAAN_dot = -1.5 * n * J2 * (Re/a)^2 * cos(inc) / (1-e^2)^2;
fprintf('RAAN precession rate : %.4f deg/day\n', RAAN_dot*180/pi * 86400);
fprintf('Earth rotation rate  : %.4f deg/day\n', 360/365.25);
fprintf('SSO condition met    : %s\n\n', ...
    string(abs(RAAN_dot*180/pi*86400 - 360/365.25) < 0.05));

%% --- KEY PARAMETERS ---
FOV_half   = 5 * pi/180;
swath      = 2 * h_orb * tan(FOV_half);
GSD        = 15e-6 / 500e-3 * h_orb;
passes_day = 86400 / T;

fprintf('--- Orbital Parameters ---\n');
fprintf('Altitude           : %d km\n', h_orb/1000);
fprintf('Orbital Velocity   : %.2f km/s\n', V_orb/1000);
fprintf('Orbital Period     : %.1f min\n', T/60);
fprintf('Passes per day     : %.1f\n', passes_day);
fprintf('Swath Width        : %.1f km\n', swath/1000);
fprintf('Ground Sampling Distance : %.1f m\n', GSD);

%% --- GROUND TRACK SIMULATION (1 day) ---
t_sim  = 0:30:86400;
theta  = n * t_sim;
RAAN0  = 166 * pi/180;
omega_E= 7.2921e-5;       % Earth rotation [rad/s]

lat = asin(sin(inc) .* sin(theta)) * 180/pi;
lon = (RAAN0 + atan2(cos(inc).*sin(theta), cos(theta)) - omega_E*t_sim) * 180/pi;
lon = mod(lon + 180, 360) - 180;

%% --- PLOTS ---
figure('Position',[50,50,1400,500]);

% Ground track
subplot(1,2,1);
scatter(lon, lat, 2, t_sim/3600, 'filled');
colorbar; colormap(jet);
xlabel('Longitude [deg]'); ylabel('Latitude [deg]');
title('CubeSat Ground Track (1 Day)');
grid on; xlim([-180 180]); ylim([-90 90]);
hold on;
% India region box
rectangle('Position',[67,5,30,30],'EdgeColor','r','LineWidth',2);
text(68,7,'India','Color','r','FontWeight','bold','FontSize',10);

% Coverage area
subplot(1,2,2);
lat_bins = -90:2:90;
lat_counts = histc(lat, lat_bins);
bar(lat_bins, lat_counts, 'FaceColor', [0.2 0.5 0.8], 'EdgeColor','none');
xlabel('Latitude [deg]'); ylabel('Pass count');
title('Coverage Distribution by Latitude');
grid on;
xline(12.97,'r--','LineWidth',1.5,'Label','Bengaluru GS');

sgtitle('Orbital Analysis — 500 km SSO, i=97.4°','FontSize',13,'FontWeight','bold');
saveas(gcf, '../results/ground_track.png');
fprintf('\n[DONE] Ground track saved to results/ground_track.png\n');
