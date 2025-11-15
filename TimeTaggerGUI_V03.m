function TimeTaggerGUI_V03()
    % Create main figure
    fig = figure('Name', 'Time Tagger Measurement GUI', ...
        'NumberTitle', 'off', ...
        'Position', [100 100 1000 850], ...
        'CloseRequestFcn', @closeGUI);

    % Configuration panel
    configPanel = uipanel('Title', 'Configuration Parameters', ...
        'Position', [0.02 0.67 0.96 0.33], ...
        'FontWeight', 'bold');

    % Create controls for all parameters
    yPos = 0.85;
    controlHeight = 0.1;
    spacing = 0.12;

    % Mode selection
    uicontrol(configPanel, 'Style', 'text', 'String', 'Measurement Mode:', ...
        'Units', 'normalized', 'Position', [0.02 yPos 0.2 controlHeight], ...
        'HorizontalAlignment', 'left');
    modeButtonGroup = uibuttongroup(configPanel, 'Position', [0.22 yPos 0.3 controlHeight], ...
        'SelectionChangedFcn', @modeChanged);
    uicontrol(modeButtonGroup, 'Style', 'radiobutton', 'String', 'Continuous', ...
        'Units', 'normalized', 'Position', [0.1 0.1 0.4 0.8], 'Tag', 'continuous');
    uicontrol(modeButtonGroup, 'Style', 'radiobutton', 'String', 'Single Shot', ...
        'Units', 'normalized', 'Position', [0.5 0.1 0.4 0.8], 'Tag', 'single');

    % Signal source selection
    uicontrol(configPanel, 'Style', 'text', 'String', 'Signal Source:', ...
        'Units', 'normalized', 'Position', [0.55 yPos 0.2 controlHeight], ...
        'HorizontalAlignment', 'left');
    sourceButtonGroup = uibuttongroup(configPanel, 'Position', [0.75 yPos 0.2 controlHeight], ...
        'SelectionChangedFcn', @sourceChanged);
    uicontrol(sourceButtonGroup, 'Style', 'radiobutton', 'String', 'Test', ...
        'Units', 'normalized', 'Position', [0.1 0.1 0.4 0.8], 'Tag', 'test');
    uicontrol(sourceButtonGroup, 'Style', 'radiobutton', 'String', 'Real', ...
        'Units', 'normalized', 'Position', [0.5 0.1 0.4 0.8], 'Tag', 'real');

    yPos = yPos - spacing;

    % Acquisition parameters
    uicontrol(configPanel, 'Style', 'text', 'String', 'Acquisition Time (s):', ...
        'Units', 'normalized', 'Position', [0.02 yPos 0.2 controlHeight], ...
        'HorizontalAlignment', 'left');
    acqTimeEdit = uicontrol(configPanel, 'Style', 'edit', ...
        'Units', 'normalized', 'Position', [0.22 yPos 0.1 controlHeight], ...
        'String', '0.3');

    % Coincidence window control
    uicontrol(configPanel, 'Style', 'text', 'String', 'Coincidence Window (ps):', ...
        'Units', 'normalized', 'Position', [0.35 yPos 0.2 controlHeight], ...
        'HorizontalAlignment', 'left');
    coincWindowEdit = uicontrol(configPanel, 'Style', 'edit', ...
        'Units', 'normalized', 'Position', [0.55 yPos 0.1 controlHeight], ...
        'String', '300');

    % Manual delay control
    uicontrol(configPanel, 'Style', 'text', 'String', ' Delay Ch2 (ps):', ...
        'Units', 'normalized', 'Position', [0.7 yPos 0.2 controlHeight], ...
        'HorizontalAlignment', 'left');
    delayEdit = uicontrol(configPanel, 'Style', 'edit', ...
        'Units', 'normalized', 'Position', [0.8 yPos 0.1 controlHeight], ...
        'String', '-90');

    yPos = yPos - spacing;

    % Counter parameters
    uicontrol(configPanel, 'Style', 'text', 'String', 'Counter Binwidth (ps):', ...
        'Units', 'normalized', 'Position', [0.02 yPos 0.2 controlHeight], ...
        'HorizontalAlignment', 'left');
    counterBinwidthEdit = uicontrol(configPanel, 'Style', 'edit', ...
        'Units', 'normalized', 'Position', [0.22 yPos 0.1 controlHeight], ...
        'String', '5e9');

    uicontrol(configPanel, 'Style', 'text', 'String', 'Counter Bins:', ...
        'Units', 'normalized', 'Position', [0.35 yPos 0.2 controlHeight], ...
        'HorizontalAlignment', 'left');
    counterBinsEdit = uicontrol(configPanel, 'Style', 'edit', ...
        'Units', 'normalized', 'Position', [0.55 yPos 0.1 controlHeight], ...
        'String', '50');

    yPos = yPos - spacing;

    % Correlation parameters
    uicontrol(configPanel, 'Style', 'text', 'String', 'Correlation Binwidth (ps):', ...
        'Units', 'normalized', 'Position', [0.02 yPos 0.2 controlHeight], ...
        'HorizontalAlignment', 'left');
    corrBinwidthEdit = uicontrol(configPanel, 'Style', 'edit', ...
        'Units', 'normalized', 'Position', [0.22 yPos 0.1 controlHeight], ...
        'String', '50');

    uicontrol(configPanel, 'Style', 'text', 'String', 'Correlation Bins:', ...
        'Units', 'normalized', 'Position', [0.35 yPos 0.2 controlHeight], ...
        'HorizontalAlignment', 'left');
    corrBinsEdit = uicontrol(configPanel, 'Style', 'edit', ...
        'Units', 'normalized', 'Position', [0.55 yPos 0.1 controlHeight], ...
        'String', '100');

    % Plot panel
    plotPanel = uipanel('Title', 'Measurement Results', ...
        'Position', [0.02 0.02 0.96 0.8], ...
        'FontWeight', 'bold');

    % Initialize plots
    subplot(3,1,1, 'Parent', plotPanel);
    h1 = plot(NaN, NaN, 'bo-', NaN, NaN, 'r', 'LineWidth', 1.5);
    legend({'Channel 1', 'Channel 2'}, 'Location', 'northeast');
    title('Single Count Rates');
    xlabel('Time (ms)');
    ylabel('Countrate (KHz)');
    grid on;

    subplot(3,1,2, 'Parent', plotPanel);
    h2 = plot(NaN, NaN, 'b', 'LineWidth', 1.5);
    hold on;
    h2_fill = fill(NaN, NaN, 'g', 'FaceAlpha', 0.2, 'EdgeColor', 'none');
    hold off;
    title('Correlation Counts');
    xlabel('Time Interval (ps)');
    ylabel('Counts per Bin (KHz)');
    grid on;
    xlim([-1500 1500]);

    subplot(3,1,3, 'Parent', plotPanel);
    h3 = plot(NaN, NaN, 'b', 'LineWidth', 1.5);
    hold on;
    h3_fill = fill(NaN, NaN, 'g', 'FaceAlpha', 0.2, 'EdgeColor', 'none');
    hold off;
    title('Coincidence counts');
    xlabel('Time Interval (ps)');
    ylabel('Counts per Bin (KHz)');
    grid on;

    % Control buttons
    startButton = uicontrol('Style', 'pushbutton', 'String', 'START', ...
        'Units', 'normalized', 'Position', [0.72 0.83 0.1 0.05], ...
        'Callback', @startMeasurement, ...
        'BackgroundColor', [0.5 1 0.5], ...
        'FontWeight', 'bold');

    stopButton = uicontrol('Style', 'pushbutton', 'String', 'STOP', ...
        'Units', 'normalized', 'Position', [0.84 0.83 0.1 0.05], ...
        'Callback', @stopMeasurement, ...
        'BackgroundColor', [1 0.5 0.5], ...
        'FontWeight', 'bold', ...
        'Enable', 'off');

    % Initialize Time Tagger
    try
        tagger = TimeTagger.createTimeTagger();
        fprintf('Time Tagger initialized successfully\n');
    catch ME
        errordlg(sprintf('Failed to initialize Time Tagger: %s\nCheck hardware connections and drivers.', ME.message));
        return;
    end

    % Store handles and data
    handles = struct();
    handles.tagger = tagger;
    handles.h1 = h1;
    handles.h2 = h2;
    handles.h2_fill = h2_fill;
    handles.h3 = h3;
    handles.h3_fill = h3_fill;
    handles.fig = fig;
    handles.continuousMode = true;
    handles.useTestSignal = true;
    handles.measurementRunning = false;
    handles.videoWriter = [];

    guidata(fig, handles);

    % Set default modes
    modeButtonGroup.SelectedObject = findobj(modeButtonGroup, 'Tag', 'continuous');
    sourceButtonGroup.SelectedObject = findobj(sourceButtonGroup, 'Tag', 'test');

    % Callback functions
    function modeChanged(~, event)
        handles = guidata(fig);
        handles.continuousMode = strcmp(event.NewValue.Tag, 'continuous');
        guidata(fig, handles);
    end

    function sourceChanged(~, event)
        handles = guidata(fig);
        handles.useTestSignal = strcmp(event.NewValue.Tag, 'test');
        guidata(fig, handles);
    end

    function startMeasurement(~, ~)
        handles = guidata(fig);

        % Get configuration from GUI
        config = struct();
        config.acq_time = str2double(acqTimeEdit.String);
        config.counter_bins = str2double(counterBinsEdit.String);
        config.counter_binwidth = str2double(counterBinwidthEdit.String);
        config.corr_binwidth = str2double(corrBinwidthEdit.String);
        config.corr_n_bins = str2double(corrBinsEdit.String);
        config.coinc_window = str2double(coincWindowEdit.String);
        config.manual_delay_ch2 = str2double(delayEdit.String);
        config.plot_xlim = [-1500 1500];
        config.use_test_signal = handles.useTestSignal;
        config.continuous_mode = handles.continuousMode;

        % Validate inputs
        fields = fieldnames(config);
        valid = true;
        for i = 1:length(fields)
            val = config.(fields{i});
            if isempty(val) || (isnumeric(val) && any(isnan(val)))
                valid = false;
                break;
            end
        end

        if ~valid
            errordlg('Please enter valid numeric values for all parameters');
            return;
        end

        % Get channels based on mode selection
        if config.use_test_signal
            channels = [1 2];
            handles.tagger.setTestSignal(1, true);
            handles.tagger.setTestSignal(2, true);
            fprintf('Using TEST SIGNAL mode (channels 1 and 2)\n');
        else
            handles.tagger.setTestSignal(1, false);
            handles.tagger.setTestSignal(2, false);
            channels = handles.tagger.getChannelList(TTChannelEdge.Rising);
            if numel(channels) < 2
                errordlg('Need at least 2 real channels available');
                return;
            end
            channels = channels(1:2);
            fprintf('Using REAL SIGNAL mode (channels %d and %d)\n', channels(1), channels(2));
        end

        % Apply manual delay
        handles.tagger.setInputDelay(channels(2), config.manual_delay_ch2);
        fprintf('Applied delay of %d ps to channel %d\n', config.manual_delay_ch2, channels(2));

        % Update handles
        handles.config = config;
        handles.channels = channels;
        handles.measurementRunning = true;
        handles.iteration = 0;

        % Setup for continuous mode
        if config.continuous_mode
            fprintf('Continuous mode active\n');
        end

        % Update UI
        startButton.Enable = 'off';
        stopButton.Enable = 'on';
        set(findall(configPanel, '-property', 'Enable'), 'Enable', 'off');

        guidata(fig, handles);

        % Start measurement
        measurementLoop();
    end

    function stopMeasurement(~, ~)
        handles = guidata(fig);
        handles.measurementRunning = false;
        guidata(fig, handles);
    end

    function measurementLoop()
        handles = guidata(fig);
        config = handles.config;

        % Normalization factor
        normalizationFactor = (1e12 / config.counter_binwidth) / 1e3;

        % Create counter for continuous mode
        if config.continuous_mode
            count = TTCounter(handles.tagger, handles.channels, config.counter_binwidth, config.counter_bins);
            count.start()
        end

        while handles.measurementRunning && ishandle(handles.fig)
            handles.iteration = handles.iteration + 1;
            
            try
                if config.continuous_mode
                    % Continuous mode - optimized data collection
                    data = count.getData() * normalizationFactor;
                    data = data';
                    time_vec = double(count.getIndex())/1e9;
                    time_vec = time_vec';
                    
                    % Update count rate plot
                    set(handles.h1(1), 'XData', time_vec, 'YData', data(:,1));
                    set(handles.h1(2), 'XData', time_vec, 'YData', data(:,2));
                    
                    % Update correlation plot occasionally to reduce load
                    if mod(handles.iteration, 5) == 0
                        [corr_time, corr_data, coinc_rate, CAR] = updateCorrelationPlot();
                    end
                    
                    pause(0.001); % Short pause for UI responsiveness
                else
                    % Single shot mode - complete measurement with saving
                    count = TTCounter(handles.tagger, handles.channels, config.counter_binwidth, config.counter_bins); 
                    pause(config.acq_time);
                    
                    % Get count data
                    data = count.getData() * normalizationFactor;
                    data = data';
                    time_vec = double(count.getIndex())/1e9;
                    time_vec = time_vec';

                    % Update plots
                    set(handles.h1(1), 'XData', time_vec, 'YData', data(:,1));
                    set(handles.h1(2), 'XData', time_vec, 'YData', data(:,2));
                    
                    % Get correlation data
                    [corr_time, corr_data, coinc_rate, CAR] = updateCorrelationPlot();
                    
                    % Save both count and correlation data
                    count_data = struct('time_ms', time_vec, 'ch1_kHz', data(:,1), 'ch2_kHz', data(:,2), 'config', config);
                    corr_data_struct = struct('time_ps', corr_time, 'counts', corr_data, ...
                                          'coinc_rate_cps', coinc_rate, 'CAR', CAR, 'config', config);
                    
                    timestamp = char(datetime('now','Format','yyyy-MM-dd_HHmmss'));
                    save(sprintf('TimeTaggerData_%s.mat', timestamp), 'count_data', 'corr_data_struct');
                    fprintf('Data saved to: TimeTaggerData_%s.mat\n', timestamp);
                    
                    handles.measurementRunning = false;
                end

                if ~handles.measurementRunning
                    break;
                end

            catch ME
                fprintf('Error in iteration %d: %s\n', handles.iteration, ME.message);
            end
        end

        % Clean up counter if it was created
        if config.continuous_mode && exist('count', 'var')
            clear count;
        end

        % Update UI
        startButton.Enable = 'on';
        stopButton.Enable = 'off';
        set(findall(configPanel, '-property', 'Enable'), 'Enable', 'on');

        fprintf('\nMeasurement was stopped by user.\n');
    end

    function [corr_time, corr_data, coinc_rate, CAR] = updateCorrelationPlot()
        handles = guidata(fig);
        config = handles.config;
        
        % Correlation measurement
        corr = TTCorrelation(handles.tagger, handles.channels(1), handles.channels(2), ...
            config.corr_binwidth, config.corr_n_bins);
        corr.startFor(config.acq_time * 1e12);
        corr.waitUntilFinished();

        corr_time = corr.getIndex();
        corr_time = corr_time';
        corr_data = corr.getData();
        corr_data = corr_data';

        % Coincidence analysis using the configured window
        effective_delay = 0;
        win_half = config.coinc_window/2;
        coinc_idx = (corr_time >= (effective_delay - win_half)) & ...
            (corr_time <= (effective_delay + win_half));
        sum_counts = sum(corr_data(coinc_idx));

        coinc_rate = sum_counts / config.acq_time;
        if config.continuous_mode
            avg_rate_ch1 = mean(get(handles.h1(1), 'YData'))*10^3;
            avg_rate_ch2 = mean(get(handles.h1(2), 'YData'))*10^3;
        else
            avg_rate_ch1 = mean(get(handles.h1(1), 'YData'))*10^3;
            avg_rate_ch2 = mean(get(handles.h1(2), 'YData'))*10^3;
        end
        CAR = coinc_rate / (avg_rate_ch1 * avg_rate_ch2 * config.coinc_window * 1e-12);

        % Update plots
        set(handles.h2, 'XData', corr_time, 'YData', corr_data*1e-3);
        fill_x = [effective_delay-win_half, effective_delay+win_half, ...
            effective_delay+win_half, effective_delay-win_half];
        fill_y = [0, 0, max(corr_data*1e-3), max(corr_data*1e-3)];
        set(handles.h2_fill, 'XData', fill_x, 'YData', fill_y);
        title(subplot(3,1,2), sprintf('Correlation Counts (Rate: %.2f kcps)', coinc_rate*1e-3));

        zoom_idx = (corr_time >= (effective_delay - 2*win_half)) & ...
            (corr_time <= (effective_delay + 2*win_half));
        zoom_time = corr_time(zoom_idx);
        zoom_data = corr_data(zoom_idx);

        set(handles.h3, 'XData', zoom_time, 'YData', zoom_data*1e-3);
        set(handles.h3_fill, 'XData', fill_x, 'YData', fill_y);
        title(subplot(3,1,3), sprintf('Coincidence Window (CAR: %.2f)', CAR));
        xlim(subplot(3,1,3), [effective_delay - 2*win_half, effective_delay + 2*win_half]);

        clear corr;
    end

    function closeGUI(~, ~)
        handles = guidata(fig);

        if handles.measurementRunning
            handles.measurementRunning = false;
            guidata(fig, handles);
        end

        if isfield(handles, 'videoWriter') && ~isempty(handles.videoWriter)
            close(handles.videoWriter);
        end

        if isfield(handles, 'tagger') && ~isempty(handles.tagger)
            freeTimeTagger(handles.tagger);
        end

        delete(fig);
    end
end