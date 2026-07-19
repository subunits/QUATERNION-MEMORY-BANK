# Quaternion Memory Bank System

A **struct-based memory management system** for storing, retrieving, and analyzing quaternion rotation states in MATLAB with persistent storage.

## Overview

The `QuaternionMemoryBank` class provides a robust framework for:

- **Saving** quaternion snapshots with metadata (timestamp, angle, label, description)
- **Loading** previously stored rotations
- **Analyzing** collections of rotation states
- **Exporting** data to CSV for external analysis
- **Organizing** rotation configurations with semantic labels

## Files

| File | Purpose |
|------|---------|
| `QuaternionMemoryBank.m` | Core class for memory management |
| `QuaternionVisualizationWithMemory.m` | Interactive visualization with integrated memory bank |
| `QuaternionMemoryBank_Examples.m` | 10 detailed usage examples |
| `MEMORY_BANK_README.md` | This documentation |

---

## Quick Start

### 1. Create a Memory Bank

```matlab
bank = QuaternionMemoryBank();
```

### 2. Add Snapshots

```matlab
% Define a quaternion and angle
q = [cos(pi/8), sin(pi/8), 0, 0];  % Quaternion [s, x, y, z]
theta = pi/4;                       % Angle in radians

% Add to memory bank
bank = bank.addSnapshot(q, theta, 'My First Rotation', 'Optional description');
```

### 3. View Stored Data

```matlab
bank.displaySummary();
```

### 4. Save & Load

```matlab
% Save to disk
bank.save('my_quaternions.mat');

% Load later
bank = QuaternionMemoryBank.load('my_quaternions.mat');
```

### 5. Export to CSV

```matlab
bank.exportCSV('quaternion_data.csv');
```

---

## Core Methods

### Constructor
```matlab
bank = QuaternionMemoryBank()
```
Creates an empty memory bank.

### Add Snapshot
```matlab
bank = bank.addSnapshot(quaternion, angle, label)
bank = bank.addSnapshot(quaternion, angle, label, description)
```

**Inputs:**
- `quaternion`: [1×4] or [4×1] array [s, x, y, z]
- `angle`: Rotation angle in radians
- `label`: String identifier (e.g., 'Home', 'Pose_1')
- `description`: (Optional) Detailed description

**Example:**
```matlab
q = [1, 0, 0, 0];  % Identity quaternion
bank = bank.addSnapshot(q, 0, 'Identity', 'No rotation');
```

---

### Find Snapshot
```matlab
idx = bank.findSnapshot(label)
```

Find snapshot index by label string.

**Example:**
```matlab
idx = bank.findSnapshot('Home');
if idx > 0
    fprintf('Found at index %d\n', idx);
end
```

---

### Get Snapshot
```matlab
[q, theta] = bank.getSnapshot(idx)
```

Retrieve quaternion and angle by index.

**Example:**
```matlab
[q, theta] = bank.getSnapshot(1);
fprintf('Quaternion: [%.4f, %.4f, %.4f, %.4f]\n', q(1), q(2), q(3), q(4));
fprintf('Angle: %.4f rad\n', theta);
```

---

### Delete Snapshot
```matlab
bank = bank.deleteSnapshot(idx)
```

Remove a snapshot by index.

**Example:**
```matlab
bank = bank.deleteSnapshot(2);  % Remove snapshot 2
```

---

### Display Summary
```matlab
bank.displaySummary()
```

Print formatted table of all stored snapshots. Useful for interactive inspection.

**Output:**
```
========== QUATERNION MEMORY BANK SUMMARY ==========
Total snapshots: 3

ID  | Timestamp                | Angle (rad) | Label           | Description
--- | ---------------------- | ----------- | --------------- | ---------------------------
  1 | 23-Jul-2026 14:32:15 |     0.0000 | Identity        | No rotation
  2 | 23-Jul-2026 14:32:16 |     1.5708 | 90_degree       | Quarter turn
  3 | 23-Jul-2026 14:32:17 |     3.1416 | 180_degree      | Half rotation
===================================================
```

---

### Save to MAT File
```matlab
bank.save(filename)
```

Persist memory bank to disk in MATLAB binary format (`.mat`).

**Example:**
```matlab
bank.save('important_rotations.mat');
% Output: Memory bank saved to: important_rotations.mat
```

---

### Load from MAT File
```matlab
bank = QuaternionMemoryBank.load(filename)
```

Restore memory bank from saved file.

**Example:**
```matlab
bank = QuaternionMemoryBank.load('important_rotations.mat');
% Output: Memory bank loaded from: important_rotations.mat
```

---

### Export to CSV
```matlab
bank.exportCSV(filename)
```

