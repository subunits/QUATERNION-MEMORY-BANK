%% QUATERNION VISUALIZATION WITH MEMORY BANK
% Interactive visualization of quaternion rotations with persistent storage
% of interesting states, snapshots, and analysis.
%
% Features:
% - Interactive slider for rotation angle control
% - Save/load snapshots to memory bank
% - View saved states in dropdown
% - Export history to CSV
% - Full S^3 and 3D rotation visualization

clear all; close all; clc;

%% Setup
% Create figure with optimized layout
fig = figure('Name', 'Quaternion Visualization with Memory Bank', ...
    'NumberTitle', 'off', 'Position', [100 100 1400 700]);

% Create memory bank
global MEMORY_BANK;
MEMORY_BANK = QuaternionMemoryBank();

% Rotation axis (fixed for this demo)
u = [0, 1, 0];  % Rotate around Y-axis

% Angle range
theta_min = 0;
theta_max = 2*pi;

%% Left Panel: S^3 Projection with Quaternion Path
ax_left = subplot(1, 2, 1);
hold on; grid on; axis equal; box on;
xlabel('X'); ylabel('Y'); zlabel('Z');
title('Quaternion Path on S^3 (3D Projection)');
set(ax_left, 'View', [45, 30]);
set(ax_left, 'XLim', [-1.5 1.5], 'YLim', [-1.5 1.5], 'ZLim', [-1.5 1.5]);

% Precompute quaternion path
theta_path = linspace(theta_min, theta_max, 100);
quat_path = zeros(length(theta_path), 4);
for i = 1:length(theta_path)
    s = cos(theta_path(i)/2);
    v = u * sin(theta_path(i)/2);
    quat_path(i, :) = [s, v];
end

% Plot full path
plot3(quat_path(:,2), quat_path(:,3), quat_path(:,4), ...
    'b-', 'LineWidth', 1.5, 'DisplayName', 'Quaternion path');

% Mirror path (±q double cover)
plot3(-quat_path(:,2), -quat_path(:,3), -quat_path(:,4), ...
    'b--', 'LineWidth', 0.5, 'Color', [0.7 0.7 1], 'DisplayName', '±q mirror');

% Current quaternion marker
h_quat_marker = plot3(0, 0, 0, 'ro', 'MarkerSize', 10, 'MarkerFaceColor', 'r', ...
    'DisplayName', 'Current quaternion');

legend('Location', 'northeast');

%% Right Panel: 3D Vector Rotation
ax_right = subplot(1, 2, 2);
hold on; grid on; axis equal; box on;
xlabel('X'); ylabel('Y'); zlabel('Z');
title('3D Vector Rotation');
set(ax_right, 'View', [45, 30]);
set(ax_right, 'XLim', [-1.5 1.5], 'YLim', [-1.5 1.5], 'ZLim', [-1.5 1.5]);

% Reference vector (blue)
v_ref = [1, 0, 0];  % Point along X-axis
h_v_ref = quiver3(0, 0, 0, v_ref(1), v_ref(2), v_ref(3), ...
    'b', 'LineWidth', 2, 'DisplayName', 'Reference vector');

% Rotated vector (red)
h_v_rot = quiver3(0, 0, 0, v_ref(1), v_ref(2), v_ref(3), ...
    'r', 'LineWidth', 2, 'DisplayName', 'Rotated vector');

legend('Location', 'northeast');

%% Bottom Control Panel
% Slider for angle
panel_height = 0.12;
uicontrol('Style', 'text', 'String', 'Rotation Angle θ (radians):', ...
    'Units', 'normalized', 'Position', [0.05 0.02 0.15 0.04], ...
    'FontSize', 11, 'HorizontalAlignment', 'left');

h_slider = uicontrol('Style', 'slider', ...
    'Units', 'normalized', 'Position', [0.05 0.08 0.35 0.03], ...
    'Min', theta_min, 'Max', theta_max, 'Value', 0, ...
    'Callback', @updateVisualization);

h_angle_text = uicontrol('Style', 'text', 'String', '0.0000 rad (0°)', ...
    'Units', 'normalized', 'Position', [0.42 0.08 0.12 0.03], ...
    'FontSize', 10, 'BackgroundColor', 'white');

%% Memory Bank Controls
% Save snapshot button
uicontrol('Style', 'pushbutton', 'String', 'Save Snapshot', ...
    'Units', 'normalized', 'Position', [0.55 0.08 0.12 0.03], ...
    'Callback', @saveSnapshot, 'FontSize', 10);

% Load snapshot dropdown
uicontrol('Style', 'text', 'String', 'Load Snapshot:', ...
    'Units', 'normalized', 'Position', [0.68 0.08 0.08 0.03], ...
    'FontSize', 10, 'HorizontalAlignment', 'left');

h_dropdown = uicontrol('Style', 'popupmenu', 'String', {'None'}, ...
    'Units', 'normalized', 'Position', [0.77 0.08 0.12 0.03], ...
    'Callback', @loadSnapshot, 'FontSize', 10);

