% File names for each experiment
filenames = {'e11_2.ecgr_1.iox.txt', 'e11-4.ecgr_1.iox.txt'};
basePath = '/Users/julianmaldonado/Documents/MATLAB/IOX Data Analysis/Physiology_Validation/';

% Initialize storage for processed trials
allProcessedTrials = cell(2,1); % Store processedTrials for each experiment

% Process each experiment
for exp = 1:2
    fprintf('Processing experiment %d: %s\n', exp, filenames{exp});
    
    %%Code to import data into new variable
    hrData = struct;
    filename = fullfile(basePath, filenames{exp});
    hrData.allData = readtable(filename);

    %Create separate objects for each trial
    if exp == 2 && contains(filenames{exp}, 'e11-4')
        % For e11-4.ecgr_1.iox.txt, skip Noname #1 and use Noname #2-6
        fprintf('Skipping Noname #1 for %s\n', filenames{exp});
        
        noname2_rows = find(strcmp(hrData.allData.Var7, 'Noname #2'));
        trial1_data = hrData.allData(noname2_rows(1):noname2_rows(2)-1, :); % Use #2 as trial1
        
        noname3_rows = find(strcmp(hrData.allData.Var7, 'Noname #3'));
        trial2_data = hrData.allData(noname3_rows(1):noname3_rows(2)-1, :); % Use #3 as trial2
        
        noname4_rows = find(strcmp(hrData.allData.Var7, 'Noname #4'));
        trial3_data = hrData.allData(noname4_rows(1):noname4_rows(2)-1, :); % Use #4 as trial3
        
        noname5_rows = find(strcmp(hrData.allData.Var7, 'Noname #5'));
        trial4_data = hrData.allData(noname5_rows(1):noname5_rows(2)-1, :); % Use #5 as trial4
        
        noname6_rows = find(strcmp(hrData.allData.Var7, 'Noname #6'));
        trial5_data = hrData.allData(noname6_rows(1):noname6_rows(2)-1, :); % Use #6 as trial5
        
    else
        % Normal processing for other experiments (Noname #1-5)
        noname1_rows = find(strcmp(hrData.allData.Var7, 'Noname #1'));
        trial1_data = hrData.allData(noname1_rows(1):noname1_rows(2)-1, :);
        
        noname2_rows = find(strcmp(hrData.allData.Var7, 'Noname #2'));
        trial2_data = hrData.allData(noname2_rows(1):noname2_rows(2)-1, :);
        
        noname3_rows = find(strcmp(hrData.allData.Var7, 'Noname #3'));
        trial3_data = hrData.allData(noname3_rows(1):noname3_rows(2)-1, :);
        
        noname4_rows = find(strcmp(hrData.allData.Var7, 'Noname #4'));
        trial4_data = hrData.allData(noname4_rows(1):noname4_rows(2)-1, :);
        
        noname5_rows = find(strcmp(hrData.allData.Var7, 'Noname #5'));
        trial5_data = hrData.allData(noname5_rows(1):noname5_rows(2)-1, :);
    end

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
        
        % CRITICAL: Trim to 600 seconds (don't interpolate)
        time_indices_600s = hrData_temp.timeNumerical <= 600;
        hrData_temp.raw = hrData_temp.raw(time_indices_600s);
        hrData_temp.timeNumerical = hrData_temp.timeNumerical(time_indices_600s);
        
        % Create sub-array of smoothed HR data
        hrData_temp.smoothed = movmean(hrData_temp.raw, 3);
        
        % Calculate normalized HR (baseline 0-100s)
        baseline_indices = hrData_temp.timeNumerical >= 0 & hrData_temp.timeNumerical <= 100;
        baseline_HR = mean(hrData_temp.raw(baseline_indices), 'omitnan');
        hrData_temp.normalized = hrData_temp.raw / baseline_HR;
        hrData_temp.baseline_HR = baseline_HR;
        
        % Store in cell array
        processedTrials{i} = hrData_temp;
        
        fprintf('Processed trial %d - %d data points (trimmed to 600s), baseline HR: %.2f\n', i, length(hrData_temp.raw), baseline_HR);
    end

    % Store processedTrials for this experiment
    allProcessedTrials{exp} = processedTrials;
end

%% Plot Pre-treatment vs Post-treatment Trials

% Define colors for each experiment
exp1_color = [0 0.4 0.8];  % Blue for e11_2
exp2_color = [0.8 0.4 0];  % Orange for e11-4

% Create pre-treatment plot (Average of Trials 1 and 2)
figure;
hold on;

for exp = 1:2
    processedTrials = allProcessedTrials{exp};
    
    if exp == 1
        color_base = exp1_color;
        exp_name = 'e11_2';
    else
        color_base = exp2_color;
        exp_name = 'e11-4';
    end
    
    % Find common time points for trials 1 and 2 (use shorter trial)
    minLength_12 = min(length(processedTrials{1}.timeNumerical), length(processedTrials{2}.timeNumerical));
    
    % Trim both trials to same length and average
    trial1_trimmed = processedTrials{1}.smoothed(1:minLength_12);
    trial2_trimmed = processedTrials{2}.smoothed(1:minLength_12);
    avgSmoothed_12 = (trial1_trimmed + trial2_trimmed) / 2;
    commonTime_12 = processedTrials{1}.timeNumerical(1:minLength_12);
    
    plot(commonTime_12, avgSmoothed_12, ...
         'Color', color_base, 'LineWidth', 2.5, ...
         'DisplayName', sprintf('%s Avg (Trials 1&2)', exp_name));
end

% Add stimulus delivery line
xline(120, '--b', 'LineWidth', 2, 'DisplayName', 'Stimulus Delivery');

xlabel('Time (seconds)');
ylabel('Heart Rate (smoothed)');
title('Pre-treatment Average (Trials 1 & 2) - Smoothed HR vs Time');
xlim([0 600]);
ylim([200 700]);
legend('show', 'Location', 'best');
grid on;
hold off;
theme('light');

% Create post-treatment plot (Average of Trials 4 and 5)
figure;
hold on;

for exp = 1:2
    processedTrials = allProcessedTrials{exp};
    
    if exp == 1
        color_base = exp1_color;
        exp_name = 'e11_2';
    else
        color_base = exp2_color;
        exp_name = 'e11-4';
    end
    
    % Find common time points for trials 4 and 5 (use shorter trial)
    minLength_45 = min(length(processedTrials{4}.timeNumerical), length(processedTrials{5}.timeNumerical));
    
    % Trim both trials to same length and average
    trial4_trimmed = processedTrials{4}.smoothed(1:minLength_45);
    trial5_trimmed = processedTrials{5}.smoothed(1:minLength_45);
    avgSmoothed_45 = (trial4_trimmed + trial5_trimmed) / 2;
    commonTime_45 = processedTrials{4}.timeNumerical(1:minLength_45);
    
    plot(commonTime_45, avgSmoothed_45, ...
         'Color', color_base, 'LineWidth', 2.5, ...
         'DisplayName', sprintf('%s Avg (Trials 4&5)', exp_name));
end

% Add stimulus delivery line
xline(120, '--b', 'LineWidth', 2, 'DisplayName', 'Stimulus Delivery');

xlabel('Time (seconds)');
ylabel('Heart Rate (smoothed)');
title('Post-treatment Average (Trials 4 & 5) - Smoothed HR vs Time');
xlim([0 600]);
ylim([200 700]);
legend('show', 'Location', 'best');
grid on;
hold off;
theme('light');

%% Plot Pre-treatment vs Post-treatment Trials - NORMALIZED HR

% Create pre-treatment normalized HR plot (Average of Trials 1 and 2)
figure;
hold on;

for exp = 1:2
    processedTrials = allProcessedTrials{exp};
    
    if exp == 1
        color_base = exp1_color;
        exp_name = 'e11_2';
    else
        color_base = exp2_color;
        exp_name = 'e11-4';
    end
    
    % Find common time points for trials 1 and 2 (use shorter trial)
    minLength_12 = min(length(processedTrials{1}.timeNumerical), length(processedTrials{2}.timeNumerical));
    
    % Trim both trials to same length and average
    trial1_norm_trimmed = processedTrials{1}.normalized(1:minLength_12);
    trial2_norm_trimmed = processedTrials{2}.normalized(1:minLength_12);
    avgNormalized_12 = (trial1_norm_trimmed + trial2_norm_trimmed) / 2;
    commonTime_12 = processedTrials{1}.timeNumerical(1:minLength_12);
    
    plot(commonTime_12, avgNormalized_12, ...
         'Color', color_base, 'LineWidth', 2.5, ...
         'DisplayName', sprintf('%s Avg (Trials 1&2)', exp_name));
end

% Add stimulus delivery line
xline(120, '--b', 'LineWidth', 2, 'DisplayName', 'Stimulus Delivery');

xlabel('Time (seconds)');
ylabel('Normalized Heart Rate');
title('Pre-treatment Average (Trials 1 & 2) - Normalized HR vs Time');
xlim([0 600]);
ylim([0.3 1.1]);
legend('show', 'Location', 'best');
grid on;
hold off;
theme('light');

% Create post-treatment normalized HR plot (Average of Trials 4 and 5)
figure;
hold on;

for exp = 1:2
    processedTrials = allProcessedTrials{exp};
    
    if exp == 1
        color_base = exp1_color;
        exp_name = 'e11_2';
    else
        color_base = exp2_color;
        exp_name = 'e11-4';
    end
    
    % Find common time points for trials 4 and 5 (use shorter trial)
    minLength_45 = min(length(processedTrials{4}.timeNumerical), length(processedTrials{5}.timeNumerical));
    
    % Trim both trials to same length and average
    trial4_norm_trimmed = processedTrials{4}.normalized(1:minLength_45);
    trial5_norm_trimmed = processedTrials{5}.normalized(1:minLength_45);
    avgNormalized_45 = (trial4_norm_trimmed + trial5_norm_trimmed) / 2;
    commonTime_45 = processedTrials{4}.timeNumerical(1:minLength_45);
    
    plot(commonTime_45, avgNormalized_45, ...
         'Color', color_base, 'LineWidth', 2.5, ...
         'DisplayName', sprintf('%s Avg (Trials 4&5)', exp_name));
end

% Add stimulus delivery line
xline(120, '--b', 'LineWidth', 2, 'DisplayName', 'Stimulus Delivery');

xlabel('Time (seconds)');
ylabel('Normalized Heart Rate');
title('Post-treatment Average (Trials 4 & 5) - Normalized HR vs Time');
xlim([0 600]);
ylim([0.3 1.1]);
legend('show', 'Location', 'best');
grid on;
hold off;
theme('light');

%% Bar plots for minimum heart rate in 120-150s window

% Initialize storage for minimum HR values
minHR_data = struct();
minHR_data.pre = [];  % Trials 1&2 from both mice
minHR_data.post = []; % Trials 4&5 from both mice
minHR_data.pre_labels = {};
minHR_data.post_labels = {};

% Calculate minimum HR in 120-150s window for each trial
for exp = 1:2
    processedTrials = allProcessedTrials{exp};
    
    if exp == 1
        exp_name = 'e11_2';
    else
        exp_name = 'e11-4';
    end
    
    % Pre-treatment trials (1 & 2)
    for trial = [1, 2]
        % Find indices for 120-150s window
        time_window = processedTrials{trial}.timeNumerical >= 120 & processedTrials{trial}.timeNumerical <= 150;
        
        if any(time_window)
            minHR = min(processedTrials{trial}.smoothed(time_window));
            minHR_data.pre(end+1) = minHR;
            minHR_data.pre_labels{end+1} = sprintf('%s T%d', exp_name, trial);
        end
    end
    
    % Post-treatment trials (4 & 5)
    for trial = [4, 5]
        % Find indices for 120-150s window
        time_window = processedTrials{trial}.timeNumerical >= 120 & processedTrials{trial}.timeNumerical <= 150;
        
        if any(time_window)
            minHR = min(processedTrials{trial}.smoothed(time_window));
            minHR_data.post(end+1) = minHR;
            minHR_data.post_labels{end+1} = sprintf('%s T%d', exp_name, trial);
        end
    end
end

% Calculate means and individual values for bar plot
mean_pre = mean(minHR_data.pre);
mean_post = mean(minHR_data.post);

% Create bar plot
figure;
hold on;

% Create bar plot with means
bar_data = [mean_pre, mean_post];
bar_labels = {'Pre-treatment\n(Trials 1&2)', 'Post-treatment\n(Trials 4&5)'};

b = bar(bar_data, 'FaceColor', [0.7 0.7 0.7], 'EdgeColor', 'black', 'LineWidth', 1.5);

% Add individual data points
x_pre = 1 + 0.15 * randn(1, length(minHR_data.pre));  % Add some jitter
x_post = 2 + 0.15 * randn(1, length(minHR_data.post)); % Add some jitter

scatter(x_pre, minHR_data.pre, 80, 'ko', 'filled', 'MarkerEdgeColor', 'black', 'LineWidth', 1);
scatter(x_post, minHR_data.post, 80, 'ko', 'filled', 'MarkerEdgeColor', 'black', 'LineWidth', 1);

% Add error bars (standard error)
se_pre = std(minHR_data.pre) / sqrt(length(minHR_data.pre));
se_post = std(minHR_data.post) / sqrt(length(minHR_data.post));

errorbar([1, 2], bar_data, [se_pre, se_post], 'k', 'LineStyle', 'none', 'LineWidth', 2, 'CapSize', 10);

% Formatting
set(gca, 'XTickLabel', bar_labels);
xlabel('Treatment Period');
ylabel('Minimum Heart Rate (120-150s window)');
title('Minimum Heart Rate Response to Stimulus (120-150s)');
ylim([200 700]);
grid on;

% Add text labels for individual points
for i = 1:length(minHR_data.pre)
    text(x_pre(i), minHR_data.pre(i) + 10, minHR_data.pre_labels{i}, ...
         'HorizontalAlignment', 'center', 'FontSize', 8, 'Rotation', 45);
end

for i = 1:length(minHR_data.post)
    text(x_post(i), minHR_data.post(i) + 10, minHR_data.post_labels{i}, ...
         'HorizontalAlignment', 'center', 'FontSize', 8, 'Rotation', 45);
end

hold off;
theme('light');

%% Bar plots for minimum heart rate in 120-150s window (UPDATED)

% Initialize storage for minimum HR values
minHR_data = struct();
minHR_data.pre = [];  % Trials 1&2 from both mice
minHR_data.post = []; % Trials 4&5 from both mice

% Calculate minimum HR in 120-150s window for each trial
for exp = 1:2
    processedTrials = allProcessedTrials{exp};
    
    % Pre-treatment trials (1 & 2)
    for trial = [1, 2]
        % Find indices for 120-150s window
        time_window = processedTrials{trial}.timeNumerical >= 120 & processedTrials{trial}.timeNumerical <= 150;
        
        if any(time_window)
            minHR = min(processedTrials{trial}.smoothed(time_window));
            minHR_data.pre(end+1) = minHR;
        end
    end
    
    % Post-treatment trials (4 & 5)
    for trial = [4, 5]
        % Find indices for 120-150s window
        time_window = processedTrials{trial}.timeNumerical >= 120 & processedTrials{trial}.timeNumerical <= 150;
        
        if any(time_window)
            minHR = min(processedTrials{trial}.smoothed(time_window));
            minHR_data.post(end+1) = minHR;
        end
    end
end

% Calculate means and individual values for bar plot
mean_pre = mean(minHR_data.pre);
mean_post = mean(minHR_data.post);

% Create bar plot
figure;
hold on;

% Create bar plot with means
bar_data = [mean_pre, mean_post];
bar_labels = {'Baseline', 'Post Atropine'};

b = bar(bar_data, 'FaceColor', [0.7 0.7 0.7], 'EdgeColor', 'black', 'LineWidth', 1.5);

% Add individual data points with reduced jitter, clustered at center
x_pre = 1 + 0.05 * randn(1, length(minHR_data.pre));  % Reduced jitter
x_post = 2 + 0.05 * randn(1, length(minHR_data.post)); % Reduced jitter

scatter(x_pre, minHR_data.pre, 80, 'ko', 'filled', 'MarkerEdgeColor', 'black', 'LineWidth', 1);
scatter(x_post, minHR_data.post, 80, 'ko', 'filled', 'MarkerEdgeColor', 'black', 'LineWidth', 1);

% Add error bars (standard error)
se_pre = std(minHR_data.pre) / sqrt(length(minHR_data.pre));
se_post = std(minHR_data.post) / sqrt(length(minHR_data.post));

errorbar([1, 2], bar_data, [se_pre, se_post], 'k', 'LineStyle', 'none', 'LineWidth', 2, 'CapSize', 10);

% Formatting
set(gca, 'XTickLabel', bar_labels);
xlabel('Treatment Condition');
ylabel('Minimum Heart Rate (120-150s window)');
title('Minimum Heart Rate Response to Stimulus (120-150s)');
ylim([200 700]);
grid on;

hold off;
theme('light');

%% Bar plots for minimum heart rate in 120-150s window (UPDATED)

% Initialize storage for minimum HR values
minHR_data = struct();
minHR_data.pre = [];  % Trials 1&2 from both mice
minHR_data.post = []; % Trials 4&5 from both mice

% Calculate minimum HR in 120-150s window for each trial
for exp = 1:2
    processedTrials = allProcessedTrials{exp};
    
    % Pre-treatment trials (1 & 2)
    for trial = [1, 2]
        % Find indices for 120-150s window
        time_window = processedTrials{trial}.timeNumerical >= 120 & processedTrials{trial}.timeNumerical <= 150;
        
        if any(time_window)
            minHR = min(processedTrials{trial}.smoothed(time_window));
            minHR_data.pre(end+1) = minHR;
        end
    end
    
    % Post-treatment trials (4 & 5)
    for trial = [4, 5]
        % Find indices for 120-150s window
        time_window = processedTrials{trial}.timeNumerical >= 120 & processedTrials{trial}.timeNumerical <= 150;
        
        if any(time_window)
            minHR = min(processedTrials{trial}.smoothed(time_window));
            minHR_data.post(end+1) = minHR;
        end
    end
end

% Calculate means and individual values for bar plot
mean_pre = mean(minHR_data.pre);
mean_post = mean(minHR_data.post);

% Create bar plot
figure;
hold on;

% Create bar plot with means
bar_data = [mean_pre, mean_post];
bar_labels = {'Baseline', 'Post Atropine'};

b = bar(bar_data, 'FaceColor', [0.7 0.7 0.7], 'EdgeColor', 'black', 'LineWidth', 1.5);

% Add individual data points with reduced jitter, clustered at center
x_pre = 1 + 0.05 * randn(1, length(minHR_data.pre));  % Reduced jitter
x_post = 2 + 0.05 * randn(1, length(minHR_data.post)); % Reduced jitter

scatter(x_pre, minHR_data.pre, 80, 'ko', 'filled', 'MarkerEdgeColor', 'black', 'LineWidth', 1);
scatter(x_post, minHR_data.post, 80, 'ko', 'filled', 'MarkerEdgeColor', 'black', 'LineWidth', 1);

% Add error bars (standard error)
se_pre = std(minHR_data.pre) / sqrt(length(minHR_data.pre));
se_post = std(minHR_data.post) / sqrt(length(minHR_data.post));

errorbar([1, 2], bar_data, [se_pre, se_post], 'k', 'LineStyle', 'none', 'LineWidth', 2, 'CapSize', 10);

% Formatting
set(gca, 'XTick', [1, 2]);  % Set x-tick positions explicitly
set(gca, 'XTickLabel', bar_labels);
xlabel('Treatment Condition');
ylabel('Minimum Heart Rate (120-150s window)');
title('Minimum Heart Rate Response to Stimulus (120-150s)');
ylim([200 700]);
grid on;

hold off;
theme('light');

%% Bar plot for percent change in HR with t-test p-value (UPDATED)

% Calculate percent change in HR for each trial
pct_change_data = struct();
pct_change_data.pre = [];  % Trials 1&2 from both mice
pct_change_data.post = []; % Trials 4&5 from both mice

for exp = 1:2
    processedTrials = allProcessedTrials{exp};
    
    % Pre-treatment trials (1 & 2)
    for trial = [1, 2]
        % Find indices for baseline (0-100s) and response window (120-150s)
        baseline_window = processedTrials{trial}.timeNumerical >= 0 & processedTrials{trial}.timeNumerical <= 100;
        response_window = processedTrials{trial}.timeNumerical >= 120 & processedTrials{trial}.timeNumerical <= 150;
        
        if any(baseline_window) && any(response_window)
            baseline_HR = mean(processedTrials{trial}.smoothed(baseline_window));
            min_response_HR = min(processedTrials{trial}.smoothed(response_window));
            pct_change_HR = (min_response_HR/baseline_HR - 1) * 100; % Percent change from baseline
            
            pct_change_data.pre(end+1) = pct_change_HR;
        end
    end
    
    % Post-treatment trials (4 & 5)
    for trial = [4, 5]
        % Find indices for baseline and response window
        baseline_window = processedTrials{trial}.timeNumerical >= 0 & processedTrials{trial}.timeNumerical <= 100;
        response_window = processedTrials{trial}.timeNumerical >= 120 & processedTrials{trial}.timeNumerical <= 150;
        
        if any(baseline_window) && any(response_window)
            baseline_HR = mean(processedTrials{trial}.smoothed(baseline_window));
            min_response_HR = min(processedTrials{trial}.smoothed(response_window));
            pct_change_HR = (min_response_HR/baseline_HR - 1) * 100; % Percent change from baseline
            
            pct_change_data.post(end+1) = pct_change_HR;
        end
    end
end

% Perform two-sample t-test
[h, p_value, ci, stats] = ttest2(pct_change_data.pre, pct_change_data.post);

% Calculate means for bar plot
mean_pct_change_pre = mean(pct_change_data.pre);
mean_pct_change_post = mean(pct_change_data.post);

% Create bar plot for percent HR change
figure;
hold on;

% Create bar plot with means
bar_pct_data = [mean_pct_change_pre, mean_pct_change_post];
bar_labels = {'Baseline', 'Post Atropine'};

b = bar(bar_pct_data, 'FaceColor', [0.5 0.8 0.5], 'EdgeColor', 'black', 'LineWidth', 1.5);

% Add individual data points with reduced jitter, clustered at center
x_pre = 1 + 0.05 * randn(1, length(pct_change_data.pre));  % Reduced jitter
x_post = 2 + 0.05 * randn(1, length(pct_change_data.post)); % Reduced jitter

scatter(x_pre, pct_change_data.pre, 80, 'ko', 'filled', 'MarkerEdgeColor', 'black', 'LineWidth', 1);
scatter(x_post, pct_change_data.post, 80, 'ko', 'filled', 'MarkerEdgeColor', 'black', 'LineWidth', 1);

% Add error bars (standard error)
se_pct_change_pre = std(pct_change_data.pre) / sqrt(length(pct_change_data.pre));
se_pct_change_post = std(pct_change_data.post) / sqrt(length(pct_change_data.post));

errorbar([1, 2], bar_pct_data, [se_pct_change_pre, se_pct_change_post], 'k', 'LineStyle', 'none', 'LineWidth', 2, 'CapSize', 10);

% Add horizontal line at y=0 for reference
yline(0, '--', 'LineWidth', 1, 'Color', [0.5 0.5 0.5]);

% Add significance line and p-value
y_max = max([pct_change_data.pre, pct_change_data.post]) + 5;
plot([1, 2], [y_max, y_max], 'k-', 'LineWidth', 1.5);

% Format p-value text
if p_value < 0.001
    p_text = 'p < 0.001';
elseif p_value < 0.01
    p_text = sprintf('p = %.3f', p_value);
elseif p_value < 0.05
    p_text = sprintf('p = %.3f', p_value);
else
    p_text = sprintf('p = %.3f (n.s.)', p_value);
end

% Add p-value text above the significance line
text(1.5, y_max + 2, p_text, 'HorizontalAlignment', 'center', 'FontSize', 11, 'FontWeight', 'bold');

% Formatting
set(gca, 'XTick', [1, 2]);  % Set x-tick positions explicitly
set(gca, 'XTickLabel', bar_labels);
xlabel('Treatment Condition');
ylabel('% Change in Heart Rate from Baseline');
title('Heart Rate Response (% Change from Baseline to Minimum in 120-150s)');
grid on;

% Set y-axis limits to show negative values
y_min = min([pct_change_data.pre, pct_change_data.post]) - 10;
ylim([y_min, y_max + 10]);

hold off;
theme('light');

% Print the t-test results to the command window
fprintf('\n=== Two-sample t-test results (Percent Change) ===\n');
fprintf('Baseline % HR change: %.2f%% ± %.2f%% (mean ± SEM, n=%d)\n', mean_pct_change_pre, se_pct_change_pre, length(pct_change_data.pre));
fprintf('Post Atropine % HR change: %.2f%% ± %.2f%% (mean ± SEM, n=%d)\n', mean_pct_change_post, se_pct_change_post, length(pct_change_data.post));
fprintf('t-statistic: %.3f\n', stats.tstat);
fprintf('Degrees of freedom: %d\n', stats.df);
fprintf('p-value: %.4f\n', p_value);
if h == 1
    fprintf('Result: Statistically significant difference (p < 0.05)\n');
else
    fprintf('Result: No statistically significant difference (p ≥ 0.05)\n');
end
fprintf('================================================\n\n');