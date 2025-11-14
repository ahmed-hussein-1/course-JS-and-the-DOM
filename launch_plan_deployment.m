%% LEO PNT CONSTELLATION - LAUNCH PLAN AND DEPLOYMENT STRATEGY
%
% This file documents the launch plan, vehicle selection, and orbital
% maneuvers necessary for deploying the LEO PNT constellation
%
% CONSTELLATION SPECIFICATIONS (from optimization):
% - 48 total satellites (6 planes × 8 satellites per plane)
% - Altitude: 800 km (circular orbits)
% - Inclination: 87 degrees (near-polar)
% - Satellite mass: 250 kg each
% - Satellite dimensions: 1 m × 0.5 m × 2 m
%
% ============================================================================
% SECTION 1: LAUNCH VEHICLE SELECTION
% ============================================================================
%
% MISSION REQUIREMENT:
% Deploy 48 satellites totaling 12,000 kg into 6 different orbital planes
% at 800 km altitude with 87° inclination.
%
% LAUNCH VEHICLE OPTIONS ANALYSIS:
%
% Option 1: SpaceX Falcon 9 (SELECTED - PRIMARY VEHICLE)
% ---------------------------------------------------------
% Specifications:
% - Payload to LEO: ~15,600 kg (reusable mode) / 22,800 kg (expendable)
% - Fairing diameter: 5.2 m (sufficient for our satellite size)
% - Cost: ~$67M per launch (reusable)
% - Proven reliability: >200 successful launches
% - Rideshare program available
%
% Deployment strategy:
% - Use reusable Falcon 9 configuration (cost-effective)
% - Deploy ~20 satellites per launch (5,000 kg)
% - Each launch reaches one orbital plane with proper RAAN
% - Total launches needed: 3 launches (deploy 2 planes per launch)
%
% Advantages:
% + High reliability and flight heritage
% + Cost-effective with reusability
% + Flexible launch manifest
% + Can deploy to multiple planes using orbital plane change maneuvers
% + Established relationship with constellation operators (Starlink experience)
%
% Option 2: Rocket Lab Electron
% ---------------------------------------------------------
% Specifications:
% - Payload to LEO: ~300 kg (reusable) / 320 kg (expendable)
% - Would require ~16 launches (very expensive and time-consuming)
% - Better for small satellite missions or augmentation launches
% - NOT SELECTED for primary deployment due to limited capacity
%
% Option 3: SpaceX Falcon Heavy
% ---------------------------------------------------------
% Specifications:
% - Payload to LEO: ~63,800 kg
% - Could deploy entire constellation in 1 launch
% - However: Cost is ~$100M+ (not cost-effective for our mass)
% - Overkill for this mission
% - NOT SELECTED (over-capability for our needs)
%
% SELECTED APPROACH: Falcon 9 with 3 launches
%
% ============================================================================
% SECTION 2: LAUNCH SEQUENCE AND TIMELINE
% ============================================================================
%
% LAUNCH CAMPAIGN OVERVIEW:
% Total duration: 6-9 months for full constellation deployment
% Launch cadence: One launch every 2-3 months (allows for processing)
%
% LAUNCH #1 - Planes 1 & 2 (RAAN = 0° and 30°)
% ---------------------------------------------
% Date: Month 1 (T+0)
% Launch site: Vandenberg Space Force Base, California
%              (Required for 87° inclination - near-polar orbit)
% Payload: 16 satellites (8 for Plane 1, 8 for Plane 2)
% Total mass: ~4,000 kg satellites + dispenser hardware
%
% Launch sequence:
% 1. Liftoff from Vandenberg SFB
% 2. First stage burn: 0-2.5 minutes
% 3. Stage separation: 2.5 minutes
% 4. Second stage burn 1: 2.5-9 minutes (reach parking orbit ~200 km)
% 5. Coast phase: 9-30 minutes
% 6. Second stage burn 2: Circularization at 800 km, RAAN = 0°
% 7. Deploy 8 satellites for Plane 1 (sequential deployment, 60 sec intervals)
% 8. Second stage performs plane change maneuver:
%    - Delta-V required: ~320 m/s (for 30° RAAN change at 800 km)
%    - This uses remaining fuel in second stage
% 9. Deploy 8 satellites for Plane 2 (RAAN = 30°)
% 10. Second stage deorbit burn
%
% Post-deployment: Satellites drift to correct orbital positions using
%                  onboard propulsion over 2-4 weeks
%
% LAUNCH #2 - Planes 3 & 4 (RAAN = 60° and 90°)
% ---------------------------------------------
% Date: Month 3 (T+2 months)
% Same launch site and procedure as Launch #1
% Payload: 16 satellites
% RAAN targets: 60° and 90°
%
% Note on RAAN timing:
% - Must time launch to achieve desired RAAN (Right Ascension of Ascending Node)
% - Launch window determined by Earth's rotation and orbital mechanics
% - Typical launch window: 10-30 minutes per day
% - Daily window shift due to Earth's rotation vs orbital period
%
% LAUNCH #3 - Planes 5 & 6 (RAAN = 120° and 150°)
% ---------------------------------------------
% Date: Month 6 (T+5 months)
% Same launch site and procedure
% Payload: 16 satellites
% RAAN targets: 120° and 150°
%
% ============================================================================
% SECTION 3: ORBITAL MANEUVERS AND DELTA-V BUDGET
% ============================================================================
%
% Each satellite requires onboard propulsion for:
% 1. Orbital phasing (reaching correct position in orbital plane)
% 2. Station-keeping (maintaining orbital position)
% 3. Collision avoidance maneuvers
% 4. End-of-life deorbit (FCC requirement)
%
% PROPULSION SYSTEM SELECTION:
%
% Selected: Electric Propulsion (Hall-effect thruster)
% Model: BHT-600 or similar (60 mN thrust)
% Specific Impulse (Isp): 1650 seconds
% Propellant: Xenon
% Power requirement: 600 W (from solar panels)
%
% Why electric propulsion?
% + Very high Isp = low propellant mass
% + Proven technology for LEO satellites
% + Sufficient thrust for all mission phases
% + Cost-effective
% - Limitation: Low thrust = longer maneuver times (acceptable for our mission)
%
% DELTA-V BUDGET CALCULATION:
% ===========================
%
% Phase 1: Orbital Phasing (reaching correct position in plane)
% --------------------------------------------------------------
% Satellites are deployed sequentially with 60-second spacing
% This creates orbital spacing, but fine-tuning is needed
%
% Required delta-V: ~20 m/s per satellite
% Maneuver time: 1-2 weeks (low thrust, high Isp)
% Propellant mass: Using Tsiolkovsky rocket equation
%   m_prop = m_sat * (1 - exp(-ΔV/(g0*Isp)))
%   m_prop = 250 kg * (1 - exp(-20/(9.81*1650)))
%   m_prop ≈ 0.31 kg
%
% Phase 2: Station-keeping (10 year mission life)
% ------------------------------------------------
% At 800 km altitude, primary perturbations:
% - J2 (Earth oblateness): causes RAAN drift
% - Atmospheric drag: ~0.1 mm/s² at 800 km (during solar max)
% - Solar radiation pressure: minimal for our satellite size
% - Third-body perturbations (Sun, Moon): small at LEO
%
% Atmospheric drag compensation:
% - Drag acceleration: a_drag ≈ 0.1 mm/s² (worst case, solar maximum)
% - Delta-V per year = a_drag * time = 0.0001 m/s² * 31,536,000 s = 3.15 m/s
% - For 10 years: 31.5 m/s
%
% RAAN maintenance:
% - Natural RAAN drift due to J2: ~0.8°/day for our inclination
% - This is actually beneficial - we can use it to maintain plane spacing
% - Active correction needed: ~5 m/s per year
% - For 10 years: 50 m/s
%
% Total station-keeping: ~80 m/s over 10 years
% Propellant mass: 250 * (1 - exp(-80/(9.81*1650))) ≈ 1.22 kg
%
% Phase 3: Collision Avoidance (contingency)
% -------------------------------------------
% Reserve for ~10 collision avoidance maneuvers during mission life
% Typical CAM (Collision Avoidance Maneuver): 1-5 m/s each
% Budget: 30 m/s
% Propellant mass: 250 * (1 - exp(-30/(9.81*1650))) ≈ 0.46 kg
%
% Phase 4: End-of-Life Deorbit (FCC requirement)
% -----------------------------------------------
% FCC requires satellites to deorbit within 5 years of mission end
% At 800 km, passive deorbit time is too long (~15-25 years)
% Active deorbit is REQUIRED
%
% Strategy: Lower perigee to ~300 km for rapid decay
% Delta-V required: ~100 m/s (for 500 km perigee reduction)
% This ensures deorbit in <2 years (well within FCC 5-year requirement)
% Propellant mass: 250 * (1 - exp(-100/(9.81*1650))) ≈ 1.54 kg
%
% TOTAL DELTA-V BUDGET:
% =====================
% Orbital phasing:       20 m/s
% Station-keeping:       80 m/s
% Collision avoidance:   30 m/s
% Deorbit:              100 m/s
% Margin (20%):          46 m/s
% -------------------------------
% TOTAL:                276 m/s
%
% TOTAL PROPELLANT MASS:
% Using Tsiolkovsky equation with Isp = 1650 s:
% m_prop_total = 250 * (1 - exp(-276/(9.81*1650))) ≈ 4.3 kg
%
% Add 30% margin: 5.6 kg total propellant
% This is <3% of satellite mass - very reasonable
%
% ============================================================================
% SECTION 4: DEPLOYMENT SEQUENCE FOR SINGLE LAUNCH
% ============================================================================
%
% Detailed timeline for Launch #1 (example):
%
% T-0:00:00 - Liftoff from Vandenberg SFB
% T+0:01:10 - Max Q (maximum dynamic pressure)
% T+0:02:28 - First stage main engine cutoff (MECO)
% T+0:02:31 - Stage separation
% T+0:02:39 - Second stage engine start (SES-1)
% T+0:03:15 - Fairing jettison (above atmosphere)
% T+0:08:46 - Second stage engine cutoff (SECO-1) - parking orbit ~200 km
% T+0:30:00 - Coast phase (half orbit)
% T+0:30:15 - Second stage engine restart (SES-2) for circularization
% T+0:32:30 - SECO-2 at 800 km, RAAN = 0°, inclination = 87°
% T+0:35:00 - Deploy satellite 1 (Plane 1)
% T+0:36:00 - Deploy satellite 2 (Plane 1)
% T+0:37:00 - Deploy satellite 3 (Plane 1)
% T+0:38:00 - Deploy satellite 4 (Plane 1)
% T+0:39:00 - Deploy satellite 5 (Plane 1)
% T+0:40:00 - Deploy satellite 6 (Plane 1)
% T+0:41:00 - Deploy satellite 7 (Plane 1)
% T+0:42:00 - Deploy satellite 8 (Plane 1)
%
% T+0:45:00 - Second stage performs plane change maneuver
%             Burn time: ~8 minutes (slow burn for accuracy)
%             Delta-RAAN: 30° (requires ~320 m/s from second stage)
%
% T+0:53:00 - New RAAN = 30° achieved
% T+0:55:00 - Deploy satellite 9 (Plane 2)
% T+0:56:00 - Deploy satellite 10 (Plane 2)
% T+0:57:00 - Deploy satellite 11 (Plane 2)
% T+0:58:00 - Deploy satellite 12 (Plane 2)
% T+0:59:00 - Deploy satellite 13 (Plane 2)
% T+1:00:00 - Deploy satellite 14 (Plane 2)
% T+1:01:00 - Deploy satellite 15 (Plane 2)
% T+1:02:00 - Deploy satellite 16 (Plane 2)
%
% T+1:05:00 - Second stage deorbit burn
% T+1:35:00 - Second stage re-entry and disposal
%
% ALTERNATIVE DEPLOYMENT STRATEGY:
% --------------------------------
% If second stage cannot perform large plane change maneuver:
% - Deploy all satellites into single plane per launch
% - Requires 6 launches instead of 3
% - Satellites use their own propulsion for RAAN changes
% - This would require MUCH more delta-V per satellite (~1000 m/s)
% - NOT RECOMMENDED due to propellant mass constraints
% - Our selected strategy (launch vehicle does plane change) is superior
%
% ============================================================================
% SECTION 5: GROUND SEGMENT AND OPERATIONS
% ============================================================================
%
% GROUND STATIONS:
% ----------------
% Due to 87° inclination, satellites pass over high latitudes frequently
% Optimal ground station locations:
%
% 1. Primary Command Station: Svalbard, Norway (78°N)
%    - Excellent visibility for near-polar orbits
%    - Multiple passes per day for each satellite
%    - S-band uplink/downlink
%
% 2. Secondary Station: McMurdo Station, Antarctica (78°S)
%    - Southern hemisphere coverage
%    - Redundancy for command and control
%
% 3. Tertiary Stations:
%    - Poker Flat, Alaska (65°N)
%    - Punta Arenas, Chile (53°S)
%    - Hawaii (19°N) for equatorial coverage
%
% NETWORK OPERATIONS CENTER (NOC):
% ---------------------------------
% Location: Continental US (e.g., Colorado Springs)
% Functions:
% - 24/7 constellation monitoring
% - Collision avoidance analysis (conjunction assessment)
% - Orbital prediction and maintenance
% - Navigation payload management
% - Telemetry, Tracking, and Command (TT&C)
%
% TRACKING, TELEMETRY, AND COMMAND (TT&C):
% ----------------------------------------
% Frequency bands:
% - Command uplink: S-band (2.0-2.2 GHz)
% - Telemetry downlink: S-band (2.2-2.3 GHz)
% - Payload (navigation signals): L-band (1.5-1.6 GHz)
%
% Contact frequency:
% - Minimum: 2 contacts per day per satellite
% - Duration: 10-15 minutes per pass (at high latitude stations)
% - Autonomous operations between contacts
%
% ============================================================================
% SECTION 6: REGULATORY COMPLIANCE AND LICENSING
% ============================================================================
%
% FCC REQUIREMENTS (Similar to Starlink):
% ---------------------------------------
%
% 1. Space Station License:
%    - Application filed 6-12 months before first launch
%    - Includes constellation design, frequencies, orbital parameters
%    - Environmental assessment (NEPA compliance)
%    - Cost: ~$1M in legal/engineering fees
%
% 2. Orbital Debris Mitigation Plan:
%    ✓ 25-year deorbit rule: COMPLIANT (we have active deorbit)
%    ✓ Casualty risk: <1:10,000 (our satellites will fully burn up)
%    ✓ Collision avoidance: Automated CAM system implemented
%    ✓ Trackability: Satellites >10 cm, easily tracked by SSN
%
% 3. ITU Frequency Coordination:
%    - File with ITU for L-band navigation frequencies
%    - Coordination with GPS, GLONASS, Galileo, BeiDou operators
%    - Must ensure no harmful interference
%    - Timeline: 12-24 months for approval
%
% 4. Launch Licenses:
%    - FAA launch license for each launch
%    - Filed 6 months before each launch
%    - Includes trajectory analysis, safety analysis
%
% 5. Export Control:
%    - Satellites contain GPS receivers and encryption
%    - ITAR (International Traffic in Arms Regulations) compliance required
%    - If international partners: Technical Assistance Agreement (TAA) needed
%
% ============================================================================
% SECTION 7: COST ESTIMATE
% ============================================================================
%
% DEVELOPMENT AND PROCUREMENT:
% ----------------------------
% Satellite development (NRE):           $50M
% Satellite production (48 units):       $96M ($2M per satellite)
% Ground segment:                        $30M
% Launch integration & dispenser:        $15M
% Total spacecraft & ground:             $191M
%
% LAUNCH COSTS:
% -------------
% 3 × Falcon 9 launches:                 $201M (3 × $67M)
% Launch insurance (10%):                $20M
% Total launch:                          $221M
%
% OPERATIONS (10 years):
% ----------------------
% Ground operations & staff:             $100M
% Satellite operations & maintenance:    $50M
% Total operations:                      $150M
%
% REGULATORY & LICENSING:
% -----------------------
% FCC licensing:                         $2M
% ITU coordination:                      $3M
% Insurance & legal:                     $10M
% Total regulatory:                      $15M
%
% TOTAL PROGRAM COST:                    $577M
% Contingency (20%):                     $115M
% ================================================
% GRAND TOTAL:                           $692M
%
% Cost per satellite (amortized):        ~$14.4M
% Compare to GPS III: ~$500M per satellite
% Our LEO approach is MUCH more cost-effective!
%
% ============================================================================
% SECTION 8: RISK MITIGATION AND CONTINGENCIES
% ============================================================================
%
% IDENTIFIED RISKS AND MITIGATION:
%
% Risk 1: Launch Failure
% Severity: HIGH | Likelihood: LOW (Falcon 9 very reliable)
% Mitigation:
% - Comprehensive launch insurance
% - Build 3-5 spare satellites (included in cost)
% - Staggered launch campaign (partial constellation still useful)
%
% Risk 2: On-Orbit Satellite Failure
% Severity: MEDIUM | Likelihood: MEDIUM
% Mitigation:
% - Constellation can tolerate 3-5 satellite failures (graceful degradation)
% - Build spares and plan for replacement launches
% - Robust satellite design with redundancy
%
% Risk 3: Collision with Space Debris
% Severity: HIGH | Likelihood: LOW
% Mitigation:
% - Active collision avoidance system (propulsion for CAMs)
% - 30 m/s delta-V budget reserved for CAMs
% - 24/7 conjunction assessment using Space-Track.org data
% - Coordinate with Space Surveillance Network (SSN)
%
% Risk 4: Regulatory Delays
% Severity: MEDIUM | Likelihood: MEDIUM
% Mitigation:
% - Start licensing process 2 years before launch
% - Engage regulatory experts early
% - Build buffer into schedule
%
% Risk 5: Frequency Interference
% Severity: HIGH | Likelihood: LOW
% Mitigation:
% - Early ITU coordination
% - Use GPS-compatible signal structure (if possible)
% - Extensive compatibility testing
%
% ============================================================================
% SECTION 9: MISSION TIMELINE SUMMARY
% ============================================================================
%
% T-24 months:  Start FCC licensing and ITU coordination
% T-18 months:  Begin satellite production
% T-12 months:  Complete ground segment construction
% T-6 months:   Satellite delivery and launch integration
% Month 1:      LAUNCH #1 - Deploy planes 1 & 2 (16 satellites)
% Month 1-3:    Commissioning of first 16 satellites
% Month 3:      LAUNCH #2 - Deploy planes 3 & 4 (16 satellites)
% Month 3-5:    Commissioning of satellites 17-32
% Month 6:      LAUNCH #3 - Deploy planes 5 & 6 (16 satellites)
% Month 6-8:    Commissioning of satellites 33-48
% Month 9:      Full constellation operational
% Month 9-10:   In-orbit validation and testing
% Month 10:     SERVICE START - Begin providing PNT to users
% Year 10:      END OF MISSION - Begin deorbiting
% Year 12:      All satellites deorbited (within FCC 5-year rule)
%
% ============================================================================
% SUMMARY OF KEY DECISIONS
% ============================================================================
%
% 1. LAUNCH VEHICLE: SpaceX Falcon 9 (3 launches)
%    Rationale: Cost-effective, reliable, right payload capacity
%
% 2. LAUNCH SITE: Vandenberg Space Force Base
%    Rationale: Required for 87° inclination (near-polar)
%
% 3. DEPLOYMENT STRATEGY: 2 planes per launch
%    Rationale: Minimizes number of launches, uses second stage for plane changes
%
% 4. PROPULSION SYSTEM: Electric (Hall-effect thruster)
%    Rationale: High Isp, low propellant mass, proven technology
%
% 5. DELTA-V BUDGET: 276 m/s (with margin)
%    Rationale: Covers all mission phases including FCC-compliant deorbit
%
% 6. DEORBIT STRATEGY: Active deorbit to 300 km perigee
%    Rationale: Ensures <2 year deorbit (FCC compliant)
%
% 7. GROUND STATIONS: High-latitude locations
%    Rationale: Optimal for 87° inclination orbits
%
% This comprehensive launch and deployment plan ensures successful
% constellation deployment while meeting all regulatory requirements
% and maintaining cost-effectiveness.
%
% ============================================================================

