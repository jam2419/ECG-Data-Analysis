% Bezold-Jarisch Reflex Analysis - Multiple Files with 5-minute trials
% Focusing on trials 1-3 pre-atropine normalized HR and statistical comparison
% BJR1: 4 pre-atropine trials, 1 skip, 1 atropine, 2 post-atropine trials
% BJR2: 4 pre-atropine trials only (NO ATROPINE - EXCLUDED FROM COMPARISONS)
% BJR3-5: 3 pre-atropine, 1 atropine (skip), 3 post-atropine trials

filenames = {'bjr1.ecgr_1.iox.txt', 'bjr2.ecgr_1.iox.txt', 'bjr3.ecgr_1.iox.txt', ...
             'bjr4.ecgr_1.iox.txt', 'bjr5.ecgr_1.iox.txt'};
basePath = '/Users/julianmaldonado/Documents/MATLAB/IOX Data Analysis/Physiology_Validation/';

% Initialize storage for processed trials from all experiments
allProcessedTrials = cell(5,1);

% Define colors for each experiment
exp_colors = [0 0.4 0.8;    % Blue for bjr1
              0.8 0.4 0;     % Orange for bjr2
              0.2 0.7 0.2;   % Green for bjr3
              0.7 0.2 0.7;   % Purple for bjr4
              0.6 0.6 0];    % Gold for bjr5

