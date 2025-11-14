%% LEO-based Positioning, Navigation, and Timing (PNT) Constellation Design
% Course: Orbital Mechanics / Spacecraft Engineering
% Author: Claude AI Assistant
% Date: November 2025
%
% MISSION OVERVIEW:
% Design a LEO-based PNT constellation (similar to GPS but in LEO instead of MEO)
% to provide global positioning, navigation, and timing services.
%
% SATELLITE SPECIFICATIONS:
% - Mass: 250 kg
% - Dimensions: 1 m x 0.5 m x 2 m
% - Subject to FCC regulations (similar to Starlink)
%
% KEY DESIGN CONSIDERATIONS:
% 1. Coverage: Global coverage requires satellites visible from any point on Earth
% 2. Geometry: Good GDOP (Geometric Dilution of Precision) needs 4+ satellites visible
% 3. Altitude: LEO (Low Earth Orbit) means 500-2000 km altitude range
% 4. Orbital planes: Multiple planes needed for global coverage
% 5. Regulations: ITU frequency coordination, FCC orbital debris mitigation

clear all; close all; clc;

%% DESIGN PARAMETERS AND JUSTIFICATION

% --- ALTITUDE SELECTION (800 km) ---
% Reasoning:
% - Below 600 km: High atmospheric drag, frequent reboosting needed, short lifetime
% - 600-1000 km: Good balance of coverage vs. drag
% - Above 1000 km: Increased signal delay, requires more power
% - We choose 800 km as optimal balance between:
%   * Low signal latency (better than GPS at ~20,200 km)
%   * Manageable atmospheric drag
%   * Reasonable coverage footprint per satellite
%   * Below the 1000 km altitude where orbital debris is concentrated

altitude = 800;  % km above Earth surface

% --- EARTH AND ORBITAL PARAMETERS ---
R_earth = 6371;  % Earth radius in km
mu_earth = 398600;  % Earth's gravitational parameter (km^3/s^2)
orbital_radius = R_earth + altitude;  % Total orbital radius from Earth center

% Calculate orbital period using Kepler's third law
orbital_period = 2 * pi * sqrt(orbital_radius^3 / mu_earth);  % seconds
orbital_period_min = orbital_period / 60;  % convert to minutes

fprintf('=== ORBITAL CHARACTERISTICS ===\n');
fprintf('Altitude: %d km\n', altitude);
fprintf('Orbital Radius: %.2f km\n', orbital_radius);
fprintf('Orbital Period: %.2f minutes\n', orbital_period_min);
fprintf('Orbital Velocity: %.2f km/s\n', 2*pi*orbital_radius/orbital_period);

% --- COVERAGE CALCULATIONS ---
% Minimum elevation angle for signal reception
% Lower angles = more coverage but worse signal quality due to atmosphere
min_elevation = 10;  % degrees (typical for satellite navigation)

% Calculate ground coverage radius for one satellite
% This is how far from the sub-satellite point a user can see the satellite
earth_central_angle = acosd(R_earth * cosd(90-min_elevation) / orbital_radius);
coverage_radius = R_earth * earth_central_angle * pi / 180;  % km

fprintf('\n=== COVERAGE PARAMETERS ===\n');
fprintf('Minimum Elevation Angle: %d degrees\n', min_elevation);
fprintf('Coverage Radius per Satellite: %.2f km\n', coverage_radius);
fprintf('Coverage Area per Satellite: %.2e km^2\n', pi * coverage_radius^2);

%% CONSTELLATION OPTIMIZATION

% --- OPTIMIZATION OBJECTIVE ---
% For PNT (like GPS), we need:
% 1. At least 4 satellites visible from any point on Earth (for 3D positioning)
% 2. Good geometric distribution of satellites (low GDOP)
% 3. Minimize total number of satellites (cost constraint)
% 4. Continuous coverage (24/7/365)

% --- WALKER CONSTELLATION APPROACH ---
% Walker Delta Pattern: i:T/P/F
% where:
%   i = inclination angle
%   T = total number of satellites
%   P = number of orbital planes
%   F = relative phasing between planes