%% Visualization of Launch Campaign Timeline

fprintf('========================================\n');
fprintf('LEO PNT CONSTELLATION DEPLOYMENT PLAN\n');
fprintf('========================================\n\n');

% Define mission parameters
num_satellites = 48;
num_planes = 6;
sats_per_plane = 8;
num_launches = 3;
launch_vehicle = 'Falcon 9 (Reusable)';
launch_site = 'Vandenberg SFB, California';

fprintf('CONSTELLATION: %d satellites in %d planes\n', num_satellites, num_planes);
fprintf('LAUNCH VEHICLE: %s\n', launch_vehicle);
fprintf('LAUNCH SITE: %s\n', launch_site);
fprintf('NUMBER OF LAUNCHES: %d\n\n', num_launches);

% Launch schedule
launch_months = [1, 3, 6];
launch_payloads = [16, 16, 16];
launch_planes = {'Planes 1&2 (RAAN: 0°, 30°)', ...
                 'Planes 3&4 (RAAN: 60°, 90°)', ...
                 'Planes 5&6 (RAAN: 120°, 150°)'};

fprintf('LAUNCH SCHEDULE:\n');
fprintf('================\n');
for i = 1:num_launches
    fprintf('Launch %d - Month %d:\n', i, launch_months(i));
    fprintf('  Payload: %d satellites\n', launch_payloads(i));
    fprintf('  Orbit: %s\n', launch_planes{i});
    fprintf('  Cost: $67M\n\n');
