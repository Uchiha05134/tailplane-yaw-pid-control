# Tailplane Yaw-Axis PID Control

**[Interactive simulation](https://uchiha05134.github.io/Uchiha05134/projects/tailplane.html)**

Coursework project for **System Dynamics and Control (ME-464)**, GIK Institute of Engineering
Sciences & Technology — Instructor: Dr. Asif Khan. Team: Syed Rayyan Junaid, Hassan Ahmed Khan,
S.M. Hamza, Muhammad Ahmed Shakeel, Adam Surti, Mudasir Hassan.

## What this project is

A 2-DOF tailplane test rig (mounted in a wind-tunnel, with sensors for real-time pitch/yaw
measurement and servo-actuated elevator/rudder) was split between two lab sections: Section A
modelled and controlled **yaw** (rudder → yaw angle), Section B modelled **pitch**. This repo
covers the **yaw-axis work** done by this team (Section A):

1. Derive a mathematical model of yaw dynamics from aerodynamic first principles (yawing moment
   as a function of rudder deflection, sideslip angle, and yaw rate), reducing to a 2nd-order ODE.
2. Fit a transfer function between rudder input angle and yaw angle from **experimental** step
   response data (peak angle, steady-state angle, peak time) recorded on the physical rig.
3. Design a PID controller in Simulink — using the root-locus method to pick candidate gains,
   then Simulink's PID autotuner to refine them — that meets the assignment's performance spec:
   stable in open- and closed-loop, tracks a step reference, rejects disturbances, no actuator
   saturation, and **<30% overshoot** with improved settling time vs. the open-loop response.
4. Validate closed-loop stability by sweeping the proportional gain and checking pole locations.

Full derivation, all intermediate figures, and the stability-vs-gain analysis are in
[`docs/ME464_Tailplane_Yaw_Control_Report.docx`](docs/ME464_Tailplane_Yaw_Control_Report.docx).

## Method & results

- **Identified transfer function** (from experimental step response, rudder angle → yaw angle):

  ```
  G(s) = 9.28 / (s² + 2.81s + 15.63)     [with ~1.15s input delay, matching the physical rig]
  ```

  `matlab/transfer_function_verification.m` simulates this model's step response (15° step) and
  overlays it against the rig's experimental response to validate the fit.

- **Root-locus controller design** — `matlab/root_locus_design.m` plots the root locus of the
  open-loop system with a real zero added (`9.28(s+50) / (s²+2.81s+15.63)`) and uses `rlocfind`
  to interactively pick gain values, which fed into Simulink's Control System Designer for the
  P → PD → PID tuning progression documented in the report:

  | Stage | Overshoot | Rise/settling time |
  |---|---:|---:|
  | Open-loop (no controller) | 39.8% | 2.76 s transient |
  | Proportional only (Kp ≈ 46.3) | 81.1% | 0.052 s rise (too aggressive) |
  | + Derivative (PD) | 12.7% | 0.013 s rise |
  | Final PID (autotuned) | **8.03%** | **1.54 s settling** |

  Starting from the raw experimental response (**30.7% overshoot, 2.85 s settling time**), the
  tuned PID controller reduced overshoot to **8%** and settling time to **1.54 s**.

- **Disturbance rejection** — with the tuned PID active, an 8° step disturbance injected 4 s into
  the simulation is rejected and the system returns to its steady-state yaw angle
  ([`results/pid_with_disturbance.pdf`](results/pid_with_disturbance.pdf)).

- **Stability sweep** — sweeping the proportional gain K and tracking the closed-loop pole shows
  the system is stable for K > -1.675 and marginally stable at K = -1.675, going unstable below
  that (positive pole) — full sweep (K = -10, -2, -1.5, -1, 10, 100) in the report.

## Repository contents

```
docs/       Full project report (.docx, with all figures embedded)
matlab/     Transfer-function verification and root-locus design scripts
simulink/   The PD controller Simulink model
results/    Exported result plots (PD response, PID with/without disturbance, tuner outputs)
```