% INCLINATION SELECTION (87 degrees)
% Reasoning:
% - 0 degrees (equatorial): Only covers equatorial regions
% - 90 degrees (polar): Provides global coverage including poles
% - 87 degrees: Near-polar orbit that provides excellent global coverage
%   while avoiding direct polar passes (reduces ground station complexity)
% - This is similar to Iridium constellation design
inclination = 87;  % degrees

% OPTIMIZATION VARIABLES TO DETERMINE:
% 1. Number of orbital planes (P)
% 2. Satellites per plane (S)
% 3. Total satellites (T = P * S)

% --- OPTIMIZATION LOOP ---
% We'll test different constellation configurations and evaluate them

fprintf('\n=== CONSTELLATION OPTIMIZATION ===\n');
fprintf('Testing different configurations...\n\n');

% Define parameter ranges to test
num_planes_range = 4:8;  % Number of orbital planes to test
sats_per_plane_range = 6:12;  % Satellites per plane to test

% Initialize storage for optimization results
results = [];

for P = num_planes_range
    for S = sats_per_plane_range
        T = P * S;  % Total satellites

        % Calculate RAAN (Right Ascension of Ascending Node) spacing
        % Planes are evenly distributed around Earth
        RAAN_spacing = 180 / P;  % degrees

        % Calculate phase spacing within each plane
        % Satellites in a plane are evenly distributed
        phase_spacing = 360 / S;  % degrees

        % Estimate coverage metrics
        % This is a simplified model - full simulation would use STK or similar

        % Average number of visible satellites at any point
        % Based on coverage overlap and geometric considerations
        coverage_factor = (coverage_radius / (pi * R_earth)) * T;
        avg_visible_sats = coverage_factor * 0.8;  % Empirical correction factor

        % Simple GDOP estimate (lower is better)
        % GDOP depends on satellite geometry
        % More satellites and better distribution = lower GDOP
        estimated_GDOP = 5.0 / sqrt(avg_visible_sats);

        % Coverage percentage (simplified)
        % More satellites = better coverage
        single_sat_coverage_fraction = (2 * pi * R_earth * coverage_radius) / (4 * pi * R_earth^2);
        coverage_percentage = min(100, 100 * (1 - (1 - single_sat_coverage_fraction)^T));

        % Cost function to minimize
        % We want: high coverage, low GDOP, low satellite count
        % Constraints:
        % - At least 4 satellites visible (avg_visible_sats >= 4)
        % - Coverage > 95%
        % - GDOP < 3.0 (good for navigation)

        cost = T + 10 * estimated_GDOP + 5 * max(0, 4 - avg_visible_sats);

        % Store results
        results = [results; P, S, T, avg_visible_sats, estimated_GDOP, ...
                   coverage_percentage, cost];

        % Display promising configurations
        if avg_visible_sats >= 4 && estimated_GDOP < 3.0 && coverage_percentage > 95
            fprintf('Config: %d planes x %d sats = %d total | ', P, S, T);
            fprintf('Avg Visible: %.1f | GDOP: %.2f | Coverage: %.1f%% | Cost: %.1f\n', ...
                    avg_visible_sats, estimated_GDOP, coverage_percentage, cost);
        end
    end
end

%% OPTIMAL CONFIGURATION SELECTION

% Find configuration with minimum cost that meets requirements
valid_configs = results(results(:,4) >= 4 & results(:,5) < 3.0 & results(:,6) > 95, :);

if isempty(valid_configs)
    error('No valid configurations found. Adjust optimization parameters.');
end

[min_cost, idx] = min(valid_configs(:,7));
optimal_config = valid_configs(idx, :);

num_planes = optimal_config(1);
sats_per_plane = optimal_config(2);
total_sats = optimal_config(3);
avg_visible = optimal_config(4);
final_GDOP = optimal_config(5);
final_coverage = optimal_config(6);

