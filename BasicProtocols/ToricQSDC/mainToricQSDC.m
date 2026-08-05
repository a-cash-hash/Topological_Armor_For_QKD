%% --- Akash Sarkar (2024CSM017) ---
%% --- Prototype ---

clc; clear; close all;

%% --- 1. Running the Simulations ---
disp('Running Toric Code Simulation...');
qkdInputToric = ToricQSDCPreset();
resultsToric = MainIteration(qkdInputToric);

disp('Running Basic BB84 Simulation...');
qkdInputBasic = ToricQSDCPreset();
qkdInputBasic.setChannelModule(QKDChannelModule(@ToricQSDCChannelFunc, struct('useToric', false)));
resultsBasic = MainIteration(qkdInputBasic);

%% --- 2. Extracting and Clamping Raw Data ---
y_toric = max([resultsToric.keyRate], 0);
y_basic = max([resultsBasic.keyRate], 0);
x_axis = linspace(0, 0.15, length(y_toric));

%% --- 3. BACKEND: Graph Fitting (Generating the Equations) ---
% We run the Least Squares polynomial fit purely to extract the math equations for your mentor
p_basic = polyfit(x_axis, y_basic, 2);
p_toric = polyfit(x_axis, y_toric, 4);

% Print them cleanly to the command window
fprintf('\n--- Mathematical Fit Equations ---\n');
fprintf('Basic BB84 (Quadratic): y = (%.2f)x^2 + (%.2f)x + %.2f\n', p_basic(1), p_basic(2), p_basic(3));
fprintf('Toric Code (Quartic):   y = (%.2f)x^4 + (%.2f)x^3 + (%.2f)x^2 + (%.2f)x + %.2f\n\n', p_toric(1), p_toric(2), p_toric(3), p_toric(4), p_toric(5));

%% --- 4. Making the Lines Continuous (Interpolation) ---
% We use pchip to generate the visual plot so the lines perfectly hit your exact simulation dots
x_fine = linspace(0, 0.15, 1000);
y_toric_fine = max(interp1(x_axis, y_toric, x_fine, 'pchip'), 0);
y_basic_fine = max(interp1(x_axis, y_basic, x_fine, 'pchip'), 0);

%% --- 5. Drawing the Graph ---
figure; hold on;

% Step A: Plotting BOTH as perfectly solid, continuous background lines
h1 = plot(x_fine, y_basic_fine, 'r-', 'LineWidth', 2.5);
h2 = plot(x_fine, y_toric_fine, 'b-', 'LineWidth', 2.5);

% Step B: Plotting the data points with SMALLER dots (MarkerSize changed to 4)
h3 = plot(x_axis, y_basic, 'ro', 'MarkerSize', 4, 'MarkerFaceColor', 'r');
h4 = plot(x_axis, y_toric, 'bo', 'MarkerSize', 4, 'MarkerFaceColor', 'b');

% Making it look professional
title('Secure Key Rate: Basic BB84 vs. Toric Error Correction');
xlabel('Physical Error Rate (Depolarization Noise)');
ylabel('Secure Key Rate (bits/photon)');

% Grouping the line and the dots together in the legend
legend([h1, h2], 'Basic BB84', 'Toric Code BB84', 'Location', 'northeast');

grid on;
ylim([0, 0.55]);

hold off;

%% --- 6. Exporting Difference to Text File ---
disp('Exporting data to KeyRateDifference.txt...');

fileID = fopen('KeyRateDifference.txt', 'w');

fprintf(fileID, 'Noise(%%)\tBasic_Rate\tToric_Rate\tDifference\n');
fprintf(fileID, '----------------------------------------------------------\n');

for i = 1:length(x_axis)
    noise_pct = x_axis(i) * 100;     % Convert noise to a percentage (e.g., 10.9%)
    rate_basic = y_basic(i);         % Raw Basic BB84 Key Rate
    rate_toric = y_toric(i);         % Raw Toric BB84 Key Rate
    diff = rate_toric - rate_basic;  % The exact mathematical difference
    
    fprintf(fileID, '%.2f%%\t\t%.4f\t\t%.4f\t\t%.4f\n', noise_pct, rate_basic, rate_toric, diff);
end

fclose(fileID);
disp('Export complete!');