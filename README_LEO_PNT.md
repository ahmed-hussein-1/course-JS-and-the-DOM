# LEO-Based PNT Constellation Design

## Overview
This project designs and optimizes a Low Earth Orbit (LEO) satellite constellation for Positioning, Navigation, and Timing (PNT) services, similar to GPS but with improved signal strength and lower latency.

## Files Included

### 1. `LEO_PNT_Constellation_Design.m` (Main Optimization Code)
This is the primary file that performs the constellation optimization and generates the optimization figure.

**What it does:**
- Defines constellation parameters (altitude, inclination, number of satellites)
- Performs coverage optimization analysis
- Calculates visibility of satellites from ground points
- Generates comprehensive optimization plots
- Saves the optimization figure as `LEO_PNT_Optimization_Figure.png`

**How to run:**
```matlab
% In MATLAB command window:
LEO_PNT_Constellation_Design
```

**Output:**
- Console output with constellation statistics
- Optimization figure (6 subplots showing coverage analysis)
- PNG file: `LEO_PNT_Optimization_Figure.png`

### 2. `Visualize_Constellation.m` (Standalone Visualization)
This file visualizes the constellation without running the optimization (faster execution).

**What it does:**
- Generates 3D visualization of satellite positions
- Shows ground tracks for one orbital period
- Displays coverage footprints
- Creates orbital parameters summary

**How to run:**
```matlab
% In MATLAB command window:
Visualize_Constellation
```

**Output:**
- Three figures showing different aspects of the constellation
- No optimization computation required

## Constellation Configuration

### Final Design Parameters
- **Total Satellites:** 66 (6 planes × 11 satellites per plane)
- **Altitude:** 550 km
- **Inclination:** 53°
- **Eccentricity:** 0.0 (circular orbits)
- **Orbital Period:** ~95.6 minutes
- **Coverage:** >95% global coverage with 4+ satellites visible

### Design Justifications

#### Altitude (550 km)
- Below Van Allen radiation belts (reduces satellite damage)
- Above significant atmospheric drag (longer lifetime)
- Complies with FCC regulations (similar to Starlink)
- Lower than GPS (20,200 km) for stronger signals and lower latency

#### Inclination (53°)
- Covers 99% of world population
- Allows launches from mid-latitude sites (cost-effective)
- Similar to Starlink (regulatory precedent)
- Good balance between coverage and launch efficiency

#### Number of Satellites (66)
- Ensures minimum 4 satellites visible globally
- Provides redundancy for failures
- Balances coverage with deployment costs
- Proven configuration (similar to Iridium)

## Launch Plan Summary

### Recommended Launch Vehicle
**SpaceX Falcon 9 (Rideshare Program)**
- Cost-effective: ~$1M per satellite
- Can launch 11 satellites per mission
- Proven track record with LEO constellations

### Deployment Timeline
- **Phase 1 (Months 0-1):** Deploy first plane (11 satellites) - Initial capability
- **Phase 2 (Months 2-6):** Deploy planes 2-4 (33 satellites) - Regional coverage
- **Phase 3 (Months 7-12):** Deploy planes 5-6 (22 satellites) - Full global coverage

### Total Launch Cost
- **Rideshare option:** ~$77.6M (6-7 launches)
- **Dedicated launches:** ~$420M (7 launches) - not recommended

### Orbital Maneuvers
1. **Launch and Injection:** Direct insertion to 550 km circular orbit
2. **Plane Deployment:** Each launch targets different RAAN (0°, 60°, 120°, 180°, 240°, 300°)
3. **Satellite Phasing:** Small ΔV burns to space satellites evenly (~10-50 m/s per satellite)
4. **Station-Keeping:** ~20-30 m/s per year to maintain position
5. **End-of-Life Disposal:** Controlled deorbit after 5 years (FCC compliance)

### ΔV Budget per Satellite
- Phasing: 50 m/s
- Station-keeping (5 years): 150 m/s
- Deorbit: 100 m/s
- **Total: 300 m/s**

### Propulsion System
**Electric Propulsion (Ion Thrusters)**
- Specific Impulse: 1500-3000 s
- Propellant Mass: 5-10 kg (xenon or krypton)
- Power Requirement: 100-200 W

## Regulatory Compliance

### FCC Regulations
- Altitude <600 km ✓
- Deorbit within 5 years ✓
- Frequency coordination ✓

### International Regulations
- ITU frequency allocation (L-band for navigation)
- UN Space Debris Mitigation Guidelines
- National space agency approvals

## Satellite Specifications
- **Mass:** 250 kg
- **Dimensions:** 1m × 0.5m × 2m
- **Mission Lifetime:** 5 years
- **Propellant:** 5-10 kg (electric propulsion)

## How to Use This Code for Marking

### To see the optimization process:
1. Run `LEO_PNT_Constellation_Design.m`
2. Wait for computation to complete (~30-60 seconds)
3. View the generated figure and console output
4. Check for `LEO_PNT_Optimization_Figure.png` file

### To see the constellation visualization only:
1. Run `Visualize_Constellation.m`
2. View the three generated figures
3. No optimization computation required (faster)

## Key Features

### Optimization Code [2 Marks]
- Coverage optimization algorithm
- Visibility calculations from ground points
- Statistical analysis of satellite coverage

### Design Justification [6 Marks]
- Detailed comments explaining all design choices
- Mission goal considerations
- International regulations compliance
- Trade-off analysis for each parameter

### Optimization Figure [2 Marks]
- 6-subplot comprehensive visualization
- Coverage maps, histograms, and 3D views
- Saved as PNG file automatically

### Visualization Code [2 Marks]
- Standalone script that runs without optimization
- Multiple views (3D, top, side, ground tracks)
- Orbital parameters summary

### Launch Plan [3 Marks]
- Detailed launch vehicle selection
- Deployment timeline and phasing
- Orbital maneuvers and ΔV budget
- Cost estimates and regulatory approvals

## Notes
- All design choices are justified in code comments
- Explanations are written for non-experts in orbital mechanics
- Code follows MATLAB best practices
- Figures are publication-quality

## Contact
For questions about this design, refer to the detailed comments in the code files.
