# Bigbear's Hands-On Cookbook for Biomechanics Analysis 

## Series 1: Foundations for Beginners 
*A practical, beginner-friendly guide to movement science with real data, clean code, and clear insights.*

---

## 🐻 Authors

**Xiong Zhao, PhD**  
Co-founder of AccMov Health Inc.

📧 xiong.zhao@accmov.com  

---
## 📚 Structure

**Series 1: Foundations for Movement Analysis**  
* Chapter 0. About This Cookbook
* Chapter 1. Kinematics (MoCap data)
  * 1.1 Optical motion capture (reflective markers)
  * 1.2 Inertial measurement units (IMU)
  * 1.3 Markerless motion capture (Pose estimation)   
* Chapter 2. Kinetics (Force plate data)
* Chapter 3. Signal Processing (sEMG)
* Chapter 4. Integrated Case Study
* Chapter 5. Useful Resources

---

## 🧰 Tools & Formats

- **Languages:** MATLAB, Python (Optional)  
- **Data formats:** `.mat`, `.c3d`, `.trc`, `.csv`  
- **Visualization:** Plots, stick figures etc.
- **Interactive Notebooks:** `.mlx` (MATLAB)

---


# 🧑‍🍳 Chapter 0: About This Cookbook

Hi, this is your chef, **Dr. Bigbear**.

Welcome to a kitchen built for people who want to stop reading about biomechanics and start doing it.

Maybe you already know the vocabulary: kinematics, kinetics, inverse dynamics, filtering, time normalization, EMG processing. Maybe you have sat through lectures, highlighted papers, and nodded along while someone else clicked through MATLAB code at impossible speed. But when you sit down with an actual data file, a blank script, and a deadline, things suddenly feel less elegant.

That is where this cookbook comes in.

This is not a textbook, and it is not a software manual. It is a **hands-on guide to biomechanical analysis** written the way many people actually learn: by opening real data, running code step by step, making mistakes, fixing them, and slowly developing intuition.

---

## 🍳 What’s Cooking?

This isn’t a textbook. It’s not a dry API doc either.  
It’s a **hands-on, code-first guide** for getting biomechanical analysis done — real data, real scripts, and real insights.

Each chapter is structured like a recipe:
- **🎯 Objectives** — what you should understand by the end
- **👩‍🔬 Ingredients**: Sample data, toolkits, and key function inputs  
- **🥣 Instructions**: Step-by-step code to follow along (MATLAB as your main spatula)  
- **🍽️ Results**: Plots, outputs, and how to taste-test them  
- **🔥 Chef Tips**: Warnings, tricks, and debugging seasoning
- **🧠 Under the Hood**: Bite-sized theory if you’re curious (feel free to skip if you’re not) 

The goal is simple: help you go from **raw biomechanical data** to **interpretable results** without making the process feel magical or inaccessible.

---

## 🛠 Tools You’ll Need

This series is **MATLAB-first** — the industry favorite in biomechanics labs and clinics.  
Each recipe comes with:
- ✅ MATLAB Script
- ✅ Sample data for instant cooking

Later on, we’ll throw in extras like:
- 📽️ Useful tools
- 💾 Real experimental datasets
- 🧠 Cool studies

---

## 🚀 Who This Is For

* students moving from theory into practical analysis
* researchers entering biomechanics from engineering, sports science, rehabilitation, neuroscience, ergonomics, or data science
* clinicians who want to understand how biomechanical outputs are produced
* anyone who has ever said, “I just want to load the file, make the plot, and understand what I’m looking at.”

---

## 👣 Where to Start

You do **not** need to read every chapter in order.

* If you are new to motion capture, begin with **Chapter 1: Kinematics**.
* If you already work with force plates, jump to **Chapter 2: Kinetics**.
* If your main interest is EMG processing, head to **Chapter 3: Signal Processing**.
* If you want to see how these streams come together in one workflow, go to **Chapter 4: Integrated Case Study**.

The examples are written to be beginner-friendly, but they are not watered down. I want you to understand both **what** the code is doing and **why** it is being done.

---

## 🤝 Acknowledgements

Series 1 grew out of coursework from **APA 6903: Biomechanics**, a graduate course at the University of Ottawa taught by **Dr. Ryan B. Graham**, with a guest lecture on EMG by **Dr. Shawn M. Beaudette**. The datasets bundled with each chapter (gait force-plate data, squat EMG, and trunk kinematics/EMG) and the original versions of several chapter scripts trace back to assignments from that course. Thank you to both instructors for the teaching foundation this cookbook builds on.


---

Welcome to the cookbook.  
Let’s punch some code and make it move.  
Let’s cook!

— **Dr. Bigbear** 🐻





---
# Chapter 1: Kinematics

---

📂 **Code & Data folder:** [Matlab_Code/Chapter_1](Matlab_Code/Chapter_1) — see the per-section links below; only 1.1 (Optical Motion Capture) has runnable code so far. 1.2 (IMU) and 1.3 (Markerless) are narrative-only until code lands.

## 🎯 Objectives

By the end of this chapter, you should be able to:

* explain the difference between 2D and 3D kinematics
* describe global and local coordinate systems
* compute displacement, velocity, and acceleration from marker trajectories
* understand why filtering is often applied before differentiation
* distinguish absolute and relative angles
* perform simple cycle segmentation and time normalization
* understand the logic of building segment coordinate systems from calibration data
* interpret joint angles obtained from relative segment orientation

---
## 1.1 Optical Motion Capture Data

> 📂 **Code:** [`Chapter_1_Coordinate_system.m`](Matlab_Code/Chapter_1/Coordinate_system/Chapter_1_Coordinate_system.m) (calibration → segment coordinate systems → knee angles), [`Chapter_1_Linear_Kinematics.m`](Matlab_Code/Chapter_1/Linear_Kinematics/Chapter_1_Linear_Kinematics.m) (displacement/velocity/acceleration → cycle segmentation → ensemble average)
> **Data:** [`CalibrationGood.csv`](Matlab_Code/Chapter_1/Data/CalibrationGood.csv), [`Squat.csv`](Matlab_Code/Chapter_1/Data/Squat.csv)
> **Run:** in MATLAB, `cd` into [Matlab_Code](Matlab_Code), run `startup_bigbear`, then run either script directly from its own folder — both resolve the data folder relative to their own location.

## 👩‍🔬 Ingredients: 
This chapter uses a simple **squat movement** collected with an optical motion capture system, Vicon Nexus.

**Example setup**

* Movement: squat
* Sampling frequency: 120 Hz
* Export format: `.csv` or `.c3d`
* Software: MATLAB

**Markers in the example**

* anatomical markers at key landmarks of the pelvis, thigh, shank, ankle, and foot
* cluster markers attached to rigid plates on the thigh and shank

### Why use both anatomical markers and clusters?

This is one of the first ideas that confuses beginners, so let’s say it plainly.

Anatomical landmarks are great for defining a segment during calibration, but they are not always the best markers to track during dynamic movement. Joint-line markers can be occluded, bumped, or jittery. Cluster markers, by contrast, are attached to a rigid plate and usually provide more stable tracking during movement.

A common workflow is therefore:

1. use anatomical landmarks during a calibration trial to define segment geometry
2. compute the relationship between the anatomical frame and the cluster frame
3. remove selected anatomical markers if needed
4. track the clusters during movement and reconstruct the anatomical segment orientation from them

That idea appears throughout practical motion analysis, and once it clicks, many biomechanics pipelines suddenly make a lot more sense.

## Data Collection Overview

Before analysis, there is always a chain of preparation:

1. camera calibration
2. static calibration trial
3. optional dynamic calibration or range-of-motion trial
4. marker labeling and reconstruction
5. gap filling and basic cleaning
6. export for analysis

For the squat example, we focus on a lower-limb model. The exact marker set can vary by lab, but the logic remains the same: define the pelvis, thigh, shank, and foot in a way that lets you compute segment orientation and joint motion consistently.

## 🥣 Instructions:
### Part 1: Load marker data and inspect displacement

The first step is often much less glamorous than people expect. You are not doing advanced biomechanical magic yet. You are simply reading the data, identifying the columns you need, checking the time vector, and looking at the raw signal.

A beginner-friendly first exercise is to extract one marker coordinate and plot it over time.

