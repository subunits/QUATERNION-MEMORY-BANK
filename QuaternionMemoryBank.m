classdef QuaternionMemoryBank
    % QuaternionMemoryBank: Struct-based memory system for quaternion states
    %
    % This class manages a collection of quaternion snapshots with associated
    % metadata, enabling easy saving, loading, and analysis of rotation states.
    %
    % Usage:
    %   bank = QuaternionMemoryBank();
    %   bank = bank.addSnapshot(q, theta, label, description);
    %   bank.save('mybank.mat');
    %   bank = QuaternionMemoryBank.load('mybank.mat');
    %
    % Properties:
    %   history  - Array of quaternion states
    %   metadata - Table with timestamps, angles, labels, descriptions
    %   filepath - Current save location
    
    properties
        history       % N x 4 array of quaternions [s, x, y, z]
        metadata      % Table with columns: Timestamp, Angle, Label, Description
        filepath      % Last save/load location
    end
    
    methods
        function obj = QuaternionMemoryBank()
            % Constructor: Initialize empty memory bank
            obj.history = [];
            obj.metadata = table([], [], {}, {}, ...
                'VariableNames', {'Timestamp', 'Angle', 'Label', 'Description'}, ...
                'VariableTypes', {'datetime', 'double', 'string', 'string'});
            obj.filepath = '';
        end
        
        function obj = addSnapshot(obj, quaternion, angle, label, description)
            % addSnapshot: Add a new quaternion state to the memory bank
            %
            % Syntax:
            %   bank = bank.addSnapshot(q, theta, label)
            %   bank = bank.addSnapshot(q, theta, label, description)
            %
            % Inputs:
            %   quaternion   - [1x4] or [4x1] quaternion [s, x, y, z]
            %   angle        - Rotation angle in radians
            %   label        - String label for snapshot (e.g., 'Home', 'Interesting pose')
            %   description  - (Optional) String description
            
            if nargin < 5
                description = "";
            end
            
            % Ensure quaternion is row vector
            q = quaternion(:)';
            if size(q, 2) ~= 4
                error('Quaternion must be [1x4] or [4x1] array [s, x, y, z]');
            end
            
            % Add to history
            obj.history(end+1, :) = q;
            
            % Create new metadata row
            new_row = table(datetime('now'), angle, string(label), string(description), ...
                'VariableNames', {'Timestamp', 'Angle', 'Label', 'Description'});
            obj.metadata = [obj.metadata; new_row];
        end
        
        function idx = findSnapshot(obj, label)
            % findSnapshot: Find snapshot index by label
            %
            % Syntax:
            %   idx = bank.findSnapshot('Home');
            %
            % Output:
            %   idx - Index in history array (0 if not found)
            
            matches = strcmp(obj.metadata.Label, label);
            indices = find(matches);
            if isempty(indices)
                idx = 0;
            else
                idx = indices(1);  % Return first match
            end
        end
        
        function [q, theta] = getSnapshot(obj, idx)
            % getSnapshot: Retrieve quaternion and angle by index
            %
            % Syntax:
            %   [q, theta] = bank.getSnapshot(1);
            %   [q, theta] = bank.getSnapshot(bank.findSnapshot('Home'));
            
            if idx > 0 && idx <= size(obj.history, 1)
                q = obj.history(idx, :);
                theta = obj.metadata.Angle(idx);
            else
                error('Invalid snapshot index: %d', idx);
            end
        end
        
        function obj = deleteSnapshot(obj, idx)
            % deleteSnapshot: Remove a snapshot by index
            
            if idx > 0 && idx <= size(obj.history, 1)
                obj.history(idx, :) = [];
                obj.metadata(idx, :) = [];
            else
                error('Invalid snapshot index: %d', idx);
            end
        end
        
        function displaySummary(obj)
            % displaySummary: Print summary of all stored snapshots
            
            n = size(obj.history, 1);
            if n == 0
                fprintf('Memory bank is empty.\n');
                return;
            end
            
            fprintf('\n========== QUATERNION MEMORY BANK SUMMARY ==========\n');
            fprintf('Total snapshots: %d\n\n', n);
            fprintf('%-3s | %-20s | %-10s | %-20s | %s\n', ...
                'ID', 'Timestamp', 'Angle (rad)', 'Label', 'Description');
            fprintf('%s\n', repmat('-', 1, 90));
            
            for i = 1:n
                q = obj.history(i, :);
                ts = obj.metadata.Timestamp(i);
                ang = obj.metadata.Angle(i);
                lbl = obj.metadata.Label(i);
                desc = obj.metadata.Description(i);
                
                fprintf('%3d | %s | %10.4f | %-20s | %s\n', ...
                    i, ts, ang, lbl, desc);
            end
            fprintf('===================================================\n\n');
        end
        
        function save(obj, filename)
            % save: Persist memory bank to MAT file
            %
            % Syntax:
            %   bank.save('my_memory.mat');
            
            bank = obj;  % Local copy for saving
            save(filename, 'bank');
            obj.filepath = filename;
            fprintf('Memory bank saved to: %s\n', filename);
        end
        
        function exportCSV(obj, filename)
            % exportCSV: Export metadata to CSV for external analysis
            %
            % Syntax:
            %   bank.exportCSV('snapshots.csv');
            
            export_table = obj.metadata;
            % Add quaternion components
            export_table.Q_scalar = obj.history(:, 1);
            export_table.Q_x = obj.history(:, 2);
            export_table.Q_y = obj.history(:, 3);
            export_table.Q_z = obj.history(:, 4);
            
            writetable(export_table, filename);
            fprintf('Memory bank exported to CSV: %s\n', filename);
        end
    end
    
    methods (Static)
        function obj = load(filename)
            % load: Restore memory bank from MAT file
            %
            % Syntax:
            %   bank = QuaternionMemoryBank.load('my_memory.mat');
            
            if ~isfile(filename)
                error('File not found: %s', filename);
            end
            
            data = load(filename);
            obj = data.bank;
            obj.filepath = filename;
            fprintf('Memory bank loaded from: %s\n', filename);
        end
    end
end