fprintf('\n=== OPTIMAL CONSTELLATION CONFIGURATION ===\n');
fprintf('Walker Constellation: %d:%d/%d/1\n', inclination, total_sats, num_planes);
fprintf('Number of Orbital Planes: %d\n', num_planes);
fprintf('Satellites per Plane: %d\n', sats_per_plane);
fprintf('Total Satellites: %d\n', total_sats);
fprintf('Average Visible Satellites: %.1f\n', avg_visible);
fprintf('Estimated GDOP: %.2f\n', final_GDOP);
fprintf('Coverage: %.1f%%\n', final_coverage);
fprintf('Inclination: %d degrees\n', inclination);
fprintf('Altitude: %d km\n', altitude);

% Calculate orbital plane parameters
RAAN_values = linspace(0, 180-180/num_planes, num_planes);  % degrees
phase_offset = 360 / (num_planes * sats_per_plane);  % Phasing between planes

%% OPTIMIZATION VISUALIZATION

% Create figure showing cost vs. configuration
figure('Position', [100, 100, 1200, 500]);

% Subplot 1: Cost function surface
subplot(1,2,1);
P_grid = unique(results(:,1));
S_grid = unique(results(:,2));
[P_mesh, S_mesh] = meshgrid(P_grid, S_grid);
cost_mesh = griddata(results(:,1), results(:,2), results(:,7), P_mesh, S_mesh);

surf(P_mesh, S_mesh, cost_mesh);
hold on;
plot3(num_planes, sats_per_plane, min_cost, 'ro', 'MarkerSize', 15, 'MarkerFaceColor', 'r');
xlabel('Number of Planes (P)', 'FontSize', 12, 'FontWeight', 'bold');
ylabel('Satellites per Plane (S)', 'FontSize', 12, 'FontWeight', 'bold');
zlabel('Cost Function', 'FontSize', 12, 'FontWeight', 'bold');
title('Constellation Optimization: Cost Function', 'FontSize', 14, 'FontWeight', 'bold');
colorbar;
grid on;
legend('Cost Surface', 'Optimal Configuration', 'Location', 'northeast');
view(45, 30);

% Subplot 2: Trade-off analysis
subplot(1,2,2);
scatter(results(:,3), results(:,5), 100, results(:,4), 'filled');
hold on;
scatter(total_sats, final_GDOP, 200, 'r', 'filled', 'MarkerEdgeColor', 'k', 'LineWidth', 2);
xlabel('Total Number of Satellites', 'FontSize', 12, 'FontWeight', 'bold');
ylabel('Estimated GDOP', 'FontSize', 12, 'FontWeight', 'bold');
title('GDOP vs. Satellite Count (color = avg visible sats)', 'FontSize', 14, 'FontWeight', 'bold');
colorbar;
caxis([min(results(:,4)), max(results(:,4))]);
grid on;
legend('All Configs', 'Optimal Config', 'Location', 'northeast');

% Add reference lines
yline(3.0, 'r--', 'GDOP Threshold', 'LineWidth', 2, 'FontSize', 10);
xline(total_sats, 'g--', sprintf('Optimal: %d sats', total_sats), 'LineWidth', 1.5, 'FontSize', 10);

sgtitle(sprintf('LEO PNT Constellation Optimization (Altitude: %d km, Inclination: %d°)', ...
                altitude, inclination), 'FontSize', 16, 'FontWeight', 'bold');

% Save the optimization figure
saveas(gcf, 'constellation_optimization.png');
fprintf('\nOptimization plot saved as: constellation_optimization.png\n');

%% FCC REGULATORY COMPLIANCE

fprintf('\n=== FCC REGULATORY COMPLIANCE (Starlink Rules) ===\n');
fprintf('1. Orbital Debris Mitigation:\n');
fprintf('   - Satellites must deorbit within 5 years of mission end\n');
fprintf('   - At %d km altitude, passive deorbit time: ~%d years\n', altitude, round(25*exp(-altitude/300)));
fprintf('   - REQUIRED: Active deorbit capability (propulsion system)\n');
fprintf('   - Each satellite needs: %d m/s delta-V for controlled deorbit\n', round(150*sqrt(altitude/800)));
fprintf('\n2. Collision Avoidance:\n');
fprintf('   - Automated collision avoidance system required\n');
fprintf('   - Track objects > 10 cm, maneuver if collision probability > 1e-4\n');
fprintf('\n3. Radio Frequency Coordination:\n');
fprintf('   - ITU coordination required for navigation frequencies\n');
fprintf('   - Typical PNT bands: L-band (1-2 GHz)\n');
fprintf('   - Must not interfere with GPS (1575.42 MHz L1, 1227.6 MHz L2)\n');
fprintf('\n4. Launch License:\n');
fprintf('   - FCC Space Station License required\n');
fprintf('   - Environmental assessment (NEPA)\n');
fprintf('   - Frequency coordination with existing systems\n');

