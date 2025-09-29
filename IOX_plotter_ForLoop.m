% File names for each experiment
filenames = {'e5_1.ecgr_1.iox.txt', 'e10_4.ecgr_1.iox.txt', 'wt1.ecgr_1.iox.txt'};
basePath = '/Users/julianmaldonado/Documents/MATLAB/IOX Data Analysis/Physiology_Validation/';

% Initialize storage for all experiments
allExperimentsData = cell(3,1);

% Process each experiment
for exp = 1:3
    fprintf('Processing experiment %d: %s\n', exp, filenames{exp});
    
    %%Code to import data into new variable
    hrData = struct;
    filename = fullfile(basePath, filenames{exp});
    hrData.allData = readtable(filename);

    %Create separate objects for each trial
    noname1_rows = find(strcmp(hrData.allData.Var7, 'Noname #1'));
    trial1_data = hrData.allData(noname1_rows(1):noname1_rows(2)-1, :);
    trial1table = trial1_data;

    noname2_rows = find(strcmp(hrData.allData.Var7, 'Noname #2'));
    trial2_data = hrData.allData(noname2_rows(1):noname2_rows(2)-1, :);
    trial2table = trial2_data;

    noname3_rows = find(strcmp(hrData.allData.Var7, 'Noname #3'));
    trial3_data = hrData.allData(noname3_rows(1):noname3_rows(2)-1, :);

    noname4_rows = find(strcmp(hrData.allData.Var7, 'Noname #4'));
    trial4_data = hrData.allData(noname4_rows(1):noname4_rows(2)-1, :);

    noname5_rows = find(strcmp(hrData.allData.Var7, 'Noname #5'));
    trial5_data = hrData.allData(noname5_rows(1):noname5_rows(2)-1, :);

    % Initialize cell array to store all processed data
    processedTrials = cell(5,1);

    % List of your trial datasets
    trialNames = {'trial1_data', 'trial2_data', 'trial3_data', 'trial4_data', 'trial5_data'};

    for i = 1:5
        % Get current trial data
        currentTrial = eval(trialNames{i});
        
        % Create a data structure to contain raw and processed heart rate data
        hrData_temp = struct();
        hrData_temp.raw = currentTrial{:, 20};
        hrData_temp.timeRaw = currentTrial{:, 5};
        
        % Convert to numeric seconds
        hrData_temp.timeNumerical = seconds(hrData_temp.timeRaw);
        
        % Find rows where EITHER variable has NaN
        valid_indices = ~isnan(hrData_temp.raw) & ~isnan(hrData_temp.timeNumerical);
        
        % Keep only valid data
        hrData_temp.raw = hrData_temp.raw(valid_indices);
        hrData_temp.timeNumerical = hrData_temp.timeNumerical(valid_indices);
        
        % Create sub-array of smoothed HR data
        hrData_temp.smoothed = movmean(hrData_temp.raw, 3);
        
        % Store in cell array
        processedTrials{i} = hrData_temp;
        
        fprintf('Processed trial %d\n', i);
    end

    % For Normalized HR, initialize data structure for all trials
    allTrialsData = struct();

    for i = 1:5
        % Get current trial data
        currentTrial = processedTrials{i};
        
        % Find baseline period (0-100 seconds)
        baseline_indices = currentTrial.timeNumerical >= 0 & currentTrial.timeNumerical <= 100;
        
        % Calculate baseline average heart rate
        baseline_HR = mean(currentTrial.raw(baseline_indices), 'omitnan');
        
        % Initialize normalized HR array with NaNs
        normalized_HR = NaN(size(currentTrial.raw));
        
        % Calculate normalized heart rate (raw HR / baseline HR)
        normalized_HR = currentTrial.raw / baseline_HR;
        
        % Store in structure
        fieldName = sprintf('trial%d', i);
        allTrialsData.(fieldName).time_seconds = currentTrial.timeNumerical;
        allTrialsData.(fieldName).raw_HR = currentTrial.raw;
        allTrialsData.(fieldName).normalized_HR = normalized_HR;
        allTrialsData.(fieldName).baseline_HR = baseline_HR; % Store baseline for reference
        
        fprintf('Trial %d: Baseline HR = %.2f, Data points = %d\n', i, baseline_HR, length(currentTrial.raw));
    end

    % MODIFIED: Find shortest trial length within this experiment
    minLength = inf;
    for i = 1:5
        fieldName = sprintf('trial%d', i);
        minLength = min(minLength, length(allTrialsData.(fieldName).normalized_HR));
    end
    
    fprintf('Shortest trial in experiment %d: %d data points\n', exp, minLength);
    
    % MODIFIED: Trim all trials to shortest length and create matrix
    normalizedHR_matrix = NaN(minLength, 5);
    
    for i = 1:5
        fieldName = sprintf('trial%d', i);
        % Simply trim to minLength instead of interpolating
        normalizedHR_matrix(:, i) = allTrialsData.(fieldName).normalized_HR(1:minLength);
    end
    
    % Use common time from first trial (trimmed)
    commonTime = allTrialsData.trial1.time_seconds(1:minLength);
    
    % Calculate average across trials (ignoring NaN values)
    avgNormalizedHR = mean(normalizedHR_matrix, 2, 'omitnan');

    % Add to structure
    allTrialsData.average.time_seconds = commonTime;
    allTrialsData.average.normalized_HR = avgNormalizedHR;
    allTrialsData.average.num_trials_per_timepoint = sum(~isnan(normalizedHR_matrix), 2);

    fprintf('Average data created with %d time points\n', minLength);

    % Store this experiment's data
    allExperimentsData{exp} = allTrialsData;
    
    % Plot individual experiment - Normalized HR
    figure;
    hold on;

    % Define black color progression (light to dark)
    blackColors = [0.5 0.5 0.5]; % Very dark gray/black

    % Plot individual trials
    for i = 1:5
        fieldName = sprintf('trial%d', i);
        plot(allTrialsData.(fieldName).time_seconds, ...
             allTrialsData.(fieldName).normalized_HR, ...
             'Color', blackColors, 'LineWidth', 1, ...
             'DisplayName', sprintf('Trial %d', i));
    end

    % Plot average with 2x thickness
    plot(allTrialsData.average.time_seconds, ...
         allTrialsData.average.normalized_HR, ...
         'Color', [1 0 0], 'LineWidth', 3, ...
         'DisplayName', 'Average');

    % Add stimulus delivery line
    xline(120, '--b', 'LineWidth', 2, 'DisplayName', 'Stimulus Delivery');

    % Add labels and formatting
    xlabel('Time (seconds)');
    ylabel('Normalized Heart Rate');
    title(sprintf('Normalized Heart Rate vs Time - %s', filenames{exp}));
    xlim([0 600]);
    legend('show', 'Location', 'best');
    grid on;
    hold off;
    theme('light');

    % Plot individual experiment - Smoothed HR
    figure;
    hold on;

    % Define red color progression (light to dark)
    redColors = [1 0.8 0.8;    % Light red
                 1 0.6 0.6;    % 
                 1 0.4 0.4;    % 
                 1 0.2 0.2;    % 
                 0.8 0 0];     % Dark red

    % Plot each trial
    for i = 1:5
        plot(processedTrials{i}.timeNumerical, processedTrials{i}.smoothed, ...
             'Color', redColors(i,:), 'LineWidth', 1.5, ...
             'DisplayName', sprintf('Trial %d', i));
    end

    % Add vertical line at 120s for stimulus delivery
    xline(120, '--b', 'LineWidth', 2, 'DisplayName', 'Stimulus Delivery');

    % Add labels and formatting
    xlabel('Time (seconds)');
    ylabel('Heart Rate (smoothed)');
    title(sprintf('Heart Rate vs Time - %s', filenames{exp}));
    xlim([0 600]);
    legend('show', 'Location', 'best');
    grid on;
    hold off;
    theme('light');
