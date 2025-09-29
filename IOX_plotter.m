

%%Code to import data into new variable
hrData = struct;
filename = '/Users/julianmaldonado/Documents/MATLAB/IOX Data Analysis/Physiology_Validation/wt1.ecgr_1.iox.txt';
hrData.allData = readtable(filename);

%Create separate objects for each trial
noname1_rows = find(strcmp(hrData.allData.Var7, 'Noname #1'));
trial1_data = hrData.allData(noname1_rows(1):noname1_rows(2)-1, :);
trial1table = trial1_data

noname2_rows = find(strcmp(hrData.allData.Var7, 'Noname #2'));
trial2_data = hrData.allData(noname2_rows(1):noname2_rows(2)-1, :);
trial2table = trial2_data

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

% For average normalized HR, find the common time range across all trials
minTime = inf;
maxTime = -inf;

for i = 1:5
    fieldName = sprintf('trial%d', i);
    minTime = min(minTime, min(allTrialsData.(fieldName).time_seconds));
    maxTime = max(maxTime, max(allTrialsData.(fieldName).time_seconds));
end

% Create a common time vector (interpolate to 1-second intervals)
commonTime = (ceil(minTime):floor(maxTime))';

% Initialize matrix to store interpolated normalized HR for all trials
normalizedHR_matrix = NaN(length(commonTime), 5);

% Interpolate each trial to the common time vector
for i = 1:5
    fieldName = sprintf('trial%d', i);
    
    % Interpolate normalized HR to common time points
    normalizedHR_matrix(:, i) = interp1(allTrialsData.(fieldName).time_seconds, ...
                                       allTrialsData.(fieldName).normalized_HR, ...
                                       commonTime, 'linear');
end

% Calculate average across trials (ignoring NaN values)
avgNormalizedHR = mean(normalizedHR_matrix, 2, 'omitnan');

% Add to structure
allTrialsData.average.time_seconds = commonTime;
allTrialsData.average.normalized_HR = avgNormalizedHR;
allTrialsData.average.num_trials_per_timepoint = sum(~isnan(normalizedHR_matrix), 2);

fprintf('Average data created with %d time points\n', length(commonTime));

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
title('Normalized Heart Rate vs Time - All Trials');
legend('show', 'Location', 'best');
grid on;
hold off;

theme('light');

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
title('Heart Rate vs Time - All Trials');
legend('show', 'Location', 'best');
grid on;
hold off;

theme('light');

% %create a data structure to contain raw and processed heart rate data
% hrData.raw = hrData.allData{:, 20};
% hrData.timeRaw = hrData.allData{:, 5};
% 
% % Convert to numeric seconds
% hrData.timeNumerical = seconds(hrData.timeRaw);
% 
% % Find rows where EITHER variable has NaN
% valid_indices = ~isnan(hrData.raw) & ~isnan(hrData.timeNumerical);
% 
% % Keep only valid data
% hrData.raw = hrData.raw(valid_indices);
% hrData.timeNumerical = hrData.timeNumerical(valid_indices);
% 
% %Create sub-array of smoothed HR data
% hrData.smoothed = movmean(hrData.raw,3);
% 
% %Create plot
% clf 
% hold on 
% plot(hrData.timeNumerical, hrData.smoothed,'b', 'LineWidth', 2) 
% xlim([min(hrData.timeNumerical), max(hrData.timeNumerical)]) 
% ylim([min(550), max(700)])
% 
% %Axis titles
% title('Total Experiment')
% xlabel('Time (seconds)')
% ylabel('Heart Rate (bpm)')
% 
% %Stimulus delivery label
% xline(120, 'k-', 'LineWidth', 3)
% 
% theme('light');
% 
% %export fig as a PNG file
% exportgraphics(gcf, 'Total_Experiment.png', 'Resolution', 300)
% 
% %vectorize file for publication
% exportgraphics(gcf, 'Total_Experiment.pdf', 'ContentType', 'vector')