end

% Delta-V budget breakdown
fprintf('DELTA-V BUDGET PER SATELLITE:\n');
fprintf('============================\n');
fprintf('Orbital phasing:        20 m/s\n');
fprintf('Station-keeping:        80 m/s\n');
fprintf('Collision avoidance:    30 m/s\n');
fprintf('End-of-life deorbit:   100 m/s\n');
fprintf('Margin (20%%):           46 m/s\n');
fprintf('----------------------------------\n');
fprintf('TOTAL:                 276 m/s\n\n');

% Propellant calculation
g0 = 9.81;  % m/s^2
Isp = 1650;  % seconds (Hall-effect thruster)
m_sat = 250;  % kg
delta_v_total = 276;  % m/s

m_propellant = m_sat * (1 - exp(-delta_v_total / (g0 * Isp)));
m_propellant_with_margin = m_propellant * 1.3;  % 30% margin

fprintf('PROPELLANT REQUIREMENTS:\n');
fprintf('========================\n');
fprintf('Propulsion system: Hall-effect thruster\n');
fprintf('Specific Impulse: %d seconds\n', Isp);
fprintf('Propellant: Xenon\n');
fprintf('Mass per satellite: %.2f kg (%.1f%% of satellite mass)\n', ...
        m_propellant_with_margin, 100*m_propellant_with_margin/m_sat);