%% Process each experiment
for exp = 1:5
    fprintf('\nProcessing Bezold-Jarisch Reflex experiment %d: %s\n', exp, filenames{exp});
    
    % Code to import data into new variable
    hrData = struct;
    filename = fullfile(basePath, filenames{exp});
    hrData.allData = readtable(filename);
    
    % Determine trial structure based on experiment
    if exp == 1
        % BJR1 has 8 trials
        numTrials = 8;
        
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
        
        noname6_rows = find(strcmp(hrData.allData.Var7, 'Noname #6'));
        trial6_data = hrData.allData(noname6_rows(1):noname6_rows(2)-1, :);
        
        noname7_rows = find(strcmp(hrData.allData.Var7, 'Noname #7'));
        trial7_data = hrData.allData(noname7_rows(1):noname7_rows(2)-1, :);
        
        noname8_rows = find(strcmp(hrData.allData.Var7, 'Noname #8'));
        if length(noname8_rows) >= 2
            trial8_data = hrData.allData(noname8_rows(1):noname8_rows(2)-1, :);
        else
            trial8_data = hrData.allData(noname8_rows(1):end, :);
        end
        
        trialNames = {'trial1_data', 'trial2_data', 'trial3_data', 'trial4_data', ...
                      'trial5_data', 'trial6_data', 'trial7_data', 'trial8_data'};
        preTrialIndices = 1:3;
        postTrialIndices = [7, 8];
        
    elseif exp == 2
        % BJR2 only has 4 pre-treatment trials (NO ATROPINE)
        numTrials = 4;
        
        noname1_rows = find(strcmp(hrData.allData.Var7, 'Noname #1'));
        trial1_data = hrData.allData(noname1_rows(1):noname1_rows(2)-1, :);
        
        noname2_rows = find(strcmp(hrData.allData.Var7, 'Noname #2'));
        trial2_data = hrData.allData(noname2_rows(1):noname2_rows(2)-1, :);
        
        noname3_rows = find(strcmp(hrData.allData.Var7, 'Noname #3'));
        trial3_data = hrData.allData(noname3_rows(1):noname3_rows(2)-1, :);
        
        noname4_rows = find(strcmp(hrData.allData.Var7, 'Noname #4'));
        if length(noname4_rows) >= 2
            trial4_data = hrData.allData(noname4_rows(1):noname4_rows(2)-1, :);
        else
            trial4_data = hrData.allData(noname4_rows(1):end, :);
        end
        
        trialNames = {'trial1_data', 'trial2_data', 'trial3_data', 'trial4_data'};
        preTrialIndices = 1:3;
        postTrialIndices = [];
        
    elseif exp == 3
        % BJR3: Start with Noname #2
        numTrials = 7;
        
        noname2_rows = find(strcmp(hrData.allData.Var7, 'Noname #2'));
        trial1_data = hrData.allData(noname2_rows(1):noname2_rows(2)-1, :);
        
        noname3_rows = find(strcmp(hrData.allData.Var7, 'Noname #3'));
        trial2_data = hrData.allData(noname3_rows(1):noname3_rows(2)-1, :);
        
        noname4_rows = find(strcmp(hrData.allData.Var7, 'Noname #4'));
        trial3_data = hrData.allData(noname4_rows(1):noname4_rows(2)-1, :);
        
        noname5_rows = find(strcmp(hrData.allData.Var7, 'Noname #5'));
        trial4_data = hrData.allData(noname5_rows(1):noname5_rows(2)-1, :); % Atropine
        
        noname6_rows = find(strcmp(hrData.allData.Var7, 'Noname #6'));
        trial5_data = hrData.allData(noname6_rows(1):noname6_rows(2)-1, :);
        
        noname7_rows = find(strcmp(hrData.allData.Var7, 'Noname #7'));
        trial6_data = hrData.allData(noname7_rows(1):noname7_rows(2)-1, :);
        
        noname8_rows = find(strcmp(hrData.allData.Var7, 'Noname #8'));
        if length(noname8_rows) >= 2
            trial7_data = hrData.allData(noname8_rows(1):noname8_rows(2)-1, :);
        else
            trial7_data = hrData.allData(noname8_rows(1):end, :);
        end
        
        trialNames = {'trial1_data', 'trial2_data', 'trial3_data', 'trial4_data', ...
                      'trial5_data', 'trial6_data', 'trial7_data'};
        preTrialIndices = 1:3;
        postTrialIndices = 5:7;
        
    else % exp == 4 or 5
        % BJR4 and BJR5
        numTrials = 7;
        
        noname1_rows = find(strcmp(hrData.allData.Var7, 'Noname #1'));
        trial1_data = hrData.allData(noname1_rows(1):noname1_rows(2)-1, :);
        
        noname2_rows = find(strcmp(hrData.allData.Var7, 'Noname #2'));
        trial2_data = hrData.allData(noname2_rows(1):noname2_rows(2)-1, :);
        
        noname3_rows = find(strcmp(hrData.allData.Var7, 'Noname #3'));
        trial3_data = hrData.allData(noname3_rows(1):noname3_rows(2)-1, :);
        
        noname4_rows = find(strcmp(hrData.allData.Var7, 'Noname #4'));
        trial4_data = hrData.allData(noname4_rows(1):noname4_rows(2)-1, :); % Atropine
        
        noname5_rows = find(strcmp(hrData.allData.Var7, 'Noname #5'));
        trial5_data = hrData.allData(noname5_rows(1):noname5_rows(2)-1, :);
        
        noname6_rows = find(strcmp(hrData.allData.Var7, 'Noname #6'));
        trial6_data = hrData.allData(noname6_rows(1):noname6_rows(2)-1, :);
        
        noname7_rows = find(strcmp(hrData.allData.Var7, 'Noname #7'));
        if length(noname7_rows) >= 2
            trial7_data = hrData.allData(noname7_rows(1):noname7_rows(2)-1, :);
        else
            trial7_data = hrData.allData(noname7_rows(1):end, :);
        end
        
        trialNames = {'trial1_data', 'trial2_data', 'trial3_data', 'trial4_data', ...
                      'trial5_data', 'trial6_data', 'trial7_data'};
        preTrialIndices = 1:3;
        postTrialIndices = 5:7;
    end
    
    % Initialize cell array to store all processed data
    processedTrials = cell(numTrials,1);
    
    % Store trial indices
    trialStructure = struct();
    trialStructure.preTrialIndices = preTrialIndices;
    trialStructure.postTrialIndices = postTrialIndices;
    
    for i = 1:numTrials
        % Get current trial data
        currentTrial = eval(trialNames{i});
        
        % Create a data structure
        hrData_temp = struct();
        hrData_temp.raw = currentTrial{:, 20};
        hrData_temp.timeRaw = currentTrial{:, 5};
        
        % Convert to numeric seconds
        hrData_temp.timeNumerical = seconds(hrData_temp.timeRaw);
        
        % Find valid indices
        valid_indices = ~isnan(hrData_temp.raw) & ~isnan(hrData_temp.timeNumerical);
        
        % Keep only valid data
        hrData_temp.raw = hrData_temp.raw(valid_indices);
        hrData_temp.timeNumerical = hrData_temp.timeNumerical(valid_indices);
        
        % Trim to 300 seconds (5 minutes)
        time_indices_300s = hrData_temp.timeNumerical <= 300;
        hrData_temp.raw = hrData_temp.raw(time_indices_300s);
        hrData_temp.timeNumerical = hrData_temp.timeNumerical(time_indices_300s);
        
        % Create smoothed HR data
        hrData_temp.smoothed = movmean(hrData_temp.raw, 3);
        
        % Calculate normalized HR (baseline 0-100s)
        baseline_indices = hrData_temp.timeNumerical >= 0 & hrData_temp.timeNumerical <= 100;
        baseline_HR = mean(hrData_temp.raw(baseline_indices), 'omitnan');
        hrData_temp.normalized = hrData_temp.raw / baseline_HR;
        hrData_temp.baseline_HR = baseline_HR;
        
        % Store in cell array
        processedTrials{i} = hrData_temp;
        processedTrials{i}.trialStructure = trialStructure;
        
        fprintf('  Trial %d - %d data points, baseline HR: %.2f\n', ...
                i, length(hrData_temp.raw), baseline_HR);
    end
    
    % Store processedTrials for this experiment
    allProcessedTrials{exp} = processedTrials;
