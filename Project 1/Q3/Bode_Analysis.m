L = 8.6677e-04;
C = 2.2500e-05;
R = 0.0446;
Vdc = 800;
Vmpp1 = 709.3;
D = Vmpp1/Vdc;
fs = 70e3;

f = logspace(1, 5, 5000);          % 10 Hz to 100 kHz
s = 1j*2*pi*f;
N = s.^2*L*C + s*R*C + 1;

Gid = s*C*Vdc ./ N;
Gvd = Vdc ./ N;
Gib = s*C*D ./ N;
Gvb = D ./ N;
Gid_simple = Vdc ./ (s*L + R);     % for question (c)

figure;
subplot(2,1,1);
semilogx(f, 20*log10(abs(Gid)), f, 20*log10(abs(Gid_simple)), '--', 'LineWidth', 2);
grid on; ylabel('Magnitude (dB)'); legend('G_{id}', 'simplified');
subplot(2,1,2);
semilogx(f, angle(Gid)*180/pi, f, angle(Gid_simple)*180/pi, '--', 'LineWidth', 2);
grid on; ylabel('Phase (deg)'); xlabel('Frequency (Hz)');

PM = 50;
for fc = [fs/10, fs/5]
    wc     = 2*pi*fc;
    phi_G  = -atan2(wc*L, R);                 % plant phase (rad)
    phi_PI = (-180 + PM)*pi/180 - phi_G;      % required PI phase (rad)
    Kp = cos(phi_PI)*sqrt((wc*L)^2 + R^2)/Vdc;
    Ki = -wc*Kp*tan(phi_PI);
    fprintf('fc = %.0f Hz: Kp = %.4f, Ki = %.0f\n', fc, Kp, Ki);
end