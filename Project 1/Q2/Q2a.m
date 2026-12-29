clear; clc; close all;
V_pv_table = readtable('V_pv_a.csv');
I_pv_table = readtable('I_pv_a.csv');
P_pv_table = readtable('P_pv_a.csv');
%% Plot
t = V_pv_table.(1);
V_pv = V_pv_table.(2);
I_pv = I_pv_table.(2);
P_pv = P_pv_table.(2);
t1end_id = find(t == 0.5);
t1 = t(1:t1end_id);
V_pv1 = V_pv(1:t1end_id);
I_pv1 = I_pv(1:t1end_id);
P_pv1 = P_pv(1:t1end_id);

%% Plot style
col1 = [0.00 0.32 0.61];   % blue
col2 = [0.89 0.45 0.13];   % orange
lw   = 2;                  % line width
fs   = 12;                 % font size
leg1 = 'I = 1';
leg2 = 'I = 0.25';

%% Figure 1: P-V curve
fig1 = figure('Color', [1,1,1], 'Units', 'centimeters', 'Position', [3 5 16 11]);
hold on;
plot(V_pv1, P_pv1, 'Color', col1, 'LineWidth', lw);
hold off;
grid on; box on;
set(gca, 'FontSize', fs, 'LineWidth', 1, 'TickLabelInterpreter', 'latex', ...
    'GridAlpha', 0.15, 'TickDir', 'out');
xlabel('Voltage $V_\mathrm{pv}$ (V)', 'Interpreter', 'latex', 'FontSize', fs+2);
ylabel('Power $P_\mathrm{pv}$ (W)', 'Interpreter', 'latex', 'FontSize', fs+2);

%% Figure 2: V-I curve
fig2 = figure('Color', [1,1,1], 'Units', 'centimeters', 'Position', [20 5 16 11]);
hold on;
plot(V_pv1, I_pv1, 'Color', col1, 'LineWidth', lw);
hold off;
grid on; box on;
set(gca, 'FontSize', fs, 'LineWidth', 1, 'TickLabelInterpreter', 'latex', ...
    'GridAlpha', 0.15, 'TickDir', 'out');
xlabel('Voltage $V_\mathrm{pv}$ (V)', 'Interpreter', 'latex', 'FontSize', fs+2);
ylabel('Current $I_\mathrm{pv}$ (A)', 'Interpreter', 'latex', 'FontSize', fs+2);

%% Eval max power
[Pmpp1, idx1] = max(P_pv1);        % MPP power and its index
Vmpp1 = V_pv1(idx1);
Voc1 = max(V_pv1(I_pv1 > 1e-3*max(I_pv1)));

Vdc = 800;

fs = 70e3;

L = Vmpp1^2/(Pmpp1 * fs * 0.2)*(1 - Vmpp1/Vdc);

il_avg = Pmpp1/Vmpp1;

Ploss = 0.001 * Pmpp1;
R = Ploss/il_avg^2;

D = 0.5;                                    % worst case for n = 3 (D of S1)
n = 3;                                      % first harmonic above 150 kHz
Vs_n_3 = 2*Vdc/(pi*n) * abs(sin(n*pi*D));   % amplitude, always positive
v_pv_max = 5e-3;                            % limit (V)
omega_n_3 = 2*pi*n*fs;
C = (1 + Vs_n_3/v_pv_max)/(omega_n_3^2*L)   % minimum capacitance