Save memory bank to CSV format with all metadata and quaternion components. Useful for analysis in Python, Excel, etc.

**Output CSV Structure:**
```
Timestamp,Angle,Label,Description,Q_scalar,Q_x,Q_y,Q_z
23-Jul-2026 14:32:15,0,Identity,No rotation,1.0000,0.0000,0.0000,0.0000
23-Jul-2026 14:32:16,1.5708,90_degree,Quarter turn,0.7071,0.7071,0.0000,0.0000
```

---

## Properties

| Property | Type | Description |
|----------|------|-------------|
| `history` | N×4 double | Quaternion states [s, x, y, z] |
| `metadata` | Table | Timestamps, angles, labels, descriptions |
| `filepath` | string | Last save/load location |

### Accessing Properties Directly

```matlab
% Get all quaternions
all_quaternions = bank.history;

% Get metadata table
metadata_table = bank.metadata;

% Access specific column
angles = bank.metadata.Angle;
labels = bank.metadata.Label;
timestamps = bank.metadata.Timestamp;

% Iterate through all snapshots
for i = 1:size(bank.history, 1)
    q = bank.history(i, :);
    label = bank.metadata.Label(i);
    fprintf('%s: %s\n', label, mat2str(q));
end
```

---

## Usage Patterns

### Pattern 1: Reference Pose Library

Store key poses for your application:

```matlab
library = QuaternionMemoryBank();
library = library.addSnapshot([1, 0, 0, 0], 0, 'Home', 'Default position');
library = library.addSnapshot([0.7071, 0.7071, 0, 0], pi/2, 'Left_90', '90° left');
library = library.addSnapshot([0.7071, -0.7071, 0, 0], -pi/2, 'Right_90', '90° right');

library.save('robot_poses.mat');
```

Later, load and use:
```matlab
poses = QuaternionMemoryBank.load('robot_poses.mat');
[home_q, ~] = poses.getSnapshot(poses.findSnapshot('Home'));
% Use home_q for initialization
```

### Pattern 2: Experimental Data Logging

Record sensor measurements during experiments:

```matlab
experiment = QuaternionMemoryBank();

% Simulated sensor stream
for t = 1:10
    % Get sensor quaternion (your code)
    q_sensor = sensorRead();
    angle = computeAngle(q_sensor);
    
    experiment = experiment.addSnapshot(q_sensor, angle, ...
        sprintf('t=%d', t), sprintf('Measurement at time=%d', t));
end

experiment.save(sprintf('experiment_%s.mat', datetime('now', 'Format', 'yyyyMMdd_HHmmss')));
experiment.exportCSV('experimental_data.csv');
```

### Pattern 3: Visualization with Memory

Use with `QuaternionVisualizationWithMemory.m`:

1. Run the visualization script
2. Adjust slider to interesting rotations
3. Click "Save Snapshot" and label each pose
4. Use dropdown to recall saved poses
5. Click "View Bank" to see all stored states
6. Click "Export CSV" to analyze data externally

### Pattern 4: Real-time Application State

Save application configuration states:

```matlab
app_state = QuaternionMemoryBank();

function saveApplicationState(orientation)
    global app_state;
    app_state = app_state.addSnapshot(orientation, ...
        computeAngle(orientation), ...
        sprintf('State_%d', size(app_state.history, 1)), ...
        'Application checkpoint');
end

function restoreApplicationState(idx)
    global app_state;
    [q, ~] = app_state.getSnapshot(idx);
    applyOrientation(q);
end
```

---

## Data Structure Details

### Memory Bank Structure

```matlab
struct
├── history: [N × 4] double
│   └── Each row: [scalar_part, x_component, y_component, z_component]
├── metadata: table
│   ├── Timestamp: [N × 1] datetime
│   ├── Angle: [N × 1] double (radians)
│   ├── Label: [N × 1] string
│   └── Description: [N × 1] string
└── filepath: string (last save location)
```

### Quaternion Format

All quaternions are stored as **[s, x, y, z]** (scalar first):

```
q = [cos(θ/2), u_x·sin(θ/2), u_y·sin(θ/2), u_z·sin(θ/2)]

where:
  θ   = rotation angle (stored separately in metadata.Angle)
  u   = [u_x, u_y, u_z] = unit rotation axis
```

---

## Examples

Run the comprehensive examples:

```matlab
QuaternionMemoryBank_Examples
```

This covers:
1. Basic snapshot creation
2. Viewing memory bank contents
3. Retrieving specific snapshots
4. Save/load operations
5. CSV export
6. Modifying memory banks
7. Simulated sensor data
8. Statistical analysis
9. Metadata access
10. Practical workflows

---

## Integration with Visualization

### Using with QuaternionVisualizationWithMemory.m

The enhanced visualization includes:

**UI Controls:**
- **Slider**: Adjust rotation angle interactively
- **Angle Display**: Shows current angle in radians and degrees
- **Save Snapshot**: Create labeled bookmark of current rotation
- **Load Snapshot**: Dropdown menu to recall saved poses
- **View Bank**: Display summary in Command Window
- **Export CSV**: Save all data to file
- **Clear Bank**: Remove all snapshots (with confirmation)

**Workflow:**
1. Launch the visualization
2. Adjust slider to find interesting rotations
3. Click "Save Snapshot" when you find something interesting
4. Give it a descriptive label and optional notes
5. Use dropdown to jump between saved poses
6. Export to CSV for analysis

---

## Advanced Topics

### Batch Import from Array

```matlab
% Suppose you have quaternions and angles from another source
quaternions = [
    1.0000, 0.0000, 0.0000, 0.0000;
    0.9239, 0.3827, 0.0000, 0.0000;
    0.7071, 0.7071, 0.0000, 0.0000;
];
angles = [0, pi/8, pi/4];
labels = {'Pose_1', 'Pose_2', 'Pose_3'};

bank = QuaternionMemoryBank();
for i = 1:size(quaternions, 1)
    bank = bank.addSnapshot(quaternions(i, :), angles(i), labels{i});
end
```

### Access Quaternion Components

```matlab
% Get all quaternion components as separate arrays
scalars = bank.history(:, 1);
x_parts = bank.history(:, 2);
y_parts = bank.history(:, 3);
z_parts = bank.history(:, 4);

% Compute quaternion norms (should be ~1 for unit quaternions)
norms = sqrt(sum(bank.history.^2, 2));

% Find quaternions with specific properties
large_x = bank.history(bank.history(:, 2) > 0.5, :);
```

### Statistical Analysis

```matlab
% Angle statistics
angles = bank.metadata.Angle;
fprintf('Mean angle: %.4f rad (%.2f°)\n', mean(angles), rad2deg(mean(angles)));
fprintf('Angle range: %.4f to %.4f rad\n', min(angles), max(angles));

% Quaternion statistics
fprintf('Mean quaternion: [%.4f, %.4f, %.4f, %.4f]\n', ...
    mean(bank.history, 1));
fprintf('Quaternion std dev: [%.4f, %.4f, %.4f, %.4f]\n', ...
    std(bank.history, 1));
```

---

## Best Practices

1. **Use Descriptive Labels**: Label snapshots with meaningful names
   ```matlab
   bank = bank.addSnapshot(q, theta, 'home_position', 'Robot home pose');
   ```

2. **Save Regularly**: Don't lose work
   ```matlab
   bank.save('my_rotations.mat');
   ```

3. **Export for Backup**: Keep CSV copies
   ```matlab
   bank.exportCSV('backup.csv');
   ```

4. **Check Before Deleting**: Verify index before removing
   ```matlab
   bank.displaySummary();
   bank = bank.deleteSnapshot(2);  % After visual confirmation
   ```

5. **Document Snapshots**: Use descriptions for context
   ```matlab
   bank = bank.addSnapshot(q, theta, 'calibration_1', ...
       'Calibration measurement taken after 2-hour warmup');
   ```

6. **Organize by Convention**: Use consistent naming
   ```matlab
   % Good naming patterns:
   'ref_pose_1'
   'calibration_2024_07_23'
   'measurement_trial_A'
   ```

---

## Troubleshooting

### Issue: "Quaternion must be [1x4] or [4x1] array"

**Solution**: Ensure quaternion is [s, x, y, z] format with 4 elements:
```matlab
q = [cos(angle/2), axis * sin(angle/2)];  % Correct
```

### Issue: Snapshot not found

**Solution**: Check label spelling (case-sensitive):
```matlab
bank.displaySummary();  % View all labels
idx = bank.findSnapshot('Correct_Label');
```

### Issue: Can't load saved file

**Solution**: Ensure file exists and is in current directory:
```matlab
if isfile('quaternion_memory.mat')
    bank = QuaternionMemoryBank.load('quaternion_memory.mat');
else
    error('File not found');
end
```

---

## Performance Considerations

- **Small banks** (< 1000 snapshots): No issues
- **Medium banks** (1000-10000): Negligible overhead
- **Large banks** (> 10000): Consider splitting into multiple files

---

## License & Citation

For academic use, cite the QuaternionMemoryBank class in your work.

---

## Version History

- **v1.0** (Jul 2026): Initial release
  - Core memory bank functionality
  - MAT file save/load
  - CSV export
  - Integrated visualization

---

## Contact & Support

For issues or feature requests, refer to the main quaternion visualization project repository.

---

**Happy quaternion storing!** 🎯