**What you are learning here**

* how the exported file is structured
* how sampling frequency becomes a time vector
* how noisy a real marker trajectory can look before processing

Once displacement is visible, you can compute velocity and acceleration with numerical differentiation.

### Part 2: Why differentiation amplifies noise

Displacement is usually smoother than velocity. Velocity is usually smoother than acceleration. This is not a mystery; differentiation amplifies high-frequency noise.

That is why beginners often calculate velocity and acceleration correctly in code and still get ugly results. The math is fine. The signal is not yet ready.

So the workflow usually becomes:

1. inspect raw displacement
2. decide whether filtering is appropriate
3. filter displacement
4. compute velocity and acceleration from the filtered trajectory
5. compare filtered and unfiltered outputs

### Part 3: Filtering marker trajectories

A low-pass Butterworth filter is commonly used in teaching examples because it is straightforward and easy to implement.

In a squat, where the movement is relatively slow and controlled, a cutoff around 6 Hz is often used as a teaching example. But this is not a sacred number. Filtering decisions should depend on the movement, the signal quality, and the analysis purpose.

The important lesson is not to memorize one cutoff. The important lesson is to understand the tradeoff:

* too little filtering leaves noise in the derivative signals
* too much filtering can smooth out meaningful features

### Part 4: Segmenting repeated movement cycles

After plotting the joint-angle signal, you often want to split repeated trials or repeated cycles within a trial.

For an introductory squat example, manual selection with tools like `ginput` is perfectly acceptable. It teaches students to inspect the waveform and relate visual landmarks to events in the motion.

Later, you can automate this with event-detection logic.

After segmentation, each cycle can be normalized to the same number of points, such as 101 samples representing 0–100% of the movement cycle. This allows repeated cycles to be averaged even if they differ slightly in duration.

### Part 5: Building 3D coordinate systems from calibration data

This is where the chapter begins to shift from plotting signals to building biomechanical meaning.

The calibration trial gives you the anatomical landmarks needed to define segment coordinate systems. From those landmarks, you can estimate:

* joint centers
* segment axes
* local coordinate systems for the thigh and shank
* transformation matrices between cluster frames and anatomical frames

Once those relationships are known, the dynamic trial can use the cluster markers to reconstruct segment orientation over time.

### Part 6: Joint angles from relative orientation

A joint angle in 3D is not just “one segment minus another.” It is the relative orientation between two local coordinate systems, expressed through a chosen rotation convention.

That means your result depends on:

* how you define the segment axes
* which segment is proximal and which is distal
* which rotation sequence you choose
* how consistent you are across all trials and subjects

That is why two people can analyze the same movement and produce slightly different angles if their conventions differ.

**Why the rotation sequence itself can bite you.** A 3-axis rotation matrix only has 3 independent parameters, so any Euler/Cardan sequence (e.g., Z-Y-X) is just one of several ways to parameterize it — and the choice is not free of side effects. If two of the three rotation axes become parallel (this happens when a joint moves through certain positions), you hit **gimbal lock**: two of the axes stop being independent, and small amounts of noise in the input data can produce large, correlated errors in the reported angles. Joints also rarely rotate about perfectly orthogonal axes, which produces **kinematic cross-talk** — apparent motion in one rotation axis caused by real motion in another. This is exactly why the ISB recommends specific axis and sequence conventions per joint (Wu et al., 2002, 2005) rather than leaving it to each analyst, and why some pipelines use a **Joint Coordinate System** (Grood & Suntay, 1983) — a hybrid, non-orthogonal floating-axis convention designed to give each of the three angles a consistent, clinically interpretable meaning — instead of a plain Euler sequence.

## Results

At the end of this chapter, your outputs should typically include:

* raw and filtered marker trajectories
* velocity and acceleration curves
* time-normalized cycles for a selected variable
* mean curve across repeated squat cycles
* a visualization of segment coordinate systems in the calibration frame
* example joint-angle values or joint-angle curves

A successful beginner outcome is not “perfect biomechanics.” A successful beginner outcome is this:

> you can explain where each plotted variable came from, what processing happened to it, and what assumptions are built into it.




## 🔥 Chef Tips: 

### 1. Plot early, plot often

Do not trust an exported file just because it loaded without errors. Plot the raw trajectories before doing anything else.

### 2. Units matter more than you think

Know whether your system exported data in millimeters or meters, degrees or radians, frames or seconds.

### 3. Calibration quality can quietly ruin everything

If the static trial is poor, your later joint angles may look noisy or biased even if the dynamic trial looks fine.

### 4. Right-handed coordinate systems are not optional

Check your axis definitions and determinants. A sign error early in the pipeline can create a beautifully plotted but fundamentally wrong result.

### 5. Filtering is not a moral issue

People love to argue about filters. The practical question is not whether filtering is “good” or “bad.” The practical question is whether your processing choice is justified for your signal and your analysis goal.

### 6. Keep the teaching example simple

For beginners, a single squat trial with clear segmentation is better than ten files and a complicated automation layer.

## 🧠 Under the Hood: 

**1. What is Kinematics?** 

Kinematics describes motion **without directly considering the forces that cause it**.

It includes:

* linear displacement, velocity, and acceleration
* angular displacement, angular velocity, and angular acceleration
* how body segments move through space over time


---

## 🧊 3D Segment Description

A full 3D segment analysis requires 15 time-dependent variables:

* Position, velocity, acceleration of COM (3 each)
* Segment orientation, angular velocity, angular acceleration (2 planes x 3)

---

## 📐 2D vs. 3D Kinematics

| Aspect | 2D             | 3D                       |
| ------ | -------------- | ------------------------ |
| Math   | Algebra & Trig | Vectors & Matrix Algebra |
| Angles | Planar         | True 3D required         |

---

## 🗺 Coordinate Systems

### Global Coordinate System (GCS)

* Lab-based, fixed reference frame

```text
 X →
 ↑ Y
Origin = (0,0)
```

### ISB Recommended 3D GCS

* Add Z-axis
* Right-Hand Rule:

```text
 X: forward (progression)
 Y: lateral
 Z: vertical
```

### Switching Between Coordinate Systems

* Important to map correctly (e.g. swapping X and Y)

---

## 🔢 Matrix Multiplication Refresher

* Combines two matrices: `(m x n) * (n x p) = (m x p)`
* Each cell = dot product of row (A) and column (B)

```mathematical
C(i,j) = sum(A(i,:) .* B(:,j))
```

---

## 📈 2D Transformations

### Identity Matrix Example

```text
[1 0]
[0 1]
```

→ No transformation applied

### Swapping Axes (non-identity)

```text
[0 1]
[1 0]
```

→ X and Y axes swapped

### Matrix Transformation Equation

```math
[x' y'] = [x y] * [a b; c d]
```

---

## 🧮 3D Transformations

* Same principles, but with 3x3 matrices
* Changing reference frames in 3D requires rotation and sometimes translation

### Example:

Transforming coordinates from force plate to camera:

```text
[x y z] * transformation_matrix = [x' y' z']
```

→ Use Right-Hand Rule and cross-product definitions

---

## 🔄 Rotation Matrices

### 2D Rotation Matrix

```math
[x' y'] = [x y] * [cosθ -sinθ; sinθ cosθ]
```

* Positive θ = counterclockwise
* Negative θ = clockwise

### 3D Rotations (Euler/Cardan Angles)

* Use a combination of 3 sequential rotations around different axes
* Standard order depends on convention (e.g., XYZ, YZX)

---

## 🌍 Global vs Local Coordinate Systems

| System | Description                 |
| ------ | --------------------------- |
| GCS    | Fixed in the lab            |
| LCS    | Moves with the body/segment |

The orientation of the LCS relative to the GCS defines segment orientation.

---

## 🔁 2D vs 3D Summary Table

| Feature          | 2D                                | 3D                                   |
| ---------------- | --------------------------------- | ------------------------------------ |
| Segment Position | (X, Y) of COM                     | (X, Y, Z) of COM                     |
| Segment Angle    | One angle                         | Three angles using rotation matrices |
| Joint Angle      | Difference between segment angles | Relative rotation using LCS to LCS   |

---

## 🎥 Kinematic Equipment Overview

* Active systems (e.g. Optotrak): emit infrared
* Passive systems (e.g. Vicon): reflect infrared

