classdef QuaternionMemoryBank
    % QuaternionMemoryBank: Struct-based memory system for quaternion states
    
    properties
        history       % N x 4 array of quaternions [s, x, y, z]
        metadata      % Table with columns: Timestamp, Angle, Label, Description
        filepath      % Last save/load location
    end
    
    methods
        function obj = QuaternionMemoryBank()
            % Constructor: Initialize empty memory bank with corrected table definition
            obj.history = [];
            obj.metadata = table('Size', [0, 4], ...
                'VariableNames', {'Timestamp', 'Angle', 'Label', 'Description'}, ...
                'VariableTypes', {'datetime', 'double', 'string', 'string'});
            obj.filepath = '';
        end
        
        function obj = addSnapshot(obj, quaternion, angle, label, description)
            if nargin < 5
                description = "";
            end
            
            q = quaternion(:)';
            if size(q, 2) ~= 4
                error('Quaternion must be [1x4] or [4x1] array [s, x, y, z]');
            end
            
            obj.history(end+1, :) = q;
            new_row = table(datetime('now'), angle, string(label), string(description), ...
                'VariableNames', {'Timestamp', 'Angle', 'Label', 'Description'});
            obj.metadata = [obj.metadata; new_row];
        end
        
        function idx = findSnapshot(obj, label)
            matches = strcmp(obj.metadata.Label, label);
            indices = find(matches);
            if isempty(indices)
                idx = 0;
            else
                idx = indices(1);
            end
        end
        
        function [q, theta] = getSnapshot(obj, idx)
            if idx > 0 && idx <= size(obj.history, 1)
                q = obj.history(idx, :);
                theta = obj.metadata.Angle(idx);
            else
                error('Invalid snapshot index: %d', idx);
            end
        end
        
        function obj = deleteSnapshot(obj, idx)
            if idx > 0 && idx <= size(obj.history, 1)
                obj.history(idx, :) = [];
                obj.metadata(idx, :) = [];
            else
                error('Invalid snapshot index: %d', idx);
            end
        end
        
        function displaySummary(obj)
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
                fprintf('%3d | %s | %10.4f | %-20s | %s\n', ...
                    i, obj.metadata.Timestamp(i), obj.metadata.Angle(i), ...
                    obj.metadata.Label(i), obj.metadata.Description(i));
            end
            fprintf('===================================================\n\n');
        end
        
        function save(obj, filename)
            bank = obj;
            save(filename, 'bank');
            obj.filepath = filename;
            fprintf('Memory bank saved to: %s\n', filename);
        end
        
        function exportCSV(obj, filename)
            export_table = obj.metadata;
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
