# 🗄️ Trimodal Dataset Pipeline

<!-- Banner -->
<p align="center">
  <img src="https://capsule-render.vercel.app/api?type=waving&color=0:0f2027,50:203a43,100:2c5364&height=200&section=header&text=Trimodal%20Data%20Pipeline&fontSize=38&fontColor=ffffff&animation=fadeIn&desc=RGB%20•%20LiDAR%201%20•%20LiDAR%202&descSize=18&descAlignY=75" />
</p>

<p align="center">
  <img src="https://img.shields.io/badge/CoppeliaSim-Simulation-00599C?style=for-the-badge"/>
  <img src="https://img.shields.io/badge/MATLAB-Acquisition-FF6B00?style=for-the-badge&logo=mathworks&logoColor=white"/>
  <img src="https://img.shields.io/badge/Python-Preprocessing-3776AB?style=for-the-badge&logo=python&logoColor=white"/>
  <img src="https://img.shields.io/badge/CNN-Ready-1E90FF?style=for-the-badge"/>
</p>

<p align="center">
  <b>Acquisition · Preprocessing · Augmentation · Splitting</b><br/>
  <i>A complete pipeline for building a trimodal image dataset for autonomous safe-space detection</i>
</p>

---

## 🗺️ Pipeline Overview

<p align="center">

```
┌─────────────────────────────────────────────────────────────────────┐
│                      TRIMODAL DATA PIPELINE                         │
└─────────────────────────────────────────────────────────────────────┘
         │
         ▼
┌─────────────────────┐
│  STEP 1             │
│  CoppeliaSim Setup  │  ← Download scenes from Drive
│  (3 scenarios)      │    Sensors pre-configured ✅
└────────┬────────────┘
         │
         ▼
┌─────────────────────┐
│  STEP 2 & 3         │
│  MATLAB Acquisition │  ← Synchronized capture
│  RGB + L1 + L2      │    Teleoperated vehicle 🚗
└────────┬────────────┘
         │
         ▼
┌─────────────────────┐
│  STEP 4 & 5         │
│  LiDAR              │  ← Normalize [0–255]
│  Preprocessing      │    Verify 684 columns only
│                     │    Match RGB frame count ✅
└────────┬────────────┘
         │
         ▼
┌─────────────────────┐
│  STEP 6             │
│  Data Augmentation  │  ← Rotations: -10°,-5°,+5°,+10°
│  (Safe class only)  │    Balance class distribution ⚖️
└────────┬────────────┘
         │
         ▼
┌─────────────────────┐
│  STEP 7             │
│  Dataset Grouping   │  ← Numerical key sorting
│  RGB / L1 / L2      │    Separated by class 📁
└────────┬────────────┘
         │
         ▼
┌─────────────────────┐
│  STEP 8             │
│  Global Shuffle     │  ← Train / Val / Test split
│  & Final Split      │    CNN-ready dataset 🧠
└─────────────────────┘
```

</p>

---

## 📋 Requirements

<table>
  <thead>
    <tr>
      <th>Tool</th>
      <th>Purpose</th>
      <th>Version</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td>🔵 CoppeliaSim</td>
      <td>Simulation environment with pre-configured sensors</td>
      <td>EDU 4.x+</td>
    </tr>
    <tr>
      <td>🟠 MATLAB</td>
      <td>Synchronized sensor data acquisition</td>
      <td>R2021a+</td>
    </tr>
    <tr>
      <td>🐍 Python</td>
      <td>Preprocessing, augmentation, and dataset splitting</td>
      <td>3.8+</td>
    </tr>
    <tr>
      <td>☁️ Google Drive</td>
      <td>CoppeliaSim simulation scenes</td>
      <td>—</td>
    </tr>
  </tbody>
</table>

---

## 🔵 Step 1 — CoppeliaSim Simulation Scenes

<table>
  <tr>
    <td width="60px" align="center">☁️</td>
    <td>
      Request access to the simulation scenes via the shared Google Drive folder.<br/>
      The scenes contain <b>3 road scenarios</b> with all sensors already configured and ready to use.
    </td>
  </tr>
</table>