end

%% MODIFIED: Create overall plots across all experiments

% First, find the shortest average length across all 3 experiments
minAvgLength = inf;
for exp = 1:3
    minAvgLength = min(minAvgLength, length(allExperimentsData{exp}.average.normalized_HR));
end

fprintf('Shortest experiment average length: %d data points\n', minAvgLength);

% Create matrix with experiment averages (trimmed to shortest)
expAverages_matrix = NaN(minAvgLength, 3);
for exp = 1:3
    expAverages_matrix(:, exp) = allExperimentsData{exp}.average.normalized_HR(1:minAvgLength);
end

% Use common time from first experiment (trimmed)
commonTime = allExperimentsData{1}.average.time_seconds(1:minAvgLength);

% MODIFIED: Calculate overall statistics using 3 experiment averages
overallMean = mean(expAverages_matrix, 2, 'omitnan');  % Mean of 3 experiment averages
overallStd = std(expAverages_matrix, 0, 2, 'omitnan'); % SD of 3 experiment averages
overallSE = overallStd ./ sqrt(3);  % SE with n=3 (number of experiments)
overallMedian = median(expAverages_matrix, 2, 'omitnan');
overallMAD = mad(expAverages_matrix, 1, 2); % Median absolute deviation

% Plot with Standard Deviation
figure;
hold on;