end

%% Create figure with subplots for all experiments - Smoothed HR
figure('Position', [100, 100, 1400, 900]);
sgtitle('Bezold-Jarisch Reflex: Smoothed HR - All Experiments');

for exp = 1:5
    processedTrials = allProcessedTrials{exp};
    exp_name = sprintf('BJR%d', exp);
    
    % Create subplot
    subplot(2, 3, exp);
    hold on;
    
    % Determine which trials to plot based on experiment
    if exp == 1
        preIndices = 1:3;
        postIndices = [7, 8];
    elseif exp == 2
        preIndices = 1:3;
        postIndices = [];
    else
        preIndices = 1:3;
        postIndices = 5:7;
    end
    
    % Plot pre-treatment individual trials in light gray
    for idx = preIndices
        if idx <= length(processedTrials)
            plot(processedTrials{idx}.timeNumerical, processedTrials{idx}.smoothed, ...
                 'Color', [0.7 0.7 0.7], 'LineWidth', 0.5, 'HandleVisibility', 'off');
        end
    end
    
    % Plot post-treatment individual trials if they exist
    if ~isempty(postIndices)
        for idx = postIndices
            if idx <= length(processedTrials)
                plot(processedTrials{idx}.timeNumerical, processedTrials{idx}.smoothed, ...
                     'Color', [0.85 0.85 0.85], 'LineWidth', 0.5, 'HandleVisibility', 'off');
            end
        end
    end
    
    % Calculate and plot pre-treatment average
    minLength_pre = inf;
    for idx = preIndices
        if idx <= length(processedTrials)
            minLength_pre = min(minLength_pre, length(processedTrials{idx}.timeNumerical));
        end
    end
    
    numPreTrials = length(preIndices);
    preTrials_smoothed = zeros(numPreTrials, minLength_pre);
    for i = 1:numPreTrials
        trial = preIndices(i);
        preTrials_smoothed(i, :) = processedTrials{trial}.smoothed(1:minLength_pre);
    end
    avgSmoothed_pre = mean(preTrials_smoothed, 1);
    commonTime_pre = processedTrials{preIndices(1)}.timeNumerical(1:minLength_pre);
    
    plot(commonTime_pre, avgSmoothed_pre, 'k', 'LineWidth', 3, ...
         'DisplayName', sprintf('Pre-Atropine (n=%d)', numPreTrials));
    
    % Calculate and plot post-treatment average if applicable
    if ~isempty(postIndices)
        minLength_post = inf;
        for idx = postIndices
            if idx <= length(processedTrials)
                minLength_post = min(minLength_post, length(processedTrials{idx}.timeNumerical));
            end
        end
        
        numPostTrials = length(postIndices);
        postTrials_smoothed = zeros(numPostTrials, minLength_post);
        for i = 1:numPostTrials
            trial = postIndices(i);
            postTrials_smoothed(i, :) = processedTrials{trial}.smoothed(1:minLength_post);
        end
        avgSmoothed_post = mean(postTrials_smoothed, 1);
        commonTime_post = processedTrials{postIndices(1)}.timeNumerical(1:minLength_post);
        
        plot(commonTime_post, avgSmoothed_post, 'r', 'LineWidth', 3, ...
             'DisplayName', sprintf('Post-Atropine (n=%d)', numPostTrials));
    end
    
    xline(120, '--b', 'LineWidth', 2, 'DisplayName', 'Stimulus');
    xlabel('Time (seconds)');
    ylabel('Heart Rate (bpm)');
    title(exp_name);
    xlim([0 300]);
    ylim([50 700]);
    legend('show', 'Location', 'best');
    grid on;
    hold off;