> **📁 Google Drive Folder →** *(Request access to the owner)*

Each scene includes:
- ✅ RGB camera sensor
- ✅ LiDAR sensor 1 (L1)
- ✅ LiDAR sensor 2 (L2)
- ✅ Vehicle with teleoperation control

```
📦 CoppeliaSim_Scenes/
 ├── 📄 Scenario_01.ttt
 ├── 📄 Scenario_02.ttt
 └── 📄 Scenario_03.ttt
```

---

## 🟠 Step 2 & 3 — MATLAB: Synchronized Data Acquisition

<table>
  <tr>
    <td width="60px" align="center">🟠</td>
    <td>
      Copy the provided MATLAB script into your MATLAB environment.<br/>
      This code handles <b>synchronized acquisition</b> of all three sensor streams simultaneously.
    </td>
  </tr>
</table>

### ▶️ Execution Order

```
1. Open the CoppeliaSim scene  →  Press ▶ Play
2. Run the MATLAB script       →  Press Run (F5)
3. Teleoperate the vehicle     →  Navigate to the target zone
4. Collect data per class      →  Safe zones / Unsafe zones
```

### 📂 Expected Output Structure

```
📦 Raw_Data/
 ├── 📁 Scenario_01/
 │    ├── 📁 RGB/        ← .png images
 │    ├── 📁 LiDAR_1/    ← .csv distance matrices
 │    └── 📁 LiDAR_2/    ← .csv distance matrices
 ├── 📁 Scenario_02/
 └── 📁 Scenario_03/
```

> ⚠️ **Important:** Start the simulation in CoppeliaSim **before** running the MATLAB script.

---

## 🟡 Step 4 & 5 — LiDAR Preprocessing

<table>
  <tr>
    <td width="60px" align="center">⚙️</td>
    <td>
      Normalize raw LiDAR distance values to the <b>[0–255]</b> range to generate grayscale images compatible with CNN input layers.
    </td>
  </tr>
</table>

### Normalization Formula

```
pixel_value = (distance - d_min) / (d_max - d_min) × 255
```

### ✅ Quality Checklist

| Check | Condition | Action if fails |
|---|---|---|
| 🔢 Column count | Must be exactly **684** | Delete extra columns or re-acquire |
| 🚫 First column | Must **not** be all zeros | Delete the first column |
| 🖼️ Frame count | Must match RGB image count | Re-synchronize acquisition |
| 🎨 Output format | Grayscale `.png` (0–255) | Re-run normalization script |

> ⚠️ **Critical:** The number of LiDAR frames **must exactly match** the number of RGB images. Mismatches will corrupt the dataset correspondence.

### 📂 Output Structure

```
📦 Preprocessed/
 ├── 📁 LiDAR_1_grayscale/
 │    ├── 🖼️ frame_0001.png
 │    ├── 🖼️ frame_0002.png
 │    └── ...
 └── 📁 LiDAR_2_grayscale/
      └── ...
```

---

## 🟢 Step 6 — Data Augmentation (Safe Class Only)

<table>
  <tr>
    <td width="60px" align="center">⚖️</td>
    <td>
      Apply rotation augmentation <b>exclusively to the Safe class</b> to compensate for the expected class imbalance, since unsafe zones naturally produce more samples.
    </td>
  </tr>
</table>

### 🔄 Rotation Angles Applied

<p align="center">

| Angle | Direction | Applied to |
|:---:|:---:|:---:|
| **-10°** | ↺ Counter-clockwise | Safe class |
| **-5°** | ↺ Counter-clockwise | Safe class |
| **+5°** | ↻ Clockwise | Safe class |
| **+10°** | ↻ Clockwise | Safe class |

</p>

> 📌 All rotations are performed **around the image center** to preserve spatial context.

> ⚠️ **Apply augmentation to all three modalities (RGB, L1, L2) consistently** so that frame correspondence is maintained.

---

## 📁 Step 7 — Dataset Grouping with Numerical Key Sorting

<table>
  <tr>
    <td width="60px" align="center">🗂️</td>
    <td>
      Merge all scenario folders into unified per-modality folders, separated by class.<br/>
      Use <b>numerical key extraction sorting</b> to guarantee correct frame order.
    </td>
  </tr>