% Plot shaded area for standard deviation
upper_std = overallMean + overallStd;
lower_std = overallMean - overallStd;
fill([commonTime; flipud(commonTime)], ...
     [upper_std; flipud(lower_std)], ...
     [0.7 0.7 0.7], 'FaceAlpha', 0.3, 'EdgeColor', 'none', ...
     'DisplayName', '±1 SD');

% Plot mean line
plot(commonTime, overallMean, 'k-', 'LineWidth', 3, ...
     'DisplayName', 'Mean of Experiments');

% Add stimulus delivery line
xline(120, '--b', 'LineWidth', 2, 'DisplayName', 'Stimulus Delivery');

xlabel('Time (seconds)');
ylabel('Normalized Heart Rate');
title('Overall Normalized HR - Mean ± SD (n=3 experiments)');
xlim([0 600]);
legend('show', 'Location', 'best');
grid on;
hold off;
theme('light');

% Plot with Standard Error
figure;
hold on;

% Plot shaded area for standard error
upper_se = overallMean + overallSE;
lower_se = overallMean - overallSE;
fill([commonTime; flipud(commonTime)], ...
     [upper_se; flipud(lower_se)], ...
     [0.7 0.7 0.7], 'FaceAlpha', 0.3, 'EdgeColor', 'none', ...
     'DisplayName', '±1 SE');

% Plot mean line
plot(commonTime, overallMean, 'k-', 'LineWidth', 3, ...
     'DisplayName', 'Mean of Experiments');

% Add stimulus delivery line
xline(120, '--b', 'LineWidth', 2, 'DisplayName', 'Stimulus Delivery');

xlabel('Time (seconds)');
ylabel('Normalized Heart Rate');
title('Overall Normalized HR - Mean ± SE (n=3 experiments)');
xlim([0 600]);
legend('show', 'Location', 'best');
grid on;
hold off;
theme('light');

% Plot with Median ± Median Absolute Deviation
figure;
hold on;

% Plot shaded area for median absolute deviation
upper_mad = overallMedian + overallMAD;
lower_mad = overallMedian - overallMAD;
fill([commonTime; flipud(commonTime)], ...
     [upper_mad; flipud(lower_mad)], ...
     [0.7 0.7 0.7], 'FaceAlpha', 0.3, 'EdgeColor', 'none', ...
     'DisplayName', '±1 MAD');