end
theme('light');

%% Create figure with subplots for all experiments - Normalized HR (no individual traces)
figure('Position', [100, 100, 1400, 900]);
sgtitle('Bezold-Jarisch Reflex: Normalized HR - All Experiments');

for exp = 1:5
    processedTrials = allProcessedTrials{exp};
    exp_name = sprintf('BJR%d', exp);
    
    % Create subplot
    subplot(2, 3, exp);
    hold on;
    
    % Determine which trials to use based on experiment
    if exp == 1
        preIndices = 1:3;
        postIndices = [7, 8];
    elseif exp == 2
        preIndices = 1:3;
        postIndices = [];
    else
        preIndices = 1:3;
        postIndices = 5:7;
    end
    
    % Calculate and plot pre-treatment average normalized only
    minLength_pre = inf;
    for idx = preIndices
        if idx <= length(processedTrials)
            minLength_pre = min(minLength_pre, length(processedTrials{idx}.timeNumerical));
        end
    end
    
    numPreTrials = length(preIndices);
    preTrials_normalized = zeros(numPreTrials, minLength_pre);
    for i = 1:numPreTrials
        trial = preIndices(i);
        preTrials_normalized(i, :) = processedTrials{trial}.normalized(1:minLength_pre);
    end
    avgNormalized_pre = mean(preTrials_normalized, 1);
    commonTime_pre = processedTrials{preIndices(1)}.timeNumerical(1:minLength_pre);
    
    plot(commonTime_pre, avgNormalized_pre, 'k', 'LineWidth', 3, ...
         'DisplayName', sprintf('Pre-Atropine (n=%d)', numPreTrials));
    
    % Calculate and plot post-treatment average normalized if applicable
    if ~isempty(postIndices)
        minLength_post = inf;
        for idx = postIndices
            if idx <= length(processedTrials)
                minLength_post = min(minLength_post, length(processedTrials{idx}.timeNumerical));
            end
        end
        
        numPostTrials = length(postIndices);
        postTrials_normalized = zeros(numPostTrials, minLength_post);
        for i = 1:numPostTrials
            trial = postIndices(i);
            postTrials_normalized(i, :) = processedTrials{trial}.normalized(1:minLength_post);
        end
        avgNormalized_post = mean(postTrials_normalized, 1);
        commonTime_post = processedTrials{postIndices(1)}.timeNumerical(1:minLength_post);
        
        plot(commonTime_post, avgNormalized_post, 'r', 'LineWidth', 3, ...
             'DisplayName', sprintf('Post-Atropine (n=%d)', numPostTrials));
    end
    
    xline(120, '--b', 'LineWidth', 2, 'DisplayName', 'Stimulus');
    yline(1.0, ':', 'LineWidth', 1, 'Color', [0.5 0.5 0.5], 'DisplayName', 'Baseline');
    xlabel('Time (seconds)');
    ylabel('Normalized Heart Rate');
    title(exp_name);
    xlim([0 300]);
    ylim([0.3 1.1]);
    legend('show', 'Location', 'best');
    grid on;
    hold off;
