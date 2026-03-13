%% ============================================================
%% CubeSat S-band Communication Link Budget
%% Author: Varadaraut
%% ============================================================
clear; clc; close all;

fprintf('========================================\n');
fprintf(' S-band Downlink Link Budget\n');
fprintf('========================================\n\n');

c  = 3e8;
k  = 1.38e-23;
Re = 6371e3;

%% --- PARAMETERS ---
f_down  = 2.2e9;
h       = 500e3;
el_min  = 5;
el_rad  = el_min * pi/180;
rho_max = sqrt((Re+h)^2 - Re^2*cos(el_rad)^2) - Re*sin(el_rad);
lambda  = c / f_down;

P_tx_dBW  = 10*log10(1.0);
G_tx_dBi  = 2.0;
EIRP_dBW  = P_tx_dBW + G_tx_dBi - 0.5;

FSPL_dB   = 20*log10(4*pi*rho_max/lambda);
L_atm     = 2.0;

G_rx_dBi  = 26.0;
T_sys     = 150;
R_data    = 1e6;

P_rx_dBW  = EIRP_dBW - FSPL_dB - L_atm + G_rx_dBi;
N0_dBW    = 10*log10(k * T_sys);
Nb_dBW    = N0_dBW + 10*log10(R_data);
Eb_N0_dB  = P_rx_dBW - Nb_dBW;
Eb_N0_req = 9.6;
link_margin = Eb_N0_dB - Eb_N0_req;

fprintf('Slant Range (worst case)  : %.0f km\n', rho_max/1000);
fprintf('EIRP                      : %.1f dBW\n', EIRP_dBW);
fprintf('Free Space Path Loss      : %.1f dB\n', FSPL_dB);
fprintf('Received Power            : %.1f dBW\n', P_rx_dBW);
fprintf('Eb/N0 Achieved            : %.1f dB\n', Eb_N0_dB);
fprintf('Eb/N0 Required (BPSK)     : %.1f dB\n', Eb_N0_req);
fprintf('*** LINK MARGIN           : %.1f dB ***\n', link_margin);
if link_margin >= 3
    fprintf('STATUS: LINK CLOSED ✓\n');
end

%% --- LINK MARGIN vs ELEVATION ANGLE ---
el_range = 5:1:90;
LM = zeros(size(el_range));
for idx = 1:length(el_range)
    el_r = el_range(idx)*pi/180;
    rho  = sqrt((Re+h)^2 - Re^2*cos(el_r)^2) - Re*sin(el_r);
    fspl = 20*log10(4*pi*rho/lambda);
    pr   = EIRP_dBW - fspl - L_atm + G_rx_dBi;
    LM(idx) = pr - Nb_dBW - Eb_N0_req;
end

figure('Position',[100,100,800,450]);
plot(el_range, LM, 'b-', 'LineWidth', 2.5); hold on;
yline(3, 'r--', 'LineWidth', 1.5);
fill([el_range, fliplr(el_range)], [LM, zeros(size(LM))], 'b', 'FaceAlpha', 0.15, 'EdgeColor','none');
xlabel('Elevation Angle [deg]'); ylabel('Link Margin [dB]');
title('S-band Downlink Margin vs Elevation Angle');
legend('Link Margin','3 dB threshold'); grid on;
saveas(gcf, '../results/link_budget.png');
fprintf('\n[DONE] Link budget plot saved to results/link_budget.png\n');
