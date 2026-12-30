clear; clc; close all;

%% Parameters
Udc = 800;
L   = 8.6677e-04;
C   = 2.2500e-05;
R   = 0.0446;
fs  = 70e3;                        % switching frequency (Hz)
f   = logspace(1, 5, 5000);
s   = 1j*2*pi*f;

%% (d) Current controllers, simplified plant
G_s = Udc./(L*s + R);
wc1 = 2*pi*fs/5;                   % 14 kHz
wc2 = 2*pi*fs/10;                  % 7 kHz
pm  = 50;
phi = -180 + pm;

T1 = tand(phi + 90 + rad2deg(atan2(L*wc1, R)))/wc1;
T2 = tand(phi + 90 + rad2deg(atan2(L*wc2, R)))/wc2;
V1 = wc1*sqrt((L*wc1)^2 + R^2)/(Udc*sqrt(1 + (T1*wc1)^2));
V2 = wc2*sqrt((L*wc2)^2 + R^2)/(Udc*sqrt(1 + (T2*wc2)^2));

L_s_1 = G_s .* V1.*(1 + T1*s)./s;
L_s_2 = G_s .* V2.*(1 + T2*s)./s;

%% (f) Voltage controllers, current loop neglected (i_L = i_L*)
PM2 = 60;
wc3 = wc2/4;                       % 1750 Hz
wc4 = wc2/10;                      % 700 Hz

T3 = tand(PM2)/wc3;
T4 = tand(PM2)/wc4;
V3 = wc3^2*C/sqrt(1 + (T3*wc3)^2);
V4 = wc4^2*C/sqrt(1 + (T4*wc4)^2);

R_s_3 = V3*(1 + T3*s)./s;
R_s_4 = V4*(1 + T4*s)./s;

%% (g) Voltage controllers including the closed current loop
% Closed current loop (7 kHz design):
%   Ti(s) = V2*Udc*(1 + T2*s) / (L*s^2 + (R + V2*T2*Udc)*s + V2*Udc)
Ti = V2*Udc*(1 + T2*s) ./ (L*s.^2 + (R + V2*T2*Udc)*s + V2*Udc);
P  = Ti ./ (s*C);                  % new plant v_pv/i_L*

wcv = [wc3, wc4];
T_g = zeros(1, 2);
V_g = zeros(1, 2);
for k = 1:2
    wc = wcv(k);

    % angles of numerator and denominator of Ti (degrees)
    a_num = rad2deg(atan2(V2*Udc*T2*wc, V2*Udc));
    a_den = rad2deg(atan2((R + V2*T2*Udc)*wc, V2*Udc - L*wc^2));

    % magnitudes of numerator and denominator of Ti
    m_num = sqrt((V2*Udc)^2 + (V2*Udc*T2*wc)^2);
    m_den = sqrt((V2*Udc - L*wc^2)^2 + ((R + V2*T2*Udc)*wc)^2);

    T_g(k) = tand(PM2 - a_num + a_den)/wc;
    V_g(k) = wc^2*C * m_den/m_num / sqrt(1 + (T_g(k)*wc)^2);
end

R_s_5 = V_g(1)*(1 + T_g(1)*s)./s;  % 1750 Hz
R_s_6 = V_g(2)*(1 + T_g(2)*s)./s;  % 700 Hz

%% Check of design (g): gain must be 1, phase margin must be 60
for k = 1:2
    sc = 1j*wcv(k);
    Tc = V2*Udc*(1 + T2*sc)/(L*sc^2 + (R + V2*T2*Udc)*sc + V2*Udc);
    Lc = V_g(k)*(1 + T_g(k)*sc)/sc * Tc/(sc*C);
    fprintf('(g) fc = %4.0f Hz: gain = %.3f, PM = %.1f deg, T = %.4g, Kp = %.4f, Ki = %.1f\n', ...
        wcv(k)/(2*pi), abs(Lc), 180 + rad2deg(angle(Lc)), T_g(k), V_g(k)*T_g(k), V_g(k));
end

%% Bode plots
col1 = [0.00 0.32 0.61];           % blue
col2 = [0.89 0.45 0.13];           % orange
lw   = 2;
dB   = @(x) 20*log10(abs(x));
ph   = @(x) rad2deg(unwrap(angle(x)));

% Figure 1: open current loops
figure('Color', 'w');
subplot(2,1,1);
semilogx(f, dB(L_s_1), 'Color', col1, 'LineWidth', lw); hold on;
semilogx(f, dB(L_s_2), 'Color', col2, 'LineWidth', lw);
plot([f(1) f(end)], [0 0], 'k--');
grid on; ylabel('Magnitude (dB)'); title('Open current loop');
legend('f_c = 14 kHz', 'f_c = 7 kHz');
subplot(2,1,2);
semilogx(f, ph(L_s_1), 'Color', col1, 'LineWidth', lw); hold on;
semilogx(f, ph(L_s_2), 'Color', col2, 'LineWidth', lw);
plot([f(1) f(end)], [-130 -130], 'k--');
grid on; ylabel('Phase (deg)'); xlabel('Frequency (Hz)');

% Figure 2: closed current loop, compared with the assumption Ti = 1
figure('Color', 'w');
subplot(2,1,1);
semilogx(f, dB(Ti), 'Color', col1, 'LineWidth', lw); hold on;
plot([f(1) f(end)], [0 0], 'k--');
plot([1750 1750], [-25 5], ':', 'Color', col2, 'LineWidth', lw);
plot([700 700], [-25 5], ':', 'Color', col2, 'LineWidth', lw);
ylim([-25 5]);
grid on; ylabel('Magnitude (dB)'); title('Closed current loop T_i(s), 7 kHz design');
legend('T_i(s)', 'assumption in (f): T_i = 1', '700 Hz and 1750 Hz', 'Location', 'southwest');
subplot(2,1,2);
semilogx(f, ph(Ti), 'Color', col1, 'LineWidth', lw); hold on;
plot([f(1) f(end)], [0 0], 'k--');
grid on; ylabel('Phase (deg)'); xlabel('Frequency (Hz)');

% Figures 3 and 4: open voltage loop, controllers (f) and (g) on the new plant
Rf = {R_s_3, R_s_4};
Rg = {R_s_5, R_s_6};
fcv = [1750, 700];
for k = 1:2
    figure('Color', 'w');
    subplot(2,1,1);
    semilogx(f, dB(Rf{k}.*P), 'Color', col2, 'LineWidth', lw); hold on;
    semilogx(f, dB(Rg{k}.*P), 'Color', col1, 'LineWidth', lw);
    plot([f(1) f(end)], [0 0], 'k--');
    plot([fcv(k) fcv(k)], [-40 40], 'k:');
    xlim([100 2e4]); ylim([-40 40]);
    grid on; ylabel('Magnitude (dB)');
    title(sprintf('Open voltage loop, f_c = %d Hz', fcv(k)));
    legend('controller (f)', 'controller (g)');
    subplot(2,1,2);
    semilogx(f, ph(Rf{k}.*P), 'Color', col2, 'LineWidth', lw); hold on;
    semilogx(f, ph(Rg{k}.*P), 'Color', col1, 'LineWidth', lw);
    plot([f(1) f(end)], [-120 -120], 'k--');
    plot([fcv(k) fcv(k)], [-200 -90], 'k:');
    xlim([100 2e4]); ylim([-200 -90]);
    grid on; ylabel('Phase (deg)'); xlabel('Frequency (Hz)');
end