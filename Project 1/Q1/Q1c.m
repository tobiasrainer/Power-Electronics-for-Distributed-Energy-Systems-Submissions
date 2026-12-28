clear; clc; close all;
V_pv_table = readtable('V_pv_c.csv');
I_pv_table = readtable('I_pv_c.csv');
P_pv_table = readtable('P_pv_c.csv');
%% Plot I = 1 t = 0 to 0.5
t = V_pv_table.(1);
V_pv = V_pv_table.(2);
I_pv = I_pv_table.(2);
P_pv = P_pv_table.(2);
t1end_id = find(t == 0.5);
t2end_id = find(t == 1);
t1 = t(1:t1end_id);
t2 = t((t1end_id+1):t2end_id);
V_pv1 = V_pv(1:t1end_id);
V_pv2 = V_pv((t1end_id+1):t2end_id);
I_pv1 = I_pv(1:t1end_id);
I_pv2 = I_pv((t1end_id+1):t2end_id);
P_pv1 = P_pv(1:t1end_id);
P_pv2 = P_pv((t1end_id+1):t2end_id);
%% Find Maximum Voltage
%% MPP of batch 1 (I = 1)
[Pmpp1, idx1] = max(P_pv1);        % MPP power and its index
Vmpp1 = V_pv1(idx1);               % MPP voltage

%% Batch 2 (I = 0.2) operated at the batch 1 MPP voltage
[dV, idx2] = min(abs(V_pv2 - Vmpp1));   % closest voltage sample
V2_at_Vmpp1 = V_pv2(idx2);
P2_at_Vmpp1 = P_pv2(idx2);              % <-- the power you want

%% True MPP of batch 2, for comparison
[Pmpp2, idx2_mpp] = max(P_pv2);
Vmpp2 = V_pv2(idx2_mpp);
P_loss = Pmpp2 - P2_at_Vmpp1;

fprintf('Batch 1 MPP:           %.3f W at %.3f V\n', Pmpp1, Vmpp1);
fprintf('Batch 2 at that V:     %.3f W at %.3f V (dV = %.2g V)\n', P2_at_Vmpp1, V2_at_Vmpp1, dV);
fprintf('Batch 2 true MPP:      %.3f W at %.3f V\n', Pmpp2, Vmpp2);
fprintf('Loss without tracking: %.3f W (%.2f %%)\n', P_loss, 100*P_loss/Pmpp2);
%% Plot style
col1 = [0.00 0.32 0.61];   % blue
col2 = [0.89 0.45 0.13];   % orange
lw   = 2;                  % line width
fs   = 12;                 % font size
leg1 = 'I = 1';
leg2 = 'I = 0.2';

%% Figure 1: P-V curve
fig1 = figure('Color', [1,1,1], 'Units', 'centimeters', 'Position', [3 5 16 11]);
hold on;
plot(V_pv1, P_pv1, 'Color', col1, 'LineWidth', lw);
plot(V_pv2, P_pv2, 'Color', col2, 'LineWidth', lw);
xline(Vmpp1, '--k', '$V_\mathrm{MPP}(I = 1)$', 'Interpreter', 'latex', 'FontSize', fs, ...
    'LineWidth', 1.5, 'LabelOrientation', 'aligned', ...
    'LabelVerticalAlignment', 'middle', 'HandleVisibility', 'off');
hold off;
grid on; box on;
set(gca, 'FontSize', fs, 'LineWidth', 1, 'TickLabelInterpreter', 'latex', ...
    'GridAlpha', 0.15, 'TickDir', 'out');
xlabel('Voltage $V_\mathrm{pv}$ (V)', 'Interpreter', 'latex', 'FontSize', fs+2);
ylabel('Power $P_\mathrm{pv}$ (W)', 'Interpreter', 'latex', 'FontSize', fs+2);
legend({leg1, leg2}, 'Interpreter', 'latex', 'FontSize', fs, 'Location', 'best');

%% Export to TikZ
cleanfigure('handle', fig1);   % removes points you can't see, makes the file smaller
matlab2tikz('PV_curve_c.tikz', 'figurehandle', fig1, ...
    'width', '\figwidth', 'height', '\figheight', 'showInfo', false);

%% Figure 2: V-I curve
fig2 = figure('Color', [1,1,1], 'Units', 'centimeters', 'Position', [20 5 16 11]);
hold on;
plot(V_pv1, I_pv1, 'Color', col1, 'LineWidth', lw);
plot(V_pv2, I_pv2, 'Color', col2, 'LineWidth', lw);
xline(Vmpp1, '--k', '$V_\mathrm{MPP}(I = 1)$', 'Interpreter', 'latex', 'FontSize', fs, ...
    'LineWidth', 1.5, 'LabelOrientation', 'aligned', ...
    'LabelVerticalAlignment', 'middle', 'HandleVisibility', 'off');
hold off;
grid on; box on;
set(gca, 'FontSize', fs, 'LineWidth', 1, 'TickLabelInterpreter', 'latex', ...
    'GridAlpha', 0.15, 'TickDir', 'out');
xlabel('Voltage $V_\mathrm{pv}$ (V)', 'Interpreter', 'latex', 'FontSize', fs+2);
ylabel('Current $I_\mathrm{pv}$ (A)', 'Interpreter', 'latex', 'FontSize', fs+2);
legend({leg1, leg2}, 'Interpreter', 'latex', 'FontSize', fs, 'Location', 'best');

%% Export Figure 2 with TickZ
cleanfigure('handle', fig2);
matlab2tikz('VI_curve_c.tikz', 'figurehandle', fig2, ...
    'width', '\figwidth', 'height', '\figheight', 'showInfo', false);