### Calibration Steps

1. **Dynamic Registration** – Align camera coordinate axes (DLT)
2. **Static Alignment** – Set camera axes relative to global frame

→ Multiple cameras require proper calibration for valid data

---

(*Next section will cover: displacement, velocity, acceleration, and angular kinematics in 2D*)


## 1.2 Inertial Measurement Units (IMU) Data

> 📂 **Code & Data:** none yet. This subsection is narrative-only until an IMU dataset and MATLAB/Python demo are added.

## 🎯 Secondary Objectives

By the end of this chapter, you should be able to:

* explain what an IMU measures and what it does not measure directly
* distinguish accelerometer, gyroscope, and magnetometer signals
* describe the difference between sensor coordinates and anatomical coordinates
* import and inspect raw IMU data from a movement trial
* understand why filtering and calibration are important before interpretation
* estimate orientation from IMU signals using sensor fusion
* detect basic movement events from acceleration or angular velocity signals
* extract simple biomechanical features from IMU time series
* recognize common sources of drift, noise, and placement error
* interpret IMU-derived outputs with appropriate caution

---

## 👩‍🔬 Ingredients:

This chapter uses a simple **sit-to-stand or squat movement** collected with one or more inertial measurement units (IMUs).

**Example setup**

* Movement: squat or sit-to-stand
* Sampling frequency: 100–200 Hz
* Export format: `.csv`
* Software: MATLAB

**Sensors in the example**

* one IMU attached to the shank
* one IMU attached to the thigh
* optional third IMU attached to the pelvis
* each IMU includes:
  * 3-axis accelerometer
  * 3-axis gyroscope
  * optional 3-axis magnetometer

### Why use more than one IMU?

This is one of the first practical questions in wearable biomechanics.

A single IMU can tell you a lot about how one segment is moving, but it cannot fully describe joint motion by itself. If you want to estimate something like knee angle, you usually need the relative orientation of two body segments, not just one.

A common workflow is therefore:

1. attach one sensor to each segment of interest
2. collect a calibration pose or reference trial
3. define how the sensor frame relates to the body segment
4. estimate each segment orientation over time
5. compute relative orientation between segments to estimate joint motion

That idea is central to IMU-based biomechanics. The sensor gives you local motion data, but the biomechanical meaning comes from how you define and connect the segments.

## Data Collection Overview

Before analysis, there is always a chain of preparation:

1. choose sensor locations and attachment method
2. record sensor orientation and segment placement
3. collect a static calibration trial or known posture
4. collect the dynamic movement trial
5. export raw sensor data
6. inspect for signal quality, missing data, and timing issues

For the squat or sit-to-stand example, we focus on lower-limb motion. The exact sensor setup can vary by lab or device, but the logic remains the same: secure the sensors, define the segment frames carefully, and process the signals in a way that keeps the biomechanical interpretation consistent.

## 🥣 Instructions:

### Part 1: Load IMU data and inspect the raw signals

The first step is not glamorous, but it is essential. Before trying to estimate angles, detect events, or compute anything fancy, load the raw signals and look at them.

A beginner-friendly first exercise is to plot:

* accelerometer x, y, z
* gyroscope x, y, z
* optional magnetometer x, y, z

**What you are learning here**

* how the exported file is structured
* how the sampling frequency becomes a time vector
* how real IMU signals behave during a movement trial
* how sensor noise, offsets, and motion artifacts appear in raw data

This matters because IMU analysis can become misleading very quickly if you skip visual inspection and go straight to derived outputs.

### Part 2: Understand what each sensor is really measuring

One reason IMU analysis feels confusing at first is that the signals are not direct biomechanical variables.

The accelerometer does not measure “pure movement acceleration.” It measures total acceleration, including the effect of gravity.

The gyroscope does not measure angle. It measures angular velocity.

The magnetometer does not measure rotation directly either. It measures the surrounding magnetic field, which may or may not give you a stable heading estimate depending on the environment.

That means raw IMU channels are ingredients, not finished variables. They become useful biomechanical outputs only after calibration, processing, and interpretation.

### Part 3: Filtering and signal preparation

Raw IMU data often contains:

* sensor noise
* vibration
* movement artifact from loose attachment
* transient spikes at the start or end of a trial

A simple teaching workflow is often:

1. inspect raw signals
2. trim obvious handling artifacts
3. apply an appropriate filter
4. compare raw and filtered signals
5. decide whether the filtered version is more useful for the intended analysis

For relatively slow movements like squats or sit-to-stand tasks, a low-pass filter is often a reasonable starting point. But, as with marker trajectories, there is no magical cutoff that works for every situation.

The important lesson is not to memorize one number. The important lesson is to understand the tradeoff:

* too little filtering leaves noise and vibration in the signal
* too much filtering can erase meaningful movement features

### Part 4: Calibration and alignment

This is where IMU analysis becomes biomechanical rather than merely numerical.

Each sensor has its own local coordinate system. The body segment also has its own anatomical coordinate system. Those two are not automatically the same.

So before you interpret the data meaningfully, you need some method of relating the sensor frame to the segment frame.

This may involve:

* a static upright pose
* a known calibration posture
* a functional calibration movement
* a manufacturer-defined alignment procedure

The purpose is simple: connect the sensor axes to the body segment in a consistent way.

Without that step, your x-, y-, and z-signals may still be mathematically valid, but their anatomical meaning may be unclear or misleading.

### Part 5: Estimating orientation from IMU signals

Once the data is cleaned and calibrated, you can begin estimating segment orientation.

This usually involves combining signals from multiple sensor channels:

* gyroscope data tracks short-term rotational change well
* accelerometer data helps identify tilt relative to gravity
* magnetometer data may help with heading, if the magnetic environment is stable

This process is called **sensor fusion**.

In beginner workflows, orientation may be represented as:

* Euler angles
* quaternions
* rotation matrices

The key idea is that no one sensor solves the whole problem by itself.

If you rely only on the gyroscope, small errors accumulate over time and cause drift.

If you rely only on the accelerometer, dynamic movement can confuse the estimate because the sensor is experiencing both gravity and motion-related acceleration.

If you rely only on the magnetometer, nearby metal or electronics may distort the result.

Sensor fusion tries to combine the strengths of each source while reducing their weaknesses.

### Part 6: Event detection from IMU signals

One of the most practical uses of IMU data is detecting when important movement events occur.

In a squat or sit-to-stand task, you might detect:

* movement initiation
* descent
* bottom position
* ascent
* return to standing

These events can often be estimated from patterns in:

* angular velocity
* acceleration magnitude
* tilt angle
* zero-crossings or threshold crossings

For beginners, manual inspection is still extremely valuable. A threshold that works for one participant may fail for another if the sensor placement, speed, or movement strategy changes.

So the teaching logic is:

1. plot the signal
2. identify visible landmarks
3. define a simple event rule
4. compare the rule against the plotted motion
5. refine the rule if needed

Later, this can become automated.

### Part 7: Feature extraction from IMU time series

Once the signal is cleaned and key events are identified, you can extract simple movement features.

Examples include:

* peak angular velocity
* movement duration
* time to peak velocity
* peak segment tilt
* cycle duration
* repetition count
* variability across repetitions

These outputs can be useful, but only if the meaning of the signal is clear.

A clean-looking peak is not automatically a valid biomechanical variable. You still need to know:

* what segment the sensor was attached to
* what axis you are interpreting
* how the data was filtered
* how the events were defined
* what assumptions the orientation estimate depends on

## Results

At the end of this chapter, your outputs should typically include:

* raw and filtered accelerometer and gyroscope signals
* orientation estimates for one or more segments
* detected movement events from a selected trial
* summary features such as peak angular velocity or movement duration
* optional relative orientation between adjacent segments
* plots showing how the processed outputs relate to the raw data

A successful beginner outcome is not “perfect wearable biomechanics.” A successful beginner outcome is this:

> you can explain what each signal represents, what processing was applied to it, what assumptions were required, and where the main sources of uncertainty still remain.

---

## 🔥 Chef Tips:

### 1. Plot raw data before anything else

Do not trust processed outputs unless you have already looked at the raw accelerometer and gyroscope channels.

### 2. Attachment quality matters more than many beginners expect

A perfectly functioning IMU can still produce poor data if it is loosely attached or shifts during movement.

