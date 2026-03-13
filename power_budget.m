%% ============================================================
%% CubeSat Power Budget Analysis
%% 3U CubeSat - Earth Observation Mission (500 km SSO)
%% Author: Varadaraut
%% ============================================================
clear; clc; close all;

fprintf('========================================\n');
fprintf(' CubeSat Power Budget Analysis\n');
fprintf('========================================\n\n');

%% --- ORBITAL PARAMETERS ---
Re       = 6371e3;
mu       = 3.986e14;
h_orbit  = 500e3;
T_orbit  = 2*pi * sqrt((Re + h_orbit)^3 / mu);

eclipse_frac = 0.35;
t_sun   = (1 - eclipse_frac) * T_orbit;
t_ecl   = eclipse_frac * T_orbit;

fprintf('Orbital Period     : %.1f minutes\n', T_orbit/60);
fprintf('Eclipse Duration   : %.1f minutes\n', t_ecl/60);
fprintf('Sunlit Duration    : %.1f minutes\n\n', t_sun/60);

%% --- POWER GENERATION ---
A_solar     = 0.08;
eta_cell    = 0.28;
I_solar     = 1367;
cos_theta   = 0.85;
eta_loss    = 0.90;
P_generated = A_solar * eta_cell * I_solar * cos_theta * eta_loss;
fprintf('Generated Power (sunlit) : %.2f W\n', P_generated);

%% --- POWER CONSUMPTION ---
subsystems = {'OBC', 'ADCS Reaction Wheels', 'ADCS Magnetorquers', ...
              'S-band Transmitter', 'UHF Receiver', 'Payload Camera', ...
              'EPS Housekeeping', 'Thermal Heaters'};
peak_power = [1.5, 3.0, 0.8, 5.0, 0.5, 4.0, 0.5, 2.0];
duty_cycle = [1.0, 1.0, 0.5, 0.2, 1.0, 0.2, 1.0, 0.3];
avg_power  = peak_power .* duty_cycle;

fprintf('\n--- Power Consumption Budget ---\n');
fprintf('%-28s %8s %8s %10s\n', 'Subsystem', 'Peak(W)', 'DC(%)', 'Avg(W)');
fprintf('%s\n', repmat('-', 58, 1));
for i = 1:length(subsystems)
    fprintf('%-28s %8.1f %8.0f %10.2f\n', subsystems{i}, peak_power(i), duty_cycle(i)*100, avg_power(i));
end
fprintf('%s\n', repmat('-', 58, 1));
fprintf('%-28s %8.1f %8s %10.2f\n', 'TOTAL', sum(peak_power), '---', sum(avg_power));

P_avg = sum(avg_power);

%% --- BATTERY SIZING ---
E_eclipse    = P_avg * (t_ecl / 3600);
DoD_design   = 0.20;
bat_capacity = E_eclipse / DoD_design;

fprintf('\n--- Battery Sizing ---\n');
fprintf('Energy required during eclipse : %.2f Wh\n', E_eclipse);
fprintf('Battery capacity (at 20%% DoD)  : %.2f Wh\n', bat_capacity);
fprintf('Selected battery capacity       : 10 Wh\n');
fprintf('Actual DoD                      : %.1f%%\n', E_eclipse/10*100);

%% --- SIMULATION ---
t = 0:1:T_orbit;
solar_power = zeros(size(t));
solar_power(t > t_ecl) = P_generated;
net_power  = solar_power - P_avg;
bat_cap_J  = 10 * 3600;
bat_energy = bat_cap_J*0.5 + cumtrapz(t, net_power);
bat_energy = min(max(bat_energy, 0), bat_cap_J);
bat_SoC    = 100 * bat_energy / bat_cap_J;

%% --- PLOT ---
figure('Position', [100, 100, 1200, 500]);

subplot(1,2,1);
area(t/60, solar_power, 'FaceColor', [1,0.85,0.1], 'EdgeColor','none','FaceAlpha',0.6);
hold on;
plot(t/60, P_avg*ones(size(t)), 'r--', 'LineWidth', 2);
xline(t_ecl/60, 'k:', 'LineWidth', 1.5);
xlabel('Time [min]'); ylabel('Power [W]');
title('Power Profile over One Orbit');
legend('Generated Power','Avg Consumption');
grid on; ylim([0 30]);

subplot(1,2,2);
plot(t/60, bat_SoC, 'b-', 'LineWidth', 2.5);
hold on;
yline(20, 'r--', 'LineWidth', 1.5);
xlabel('Time [min]'); ylabel('Battery SoC [%]');
title('Battery State of Charge'); ylim([0 110]); grid on;

sgtitle('CubeSat EPS Analysis — 500 km SSO','FontSize',14,'FontWeight','bold');
saveas(gcf, '../results/power_analysis.png');
fprintf('\n[DONE] Power analysis saved to results/power_analysis.png\n');