end
theme('light');

%% Grand Average Normalized HR (BJR1,3,4,5 only - excluding BJR2)
figure('Position', [100, 100, 900, 600]);
hold on;

% Storage for calculating overall average (excluding BJR2)
exp_averages = {};
exp_indices = [1, 3, 4, 5];  % Exclude BJR2
min_common_length = inf;

% First pass: determine minimum common length
for exp = exp_indices
    processedTrials = allProcessedTrials{exp};
    preIndices = 1:3;
    
    for idx = preIndices
        if idx <= length(processedTrials)
            min_common_length = min(min_common_length, length(processedTrials{idx}.timeNumerical));
        end
    end
end

% Second pass: calculate average for each experiment
for i = 1:length(exp_indices)
    exp = exp_indices(i);
    processedTrials = allProcessedTrials{exp};
    
    % Calculate average normalized HR for trials 1-3
    numPreTrials = 3;
    preTrials_normalized = zeros(numPreTrials, min_common_length);
    for j = 1:numPreTrials
        preTrials_normalized(j, :) = processedTrials{j}.normalized(1:min_common_length);
    end
    
    % Store the average for this experiment
    exp_averages{i} = mean(preTrials_normalized, 1);
    
    if exp == 1
        common_time_points = processedTrials{1}.timeNumerical(1:min_common_length);
        common_time_points = common_time_points(:)'; % Force to row vector
    end
end

% Calculate grand average across experiments (average of averages)
grand_avg_matrix = zeros(length(exp_indices), min_common_length);
for i = 1:length(exp_indices)
    grand_avg_matrix(i, :) = exp_averages{i};
end

grand_avg = mean(grand_avg_matrix, 1);
grand_sem = std(grand_avg_matrix, 0, 1) / sqrt(length(exp_indices));

% Ensure all are row vectors
grand_avg = grand_avg(:)';
grand_sem = grand_sem(:)';

% Create shaded area for ±1 SEM
upper_bound = grand_avg + grand_sem;
lower_bound = grand_avg - grand_sem;

% Plot shaded area
time_patch = [common_time_points, fliplr(common_time_points)];
sem_patch = [upper_bound, fliplr(lower_bound)];

fill(time_patch, sem_patch, ...
     [0.7 0.7 0.7], 'EdgeColor', 'none', 'FaceAlpha', 0.5, ...
     'DisplayName', '±1 SEM');

% Plot grand average
plot(common_time_points, grand_avg, ...
     'Color', 'k', 'LineWidth', 3, ...
     'DisplayName', 'Grand Average (BJR1,3,4,5)');

xline(120, '--b', 'LineWidth', 2, 'DisplayName', 'Stimulus');
yline(1.0, ':', 'LineWidth', 1, 'Color', [0.5 0.5 0.5], 'DisplayName', 'Baseline');

xlabel('Time (seconds)');
ylabel('Normalized Heart Rate');
title('Bezold-Jarisch Reflex: Grand Average Normalized HR (BJR1,3,4,5 Pre-Atropine)');
xlim([0 300]);
ylim([0.3 1.1]);
legend('show', 'Location', 'best');
grid on;
theme('light');
hold off;

%% Individual Experiment Bar Plot (BJR1,3,4,5 only)
figure('Position', [100, 100, 800, 600]);
hold on;

exp_with_atropine = [1, 3, 4, 5];  % Exclude BJR2
exp_labels = {};
bar_pre_means = [];
bar_post_means = [];
bar_pre_se = [];
bar_post_se = [];
p_values = [];