### 3. Calibration is not optional bookkeeping

If you do not know how the sensor frame relates to the segment, you may not know what your final angle or axis actually means.

### 4. Drift does not announce itself politely

An angle estimate can look smooth and professional while slowly drifting away from reality.

### 5. Magnetometers are useful, but not sacred

They can help with heading, but they can also be distorted by the environment. Always interpret them carefully.

### 6. Start with simple tasks

A controlled squat or sit-to-stand trial is usually a better teaching example than a fast, multi-planar sport movement.

### 7. A derived variable is not automatically a valid variable

Just because your code outputs an angle, a peak, or a cycle segmentation does not mean the result is biomechanically meaningful.

## 🧠 Under the Hood:

**1. What is an IMU?**

An IMU is a small sensor unit that usually contains:

* an accelerometer
* a gyroscope
* sometimes a magnetometer

It measures motion-related signals in its own local coordinate frame.

---

**2. What does the accelerometer measure?**

The accelerometer measures total acceleration acting on the sensor.

That includes:

* linear acceleration due to movement
* gravitational acceleration

This is why a stationary sensor can still report approximately 1 g.

---

**3. What does the gyroscope measure?**

The gyroscope measures angular velocity.

That means it tells you how fast the sensor is rotating around its axes, not its angle directly.

To estimate angle from gyroscope data alone, you would typically integrate over time, which introduces drift.

---

**4. Why is sensor fusion needed?**

Each IMU component has strengths and weaknesses:

* gyroscope: good short-term rotational tracking, but drifts over time
* accelerometer: useful for tilt relative to gravity, but affected by movement acceleration
* magnetometer: useful for heading, but sensitive to magnetic disturbance

Sensor fusion combines them to create a more stable orientation estimate.

---

**5. Why is IMU biomechanics harder than it first appears?**

Because the sensor measures motion locally, not anatomically.

To turn sensor data into biomechanics, you must define:

* where the sensor sits on the body
* how its axes relate to the segment
* how the segment relates to adjacent segments
* how you interpret the resulting motion variable

That is why IMU analysis is not just signal processing. It is signal processing tied to a movement model.



## 1.3 Markerless Motion Capture Data

> 📂 **Code & Data:** none yet. This subsection is narrative-only until a pose-estimation dataset and demo are added.

## 🎯 Secondary Objectives

By the end of this section, you should be able to:

* explain what markerless motion capture is and how it differs from marker-based motion capture
* describe how computer vision and pose estimation are used to estimate body kinematics
* distinguish 2D keypoint tracking from 3D pose reconstruction
* understand why camera placement, calibration, and video quality strongly affect the results
* identify common sources of error in markerless motion analysis
* process basic pose-estimation outputs into displacement, velocity, and joint-angle variables
* understand when markerless methods are useful and when they should be interpreted cautiously
* interpret pose-derived kinematics with attention to assumptions and uncertainty

---

## 👩‍🔬 Ingredients:

This section uses a simple **squat movement** recorded with one or more standard video cameras and processed with a pose-estimation pipeline.

**Example setup**

* Movement: squat
* Sampling frequency: 30–120 Hz video
* Export format: `.csv`, `.json`, or pose-estimation output tables
* Software: MATLAB

**Data sources in the example**

* one side-view video for a simple 2D example
* optional multi-camera setup for 3D reconstruction
* pose-estimation software that detects body landmarks such as:
  * hip
  * knee
  * ankle
  * shoulder
  * elbow
  * wrist

### Why use markerless motion capture?

This is one of the most appealing developments in movement analysis because it lowers the barrier to collecting kinematic data.

Traditional optical motion capture requires reflective markers, multiple calibrated cameras, lab space, and a careful reconstruction workflow. Markerless motion capture aims to estimate body landmarks directly from video using computer vision and pose-estimation models.

A common workflow is therefore:

1. record movement with one or more cameras
2. run a pose-estimation model to detect body landmarks in each frame
3. clean and organize the tracked keypoints
4. convert pixel-based coordinates into meaningful kinematic variables
5. compute displacement, velocity, angles, or cycle-based summaries

That sounds simple, but the important lesson is this: markerless systems do not directly “measure biomechanics.” They estimate body landmarks from images, and the quality of the final kinematics depends heavily on the video, the model, and the processing choices.

## Data Collection Overview

Before analysis, there is always a chain of preparation:

1. choose the camera view or camera arrangement
2. record the movement with appropriate lighting and framing
3. minimize occlusion and background clutter
4. calibrate the camera system if spatial scaling or 3D reconstruction is needed
5. run the pose-estimation pipeline
6. inspect keypoint tracking quality frame by frame
7. export the tracked coordinates for analysis

For the squat example, we often begin with a side-view recording because the movement is easy to visualize and many of the main motion features occur in the sagittal plane. The exact software can vary, but the overall logic remains the same: obtain body landmarks from video, check their quality, and turn them into interpretable kinematic variables.

## 🥣 Instructions:

### Part 1: Load pose-estimation data and inspect the tracked landmarks

The first step is to load the pose-estimation output and inspect the raw tracked coordinates.

A beginner-friendly first exercise is to extract and plot the x- and y-coordinates of a single landmark over time, such as the knee or hip.

**What you are learning here**

* how the pose-estimation export is structured
* how each frame corresponds to a point in time
* how tracked keypoints behave during movement
* how missing detections, jitter, and frame-to-frame noise appear in the raw output

This step matters because markerless tracking can look impressive in a demo video while still producing unstable coordinates underneath.

### Part 2: Understand what pose estimation is really giving you

One reason markerless motion capture can be misunderstood is that the output looks very anatomical.

You may see a skeleton drawn over the video, with clear joints and body segments. But the software is not measuring bones directly. It is estimating landmark positions from image features using a trained computer vision model.

That means the output depends on:

* image quality
* camera angle
* lighting
* occlusion
* clothing
* the pose-estimation model itself
* the confidence of each detected keypoint

So the landmark coordinates are not magical ground truth. They are model-based estimates that must be checked before they are used as biomechanics variables.

### Part 3: 2D tracking versus 3D reconstruction

Markerless motion capture can be done in both 2D and 3D forms.

In a simple 2D setup, you track landmarks in a single camera view. This can be very useful for movements that happen mostly in one plane, such as a side-view squat or a sagittal-plane jump task.

In a 3D setup, multiple synchronized cameras are used so that landmark positions can be reconstructed across space.

The important distinction is this:

* 2D tracking gives image-plane coordinates
* 3D reconstruction gives spatial coordinates, if the camera setup and calibration support it

A 2D result may still be useful, but only within the limits of that viewing plane. If the movement rotates out of plane, the tracked coordinates may no longer represent the anatomical motion in a clean way.

### Part 4: Scaling, calibration, and coordinate systems

This is where the section becomes more biomechanical.

Pose-estimation outputs are often first expressed in pixels or normalized image coordinates. Those values are not yet physical kinematics.

To make the data biomechanically meaningful, you may need to:

* define the image coordinate system
* scale the motion using a known object or calibration frame
* transform coordinates into real-world units
* establish segment definitions from the tracked landmarks

In 3D systems, calibration is even more important because the quality of reconstruction depends on how well the camera geometry is known.

Without careful scaling and calibration, you may still be able to describe relative motion patterns, but you may not be able to defend the absolute values in a rigorous way.

### Part 5: Filtering and smoothing tracked coordinates

Pose-estimation outputs often contain visible jitter, especially at distal landmarks such as wrists, ankles, or feet.

This does not necessarily mean the model failed. It means the raw coordinate sequence still needs processing.

A simple teaching workflow is often:

1. inspect raw tracked coordinates
2. identify low-confidence or missing frames
3. interpolate short gaps if justified
4. apply an appropriate smoothing or low-pass filter
5. compare raw and filtered trajectories

As with marker-based motion capture, the purpose of filtering is not to make the plot prettier. The purpose is to reduce frame-to-frame noise that would otherwise be amplified when computing velocity, acceleration, or joint angles.

The important lesson is again the tradeoff:

* too little filtering leaves jitter in the signals
* too much filtering can distort the timing or flatten meaningful movement features

### Part 6: Computing kinematics from tracked landmarks

Once the coordinates are cleaned, you can begin computing kinematic variables.