% Plot median line
plot(commonTime, overallMedian, 'k-', 'LineWidth', 3, ...
     'DisplayName', 'Median of Experiments');

% Add stimulus delivery line
xline(120, '--b', 'LineWidth', 2, 'DisplayName', 'Stimulus Delivery');

xlabel('Time (seconds)');
ylabel('Normalized Heart Rate');
title('Overall Normalized HR - Median ± MAD (n=3 experiments)');
xlim([0 600]);
legend('show', 'Location', 'best');
grid on;
hold off;
theme('light');

%% Additional plot: All 15 individual trials with experiment-specific colors + overall average

% Collect all individual trials (for visualization)
allTrials = [];
allTrialData = {};
trialCount = 0;

for exp = 1:3
    currentData = allExperimentsData{exp};
    for trial = 1:5
        trialCount = trialCount + 1;
        fieldName = sprintf('trial%d', trial);
        allTrialData{trialCount} = currentData.(fieldName);
    end
end

% Find the shortest trial length across all 15 trials
minLengthAll = inf;
for i = 1:15
    minLengthAll = min(minLengthAll, length(allTrialData{i}.normalized_HR));
end

fprintf('Shortest trial length across all trials: %d data points\n', minLengthAll);

% Trim all trials to the shortest length
allTrials_matrix = NaN(minLengthAll, 15);
commonTimeAll = allTrialData{1}.time_seconds(1:minLengthAll);

for i = 1:15
    allTrials_matrix(:, i) = allTrialData{i}.normalized_HR(1:minLengthAll);
end

figure;
hold on;

% Define color progressions for each experiment
% Red shades for WT1 (experiment 3)
redColors = [1 0.8 0.8; 1 0.6 0.6; 1 0.4 0.4; 1 0.2 0.2; 0.8 0 0];

% Green shades for E10-4 (experiment 2) 
greenColors = [0.8 1 0.8; 0.6 1 0.6; 0.4 1 0.4; 0.2 1 0.2; 0 0.8 0];

% Blue shades for E5-1 (experiment 1)
blueColors = [0.8 0.8 1; 0.6 0.6 1; 0.4 0.4 1; 0.2 0.2 1; 0 0 0.8];

% Plot all 15 individual trials with experiment-specific colors
trialCount = 0;
for exp = 1:3
    for trial = 1:5
        trialCount = trialCount + 1;
        
        % Select color based on experiment
        if exp == 1  % E5-1 (blue)
            color = blueColors(trial, :);
            expName = 'E5-1';
        elseif exp == 2  % E10-4 (green)
            color = greenColors(trial, :);
            expName = 'E10-4';
        else  % exp == 3, WT1 (red)
            color = redColors(trial, :);
            expName = 'WT1';
        end
        
        % Plot individual trial (narrower traces)
        plot(commonTimeAll, allTrials_matrix(:, trialCount), ...
             'Color', color, 'LineWidth', 0.8, ...
             'DisplayName', sprintf('%s Trial %d', expName, trial));
    end
end

% MODIFIED: Plot overall average (mean of 3 experiment averages, not 15 trials)
% Need to trim to match the visualization time
minPlotLength = min(minLengthAll, length(overallMean));
plot(commonTimeAll(1:minPlotLength), overallMean(1:minPlotLength), 'k-', 'LineWidth', 3, ...
     'DisplayName', 'Overall Average (n=3 exp)');

% Add stimulus delivery line
xline(120, '--k', 'LineWidth', 2, 'DisplayName', 'Stimulus Delivery');

% Add labels and formatting
xlabel('Time (seconds)');
ylabel('Normalized Heart Rate');
title('All Individual Trials by Experiment + Overall Average');
xlim([0 600]);
legend('show', 'Location', 'best');
grid on;
hold off;
theme('light');

fprintf('Analysis complete! Created individual plots for each experiment and overall summary plots.\n');
fprintf('Overall statistics now calculated from n=3 experiment averages instead of n=15 trials.\n');