</table>

### 🔑 Numerical Key Sorting — Why It Matters

Standard alphabetical sorting produces wrong order:

```
❌ Alphabetical:  frame_1, frame_10, frame_100, frame_2, frame_20 ...
✅ Numerical key: frame_1, frame_2, frame_10, frame_20, frame_100 ...
```

Use this Python pattern with the provided scripts:

```python
import re

def numerical_key(filename):
    numbers = re.findall(r'\d+', filename)
    return int(numbers[0]) if numbers else 0

files_sorted = sorted(file_list, key=numerical_key)
```

### 📂 Final Folder Structure

```
📦 Dataset_Grouped/
 ├── 📁 RGB/
 │    ├── 📁 Safe/
 │    └── 📁 Unsafe/
 ├── 📁 LiDAR_1/
 │    ├── 📁 Safe/
 │    └── 📁 Unsafe/
 └── 📁 LiDAR_2/
      ├── 📁 Safe/
      └── 📁 Unsafe/
```

---

## 🔀 Step 8 — Global Shuffle & Dataset Split

<table>
  <tr>
    <td width="60px" align="center">🧠</td>
    <td>
      Apply a <b>global shuffle</b> across all modalities simultaneously (maintaining correspondence), then split into Train / Validation / Test sets.
    </td>
  </tr>
</table>

### 📊 Recommended Split

<p align="center">

| Split | Percentage | Purpose |
|:---:|:---:|:---|
| 🏋️ **Train** | 70% | Model learning |
| 🔍 **Validation** | 15% | Hyperparameter tuning |
| 🧪 **Test** | 15% | Final evaluation |

</p>

> ⚠️ **Critical:** The shuffle index must be applied **identically across RGB, L1, and L2** to preserve multimodal correspondence.

### 📂 CNN-Ready Final Structure

```
📦 Dataset_Final/
 ├── 📁 Train/
 │    ├── 📁 RGB/       ├── Safe/  └── Unsafe/
 │    ├── 📁 LiDAR_1/   ├── Safe/  └── Unsafe/
 │    └── 📁 LiDAR_2/   ├── Safe/  └── Unsafe/
 ├── 📁 Validation/
 │    └── ... (same structure)
 └── 📁 Test/
      └── ... (same structure)
```

---

## ⚠️ Common Issues & Solutions

| Problem | Likely Cause | Solution |
|---|---|---|
| LiDAR has first column of zeros | Sensor offset at start | Delete first column before normalization |
| Column count ≠ 684 | Acquisition error | Re-acquire or trim/pad carefully |
| RGB ≠ LiDAR frame count | Desync during acquisition | Re-run acquisition for that scenario |
| Class imbalance | More unsafe zones in scenes | Apply augmentation to Safe class (Step 6) |
| Wrong frame order after merge | Alphabetical sorting | Always use numerical key sorting (Step 7) |

---

## 🎯 Summary

```
CoppeliaSim Scenes  →  MATLAB Acquisition  →  LiDAR Normalization
       ↓                      ↓                        ↓
  3 Scenarios            RGB + L1 + L2           Grayscale [0-255]
                                                         ↓
                                              Data Augmentation
                                            (Safe class, 4 rotations)
                                                         ↓
                                           Numerical Key Grouping
                                                         ↓
                                         Global Shuffle + Train/Val/Test
                                                         ↓
                                              🧠 CNN-Ready Dataset
```

---

<p align="center">
  <i>"Data quality determines model quality.<br/>
  A well-structured pipeline is the foundation of every reliable AI system."</i>
</p>

<!-- Footer -->
<p align="center">
  <img src="https://capsule-render.vercel.app/api?type=waving&color=0:2c5364,100:0f2027&height=120&section=footer"/>
</p>

<p align="center">
  <b>Jorge Francisco Hernández Osorio</b><br/>
  Mechanical Automotive Engineer | M.Sc. in Artificial Intelligence<br/>
  <a href="https://www.linkedin.com/in/jorge-francisco-hern%C3%A1ndez-osorio-92175624a/">LinkedIn</a>
</p>