for i = 1:length(exp_with_atropine)
    exp = exp_with_atropine(i);
    processedTrials = allProcessedTrials{exp};
    exp_name = sprintf('BJR%d', exp);
    
    % Get indices
    if exp == 1
        preIndices = 1:3;
        postIndices = [7, 8];
    else
        preIndices = 1:3;
        postIndices = 5:7;
    end
    
    % Calculate percent changes for pre-treatment
    pct_change_pre = [];
    for trial = preIndices
        baseline_window = processedTrials{trial}.timeNumerical >= 0 & ...
                         processedTrials{trial}.timeNumerical <= 100;
        response_window = processedTrials{trial}.timeNumerical >= 120 & ...
                         processedTrials{trial}.timeNumerical <= 150;
        
        if any(baseline_window) && any(response_window)
            baseline_HR = mean(processedTrials{trial}.smoothed(baseline_window));
            min_response_HR = min(processedTrials{trial}.smoothed(response_window));
            pct_change = (min_response_HR/baseline_HR - 1) * 100;
            pct_change_pre(end+1) = pct_change;
        end
    end
    
    % Calculate percent changes for post-treatment
    pct_change_post = [];
    for trial = postIndices
        baseline_window = processedTrials{trial}.timeNumerical >= 0 & ...
                         processedTrials{trial}.timeNumerical <= 100;
        response_window = processedTrials{trial}.timeNumerical >= 120 & ...
                         processedTrials{trial}.timeNumerical <= 150;
        
        if any(baseline_window) && any(response_window)
            baseline_HR = mean(processedTrials{trial}.smoothed(baseline_window));
            min_response_HR = min(processedTrials{trial}.smoothed(response_window));
            pct_change = (min_response_HR/baseline_HR - 1) * 100;
            pct_change_post(end+1) = pct_change;
        end
    end
    
    % Calculate statistics
    mean_pre = mean(pct_change_pre);
    se_pre = std(pct_change_pre) / sqrt(length(pct_change_pre));
    mean_post = mean(pct_change_post);
    se_post = std(pct_change_post) / sqrt(length(pct_change_post));
    
    % Store data
    exp_labels{end+1} = exp_name;
    bar_pre_means(end+1) = mean_pre;
    bar_post_means(end+1) = mean_post;
    bar_pre_se(end+1) = se_pre;
    bar_post_se(end+1) = se_post;
    
    % Statistical test
    [h, p] = ttest2(pct_change_pre, pct_change_post);
    p_values(end+1) = p;
    
    fprintf('\n=== %s Results (Trials 1-3 pre-atropine) ===\n', exp_name);
    fprintf('Pre: %.2f%% ± %.2f%% (n=%d)\n', mean_pre, se_pre, length(pct_change_pre));
    fprintf('Post: %.2f%% ± %.2f%% (n=%d)\n', mean_post, se_post, length(pct_change_post));
    fprintf('p-value: %.4f\n', p);
end

% Create grouped bar plot
x = 1:length(exp_labels);
width = 0.35;

b1 = bar(x - width/2, bar_pre_means, width, 'FaceColor', [0.3 0.5 0.9], ...
         'EdgeColor', 'black', 'LineWidth', 1.5, 'DisplayName', 'Pre-Atropine');
b2 = bar(x + width/2, bar_post_means, width, 'FaceColor', [0 0.2 0.6], ...
         'EdgeColor', 'black', 'LineWidth', 1.5, 'DisplayName', 'Post-Atropine');

errorbar(x - width/2, bar_pre_means, bar_pre_se, 'k', ...
         'LineStyle', 'none', 'LineWidth', 2, 'CapSize', 8);
errorbar(x + width/2, bar_post_means, bar_post_se, 'k', ...
         'LineStyle', 'none', 'LineWidth', 2, 'CapSize', 8);

% Add significance indicators
for i = 1:length(p_values)
    y_max = max(bar_pre_means(i) + bar_pre_se(i), ...
                bar_post_means(i) + bar_post_se(i)) + 3;
    
    plot([x(i) - width/2, x(i) + width/2], [y_max, y_max], 'k-', 'LineWidth', 1.5);
    
    if p_values(i) < 0.001
        text(x(i), y_max + 1, '***', 'HorizontalAlignment', 'center', ...
             'FontSize', 12, 'FontWeight', 'bold');
    elseif p_values(i) < 0.01
        text(x(i), y_max + 1, '**', 'HorizontalAlignment', 'center', ...
             'FontSize', 12, 'FontWeight', 'bold');
    elseif p_values(i) < 0.05
        text(x(i), y_max + 1, '*', 'HorizontalAlignment', 'center', ...
             'FontSize', 12, 'FontWeight', 'bold');
    else
        text(x(i), y_max + 1, 'n.s.', 'HorizontalAlignment', 'center', ...
             'FontSize', 10);
    end