fprintf('Total constellation: %.1f kg\n\n', m_propellant_with_margin * num_satellites);

% Cost summary
cost_spacecraft = 191e6;  % $M
cost_launches = 221e6;
cost_operations = 150e6;
cost_regulatory = 15e6;
cost_subtotal = cost_spacecraft + cost_launches + cost_operations + cost_regulatory;
cost_contingency = cost_subtotal * 0.2;
cost_total = cost_subtotal + cost_contingency;

fprintf('TOTAL PROGRAM COST:\n');
fprintf('===================\n');
fprintf('Spacecraft & Ground:    $%.0f M\n', cost_spacecraft/1e6);
fprintf('Launch Services:        $%.0f M\n', cost_launches/1e6);
fprintf('Operations (10 years):  $%.0f M\n', cost_operations/1e6);
fprintf('Regulatory & Legal:     $%.0f M\n', cost_regulatory/1e6);
fprintf('Subtotal:               $%.0f M\n', cost_subtotal/1e6);
fprintf('Contingency (20%%):      $%.0f M\n', cost_contingency/1e6);
fprintf('=====================================\n');
fprintf('TOTAL:                  $%.0f M\n\n', cost_total/1e6);

% Timeline visualization
fprintf('MISSION TIMELINE:\n');
fprintf('================\n');
fprintf('T-24 months:  FCC/ITU licensing begins\n');
fprintf('T-18 months:  Satellite production starts\n');
fprintf('T-6 months:   Launch integration\n');
fprintf('Month 1:      Launch #1 (16 satellites)\n');
fprintf('Month 3:      Launch #2 (16 satellites)\n');
fprintf('Month 6:      Launch #3 (16 satellites)\n');
fprintf('Month 9:      Full constellation operational\n');
fprintf('Month 10:     Service begins\n');
fprintf('Year 10:      Mission end, deorbit begins\n');
fprintf('Year 12:      All satellites deorbited\n\n');

fprintf('========================================\n');
fprintf('DEPLOYMENT PLAN COMPLETE\n');
fprintf('========================================\n');