For a beginner squat example, this might include:

* vertical displacement of the hip
* horizontal displacement of the knee
* segment angles in the sagittal plane
* knee angle estimated from hip, knee, and ankle landmarks
* velocity of a selected landmark
* time-normalized movement cycles

This is where the section connects back to the broader kinematics chapter.

The same basic ideas still apply:

* displacement comes from position over time
* velocity comes from differentiation
* acceleration comes from differentiating again
* joint angles depend on how you define the segments and the angle convention

So even though the data source is different, the kinematic logic remains familiar.

### Part 7: Confidence scores, missing data, and tracking failures

Many pose-estimation systems provide a confidence value for each keypoint in each frame.

This is useful because not all tracked points should be trusted equally. A landmark with a low confidence score may be:

* partially occluded
* blurred by fast motion
* confused with another body part
* lost because of poor lighting or camera angle

A good beginner workflow is to inspect both:

* the coordinate trajectory
* the associated confidence score

That way, you can decide whether a noisy stretch of data reflects real movement or weak tracking.

This is especially important in markerless pipelines because a point can continue to exist numerically even when its anatomical validity has become doubtful.

## Results

At the end of this section, your outputs should typically include:

* raw and filtered landmark trajectories
* example confidence-score inspection for selected landmarks
* displacement, velocity, or acceleration curves from tracked points
* joint-angle estimates from pose-derived landmarks
* optional time-normalized cycles for repeated movements
* annotated plots showing how the tracked landmarks relate to the original video

A successful beginner outcome is not “perfect AI biomechanics.” A successful beginner outcome is this:

> you can explain how the video became coordinates, how the coordinates became kinematics, what assumptions were required at each step, and where the most important sources of error may still be hiding.

---

## 🔥 Chef Tips:

### 1. Video quality is part of the measurement system

Poor lighting, motion blur, bad framing, or low resolution can degrade the kinematics before analysis even begins.

### 2. A beautiful stick figure can still hide noisy data

Always inspect the exported coordinates, not just the overlay video.

### 3. 2D works best when the motion stays in plane

A side-view squat is a much better teaching example than a movement with large out-of-plane rotation.

### 4. Confidence scores are not decoration

Use them to help identify questionable frames and weakly tracked landmarks.

### 5. Calibration still matters in markerless workflows

Even when no reflective markers are used, scaling and camera geometry still determine what your coordinates actually mean.

### 6. Filtering decisions still matter

Pose-estimation noise can strongly affect derived velocity, acceleration, and angle signals.

### 7. Markerless does not mean assumption-free

The system still depends on a trained model, a camera perspective, and processing choices that shape the final result.

## 🧠 Under the Hood:

**1. What is markerless motion capture?**

Markerless motion capture uses video and computer vision to estimate body landmark positions without placing reflective markers on the participant.

Instead of reconstructing markers, the system identifies likely body keypoints from the image itself.

---

**2. What is pose estimation?**

Pose estimation is the process of detecting body landmarks from an image or video frame.

Depending on the software, those landmarks may include points such as the shoulders, hips, knees, ankles, elbows, and wrists.

Across frames, those points form trajectories that can be analyzed as motion data.

---

**3. What is the difference between 2D and 3D pose estimation?**

In 2D pose estimation, each landmark is tracked within the image plane of a single camera.

In 3D pose estimation, multiple camera views or reconstruction methods are used to estimate landmark position in space.

2D is often simpler and more accessible, but it is more sensitive to out-of-plane movement.

---

**4. Why can pose-derived kinematics be noisy?**

Because the coordinates are estimated from images rather than directly measured from fixed markers.

Noise can come from:

* frame-to-frame landmark jitter
* occlusion
* motion blur
* low contrast
* clothing that hides body contours
* model prediction errors

That is why filtering and quality checks are often necessary before computing biomechanics variables.

---

**5. Why should markerless results be interpreted carefully?**

Because the final kinematic variables depend on several linked assumptions:

* the video captured the movement clearly
* the pose-estimation model identified the correct landmarks
* the tracked coordinates are stable enough for analysis
* the scaling or calibration is appropriate
* the joint-angle definitions are consistent with the movement question

That is why markerless motion capture is powerful, but it still requires the same scientific habits as any other biomechanics pipeline.




---
# Chapter 2: Kinetics

---

> 📂 **Code:** [`Chapter_2_GRF_COP.m`](Matlab_Code/Chapter_2/Chapter_2_GRF_COP.m) (GRF import → filter → time-normalize → COP → impulse), [`Chapter_2_Sag_Inverse_Dynamics.m`](Matlab_Code/Chapter_2/Chapter_2_Sag_Inverse_Dynamics.m) (snapshot planar inverse dynamics via [`inversedynamic.m`](Matlab_Code/Chapter_2/inversedynamic.m))
> **Data:** [`Gait_FP_Data.mat`](Matlab_Code/Chapter_2/Data/Gait_FP_Data.mat)
> **Run:** `cd` into [Matlab_Code](Matlab_Code), run `startup_bigbear`, then run either script from [Matlab_Code/Chapter_2](Matlab_Code/Chapter_2).

## 🎯 Objectives

By the end of this chapter, you should be able to:

* explain the difference between kinematics and kinetics
* understand what force plates measure and what they do not measure directly
* interpret ground reaction force curves in three directions
* compute common variables such as peak force, impulse, and loading rate
* understand center of pressure conceptually
* appreciate the link between external force data and joint-level interpretation
* prepare force-plate data for synchronization with motion capture




## 👩‍🔬 Ingredients: 

This chapter uses a force-plate-based example, ideally synchronized with the squat or another lower-limb task.

**Typical inputs**

* force plate data sampled at a higher rate than motion capture
* optional synchronized marker trajectories
* subject mass and trial notes
* clear event definitions such as contact and toe-off or start and end of stance

**Typical variables**

* vertical ground reaction force
* anterior-posterior ground reaction force
* medial-lateral ground reaction force
* center of pressure
* free moment if available

## Why kinetics deserves its own chapter

Kinematics tells you what the body did.
Kinetics helps you ask what external forces were involved.

That difference sounds simple, but it changes how you interpret everything.

A knee angle curve may show a deep squat. A force curve tells you whether the movement was performed softly, explosively, symmetrically, or with a prolonged loading phase. Put the two together, and the story becomes much richer.



## 🥣 Instructions:

### Part 1: Read and orient the force-plate data

Before analysis, verify:

* the sampling frequency
* the axis orientation used by the force plate
* the sign convention for each direction
* whether the data are already filtered or converted
* whether the units are in newtons and moments in newton-meters

Many beginner mistakes in kinetics are not mathematical. They are bookkeeping errors.

### Part 2: Plot the three force components

The first plot should usually show all three force directions over time.

This gives you immediate insight into:

* when contact occurs
* whether the trial is clean
* whether the signal contains drift or offsets
* whether the movement was mostly vertical or included strong braking/propulsive components

### Part 3: Detect events

Common event-detection strategies use a threshold on vertical force to define contact.

For example, when vertical force rises above a small threshold, you may define the start of stance or contact. When it falls below that threshold, you may define the end.

The exact threshold depends on context, but the concept is always the same: force data let you define contact events directly rather than guessing them from video.

### Part 4: Compute summary variables

Once the active force window is defined, several core variables become easy to teach and useful to interpret:

* **peak vertical force**
* **time to peak force**
* **impulse** as the area under the force-time curve
* **loading rate** during the rising portion of the curve
* **braking and propulsive impulses** for movements with forward motion

These variables are simple, powerful, and often the first bridge between raw signals and practical interpretation.

### Part 5: Normalize when appropriate

External forces are often normalized to body weight so trials can be compared more intuitively across people.

This does not solve every comparability issue, but it helps.

A peak vertical force of 1200 N means something different in a 50 kg person than in a 100 kg person. Expressing the force relative to body weight can make the result easier to interpret in context.

### Part 6: Connect force data to movement phases

The most useful kinetic analysis is rarely a single number in isolation.

Instead, ask:

* What phase of the movement produced this peak?
* What did the kinematics look like at that moment?
* Did the left and right sides behave similarly?
* Did the participant load gradually or abruptly?

That is where force curves stop being abstract and start becoming meaningful.



## 🍽️ Results:

A finished chapter workflow should produce:

* raw and optionally filtered force curves
* event markers on the force plot
* summary metrics such as peak force and impulse
* normalized force plots across repeated trials or sides
* a brief interpretation linked to the movement task




## 🔥 Chef Tips: 

### 1. Check the quiet baseline

A noisy or drifting baseline can make your event detection unreliable.

### 2. Do not over-interpret a clean-looking peak

A pretty force curve is not automatically a meaningful one. Always consider task instructions, movement strategy, and synchronization.

### 3. Synchronization is everything

Force data become much more powerful when aligned with kinematics. Unsynchronized systems create confusion fast.

### 4. Threshold choice affects timing

A different event threshold can shift contact timing. Be consistent and document your method.

### 5. One force plate is useful. Two force plates are better for asymmetry

For bilateral tasks, side-specific interpretation is much stronger when left and right forces are captured separately.


## 🧠 Under the Hood: 

**1. What is Kinetics?** 

Kinetics is the study of forces and moments associated with movement.

In practical biomechanics, this often includes:

* external forces such as ground reaction force
* moments measured or derived at interfaces
* later, joint moments and powers through inverse dynamics


### What a force plate measures

A force plate does not measure “muscle force.” It measures the net external interaction between the person and the platform.

That is incredibly useful, but it is not the same thing as directly measuring what individual tissues are doing.

### Why impulse matters

Impulse captures the cumulative effect of force over time. Two trials can have the same peak force but different impulses if one is applied over a longer duration.

### Center of pressure

Center of pressure reflects the location of the resultant force application under the foot. It is especially useful for balance tasks, gait, and studies of loading distribution.

### Where do a segment's mass, COM, and moment of inertia come from?

The inverse-dynamics demo below asks you to plug in a mass, a moment of inertia (`Izz`), and a center-of-mass location for the foot, shank, and thigh. Those numbers are not measured directly on your participant — almost nobody puts a body segment on a scale. Instead, they come from **body segment parameter (BSP) tables**, built from cadaver studies, that express each segment's properties as a percentage of whole-body mass and segment length (see Winter, *Biomechanics and Motor Control of Human Movement*, Table 4.1, for the classic reference table). For example, a segment's center of mass is typically reported as a fraction of the distance from its proximal to its distal landmark, so if you know the two landmark coordinates you can locate the COM directly:

```text
FootCOM = AnkleXY + 0.5 * (MetatarsalXY - AnkleXY)
```

Moment of inertia is usually expressed the same indirect way — as a **radius of gyration** (`k`), the distance from the axis of rotation at which the segment's whole mass would need to be concentrated to produce the same rotational inertia. Once you know `k` as a fraction of segment length, moment of inertia follows from:

```text
I = m * k^2
```

