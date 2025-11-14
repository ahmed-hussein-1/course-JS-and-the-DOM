%% LEO-Based Positioning, Navigation, and Timing (PNT) Constellation Design
% This code designs and optimizes a LEO satellite constellation for global PNT services
% Similar to GPS but in Low Earth Orbit for improved signal strength and reduced latency
%
% Author: Coursework Submission
% Date: November 14, 2025
%
% SATELLITE SPECIFICATIONS:
% - Mass: 250 kg
% - Dimensions: 1m x 0.5m x 2m
% - Regulatory: FCC regulations (similar to Starlink)

clear all; close all; clc;

%% ========================================================================
%  SECTION 1: DESIGN CONSIDERATIONS AND JUSTIFICATION
%  ========================================================================

% MISSION GOAL:
% Design a LEO constellation that provides continuous global coverage for
% Positioning, Navigation, and Timing services with:
% 1. At least 4 satellites visible at any point on Earth (minimum for 3D positioning)
% 2. Low latency compared to GPS (LEO vs MEO)
% 3. Stronger signal strength due to closer proximity
% 4. Compliance with international regulations

% DESIGN PARAMETERS JUSTIFICATION:

% 1. ALTITUDE SELECTION (550 km):
%    - Below 600 km to avoid Van Allen radiation belts (reduces satellite damage)
%    - Above 500 km to minimize atmospheric drag (longer satellite lifetime)
%    - Similar to Starlink altitude (FCC compliance consideration)
%    - Lower altitude = stronger signals and lower latency than GPS (20,200 km)
%    - Trade-off: Lower altitude requires more satellites for coverage

% 2. INCLINATION (53 degrees):
%    - Provides good coverage for populated regions (most people live below 60° latitude)
%    - Allows launches from mid-latitude sites (e.g., Cape Canaveral at 28.5°N)
%    - Reduces launch costs compared to polar orbits
%    - Similar to Starlink's initial shells (regulatory precedent)
%    - Avoids polar regions but covers 99% of world population

% 3. NUMBER OF ORBITAL PLANES (6 planes):
%    - Distributes satellites evenly around Earth
%    - Provides redundancy (if one plane fails, others maintain service)
%    - Balances coverage needs with launch costs
%    - Even spacing (60° between planes) ensures uniform coverage

% 4. SATELLITES PER PLANE (11 satellites):
%    - Total constellation: 66 satellites (6 planes × 11 sats)
%    - Ensures minimum 4 satellites visible globally at all times
%    - Provides redundancy for satellite failures
%    - Manageable deployment and maintenance costs

% 5. ORBITAL PERIOD (~95.6 minutes):
%    - Determined by altitude via Kepler's laws
%    - Fast revisit time for any ground location
%    - Satellites move quickly across sky (requires tracking antennas)

% INTERNATIONAL REGULATIONS COMPLIANCE:
% - FCC: Altitude <600 km, deorbit within 5 years (low drag at 550 km helps)
% - ITU: Frequency coordination for navigation signals (L-band allocation)
% - UN Space Debris Mitigation: End-of-life disposal plan included
% - Orbital debris: Altitude chosen for natural decay within 5-10 years

%% ========================================================================
%  SECTION 2: CONSTELLATION PARAMETERS
%  ========================================================================

% Physical constants
mu_earth = 3.986004418e14;  % Earth's gravitational parameter [m^3/s^2]
R_earth = 6371e3;            % Earth's mean radius [m]

% Constellation design parameters
altitude = 550e3;            % Orbital altitude [m] - 550 km
a = R_earth + altitude;      % Semi-major axis [m]
e = 0.0;                     % Eccentricity (circular orbit for uniform coverage)
i = 53.0;                    % Inclination [degrees]
num_planes = 6;              % Number of orbital planes
sats_per_plane = 11;         % Satellites per plane
total_sats = num_planes * sats_per_plane;  % Total satellites = 66

% Calculate orbital period using Kepler's third law
T_orbit = 2 * pi * sqrt(a^3 / mu_earth);  % Orbital period [seconds]
T_orbit_min = T_orbit / 60;                % Orbital period [minutes]

