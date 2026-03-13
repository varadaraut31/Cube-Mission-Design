%% ============================================================
%% CubeSat ADCS - PD Attitude Controller Simulation
%% 3U CubeSat - Earth Observation Mission
%% Author: Varadaraut
%% ============================================================
clear; clc; close all;

fprintf('========================================\n');
fprintf(' ADCS PD Controller Simulation\n');
fprintf('========================================\n\n');

%% --- INERTIA TENSOR (3U CubeSat, diagonal approx) ---
Ixx = 0.004;   % kg.m^2
Iyy = 0.004;
Izz = 0.001;
I   = diag([Ixx, Iyy, Izz]);

%% --- CONTROLLER GAINS ---
Kp = 0.01;     % Proportional gain [Nm/rad]
Kd = 0.001;    % Derivative gain   [Nms/rad]

%% --- SIMULATION SETUP ---
dt      = 0.1;         % Time step [s]
t_end   = 300;         % Total sim time [s]
t       = 0:dt:t_end;
N       = length(t);

%% --- INITIAL CONDITIONS ---
% Initial attitude error [rad] — 10 deg slew
q_err   = zeros(3, N);
omega   = zeros(3, N);
q_err(:,1) = [10; 5; 3] * pi/180;   % Initial pointing error

%% --- DISTURBANCE TORQUES ---
T_dist  = [2.5e-7; 1.0e-7; 1.5e-7];   % [Nm]

%% --- SIMULATION LOOP ---
for i = 1:N-1
    tau_ctrl = -Kp * q_err(:,i) - Kd * omega(:,i);
    tau_total = tau_ctrl + T_dist;
    alpha     = I \ tau_total;
    omega(:,i+1)  = omega(:,i) + alpha * dt;
    q_err(:,i+1)  = q_err(:,i) + omega(:,i) * dt;
end

pointing_error = vecnorm(q_err) * 180/pi;

fprintf('Initial pointing error : %.1f deg\n', pointing_error(1));
fprintf('Settled pointing error : %.4f deg\n', pointing_error(end));
fprintf('Settling time (< 0.5 deg) : ');

settle_idx = find(pointing_error < 0.5, 1);
if ~isempty(settle_idx)
    fprintf('%.1f seconds\n', t(settle_idx));
else
    fprintf('Not settled\n');
end

%% --- PLOTS ---
figure('Position',[100,100,1200,500]);

subplot(1,2,1);
plot(t, q_err(1,:)*180/pi, 'r', 'LineWidth', 1.8); hold on;
plot(t, q_err(2,:)*180/pi, 'g', 'LineWidth', 1.8);
plot(t, q_err(3,:)*180/pi, 'b', 'LineWidth', 1.8);
yline(0.5,'k--','LineWidth',1.2); yline(-0.5,'k--','LineWidth',1.2);
xlabel('Time [s]'); ylabel('Attitude Error [deg]');
title('3-Axis Attitude Error'); grid on;
legend('Roll','Pitch','Yaw','±0.5° limit');

subplot(1,2,2);
plot(t, pointing_error, 'm-', 'LineWidth', 2.5);
yline(0.5,'r--','LineWidth',1.5);
xlabel('Time [s]'); ylabel('Total Pointing Error [deg]');
title('Total Pointing Error vs Time'); grid on;
legend('Pointing Error','0.5° Requirement');

sgtitle('CubeSat ADCS PD Controller — 500 km SSO','FontSize',13,'FontWeight','bold');
saveas(gcf, '../results/adcs_simulation.png');
fprintf('\n[DONE] ADCS simulation saved to results/adcs_simulation.png\n');