end

set(gca, 'XTick', x);
set(gca, 'XTickLabel', exp_labels);
xlabel('Experiment');
ylabel('% Change in Heart Rate from Baseline');
title('BJR Experiments: Individual HR Response (Excluding BJR2)');
yline(0, '--', 'Color', [0.5 0.5 0.5]);
legend('show', 'Location', 'best');
grid on;
theme('light');
ylim([-90 20]);
hold off;

%% Combined Average Bar Plot - Pre vs Post for BJR1,3,4,5 (experiment as n)
figure('Position', [100, 100, 600, 500]);
hold on;

% Storage for experiment averages
exp_avg_pre = [];  % Each experiment's average pre-treatment % change
exp_avg_post = []; % Each experiment's average post-treatment % change

for i = 1:length(exp_with_atropine)
    exp = exp_with_atropine(i);
    processedTrials = allProcessedTrials{exp};
    
    % Get indices
    if exp == 1
        preIndices = 1:3;
        postIndices = [7, 8];
    else
        preIndices = 1:3;
        postIndices = 5:7;
    end
    
    % Calculate average percent change for pre-treatment trials
    trial_changes_pre = [];
    for trial = preIndices
        baseline_window = processedTrials{trial}.timeNumerical >= 0 & ...
                         processedTrials{trial}.timeNumerical <= 100;
        response_window = processedTrials{trial}.timeNumerical >= 120 & ...
                         processedTrials{trial}.timeNumerical <= 150;
        
        if any(baseline_window) && any(response_window)
            baseline_HR = mean(processedTrials{trial}.smoothed(baseline_window));
            min_response_HR = min(processedTrials{trial}.smoothed(response_window));
            pct_change = (min_response_HR/baseline_HR - 1) * 100;
            trial_changes_pre(end+1) = pct_change;
        end
    end
    exp_avg_pre(end+1) = mean(trial_changes_pre);
    
    % Calculate average percent change for post-treatment trials
    trial_changes_post = [];
    for trial = postIndices
        baseline_window = processedTrials{trial}.timeNumerical >= 0 & ...
                         processedTrials{trial}.timeNumerical <= 100;
        response_window = processedTrials{trial}.timeNumerical >= 120 & ...
                         processedTrials{trial}.timeNumerical <= 150;
        
        if any(baseline_window) && any(response_window)
            baseline_HR = mean(processedTrials{trial}.smoothed(baseline_window));
            min_response_HR = min(processedTrials{trial}.smoothed(response_window));
            pct_change = (min_response_HR/baseline_HR - 1) * 100;
            trial_changes_post(end+1) = pct_change;
        end
    end
    exp_avg_post(end+1) = mean(trial_changes_post);
end

% Calculate statistics across experiments (n=4)
mean_pre_combined = mean(exp_avg_pre);
se_pre_combined = std(exp_avg_pre) / sqrt(length(exp_avg_pre));
mean_post_combined = mean(exp_avg_post);
se_post_combined = std(exp_avg_post) / sqrt(length(exp_avg_post));

% Statistical test (paired t-test since same experiments)
[h_combined, p_combined] = ttest(exp_avg_pre, exp_avg_post);

% Create bar plot
bar_data = [mean_pre_combined, mean_post_combined];
bar_errors = [se_pre_combined, se_post_combined];

b = bar(bar_data, 'FaceColor', [0.5 0.8 0.5], 'EdgeColor', 'black', 'LineWidth', 1.5);

% Add experiment averages as individual data points
colors_exp = [0 0.4 0.8;    % Blue for bjr1
              0.2 0.7 0.2;   % Green for bjr3
              0.7 0.2 0.7;   % Purple for bjr4
              0.6 0.6 0];    % Gold for bjr5