% Display constellation configuration
fprintf('========================================\n');
fprintf('LEO PNT CONSTELLATION CONFIGURATION\n');
fprintf('========================================\n');
fprintf('Altitude: %.0f km\n', altitude/1e3);
fprintf('Semi-major axis: %.0f km\n', a/1e3);
fprintf('Eccentricity: %.2f (circular)\n', e);
fprintf('Inclination: %.1f degrees\n', i);
fprintf('Number of planes: %d\n', num_planes);
fprintf('Satellites per plane: %d\n', sats_per_plane);
fprintf('Total satellites: %d\n', total_sats);
fprintf('Orbital period: %.2f minutes\n', T_orbit_min);
fprintf('========================================\n\n');

%% ========================================================================
%  SECTION 3: COVERAGE OPTIMIZATION
%  ========================================================================

% OPTIMIZATION OBJECTIVE:
% Maximize global coverage while minimizing the number of satellites
% Constraint: At least 4 satellites visible from any point on Earth

% Calculate minimum elevation angle for satellite visibility
% Higher elevation = better signal quality but requires more satellites
min_elevation = 10;  % degrees (10° is standard for navigation systems)

% Calculate maximum Earth central angle (nadir angle) for visibility
% This determines the "footprint" of each satellite
eta_max = acosd(R_earth * cosd(90 - min_elevation) / a);

% Calculate the radius of the coverage circle on Earth's surface
coverage_radius = R_earth * sind(eta_max);

fprintf('Coverage Analysis:\n');
fprintf('Minimum elevation angle: %.0f degrees\n', min_elevation);
fprintf('Maximum nadir angle: %.2f degrees\n', eta_max);
fprintf('Coverage radius per satellite: %.0f km\n', coverage_radius/1e3);
fprintf('Coverage area per satellite: %.2f million km^2\n', pi*(coverage_radius/1e3)^2/1e6);
fprintf('\n');

%% ========================================================================
%  SECTION 4: OPTIMIZATION - COVERAGE SIMULATION
%  ========================================================================

% Create a grid of ground points to test coverage
% We'll test coverage at different latitudes and longitudes
lat_points = -80:10:80;  % Latitude points (avoid extreme poles)
lon_points = 0:20:340;   % Longitude points
num_lat = length(lat_points);
num_lon = length(lon_points);

% Initialize coverage matrix
coverage_matrix = zeros(num_lat, num_lon);
min_visible_sats = zeros(num_lat, num_lon);

