%% QUATERNION MEMORY BANK - USAGE EXAMPLES
% This script demonstrates how to use QuaternionMemoryBank for storing
% and managing quaternion rotation states.

clear all; close all; clc;

%% EXAMPLE 1: Basic Snapshot Creation and Retrieval
fprintf('========== EXAMPLE 1: Basic Usage ==========\n\n');

% Create a new memory bank
bank = QuaternionMemoryBank();
fprintf('Created new memory bank.\n\n');

% Define some interesting rotations
rotations = {
    struct('q', [1, 0, 0, 0],          'theta', 0,        'label', 'Identity', 'desc', 'No rotation'),
    struct('q', [cos(pi/8), sin(pi/8), 0, 0], 'theta', pi/4, 'label', '45° X-axis', 'desc', 'Quarter turn around X'),
    struct('q', [cos(pi/4), 0, sin(pi/4), 0], 'theta', pi/2, 'label', '90° Y-axis', 'desc', 'Half turn around Y'),
    struct('q', [1/sqrt(2), 1/sqrt(2), 0, 0], 'theta', pi, 'label', '180° X-axis', 'desc', 'Full rotation'),
};

% Add snapshots to memory bank
for i = 1:length(rotations)
    rot = rotations{i};
    bank = bank.addSnapshot(rot.q, rot.theta, rot.label, rot.desc);
    fprintf('Added snapshot: %s\n', rot.label);
end

fprintf('\n');

%% EXAMPLE 2: View Memory Bank Contents
fprintf('========== EXAMPLE 2: View Memory Bank ==========\n\n');

bank.displaySummary();

%% EXAMPLE 3: Retrieve Specific Snapshots
fprintf('========== EXAMPLE 3: Retrieve Snapshots ==========\n\n');

% Find by index
idx = 2;
[q, theta] = bank.getSnapshot(idx);
fprintf('Snapshot at index %d:\n', idx);
fprintf('  Quaternion: [%.4f, %.4f, %.4f, %.4f]\n', q(1), q(2), q(3), q(4));
fprintf('  Angle: %.4f rad (%.2f°)\n\n', theta, rad2deg(theta));

% Find by label
label = '90° Y-axis';
idx = bank.findSnapshot(label);
if idx > 0
    [q, theta] = bank.getSnapshot(idx);
    fprintf('Found snapshot "%s" at index %d\n', label, idx);
    fprintf('  Quaternion: [%.4f, %.4f, %.4f, %.4f]\n', q(1), q(2), q(3), q(4));
    fprintf('  Angle: %.4f rad (%.2f°)\n\n', theta, rad2deg(theta));
else
    fprintf('Snapshot "%s" not found.\n\n', label);
end

%% EXAMPLE 4: Save to File
fprintf('========== EXAMPLE 4: Save and Load ==========\n\n');

filename = 'quaternion_memory_example.mat';
bank.save(filename);

%% EXAMPLE 5: Load from File
bank_loaded = QuaternionMemoryBank.load(filename);
fprintf('Loaded memory bank has %d snapshots.\n\n', size(bank_loaded.history, 1));

%% EXAMPLE 6: Export to CSV
fprintf('========== EXAMPLE 5: Export to CSV ==========\n\n');

csv_filename = 'quaternion_data.csv';
bank.exportCSV(csv_filename);

%% EXAMPLE 7: Modify Memory Bank
fprintf('========== EXAMPLE 6: Modify Memory Bank ==========\n\n');

fprintf('Before deletion: %d snapshots\n', size(bank.history, 1));
bank = bank.deleteSnapshot(2);  % Delete the second snapshot
fprintf('After deletion: %d snapshots\n\n', size(bank.history, 1));

bank.displaySummary();

%% EXAMPLE 8: Create Memory Bank from Sensor Data
fprintf('========== EXAMPLE 7: Simulated Sensor Stream ==========\n\n');

sensor_bank = QuaternionMemoryBank();

% Simulate 5 measurements from a sensor
fprintf('Recording sensor measurements...\n');
for i = 1:5
    % Simulate quaternion from sensor
    angle = i * pi/10;  % Increasing angle
    axis = [0, 1, 0];   % Y-axis rotation
    
    q = [cos(angle/2), axis * sin(angle/2)];
    
    % Add to bank with timestamp label
    label = sprintf('Measurement_%d', i);
    sensor_bank = sensor_bank.addSnapshot(q, angle, label, ...
        sprintf('Sensor reading at iteration %d', i));
end

sensor_bank.displaySummary();

%% EXAMPLE 9: Analysis and Statistics
fprintf('========== EXAMPLE 8: Analysis ==========\n\n');

% Compute statistics
angles = sensor_bank.metadata.Angle;
fprintf('Angle Statistics:\n');
fprintf('  Min: %.4f rad (%.2f°)\n', min(angles), rad2deg(min(angles)));
fprintf('  Max: %.4f rad (%.2f°)\n', max(angles), rad2deg(max(angles)));
fprintf('  Mean: %.4f rad (%.2f°)\n', mean(angles), rad2deg(mean(angles)));
fprintf('  Std Dev: %.4f rad\n\n', std(angles));

% Access quaternion components
fprintf('Quaternion Components:\n');
fprintf('%-15s | %-10s | %-10s | %-10s | %-10s\n', ...
    'Label', 'Scalar', 'X', 'Y', 'Z');
fprintf('%s\n', repmat('-', 1, 65));

for i = 1:size(sensor_bank.history, 1)
    q = sensor_bank.history(i, :);
    label = sensor_bank.metadata.Label(i);
    fprintf('%-15s | %10.6f | %10.6f | %10.6f | %10.6f\n', ...
        label, q(1), q(2), q(3), q(4));
end

fprintf('\n');

%% EXAMPLE 10: Work with Memory Bank Metadata
fprintf('========== EXAMPLE 9: Metadata Access ==========\n\n');

% Access metadata table directly
fprintf('Full Metadata Table:\n');
disp(sensor_bank.metadata);

fprintf('\n');

%% EXAMPLE 11: Dynamic Memory Bank Management
fprintf('========== EXAMPLE 10: Practical Workflow ==========\n\n');

workflow_bank = QuaternionMemoryBank();

% Step 1: Record important poses
fprintf('Step 1: Recording reference poses...\n');
workflow_bank = workflow_bank.addSnapshot([1, 0, 0, 0], 0, 'Rest', 'Initial rest position');
workflow_bank = workflow_bank.addSnapshot([0.7071, 0.7071, 0, 0], pi/2, 'Config_A', 'Configuration A');
workflow_bank = workflow_bank.addSnapshot([0.7071, 0, 0.7071, 0], pi/2, 'Config_B', 'Configuration B');

% Step 2: Display what we have
fprintf('Step 2: Current stored configurations:\n');
workflow_bank.displaySummary();

% Step 3: Save for later
fprintf('Step 3: Saving configuration...\n');
workflow_bank.save('workflow_configurations.mat');

% Step 4: Simulate loading in another session
fprintf('Step 4: Simulating new session - loading configuration...\n');
restored_bank = QuaternionMemoryBank.load('workflow_configurations.mat');
fprintf('Successfully loaded %d configurations.\n\n', size(restored_bank.history, 1));

%% Cleanup
fprintf('========== Cleanup ==========\n\n');
fprintf('Example files created:\n');
fprintf('  - quaternion_memory_example.mat\n');
fprintf('  - quaternion_data.csv\n');
fprintf('  - workflow_configurations.mat\n');
fprintf('\nYou can delete these files or keep them as reference.\n');