% View bank button
uicontrol('Style', 'pushbutton', 'String', 'View Bank', ...
    'Units', 'normalized', 'Position', [0.55 0.03 0.12 0.03], ...
    'Callback', @viewBank, 'FontSize', 10);

% Export CSV button
uicontrol('Style', 'pushbutton', 'String', 'Export CSV', ...
    'Units', 'normalized', 'Position', [0.68 0.03 0.12 0.03], ...
    'Callback', @exportBank, 'FontSize', 10);

% Clear button
uicontrol('Style', 'pushbutton', 'String', 'Clear Bank', ...
    'Units', 'normalized', 'Position', [0.81 0.03 0.12 0.03], ...
    'Callback', @clearBank, 'FontSize', 10);

%% Callbacks
    function updateVisualization(~, ~)
        theta = h_slider.Value;
        
        % Update angle display
        degrees = rad2deg(theta);
        set(h_angle_text, 'String', sprintf('%.4f rad (%.1f°)', theta, degrees));
        
        % Compute quaternion: q = [cos(θ/2), u*sin(θ/2)]
        s = cos(theta/2);
        v = u * sin(theta/2);
        q = [s, v];
        
        % Update left panel: quaternion marker
        set(h_quat_marker, 'XData', q(2), 'YData', q(3), 'ZData', q(4));
        
        % Update right panel: rotated vector
        % Rotation: v' = q * v * q^(-1)
        v_rotated = rotateVectorByQuaternion(v_ref, q);
        
        delete(h_v_rot);
        h_v_rot = quiver3(ax_right, 0, 0, 0, v_rotated(1), v_rotated(2), v_rotated(3), ...
            'r', 'LineWidth', 2, 'DisplayName', 'Rotated vector');
        
        drawnow;
    end

    function saveSnapshot(~, ~)
        theta = h_slider.Value;
        s = cos(theta/2);
        v = u * sin(theta/2);
        q = [s, v];
        
        % Prompt for label and description
        dlg = inputdlg({'Label (e.g., "Home", "Interesting pose"):', ...
                        'Description (optional):'}, ...
                       'Save Snapshot', [1 50; 3 50]);
        
        if ~isempty(dlg)
            label = dlg{1};
            if isempty(label)
                label = sprintf('Snapshot %d', size(MEMORY_BANK.history, 1) + 1);
            end
            description = dlg{2};
            
            % Add to memory bank
            MEMORY_BANK = MEMORY_BANK.addSnapshot(q, theta, label, description);
            
            % Update dropdown
            labels = cellstr(MEMORY_BANK.metadata.Label);
            set(h_dropdown, 'String', labels);
            
            % Notify user
            msgbox(sprintf('Snapshot saved: %s', label), 'Success');
        end
    end

    function loadSnapshot(~, ~)
        idx = h_dropdown.Value;
        if idx > 0 && idx <= size(MEMORY_BANK.history, 1)
            [q, theta] = MEMORY_BANK.getSnapshot(idx);
            
            % Update slider and visualization
            set(h_slider, 'Value', theta);
            updateVisualization();
        end
    end

    function viewBank(~, ~)
        MEMORY_BANK.displaySummary();
    end

    function exportBank(~, ~)
        [filename, pathname] = uiputfile('*.csv', 'Export Memory Bank to CSV');
        if filename ~= 0
            full_path = fullfile(pathname, filename);
            MEMORY_BANK.exportCSV(full_path);
            msgbox(sprintf('Exported to: %s', full_path), 'Success');
        end
    end

    function clearBank(~, ~)
        answer = questdlg('Clear all snapshots? This cannot be undone.', ...
                          'Confirm Clear', 'Yes', 'No', 'No');
        if strcmp(answer, 'Yes')
            MEMORY_BANK = QuaternionMemoryBank();
            set(h_dropdown, 'String', {'None'});
            msgbox('Memory bank cleared.', 'Success');
        end
    end

end

%% Helper Function: Rotate Vector by Quaternion
function v_rot = rotateVectorByQuaternion(v, q)
    % v_rot = q * v * q^{-1}
    % v = [0, x, y, z], q = [s, x, y, z]
    
    s = q(1);
    qv = q(2:4);
    
    % Quaternion multiplication: q * v * q^{-1}
    v_quat = [0, v];
    
    % q * v
    temp = quaternionProduct([s, qv], v_quat);
    
    % (q * v) * q^{-1}
    q_inv = [s, -qv];  % q^{-1} for unit quaternion
    result = quaternionProduct(temp, q_inv);
    
    v_rot = result(2:4);
end

function result = quaternionProduct(q1, q2)
    % Quaternion product: q1 * q2
    % q = [s, x, y, z]
    
    s1 = q1(1); v1 = q1(2:4);
    s2 = q2(1); v2 = q2(2:4);
    
    s = s1*s2 - dot(v1, v2);
    v = s1*v2 + s2*v1 + cross(v1, v2);
    
    result = [s, v];
end