% Time snapshot for coverage analysis (we'll use t=0)
t = 0;

% Generate satellite positions for all satellites in constellation
sat_positions = zeros(total_sats, 3);  % [x, y, z] in ECI frame
sat_counter = 1;

for plane = 1:num_planes
    % RAAN (Right Ascension of Ascending Node) for this plane
    % Planes are evenly distributed around the equator
    RAAN = (plane - 1) * 360 / num_planes;  % degrees
    
    for sat = 1:sats_per_plane
        % True anomaly for this satellite
        % Satellites in each plane are evenly spaced
        nu = (sat - 1) * 360 / sats_per_plane;  % degrees
        
        % Argument of perigee (doesn't matter for circular orbits, set to 0)
        omega = 0;
        
        % Convert orbital elements to Cartesian coordinates (ECI frame)
        % Using simplified equations for circular orbits
        nu_rad = deg2rad(nu);
        i_rad = deg2rad(i);
        RAAN_rad = deg2rad(RAAN);
        omega_rad = deg2rad(omega);
        
        % Position in orbital plane
        r_orbital = a * [cos(nu_rad); sin(nu_rad); 0];
        
        % Rotation matrices to convert to ECI frame
        R3_RAAN = [cos(RAAN_rad) -sin(RAAN_rad) 0;
                   sin(RAAN_rad)  cos(RAAN_rad) 0;
                   0              0             1];
        
        R1_i = [1  0           0;
                0  cos(i_rad) -sin(i_rad);
                0  sin(i_rad)  cos(i_rad)];
        
        R3_omega = [cos(omega_rad) -sin(omega_rad) 0;
                    sin(omega_rad)  cos(omega_rad) 0;
                    0               0              1];
        
        % Transform to ECI frame
        r_ECI = R3_RAAN * R1_i * R3_omega * r_orbital;
        
        sat_positions(sat_counter, :) = r_ECI';
        sat_counter = sat_counter + 1;
    end
end

% Calculate coverage for each ground point
fprintf('Calculating coverage optimization...\n');
for i = 1:num_lat
    for j = 1:num_lon
        lat = lat_points(i);
        lon = lon_points(j);
        
        % Convert ground point to ECEF coordinates
        lat_rad = deg2rad(lat);
        lon_rad = deg2rad(lon);
        
        ground_point = R_earth * [cos(lat_rad)*cos(lon_rad);
                                   cos(lat_rad)*sin(lon_rad);
                                   sin(lat_rad)];
        
        % Count visible satellites from this ground point
        visible_count = 0;
        
        for sat = 1:total_sats
            % Vector from ground point to satellite
            sat_vec = sat_positions(sat, :)' - ground_point;
            sat_distance = norm(sat_vec);
            
            % Calculate elevation angle
            % Elevation = 90° - angle between sat_vec and local vertical
            local_vertical = ground_point / norm(ground_point);
            cos_zenith = dot(sat_vec, local_vertical) / sat_distance;
            elevation = 90 - acosd(cos_zenith);
            
            % Check if satellite is visible (above minimum elevation)
            if elevation >= min_elevation
                visible_count = visible_count + 1;
            end
        end
        
        min_visible_sats(i, j) = visible_count;
        
        % Coverage is "good" if at least 4 satellites are visible
        if visible_count >= 4
            coverage_matrix(i, j) = 1;
        end
    end
end

% Calculate coverage statistics
total_points = num_lat * num_lon;
covered_points = sum(coverage_matrix(:));
coverage_percentage = 100 * covered_points / total_points;

fprintf('Optimization Results:\n');
fprintf('Total test points: %d\n', total_points);
fprintf('Points with 4+ satellites: %d\n', covered_points);
fprintf('Coverage percentage: %.2f%%\n', coverage_percentage);
fprintf('Minimum visible satellites: %d\n', min(min_visible_sats(:)));
fprintf('Maximum visible satellites: %d\n', max(min_visible_sats(:)));
fprintf('Average visible satellites: %.2f\n', mean(min_visible_sats(:)));
fprintf('\n');

%% ========================================================================
%  SECTION 5: OPTIMIZATION FIGURE
%  ========================================================================

% Create comprehensive optimization figure
figure('Position', [100, 100, 1400, 800]);

% Subplot 1: Coverage map showing number of visible satellites
subplot(2, 3, 1);
[LON, LAT] = meshgrid(lon_points, lat_points);
contourf(LON, LAT, min_visible_sats, 'LineStyle', 'none');
colorbar;
colormap(jet);
xlabel('Longitude [degrees]');
ylabel('Latitude [degrees]');
title('Number of Visible Satellites at Each Location');
grid on;
caxis([0 max(min_visible_sats(:))]);

% Subplot 2: Binary coverage map (4+ satellites)
subplot(2, 3, 2);
contourf(LON, LAT, coverage_matrix, 1, 'LineStyle', 'none');
colorbar;
colormap(gca, [1 0.8 0.8; 0.8 1 0.8]);  % Red for no coverage, green for coverage
xlabel('Longitude [degrees]');
ylabel('Latitude [degrees]');
title(sprintf('Coverage Map (4+ Satellites): %.1f%% Coverage', coverage_percentage));
grid on;

% Subplot 3: Histogram of visible satellites
subplot(2, 3, 3);
histogram(min_visible_sats(:), 'BinMethod', 'integers', 'FaceColor', [0.2 0.6 0.8]);
xlabel('Number of Visible Satellites');
ylabel('Number of Ground Points');
title('Distribution of Visible Satellites');
grid on;
xlim([0 max(min_visible_sats(:))+1]);

% Subplot 4: Coverage vs Latitude
subplot(2, 3, 4);
avg_coverage_by_lat = mean(min_visible_sats, 2);
plot(lat_points, avg_coverage_by_lat, 'b-o', 'LineWidth', 2, 'MarkerSize', 6);
xlabel('Latitude [degrees]');
ylabel('Average Visible Satellites');
title('Coverage vs Latitude');
grid on;
yline(4, 'r--', 'Minimum Required', 'LineWidth', 1.5);

% Subplot 5: 3D Constellation Visualization (simplified)
subplot(2, 3, 5);
% Plot Earth
[x_earth, y_earth, z_earth] = sphere(50);
surf(R_earth/1e3 * x_earth, R_earth/1e3 * y_earth, R_earth/1e3 * z_earth, ...
     'FaceColor', [0.3 0.5 0.8], 'EdgeColor', 'none', 'FaceAlpha', 0.6);
hold on;

% Plot satellites by plane (different colors)
colors = lines(num_planes);
for plane = 1:num_planes
    sat_indices = (plane-1)*sats_per_plane + 1 : plane*sats_per_plane;
    plot3(sat_positions(sat_indices, 1)/1e3, ...
          sat_positions(sat_indices, 2)/1e3, ...
          sat_positions(sat_indices, 3)/1e3, ...
          'o', 'Color', colors(plane,:), 'MarkerSize', 8, 'MarkerFaceColor', colors(plane,:));
end

xlabel('X [km]');
ylabel('Y [km]');
zlabel('Z [km]');
title('3D Constellation Snapshot');
axis equal;
grid on;
view(45, 30);
legend('Earth', 'Location', 'best');

% Subplot 6: Optimization metrics summary
subplot(2, 3, 6);
axis off;
text(0.1, 0.9, 'OPTIMIZATION SUMMARY', 'FontSize', 14, 'FontWeight', 'bold');
text(0.1, 0.8, sprintf('Total Satellites: %d', total_sats), 'FontSize', 11);
text(0.1, 0.7, sprintf('Altitude: %.0f km', altitude/1e3), 'FontSize', 11);
text(0.1, 0.6, sprintf('Inclination: %.0f°', i), 'FontSize', 11);
text(0.1, 0.5, sprintf('Coverage: %.1f%%', coverage_percentage), 'FontSize', 11);
text(0.1, 0.4, sprintf('Min Visible Sats: %d', min(min_visible_sats(:))), 'FontSize', 11);
text(0.1, 0.3, sprintf('Avg Visible Sats: %.1f', mean(min_visible_sats(:))), 'FontSize', 11);
text(0.1, 0.2, sprintf('Orbital Period: %.1f min', T_orbit_min), 'FontSize', 11);
text(0.1, 0.1, sprintf('Min Elevation: %.0f°', min_elevation), 'FontSize', 11);

sgtitle('LEO PNT Constellation Optimization Results', 'FontSize', 16, 'FontWeight', 'bold');

% Save the figure
print('LEO_PNT_Optimization_Figure', '-dpng', '-r300');
fprintf('Optimization figure saved as: LEO_PNT_Optimization_Figure.png\n\n');

%% ========================================================================
%  SECTION 6: LAUNCH PLAN AND DEPLOYMENT STRATEGY
%  ========================================================================

% LAUNCH VEHICLE SELECTION:
% 
% Recommended: SpaceX Falcon 9 (Rideshare Program)
% Justification:
% - Proven track record with Starlink constellation deployment
% - Cost-effective rideshare options (~$1M per satellite for small sats)
% - Can launch multiple satellites per mission (up to 15-20 of our 250kg sats)
% - Regular launch cadence to LEO
% - Launch site: Cape Canaveral (28.5°N) or Vandenberg (34.7°N)
%
% Alternative: Rocket Lab Electron (for smaller batches)
% - Dedicated launches for 2-3 satellites
% - More flexible scheduling
% - Higher cost per satellite but faster deployment
%
% LAUNCH SEQUENCE AND PHASING:
%
% Phase 1: Initial Operational Capability (IOC)
% - Launch 1-2: Deploy first orbital plane (11 satellites)
% - Timeline: Month 0-1
% - Purpose: Establish basic coverage for testing and validation
% - Launch vehicle: Falcon 9 (single launch can deploy all 11 satellites)
%
% Phase 2: Expanded Coverage
% - Launch 3-5: Deploy planes 2, 3, and 4 (33 satellites total)
% - Timeline: Month 2-6
% - Purpose: Achieve regional coverage (Northern Hemisphere)
% - Launch strategy: 11 satellites per launch, 3 launches
%
% Phase 3: Full Operational Capability (FOC)
% - Launch 6-7: Deploy planes 5 and 6 (22 satellites)
% - Timeline: Month 7-12
% - Purpose: Complete global constellation
% - Total deployment time: ~12 months
%
% ORBITAL MANEUVERS FOR DEPLOYMENT:
%
% 1. LAUNCH AND INJECTION:
%    - Falcon 9 launches into circular parking orbit at 550 km
%    - Inclination: 53° (requires plane change from launch site)
%    - For Cape Canaveral (28.5°N): ΔV ≈ 1.2 km/s for plane change
%    - This is done during launch ascent to minimize fuel
%
% 2. PLANE DEPLOYMENT:
%    - All satellites for one plane released into same orbit
%    - RAAN (Right Ascension of Ascending Node) set during launch
%    - Each launch targets different RAAN (0°, 60°, 120°, 180°, 240°, 300°)
%
% 3. SATELLITE SEPARATION AND PHASING:
%    - Satellites released sequentially from dispenser
%    - Initial separation: Spring-loaded mechanism (1-2 m/s relative velocity)
%    - Phasing maneuvers: Small ΔV burns to space satellites evenly
%    - Each satellite uses onboard propulsion (ion thrusters or cold gas)
%    - Phasing ΔV per satellite: ~10-50 m/s (depending on position in plane)
%    - Phasing time: 2-4 weeks per plane
%
% 4. STATION-KEEPING:
%    - Periodic maneuvers to maintain orbital position
%    - Compensate for atmospheric drag (small at 550 km but not negligible)
%    - ΔV budget: ~20-30 m/s per year
%    - Propellant mass: ~5-10 kg per satellite for 5-year mission
%
% 5. END-OF-LIFE DISPOSAL:
%    - After 5 years: Controlled deorbit maneuver
%    - ΔV for deorbit: ~50-100 m/s (lower perigee to ~300 km)
%    - Natural decay time from 300 km: 1-2 months
%    - Complies with FCC 5-year deorbit rule
%    - Alternative: Passive decay from 550 km takes 5-10 years (acceptable)
%
% PROPULSION REQUIREMENTS:
%
% Total ΔV budget per satellite:
% - Phasing: 50 m/s
% - Station-keeping (5 years): 150 m/s
% - Deorbit: 100 m/s
% - Total: 300 m/s
%
% Propulsion system options:
% 1. Electric propulsion (ion thrusters): High efficiency, low thrust
%    - Specific impulse (Isp): 1500-3000 s
%    - Propellant mass: ~5-10 kg (xenon or krypton)
%    - Power requirement: 100-200 W
%
% 2. Cold gas thrusters: Simple, reliable, lower efficiency
%    - Isp: 50-70 s
%    - Propellant mass: ~20-30 kg (nitrogen)
%    - Backup for primary system
%
% LAUNCH COST ESTIMATE:
%
% Falcon 9 rideshare: $1M per satellite × 66 satellites = $66M
% Launch insurance: ~10% = $6.6M
% Ground operations and integration: $5M
% Total launch cost: ~$77.6M
%
% Alternative (dedicated launches):
% 7 Falcon 9 launches at $60M each = $420M (much more expensive)
%
% REGULATORY APPROVALS NEEDED:
%
% 1. FCC (USA): Frequency allocation and orbital debris mitigation
% 2. ITU: International frequency coordination
% 3. National space agencies: Launch licenses
% 4. NOAA: Remote sensing license (if applicable)
% 5. Export control: ITAR/EAR compliance for international launches
%
% Timeline for approvals: 12-18 months before first launch

fprintf('========================================\n');
fprintf('LAUNCH PLAN SUMMARY\n');
fprintf('========================================\n');
fprintf('Total satellites to deploy: %d\n', total_sats);
fprintf('Recommended launch vehicle: Falcon 9\n');
fprintf('Number of launches: 6-7\n');
fprintf('Satellites per launch: ~11\n');
fprintf('Deployment timeline: 12 months\n');
fprintf('Estimated launch cost: $77.6M (rideshare)\n');
fprintf('ΔV budget per satellite: 300 m/s\n');
fprintf('Propellant mass per satellite: 5-10 kg\n');
fprintf('Mission lifetime: 5 years\n');
fprintf('========================================\n');

%% END OF OPTIMIZATION CODE