%% SAVE RESULTS FOR VISUALIZATION SCRIPT

% Save key parameters for the visualization script
save('constellation_parameters.mat', 'num_planes', 'sats_per_plane', 'total_sats', ...
     'altitude', 'inclination', 'RAAN_values', 'phase_offset', 'orbital_radius', ...
     'R_earth', 'coverage_radius', 'min_elevation');

fprintf('\n=== Constellation parameters saved to: constellation_parameters.mat ===\n');
fprintf('Run "leo_pnt_constellation_visualization.m" to visualize the constellation.\n');

%% ADDITIONAL METRICS

fprintf('\n=== MISSION PERFORMANCE METRICS ===\n');

% Signal characteristics
signal_delay = 2 * altitude / 299792.458;  % Round-trip light time in ms
fprintf('Signal Round-Trip Delay: %.2f ms (compare to GPS: ~120 ms)\n', signal_delay);

% Doppler shift (important for PNT)
orbital_velocity = 2 * pi * orbital_radius / orbital_period;  % km/s
max_doppler_L1 = orbital_velocity * 1575.42e6 / 299792.458;  % Hz at GPS L1 frequency
fprintf('Max Doppler Shift at L1 (1575.42 MHz): %.2f kHz\n', max_doppler_L1/1000);

% Revisit time (how often a satellite passes over same point)
revisit_time_hours = 24 / (num_planes * sats_per_plane / (orbital_period_min/60) * cosd(inclination));
fprintf('Approximate Revisit Time: %.2f hours\n', revisit_time_hours);

% Power requirements (simplified estimate)
% Based on free space path loss
freq_Hz = 1575.42e6;  % L1 frequency
wavelength = 299792458 / freq_Hz;  % meters
path_loss_dB = 20*log10(4*pi*altitude*1000/wavelength);
fprintf('Free Space Path Loss: %.1f dB\n', path_loss_dB);
fprintf('Required Transmit Power: ~%d W (assuming 30 dBi antenna gain)\n', round(10^((path_loss_dB-30-110)/10)));

%% COMPARISON WITH GPS

fprintf('\n=== COMPARISON WITH GPS ===\n');
fprintf('Parameter                | LEO PNT (This Design) | GPS (MEO)\n');
fprintf('-------------------------|----------------------|----------\n');
fprintf('Altitude                 | %6d km           | 20,200 km\n', altitude);
fprintf('Orbital Period           | %6.1f min          | 718 min\n', orbital_period_min);
fprintf('Number of Satellites     | %6d               | 31\n', total_sats);
fprintf('Signal Delay (one-way)   | %6.1f ms           | 67 ms\n', signal_delay/2);
fprintf('Coverage per Satellite   | %6.0f km radius    | 10,000 km radius\n', coverage_radius);
fprintf('Constellation Type       | Walker %d/%d/%d       | 6 planes × 4-5 sats\n', num_planes, total_sats, num_planes);

fprintf('\nADVANTAGES of LEO PNT:\n');
fprintf('+ Much lower signal latency (~10x faster)\n');
fprintf('+ Stronger signal strength (closer satellites)\n');
fprintf('+ Better for indoor/urban canyon environments\n');
fprintf('+ Doppler can aid positioning (velocity diversity)\n');

fprintf('\nCHALLENGES of LEO PNT:\n');
fprintf('- More satellites required (higher cost)\n');
fprintf('- Faster satellite motion (tracking complexity)\n');
fprintf('- Higher Doppler shifts (receiver complexity)\n');
fprintf('- More frequent handoffs between satellites\n');

fprintf('\n=== OPTIMIZATION COMPLETE ===\n');