x_pre = ones(1, length(exp_avg_pre)) + 0.1 * randn(1, length(exp_avg_pre));
x_post = 2 * ones(1, length(exp_avg_post)) + 0.1 * randn(1, length(exp_avg_post));

% Plot each experiment as a different colored point
for i = 1:length(exp_with_atropine)
    exp_idx = exp_with_atropine(i);
    if exp_idx == 1
        color_idx = 1;
    else
        color_idx = exp_idx - 1;
    end
    
    scatter(x_pre(i), exp_avg_pre(i), 100, colors_exp(color_idx, :), ...
            'filled', 'MarkerEdgeColor', 'black', 'LineWidth', 1);
    scatter(x_post(i), exp_avg_post(i), 100, colors_exp(color_idx, :), ...
            'filled', 'MarkerEdgeColor', 'black', 'LineWidth', 1);
    
    % Connect pre and post for same experiment
    plot([x_pre(i), x_post(i)], [exp_avg_pre(i), exp_avg_post(i)], ...
         'Color', [colors_exp(color_idx, :), 0.5], 'LineWidth', 1);
end

% Add legend for experiment colors
scatter(NaN, NaN, 100, colors_exp(1, :), 'filled', 'DisplayName', 'BJR1');
scatter(NaN, NaN, 100, colors_exp(2, :), 'filled', 'DisplayName', 'BJR3');
scatter(NaN, NaN, 100, colors_exp(3, :), 'filled', 'DisplayName', 'BJR4');
scatter(NaN, NaN, 100, colors_exp(4, :), 'filled', 'DisplayName', 'BJR5');

% Add error bars
errorbar([1, 2], bar_data, bar_errors, 'k', ...
         'LineStyle', 'none', 'LineWidth', 2, 'CapSize', 10);

% Add significance line
y_max = max([exp_avg_pre, exp_avg_post]) + 5;
plot([1, 2], [y_max, y_max], 'k-', 'LineWidth', 1.5);

if p_combined < 0.001
    p_text = 'p < 0.001';
elseif p_combined < 0.01
    p_text = sprintf('p = %.3f', p_combined);
elseif p_combined < 0.05
    p_text = sprintf('p = %.3f', p_combined);
else
    p_text = sprintf('p = %.3f (n.s.)', p_combined);
end

text(1.5, y_max + 2, p_text, 'HorizontalAlignment', 'center', ...
     'FontSize', 12, 'FontWeight', 'bold');

set(gca, 'XTick', [1, 2]);
set(gca, 'XTickLabel', {'Pre-Atropine', 'Post-Atropine'});
xlabel('Treatment');
ylabel('% Change in Heart Rate from Baseline');
title('Combined BJR Response (n=4 experiments)');
yline(0, '--', 'Color', [0.5 0.5 0.5]);
legend('show', 'Location', 'best');
grid on;
theme('light');
ylim([-90 20]);
hold off;

% Print combined results
fprintf('\n\n=== COMBINED RESULTS (BJR1,3,4,5 - Experiment as n) ===\n');
fprintf('Pre-Atropine: %.2f%% ± %.2f%% (mean ± SEM, n=4 experiments)\n', ...
        mean_pre_combined, se_pre_combined);
fprintf('  Individual experiment averages: ');
for i = 1:length(exp_avg_pre)
    fprintf('%.1f%% ', exp_avg_pre(i));
end
fprintf('\n');
fprintf('Post-Atropine: %.2f%% ± %.2f%% (mean ± SEM, n=4 experiments)\n', ...
        mean_post_combined, se_post_combined);
fprintf('  Individual experiment averages: ');
for i = 1:length(exp_avg_post)
    fprintf('%.1f%% ', exp_avg_post(i));
end
fprintf('\n');
fprintf('Paired t-test p-value: %.4f\n', p_combined);
if h_combined == 1
    fprintf('Result: Statistically significant difference (p < 0.05)\n');
else
    fprintf('Result: No statistically significant difference\n');
end
fprintf('================================================\n');
fprintf('Note: BJR2 excluded from analysis (no atropine administration)\n');
fprintf('Note: Using paired t-test as same experiments compared pre/post\n');
fprintf('================================================\n');