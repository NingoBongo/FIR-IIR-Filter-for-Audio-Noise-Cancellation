%% Comparative Analysis of FIR and IIR Digital Filters for Audio Noise Reduction
% MATLAB project - Manipal Institute of Technology
% Team:
%   Shreyas         - 240929042
%   Sherwin         - 240929204
%   Aswanth Rishi   - 240929270
% Faculty: Maithri M
%
% HOW TO RUN:
% 1. Place your noisy speech recording in the current MATLAB folder and name
%    it "noisy_speech.wav", OR select an audio file when prompted.
% 2. Run this script.
% 3. The script displays the time-domain and frequency-domain comparisons
%    and saves the filtered audio files in the current folder.
%
% REQUIREMENT:
% Signal Processing Toolbox is recommended (fir1, butter, freqz).
%
% IMPORTANT:
% The plots in the report/presentation are supplied experimental results.
% This script is a reproducible implementation template. Set the filter
% order/cutoff below to the exact values used in your experiment if known.

clear; close all; clc;

%% 1. User settings
audioFile = 'noisy_speech.wav';  % Change this filename if required
firOrder  = 100;                 % FIR filter order
iirOrder  = 6;                   % IIR Butterworth filter order
cutoffHz  = 3400;                % Low-pass cutoff frequency in Hz

%% 2. Load noisy speech
if isfile(audioFile)
    [x, Fs] = audioread(audioFile);
else
    fprintf('File "%s" was not found. Please select a noisy speech audio file.\n', audioFile);
    [file, path] = uigetfile({'*.wav;*.mp3;*.m4a;*.flac', ...
        'Audio files (*.wav, *.mp3, *.m4a, *.flac)'}, ...
        'Select noisy speech recording');
    if isequal(file, 0)
        error('No audio file selected. Add noisy_speech.wav or select an audio file.');
    end
    [x, Fs] = audioread(fullfile(path, file));
end

% Convert stereo to mono for a simple single-channel comparison
if size(x, 2) > 1
    x = mean(x, 2);
end
x = x(:);

% Remove DC offset
x = x - mean(x);

% Validate cutoff frequency
if cutoffHz <= 0 || cutoffHz >= Fs/2
    error('cutoffHz must be greater than 0 and less than Nyquist frequency Fs/2.');
end

t = (0:length(x)-1)' / Fs;
fprintf('\nAudio loaded: %d samples, Fs = %.0f Hz, duration = %.2f s\n', ...
    length(x), Fs, length(x)/Fs);

%% 3. Design FIR low-pass filter
% Window-based FIR design using a Hamming window
bFIR = fir1(firOrder, cutoffHz/(Fs/2), 'low', hamming(firOrder+1));
aFIR = 1;

%% 4. Design IIR low-pass filter
% Butterworth IIR design
[bIIR, aIIR] = butter(iirOrder, cutoffHz/(Fs/2), 'low');

%% 5. Filter the noisy speech
% filter() applies causal filtering. Initial transient behaviour may appear
% at the beginning of each output.
yFIR = filter(bFIR, aFIR, x);
yIIR = filter(bIIR, aIIR, x);

%% 6. Time-domain comparison
figure('Name', 'Time-domain comparison', 'Color', 'w');

subplot(3,1,1);
plot(t, x, 'Color', [0.15 0.55 0.20]);
grid on;
title('Original noisy speech input');
xlabel('Time (s)');
ylabel('Amplitude');

subplot(3,1,2);
plot(t, yFIR, 'Color', [0.90 0.35 0.10]);
grid on;
title('FIR filtered output');
xlabel('Time (s)');
ylabel('Amplitude');

subplot(3,1,3);
plot(t, yIIR, 'Color', [0.10 0.45 0.85]);
grid on;
title('IIR filtered output');
xlabel('Time (s)');
ylabel('Amplitude');

%% 7. Frequency-domain comparison
% FFT magnitude, expressed relative to the maximum magnitude of the
% original noisy input. A small epsilon avoids log10(0).
N = length(x);
nFFT = 2^nextpow2(N);

X    = fft(x, nFFT);
XFIR = fft(yFIR, nFFT);
XIIR = fft(yIIR, nFFT);

nHalf = floor(nFFT/2) + 1;
f = (0:nHalf-1)' * Fs/nFFT;

magX    = abs(X(1:nHalf));
magFIR  = abs(XFIR(1:nHalf));
magIIR  = abs(XIIR(1:nHalf));

reference = max(magX) + eps;
epsValue = 1e-12;

XdB   = 20*log10(magX/reference + epsValue);
FIRdB = 20*log10(magFIR/reference + epsValue);
IIRdB = 20*log10(magIIR/reference + epsValue);

figure('Name', 'Frequency-domain comparison', 'Color', 'w');
plot(f, XdB, 'Color', [0.10 0.65 0.20], 'LineWidth', 0.8);
hold on;
plot(f, FIRdB, 'Color', [0.95 0.30 0.12], 'LineWidth', 0.9);
plot(f, IIRdB, 'Color', [1.00 0.68 0.05], 'LineWidth', 0.9);
grid on;
xlabel('Frequency (Hz)');
ylabel('Magnitude (dB, relative to noisy input peak)');
title('Noisy speech input vs FIR and IIR outputs');
legend('Original noisy input', 'FIR output', 'IIR output', ...
    'Location', 'northeast');
xlim([0 Fs/2]);
ylim([-100 5]);

%% 8. Display filter frequency responses
figure('Name', 'Filter frequency responses', 'Color', 'w');
[HFIR, fFIR] = freqz(bFIR, aFIR, 2048, Fs);
[HIIR, fIIR] = freqz(bIIR, aIIR, 2048, Fs);

plot(fFIR, 20*log10(abs(HFIR)+eps), 'LineWidth', 1.2);
hold on;
plot(fIIR, 20*log10(abs(HIIR)+eps), 'LineWidth', 1.2);
grid on;
xlabel('Frequency (Hz)');
ylabel('Magnitude (dB)');
title('Designed FIR and IIR filter responses');
legend('FIR Hamming-window filter', 'IIR Butterworth filter');
xlim([0 Fs/2]);

%% 9. Basic numerical comparison
% These values describe output level, not a true SNR improvement unless
% clean reference speech is available.
rmsInput = rms(x);
rmsFIR   = rms(yFIR);
rmsIIR   = rms(yIIR);

fprintf('\n--- RMS level comparison ---\n');
fprintf('Noisy input RMS : %.6f\n', rmsInput);
fprintf('FIR output RMS  : %.6f\n', rmsFIR);
fprintf('IIR output RMS  : %.6f\n', rmsIIR);
fprintf('\nFIR order = %d; IIR order = %d; cutoff = %.1f Hz\n', ...
    firOrder, iirOrder, cutoffHz);

%% 10. Save filtered audio
% Normalize only if necessary to prevent clipping in the output files.
if max(abs(yFIR)) > 1
    yFIRsave = yFIR / max(abs(yFIR));
else
    yFIRsave = yFIR;
end

if max(abs(yIIR)) > 1
    yIIRsave = yIIR / max(abs(yIIR));
else
    yIIRsave = yIIR;
end

audiowrite('FIR_filtered_output.wav', yFIRsave, Fs);
audiowrite('IIR_filtered_output.wav', yIIRsave, Fs);

fprintf('\nSaved files:\n');
fprintf('  FIR_filtered_output.wav\n');
fprintf('  IIR_filtered_output.wav\n');
fprintf('\nProject script completed successfully.\n');