If you need the moment of inertia about a different axis than the one in the table (e.g., about a joint rather than the segment's own COM), the **parallel axis theorem** lets you shift it: `I_axis = I_COM + m*r^2`, where `r` is the distance between the two axes.

### Why the foot is a special case in the code

Look closely at `inversedynamic.m` and you'll notice the GRF and COP inputs are only used for the **foot** column, not the shank or thigh. That is not an oversight — it reflects how a bottom-up link-segment model actually works. The foot is the only segment with a genuinely free distal end (nothing pushes back on it except the ground), so its distal moment is zero and the ground reaction force/COP are the only external load you need. Every other segment's "distal" load is simply the reaction force and moment computed at the joint below it — the ankle reaction feeds into the shank equation, the knee reaction feeds into the thigh equation, and so on up the chain. That is the essence of inverse dynamics: start where the external force is known, and let each solved joint become the input to the next.

## 💻 Code Walkthrough (Chapter 2)

Run these from [Matlab_Code/Chapter_2](Matlab_Code/Chapter_2) after calling `startup_bigbear` once per session.

### `Chapter_2_GRF_COP.m` — GRF import, filtering, and center of pressure

Loads `Gait_FP_Data.mat`, converts raw force-plate volts to newtons using the Bertec calibration matrix, low-pass filters at 60 Hz, then time-normalizes left/right stance to 0–100%:

```matlab
c = [500; 500; 1000; 300; 200; 150];   % Bertec calibration factors
M_v2n = Bertec(c);                     % volts -> N/Nm conversion matrix
F = V * M_v2n;

[b,a] = butter(fOrder, fc/(fs/2), 'low');
Ff = filtfilt(b, a, F);
```

Center of pressure is then computed from the filtered moments and vertical force:

```matlab
copx(safe) = -My(right_on(safe)) ./ FzR_raw(safe);
copy(safe) =  Mx(right_on(safe)) ./ FzR_raw(safe);
```

**What you should see when you run it:**

* A two-tile figure, "GRFs (Time-normalized stance)," showing A-P, M-L, and vertical GRF curves across 0–100% stance for the right and left foot.
* A "COP (Right stance)" figure tracing the COP path under the foot during stance.
* Printed braking/propulsion A-P impulse values in the command window.

### `Chapter_2_Sag_Inverse_Dynamics.m` — planar 3-link inverse dynamics

This is a **single-frame snapshot demo**, not yet a full time-series pipeline: it plugs example kinematic and GRF values for the foot, shank, and thigh into `inversedynamic.m` (a bottom-up 2D inverse dynamics solver) and prints the resulting ankle, knee, and hip forces/moments. It is meant to teach the mechanics of the calculation — segment mass, moment of inertia, COM acceleration, angular acceleration in, joint reaction force/moment out — rather than to process a full trial. Feeding it a full time series of segment kinematics (e.g., from Chapter 1) frame-by-frame is a natural next exercise.

## Still to Come (Chapter 2)

* synchronized MoCap + force-plate visualization on the same time axis
* driving the inverse-dynamics demo from real per-frame kinematics instead of example snapshot values


---
# Chapter 3: Signal Processing (sEMG)

---

> 📂 **Code (MATLAB):** [`processemg.m`](Matlab_Code/Chapter_3/time_domain/processemg.m) (DC removal → band-pass → rectify → linear envelope), [`Chapter_3_EMG_time_domain.m`](Matlab_Code/Chapter_3/time_domain/Chapter_3_EMG_time_domain.m) (%MVC + co-contraction), [`Chapter_3_EMG_freq_domain_analysis.m`](Matlab_Code/Chapter_3/freq_domain/Chapter_3_EMG_freq_domain_analysis.m) (Welch PSD + residual analysis)
> **Code (Python pilot):** [`Chapter_3_EMG_Processing.ipynb`](Python/Chapter_3_EMG_Processing.ipynb) — time-domain pipeline only so far; [Open in Colab](https://colab.research.google.com/github/Xiong-work/Bigbear_Biomech_CookBook/blob/main/Python/Chapter_3_EMG_Processing.ipynb) for a zero-install run
> **Data:** [`EMGData_SquatTAGM.xlsx`](Matlab_Code/Chapter_3/Data/EMGData_SquatTAGM.xlsx), [`TrunkData.mat`](Matlab_Code/Chapter_3/Data/TrunkData.mat)
> **Run:** `cd` into [Matlab_Code](Matlab_Code), run `startup_bigbear`, then run the time-domain or frequency-domain scripts from their own folders under [Matlab_Code/Chapter_3](Matlab_Code/Chapter_3).

## 🎯 Objectives

By the end of this chapter, you should be able to:

* explain why raw sEMG needs processing before interpretation
* describe a standard processing pipeline
* implement a basic EMG processing function in MATLAB
* understand the purpose of rectification and linear envelope extraction
* normalize EMG to MVC when appropriate
* distinguish time-domain from frequency-domain analysis
* prepare EMG for comparison across cycles or conditions



## 👩‍🔬 Ingredients: 
This chapter uses a squat example with surface EMG collected from:

* tibialis anterior (TA)
* medial gastrocnemius (GM)

**Example setup**

* Task: three squat repetitions
* Sampling frequency: 2040 Hz
* MVC trial available: yes
* Example file format: `.xlsx` for demonstration, though `.csv` or native acquisition formats are also common

## Why raw EMG is not the final dish

Raw EMG is noisy, oscillatory, and easy to misread.

That does not make it useless. It just means the raw trace is the starting ingredient, not the finished plate.

Before interpretation, a standard workflow often includes:

1. DC offset removal
2. band-pass filtering
3. full-wave rectification
4. linear envelope extraction
5. normalization, often to MVC
6. optional segmentation and time normalization

This processing does not create meaning by itself. It creates a signal that is easier to quantify and compare.


## 🥣 Instructions:
### Part 1: Load the raw EMG

The first check is simple:

* does the signal load correctly?
* is the sampling rate correct?
* are there obvious artifacts?
* does the recording length match the trial notes?

Plot the raw signal before touching it.

### Part 2: Remove DC offset

The mean level of the raw signal is removed so the waveform is centered around zero. This is a small but standard housekeeping step.

### Part 3: Band-pass filtering

A typical teaching range such as 20–450 Hz helps remove low-frequency movement artifact and high-frequency noise.

The exact band can vary by hardware, sampling rate, and protocol, but the principle remains the same: preserve the informative EMG band while reducing contaminating frequencies.

### Part 4: Full-wave rectification

Rectification takes the absolute value of the filtered signal so the positive and negative oscillations contribute to a common amplitude-based interpretation.

### Part 5: Linear envelope

A low-pass filter applied to the rectified signal gives the linear envelope, which provides a smoother representation of how EMG amplitude changes over time.

For beginners, this is usually the first processed signal that becomes visually intuitive.

### Part 6: MVC normalization

If an MVC trial is available, the processed movement EMG can be expressed relative to the maximum value observed during the MVC.

This allows a more interpretable amplitude scale and can improve comparison across tasks or participants, though it does not eliminate all between-person variability.

### Part 7: Time-domain analysis

Once the signal is processed, common time-domain features include:

* mean amplitude
  n- peak amplitude
* root mean square (RMS)
* integrated EMG (iEMG)
* onset timing
* co-contraction indices

These features are often the first layer of quantification in movement studies.

### Part 8: Frequency-domain analysis

Amplitude tells only part of the story. Frequency-domain methods examine how signal energy is distributed across frequencies.

Common methods include:

* FFT-based analysis
* short-time Fourier transform
* wavelet-based analysis

These are often used in fatigue-related or time-varying investigations, though interpretation requires care.


## 🍽️ Results:

A finished EMG workflow should produce:

* raw EMG plot
* DC-corrected signal
* band-pass-filtered signal
* rectified signal
* linear envelope
* MVC-normalized signal in %MVC
* optional time-normalized cycle comparison across repeated squats


## 🔥 Chef Tips: 

### 1. Keep a copy of the raw signal

Never overwrite the original data in a way that makes it hard to trace what happened.

### 2. Document every processing choice

Cutoff frequencies, filter order, number of passes, normalization method, and event definitions should all be written down.

### 3. Clean pictures can still hide bad assumptions

A smooth envelope looks convincing, but it is only as meaningful as the processing decisions behind it.

### 4. MVC normalization is useful, not magical

It can improve interpretability, but it depends heavily on how the MVC trial was collected and processed.

### 5. Compare like with like

Do not compare one raw signal to another processed signal and call it interpretation.



## 🧠 Under the Hood: 

**1. What is sEMG?** 
Surface electromyography records voltage changes associated with muscle activation using electrodes placed on the skin.

It reflects electrical activity at the surface, not a direct readout of muscle force.

### Where the signal actually comes from

A muscle is made up of **motor units** — a motor neuron plus every muscle fiber it innervates, from as few as 3 to as many as ~2000 fibers depending on how fine the required control is. When a motor unit fires, the resulting electrical wave that travels along its fibers is called a **motor unit action potential (MUAP)**. What your electrodes pick up is the algebraic sum of many overlapping MUAPs from many motor units firing at once — not any single fiber's signal. That is one reason raw EMG looks so noisy and irregular: you are looking at interference between dozens of independent electrical events, not one clean waveform.

Surface electrodes are a differential measurement — the recorded voltage is the difference between two electrode sites, with a fixed inter-electrode spacing (commonly ~1 cm) that trades off signal amplitude against bandwidth. This is also why **cross-talk** (picking up MUAPs from a neighboring muscle) and **electrode placement** matter so much: move the electrode and you are, in a real sense, measuring a different signal.

### EMG and force are related, but not simply

Under isometric (constant-length) conditions, EMG amplitude and muscle tension are roughly linear across most of the range, but that relationship assumes the mix of contributing muscles stays constant — it breaks down once synergists or antagonists change their relative contribution, and it becomes clearly non-linear during dynamic (shortening/lengthening) contractions. There is also a real delay, the **electromechanical delay**, between when EMG rises and when force actually develops. This is the underlying reason Chapter 4's onset-detection code exists at all: "when EMG turns on" and "when the muscle starts producing useful force" are related but not identical events.

### Why processing is essential

The raw signal contains physiological content mixed with artifact, noise, and oscillatory structure that is difficult to compare directly across time or subjects.

### Time-domain vs frequency-domain thinking

* **Time-domain** analysis focuses on amplitude and timing.
* **Frequency-domain** analysis focuses on spectral content.

Neither is universally better. They answer different questions.

Any time-varying signal — including EMG — can be decomposed into a sum of sine and cosine waves of different frequencies and amplitudes; that decomposition is what a Fourier transform (or, for a smoother estimate, Welch's method) computes, and plotting the power at each frequency gives you the **power spectral density (PSD)**. Two single-number summaries of that spectrum come up constantly: **mean power frequency (MNF)**, the power-weighted average frequency, and **median power frequency (MDF)**, the frequency that splits the spectrum's power exactly in half. Both matter for a very practical reason: as a muscle fatigues, its EMG amplitude tends to rise while its power spectrum shifts to lower frequencies — a falling MDF/MNF across a sustained contraction is one of the standard indirect markers of localized muscle fatigue.

That still leaves the question of which low-pass cutoff to use before differentiating or computing an envelope — and "6 Hz" is a starting point, not a law. A **residual analysis** (Winter's approach, and what `Chapter_3_EMG_freq_domain_analysis.m`'s `residualCurve` helper implements) answers this more rigorously: filter the same signal at many different cutoffs, measure how much each filtered version differs from the raw signal (the residual), and plot residual against cutoff. At very low cutoffs the residual is large because you are removing real signal; at high cutoffs it flattens out because you have stopped removing anything. The cutoff near where that curve bends — where you stop trading away real signal for noise reduction — is a defensible, data-driven choice instead of a memorized number.

## 💻 Code Walkthrough (Chapter 3)

Run these from [Matlab_Code/Chapter_3](Matlab_Code/Chapter_3).

### `processemg.m` — the standard processing pipeline in one function

```matlab
output = processemg(EMGRAW, fs, LOWPASSRATE, NUMPASSES)
```

Takes raw EMG, sampling rate, linear-envelope cutoff, and filter order, and walks through DC removal → 20–450 Hz band-pass → full-wave rectification → low-pass linear envelope. Every stage is plotted automatically in a stacked 5-panel figure, so calling this function on any channel gives you the full "raw to envelope" picture in one shot — this is the figure sequence the earlier draft of this chapter promised.

### `Chapter_3_EMG_time_domain.m` — %MVC normalization and co-contraction

Loads the TA/GM MVC and squat trials from `EMGData_SquatTAGM.xlsx`, runs each through `processemg`, and normalizes the squat envelopes to the peak MVC envelope:

```matlab
mvc_TA = max(le_MV_TA);
SQ_TA_pct = 100 * (le_SQ_TA / mvc_TA);
```

It then computes a Rudolph-style co-contraction index (CCI) between TA and GM over the trial.

**What you should see when you run it:** a "EMG (%MVC) during Squat" figure with TA and GM overlaid, plus a printed CCI value in the command window.

### `Chapter_3_EMG_freq_domain_analysis.m` — spectral analysis and filter-cutoff selection

Loads `TrunkData.mat` (lumbar erector spinae EMG + lumbar flexion/extension angle), then:

* computes Welch PSD-based mean and median frequency for both signals
* runs a Winter-style residual analysis — filtering the signal across a range of cutoffs and plotting the residual — to help you *choose* a defensible low-pass cutoff instead of guessing one

**What you should see when you run it:** raw signal plots, an EMG PSD figure with MF/MDF in the title, a motion PSD figure, and a two-tile residual-vs-cutoff figure for both signals.

### 🐍 Python pilot: `Chapter_3_EMG_Processing.ipynb`

No MATLAB license? [`Python/Chapter_3_EMG_Processing.ipynb`](Python/Chapter_3_EMG_Processing.ipynb) reproduces `processemg.m` and `Chapter_3_EMG_time_domain.m` — DC removal → band-pass → rectify → envelope → %MVC → CCI — in numpy/scipy/pandas/matplotlib on the same bundled `EMGData_SquatTAGM.xlsx`, with an "Open in Colab" badge for a zero-install run. MATLAB stays the canonical version of this chapter; the notebook is a second on-ramp, not a replacement.

## Still to Come (Chapter 3)

* a cycle-averaged EMG figure across repeated squats
* a Python port of the frequency-domain script (Welch PSD, MNF/MDF, residual analysis)


# Chapter 4: Integrated Case Study

> 📂 **Code:** [`Chapter_4_muscle_onset_FA.m`](Matlab_Code/Chapter_4/Chapter_4_muscle_onset_FA.m) (batch EMG processing driver), [`emg_onset_detection.m`](Matlab_Code/Chapter_4/emg_onset_detection.m) (TKEO-based onset/offset detection)
> **Data:** none bundled yet — [Matlab_Code/Chapter_4/Data](Matlab_Code/Chapter_4/Data) is currently empty; you'll need your own multichannel EMG `.mat` file (see the code walkthrough below for the expected structure).

## Why an integrated chapter matters

Real biomechanics projects rarely live in a single silo.

Motion capture, force plates, and EMG become much more useful when they are interpreted together. This chapter shows how that integration works conceptually, even before every final dataset and script is dropped into place.

## Case Study: Squat as a Multi-Stream Analysis Task

We return to the squat because it is simple enough to teach and rich enough to connect multiple data streams.

### Question

How does the participant perform the squat across repeated cycles, and what do kinematics, force-plate data, and EMG together reveal about movement strategy?

### Data streams

* MoCap for segment motion and joint angles
* force plate data for external loading
* sEMG for muscle activation timing and amplitude trends

## Workflow

### Step 1: Define the movement cycles

Use either force thresholds, marker-based events, or manual segmentation to identify the beginning and end of each squat repetition.

### Step 2: Normalize each cycle to 0–100%

Now joint-angle curves, vertical force curves, and EMG envelopes can all be displayed on the same cycle scale.

### Step 3: Compare the timing of key events

Examples:

* when knee flexion reaches its deepest point
* when vertical force peaks
* when TA or GM activity rises most clearly

### Step 4: Build a movement story

Instead of reporting isolated variables, describe the coordination:

* Did the force peak occur during descent, transition, or ascent?
* Did EMG rise before or after the lowest squat position?
* Were repeated cycles consistent, or did they drift over time?

### Step 5: Summarize across repetitions

A practical summary can include:

* average knee angle curve
* average vertical force curve
* average normalized EMG envelope
* selected scalar metrics for each cycle

## Example Interpretation Template

Here is a clean style of interpretation for students:

> Across three squat cycles, knee flexion showed a consistent descent-ascent pattern with moderate between-cycle variability near the transition point. Vertical ground reaction force increased during the ascent phase and peaked shortly after the deepest squat position. Processed TA and GM EMG signals rose around the transition from descent to ascent, suggesting increased activation demand during reversal and upward drive. Together, the three data streams show a coordinated squat pattern with broadly repeatable timing and amplitude features.

This kind of paragraph is simple, useful, and honest. It does not overclaim. It ties the signals together.

## Common pitfalls in integrated analysis

* kinematic and force data not synchronized
* EMG not time-normalized before comparison
* comparing peaks without checking when they occur
* interpreting EMG amplitude as direct force output
* ignoring data quality in one stream while trusting another

## 💻 Code Walkthrough (Chapter 4)

The code currently in [Matlab_Code/Chapter_4](Matlab_Code/Chapter_4) covers one piece of an integrated analysis — batch EMG onset detection — not yet the full synchronized squat case study described above.

### `emg_onset_detection.m` — single-channel onset/offset detection

```matlab
[indices, data_new, start_point] = emg_onset_detection(data, threshold, window_above, window_below, f)
```

Applies a Teager-Kaiser energy operator (`x[n]^2 - x[n-1]*x[n+1]`) to sharpen the onset transient, asks you to click a baseline starting point on a plot (`ginput`), sets a threshold as a multiple of that baseline's standard deviation, and returns the on/off sample indices once they persist for at least `window_above`/`window_below` samples. With `f = 1`, it plots the raw signal with green (on) and red (off) markers on top of the TKEO'd signal.

### `Chapter_4_muscle_onset_FA.m` — batch driver across trials

Loops over every `.mat` file in the folder (or one you pick via a folder dialog), pulls 8 EMG channels per trial (4 left-side, 4 right-side) out of a `movements.sources.signals.signal_N` structure, processes each with `processemg` (Chapter 3), saves the processed left/right matrices as `.mat`/`.csv`, then runs `emg_onset_detection` on one channel as a demo.

**Known limitation:** this script expects a specific proprietary export structure (`signal_1` … `signal_8`), and `Matlab_Code/Chapter_4/Data` does not yet bundle a sample file in that format — so unlike Chapters 1–3, you'll need to point it at your own multichannel EMG `.mat` file to see it run end to end.

## Still to Come (Chapter 4)

* a bundled synchronized example dataset (MoCap + force + EMG from the same trial)
* an end-to-end Live Script tying kinematics, kinetics, and EMG together on one normalized cycle axis
* a combined figure panel (joint angle + force + EMG on shared axes)
* a table of key variables across three squat cycles
* discussion questions for classroom use



# Chapter 5: Useful Resources

## How to keep learning after this book

A cookbook should leave you more capable, but also more curious.

Once you can load the data, process it, and explain the outputs, the next step is to deepen your judgment. That usually comes from using multiple kinds of resources together:

* textbooks for principles
* software documentation for implementation details
* published papers for methods and conventions
* open datasets for practice
* your own scripts for reproducibility

## Suggested Resource Categories

### 1. Motion capture and biomechanics textbooks

Use these for:

* coordinate systems
* segment models
* kinematic and kinetic definitions
* inverse dynamics foundations

### 2. Signal processing references

Use these for:

* filtering choices
* sampling concepts
* EMG processing logic
* time-frequency methods

### 3. Software documentation

Important sources include:

* MATLAB documentation
* motion-capture software manuals
* force-plate system manuals
* EMG acquisition system documentation

### 4. Standards and conventions

These help with:

* axis definitions
* joint-angle conventions
* reporting consistency
* reproducible methods sections

### 5. Open tools and ecosystems

Depending on your workflow, useful ecosystems may include:

* MATLAB toolboxes
* Python scientific stack
* biomechanics-specific open tools
* visualization libraries for reproducible figures

## Cited in This Book

Specific sources referenced in the "Under the Hood" sections above:

* Winter, D. A. (2009). *Biomechanics and Motor Control of Human Movement* (4th ed.). Wiley. — body segment parameter tables, residual analysis for filter cutoff selection, general link-segment model conventions.
* Wu, G., et al. (2002, 2005). ISB recommendations on definitions of joint coordinate systems (upper and lower body). *Journal of Biomechanics*. — standardized axis and rotation-sequence conventions per joint.
* Grood, E. S., & Suntay, W. J. (1983). A joint coordinate system for the clinical description of three-dimensional motions. *Journal of Biomechanical Engineering*. — the floating-axis Joint Coordinate System referenced in Chapter 1.
* Phinyomark, A., et al. (2012). Feature reduction and selection for EMG signal classification. *Expert Systems with Applications*. — mean/median power frequency definitions referenced in Chapter 3.
* APA 6903: Biomechanics course materials, University of Ottawa (R. B. Graham, S. M. Beaudette) — the course this series' original code and datasets grew out of; see the acknowledgements in Chapter 0.

## What to build next

After Series 1, natural next steps include:

* inverse dynamics
* joint moments and powers
* gait-specific event detection
* musculoskeletal modeling
* batch processing across many participants
* reliability and repeatability analysis
* report automation and figure export

## Recommended additions for the final edition

Later insert:

* curated textbook list
* software links
* open datasets
* template repository structure
* script naming convention guide
* glossary of common biomechanics terms
