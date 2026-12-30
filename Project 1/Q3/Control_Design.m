Udc = 800;
L = 8.6677e-04;
C = 2.2500e-05;
R = 0.0446;

f = logspace(1, 5, 5000);

s = 1j*2*pi*f;

G_s = Udc./(L*s + R);

figure;
subplot(2,1,1);
semilogx(f, 20*log10(abs(G_s)), '-', 'LineWidth', 2);
grid on; ylabel('Magnitude (dB)'); legend('G_{id}', 'simplified');
subplot(2,1,2);
semilogx(f, angle(G_s)*180/pi, '-', 'LineWidth', 2);
grid on; ylabel('Phase (deg)'); xlabel('Frequency (Hz)');

fs = 70e3;
f1 = fs * 0.2;
f2 = fs * 0.1;
wc1 = 2*pi*f1;
wc2 = 2*pi*f2;
pm = 50;
phi = -180 + pm;

T1 = tand(phi + 90 + rad2deg(atan2(L*wc1, R)))/wc1;
T2 = tand(phi + 90 + rad2deg(atan2(L*wc2, R)))/wc2;
V1 = wc1*sqrt((L*wc1)^2 + R^2)/(Udc*sqrt(1 + (T1*wc1)^2));
V2 = wc2*sqrt((L*wc2)^2 + R^2)/(Udc*sqrt(1 + (T2*wc2)^2));

R_s_1 = V1*(1 + T1*s)./s;
R_s_2 = V2*(1 + T2*s)./s;
L_s_1 = G_s .* R_s_1;
L_s_2 = G_s .* R_s_2;

% Check: gain must be 1, phase margin must be 50
for k = 1:2
    if k == 1, wc = wc1; T = T1; V = V1; else, wc = wc2; T = T2; V = V2; end
    Lc = Udc/(1j*wc*L + R) * V*(1 + 1j*wc*T)/(1j*wc);
    fprintf('fc = %5.0f Hz: gain = %.3f, PM = %.1f deg, Kp = %.4f, Ki = %.0f\n', ...
        wc/(2*pi), abs(Lc), 180 + angle(Lc)*180/pi, V*T, V);
end

figure;
subplot(2,1,1);
semilogx(f, 20*log10(abs(L_s_1)), '-', 'LineWidth', 2);
grid on; ylabel('Magnitude (dB)'); legend('G_{id}', 'simplified');
subplot(2,1,2);
semilogx(f, angle(L_s_1)*180/pi, '-', 'LineWidth', 2);
grid on; ylabel('Phase (deg)'); xlabel('Frequency (Hz)');

figure;
subplot(2,1,1);
semilogx(f, 20*log10(abs(L_s_2)), '-', 'LineWidth', 2);
grid on; ylabel('Magnitude (dB)'); legend('G_{id}', 'simplified');
subplot(2,1,2);
semilogx(f, angle(L_s_2)*180/pi, '-', 'LineWidth', 2);
grid on; ylabel('Phase (deg)'); xlabel('Frequency (Hz)');


%% Outer voltage control loop, simplified (i_L = i_L*)
G_s_V = 1./(s*C);

wc3 = wc2/4;                 % 1750 Hz, based on the slower current loop
wc4 = wc2/10;                % 700 Hz
PM2 = 60;

T3 = tand(PM2)/wc3;
T4 = tand(PM2)/wc4;
V3 = wc3^2*C/sqrt(1 + (T3*wc3)^2);
V4 = wc4^2*C/sqrt(1 + (T4*wc4)^2);

R_s_3 = V3*(1 + T3*s)./s;
R_s_4 = V4*(1 + T4*s)./s;
L_s_3 = G_s_V .* R_s_3;
L_s_4 = G_s_V .* R_s_4;

% Check: gain must be 1, phase margin must be 60
for k = 1:2
    if k == 1, wc = wc3; T = T3; V = V3; else, wc = wc4; T = T4; V = V4; end
    Lc = 1/(1j*wc*C) * V*(1 + 1j*wc*T)/(1j*wc);
    fprintf('fc = %5.0f Hz: gain = %.3f, PM = %.1f deg, Kp = %.4f, Ki = %.1f\n', ...
        wc/(2*pi), abs(Lc), 180 + angle(Lc)*180/pi, V*T, V);
end

figure;
subplot(2,1,1);
semilogx(f, 20*log10(abs(L_s_3)), '-', 'LineWidth', 2);
grid on; ylabel('Magnitude (dB)'); legend('G_{id}', 'simplified');
subplot(2,1,2);
semilogx(f, angle(L_s_3)*180/pi, '-', 'LineWidth', 2);
grid on; ylabel('Phase (deg)'); xlabel('Frequency (Hz)');

figure;
subplot(2,1,1);
semilogx(f, 20*log10(abs(L_s_4)), '-', 'LineWidth', 2);
grid on; ylabel('Magnitude (dB)'); legend('G_{id}', 'simplified');
subplot(2,1,2);
semilogx(f, angle(L_s_4)*180/pi, '-', 'LineWidth', 2);
grid on; ylabel('Phase (deg)'); xlabel('Frequency (Hz)');
