%% LEO PNT Constellation Visualization
% This script visualizes the constellation configuration without running optimization
% It can be run independently to show the satellite positions and coverage
%
% This demonstrates the final constellation design with:
% - 66 satellites total
% - 6 orbital planes at 53° inclination
% - 11 satellites per plane
% - 550 km altitude

clear all; close all; clc;

%% ========================================================================
%  CONSTELLATION PARAMETERS (Pre-defined from optimization)
%  ========================================================================

% Physical constants
mu_earth = 3.986004418e14;  % Earth's gravitational parameter [m^3/s^2]
R_earth = 6371e3;            % Earth's mean radius [m]

% Constellation configuration (optimized values)
altitude = 550e3;            % Orbital altitude [m]
a = R_earth + altitude;      % Semi-major axis [m]
e = 0.0;                     % Eccentricity (circular)
i = 53.0;                    % Inclination [degrees]
num_planes = 6;              % Number of orbital planes
sats_per_plane = 11;         % Satellites per plane
total_sats = num_planes * sats_per_plane;

% Calculate orbital period
T_orbit = 2 * pi * sqrt(a^3 / mu_earth);
T_orbit_min = T_orbit / 60;

fprintf('========================================\n');
fprintf('VISUALIZING LEO PNT CONSTELLATION\n');
fprintf('========================================\n');
fprintf('Total satellites: %d\n', total_sats);
fprintf('Altitude: %.0f km\n', altitude/1e3);
fprintf('Inclination: %.0f degrees\n', i);
fprintf('Orbital planes: %d\n', num_planes);
fprintf('Satellites per plane: %d\n', sats_per_plane);
fprintf('========================================\n\n');

%% ========================================================================
%  GENERATE SATELLITE POSITIONS
%  ========================================================================

% Generate positions for all satellites at t=0
sat_positions = zeros(total_sats, 3);
sat_plane_id = zeros(total_sats, 1);
sat_counter = 1;

for plane = 1:num_planes
    RAAN = (plane - 1) * 360 / num_planes;  % Evenly spaced planes
    
    for sat = 1:sats_per_plane
        nu = (sat - 1) * 360 / sats_per_plane;  % Evenly spaced satellites
        omega = 0;  % Argument of perigee (circular orbit)
        
        % Convert to radians
        nu_rad = deg2rad(nu);
        i_rad = deg2rad(i);
        RAAN_rad = deg2rad(RAAN);
        omega_rad = deg2rad(omega);
        
        % Position in orbital plane
        r_orbital = a * [cos(nu_rad); sin(nu_rad); 0];
        
        % Rotation matrices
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
        sat_plane_id(sat_counter) = plane;
        sat_counter = sat_counter + 1;
    end
end

%% ========================================================================
%  VISUALIZATION 1: 3D CONSTELLATION VIEW
%  ========================================================================

figure('Position', [100, 100, 1600, 900]);

% Main 3D view
subplot(2, 3, [1, 2, 4, 5]);

% Plot Earth
[x_earth, y_earth, z_earth] = sphere(50);
h_earth = surf(R_earth/1e3 * x_earth, R_earth/1e3 * y_earth, R_earth/1e3 * z_earth);
set(h_earth, 'FaceColor', [0.2 0.4 0.7], 'EdgeColor', 'none', 'FaceAlpha', 0.8);
hold on;

% Add continents texture (simplified)
% Add equator line
theta_eq = linspace(0, 2*pi, 100);
plot3(R_earth/1e3 * cos(theta_eq), R_earth/1e3 * sin(theta_eq), zeros(size(theta_eq)), ...
      'w--', 'LineWidth', 1.5);

% Plot orbital planes as circles
colors = lines(num_planes);
for plane = 1:num_planes
    RAAN = (plane - 1) * 360 / num_planes;
    RAAN_rad = deg2rad(RAAN);
    i_rad = deg2rad(i);
    
    % Create orbit circle
    theta = linspace(0, 2*pi, 100);
    r_orbit = a * [cos(theta); sin(theta); zeros(size(theta))];
    
    % Rotation matrices
    R3_RAAN = [cos(RAAN_rad) -sin(RAAN_rad) 0;
               sin(RAAN_rad)  cos(RAAN_rad) 0;
               0              0             1];
    
    R1_i = [1  0           0;
            0  cos(i_rad) -sin(i_rad);
            0  sin(i_rad)  cos(i_rad)];
    
    % Transform orbit
    r_orbit_ECI = R3_RAAN * R1_i * r_orbit;
    
    plot3(r_orbit_ECI(1,:)/1e3, r_orbit_ECI(2,:)/1e3, r_orbit_ECI(3,:)/1e3, ...
          '-', 'Color', colors(plane,:), 'LineWidth', 1.5, 'DisplayName', sprintf('Plane %d', plane));
end

% Plot satellites
for plane = 1:num_planes
    sat_indices = (sat_plane_id == plane);
    plot3(sat_positions(sat_indices, 1)/1e3, ...
          sat_positions(sat_indices, 2)/1e3, ...
          sat_positions(sat_indices, 3)/1e3, ...
          'o', 'Color', colors(plane,:), 'MarkerSize', 10, ...
          'MarkerFaceColor', colors(plane,:), 'LineWidth', 1.5);
end

xlabel('X [km]', 'FontSize', 12);
ylabel('Y [km]', 'FontSize', 12);
zlabel('Z [km]', 'FontSize', 12);
title('3D Constellation Configuration', 'FontSize', 14, 'FontWeight', 'bold');
axis equal;
grid on;
view(45, 30);
legend('Location', 'eastoutside');
set(gca, 'Color', [0.05 0.05 0.15]);

% Subplot: Top view (looking down at North Pole)
subplot(2, 3, 3);
hold on;

% Earth circle
theta = linspace(0, 2*pi, 100);
fill(R_earth/1e3 * cos(theta), R_earth/1e3 * sin(theta), [0.2 0.4 0.7]);

% Plot satellites (X-Y plane)
for plane = 1:num_planes
    sat_indices = (sat_plane_id == plane);
    plot(sat_positions(sat_indices, 1)/1e3, ...
         sat_positions(sat_indices, 2)/1e3, ...
         'o', 'Color', colors(plane,:), 'MarkerSize', 8, ...
         'MarkerFaceColor', colors(plane,:));
end

xlabel('X [km]');
ylabel('Y [km]');
title('Top View (North Pole)');
axis equal;
grid on;
set(gca, 'Color', [0.05 0.05 0.15]);

% Subplot: Side view
subplot(2, 3, 6);
hold on;

% Earth circle
fill(R_earth/1e3 * cos(theta), R_earth/1e3 * sin(theta), [0.2 0.4 0.7]);

% Plot satellites (X-Z plane)
for plane = 1:num_planes
    sat_indices = (sat_plane_id == plane);
    plot(sat_positions(sat_indices, 1)/1e3, ...
         sat_positions(sat_indices, 3)/1e3, ...
         'o', 'Color', colors(plane,:), 'MarkerSize', 8, ...
         'MarkerFaceColor', colors(plane,:));
end

% Add inclination reference lines
max_z = a * sind(i);
plot([0 0], [-max_z max_z]/1e3, 'w--', 'LineWidth', 1.5);
text(500, max_z/1e3, sprintf('%.0f°', i), 'Color', 'white', 'FontSize', 10);

xlabel('X [km]');
ylabel('Z [km]');
title('Side View (Equatorial Plane)');
axis equal;
grid on;
set(gca, 'Color', [0.05 0.05 0.15]);

sgtitle('LEO PNT Constellation Visualization', 'FontSize', 16, 'FontWeight', 'bold');

%% ========================================================================
%  VISUALIZATION 2: GROUND TRACK AND COVERAGE
%  ========================================================================

figure('Position', [150, 150, 1400, 700]);

% Subplot 1: Ground tracks for one complete orbit
subplot(1, 2, 1);
hold on;

% Plot world map outline (simplified)
plot([-180 180], [0 0], 'w--', 'LineWidth', 1);  % Equator
plot([0 0], [-90 90], 'w--', 'LineWidth', 1);    % Prime meridian

% Calculate ground tracks for first satellite in each plane
time_steps = 100;
t_array = linspace(0, T_orbit, time_steps);

for plane = 1:num_planes
    RAAN = (plane - 1) * 360 / num_planes;
    nu_0 = 0;  % Start at first satellite position
    
    lat_track = zeros(1, time_steps);
    lon_track = zeros(1, time_steps);
    
    for t_idx = 1:time_steps
        t = t_array(t_idx);
        
        % Calculate true anomaly at time t
        n = sqrt(mu_earth / a^3);  % Mean motion
        nu = nu_0 + rad2deg(n * t);
        
        % Calculate position
        nu_rad = deg2rad(nu);
        i_rad = deg2rad(i);
        RAAN_rad = deg2rad(RAAN);
        
        r_orbital = a * [cos(nu_rad); sin(nu_rad); 0];
        
        R3_RAAN = [cos(RAAN_rad) -sin(RAAN_rad) 0;
                   sin(RAAN_rad)  cos(RAAN_rad) 0;
                   0              0             1];
        
        R1_i = [1  0           0;
                0  cos(i_rad) -sin(i_rad);
                0  sin(i_rad)  cos(i_rad)];
        
        r_ECI = R3_RAAN * R1_i * r_orbital;
        
        % Account for Earth rotation
        omega_earth = 2*pi / 86400;  % Earth rotation rate [rad/s]
        RAAN_rot = RAAN_rad - omega_earth * t;
        
        R3_rot = [cos(RAAN_rot) -sin(RAAN_rot) 0;
                  sin(RAAN_rot)  cos(RAAN_rot) 0;
                  0              0              1];
        
        r_ECEF = R3_rot' * r_ECI;
        
        % Convert to lat/lon
        lat_track(t_idx) = asind(r_ECEF(3) / norm(r_ECEF));
        lon_track(t_idx) = atan2d(r_ECEF(2), r_ECEF(1));
    end
    
    plot(lon_track, lat_track, '-', 'Color', colors(plane,:), 'LineWidth', 2);
end

xlabel('Longitude [degrees]');
ylabel('Latitude [degrees]');
title('Ground Tracks (One Orbital Period)');
xlim([-180 180]);
ylim([-90 90]);
grid on;
set(gca, 'Color', [0.05 0.05 0.15], 'XColor', 'white', 'YColor', 'white');
legend(arrayfun(@(x) sprintf('Plane %d', x), 1:num_planes, 'UniformOutput', false), ...
       'Location', 'best', 'TextColor', 'white');

% Subplot 2: Coverage footprint visualization
subplot(1, 2, 2);
hold on;

% Plot world map outline
plot([-180 180], [0 0], 'w--', 'LineWidth', 1);
plot([0 0], [-90 90], 'w--', 'LineWidth', 1);

% Calculate and plot coverage circles for all satellites at t=0
min_elevation = 10;  % degrees
eta_max = acosd(R_earth * cosd(90 - min_elevation) / a);
coverage_radius_deg = eta_max;  % Approximate angular radius

for sat = 1:total_sats
    % Convert satellite position to lat/lon
    r = sat_positions(sat, :)';
    lat_sat = asind(r(3) / norm(r));
    lon_sat = atan2d(r(2), r(1));
    
    % Plot coverage circle (simplified)
    theta_cov = linspace(0, 2*pi, 50);
    lat_cov = lat_sat + coverage_radius_deg * sin(theta_cov);
    lon_cov = lon_sat + coverage_radius_deg * cos(theta_cov) / cosd(lat_sat);
    
    % Clip to valid range
    lat_cov(lat_cov > 90) = 90;
    lat_cov(lat_cov < -90) = -90;
    lon_cov(lon_cov > 180) = lon_cov(lon_cov > 180) - 360;
    lon_cov(lon_cov < -180) = lon_cov(lon_cov < -180) + 360;
    
    plane = sat_plane_id(sat);
    plot(lon_cov, lat_cov, '-', 'Color', [colors(plane,:) 0.3], 'LineWidth', 0.5);
    plot(lon_sat, lat_sat, 'o', 'Color', colors(plane,:), ...
         'MarkerSize', 6, 'MarkerFaceColor', colors(plane,:));
end

xlabel('Longitude [degrees]');
ylabel('Latitude [degrees]');
title('Instantaneous Coverage Footprints');
xlim([-180 180]);
ylim([-90 90]);
grid on;
set(gca, 'Color', [0.05 0.05 0.15], 'XColor', 'white', 'YColor', 'white');

sgtitle('Ground Tracks and Coverage Visualization', 'FontSize', 16, 'FontWeight', 'bold');

%% ========================================================================
%  VISUALIZATION 3: ORBITAL PARAMETERS SUMMARY
%  ========================================================================

figure('Position', [200, 200, 1000, 600]);

% Create table of orbital parameters for each plane
subplot(2, 2, [1, 2]);
axis off;

% Title
text(0.5, 0.95, 'CONSTELLATION ORBITAL PARAMETERS', ...
     'FontSize', 16, 'FontWeight', 'bold', 'HorizontalAlignment', 'center');

% Table headers
y_pos = 0.85;
text(0.1, y_pos, 'Plane', 'FontSize', 12, 'FontWeight', 'bold');
text(0.25, y_pos, 'RAAN [°]', 'FontSize', 12, 'FontWeight', 'bold');
text(0.4, y_pos, 'Inclination [°]', 'FontSize', 12, 'FontWeight', 'bold');
text(0.6, y_pos, 'Altitude [km]', 'FontSize', 12, 'FontWeight', 'bold');
text(0.8, y_pos, 'Satellites', 'FontSize', 12, 'FontWeight', 'bold');

% Table data
y_pos = 0.75;
for plane = 1:num_planes
    RAAN = (plane - 1) * 360 / num_planes;
    text(0.1, y_pos, sprintf('%d', plane), 'FontSize', 11);
    text(0.25, y_pos, sprintf('%.1f', RAAN), 'FontSize', 11);
    text(0.4, y_pos, sprintf('%.1f', i), 'FontSize', 11);
    text(0.6, y_pos, sprintf('%.0f', altitude/1e3), 'FontSize', 11);
    text(0.8, y_pos, sprintf('%d', sats_per_plane), 'FontSize', 11);
    y_pos = y_pos - 0.1;
end

% Summary statistics
y_pos = y_pos - 0.05;
text(0.1, y_pos, 'SUMMARY:', 'FontSize', 12, 'FontWeight', 'bold');
y_pos = y_pos - 0.08;
text(0.1, y_pos, sprintf('Total Satellites: %d', total_sats), 'FontSize', 11);
y_pos = y_pos - 0.06;
text(0.1, y_pos, sprintf('Orbital Period: %.2f minutes', T_orbit_min), 'FontSize', 11);
y_pos = y_pos - 0.06;
text(0.1, y_pos, sprintf('Eccentricity: %.2f (circular)', e), 'FontSize', 11);

% Subplot: Satellite distribution by plane
subplot(2, 2, 3);
bar(1:num_planes, sats_per_plane * ones(1, num_planes), 'FaceColor', [0.3 0.6 0.9]);
xlabel('Orbital Plane');
ylabel('Number of Satellites');
title('Satellite Distribution');
grid on;
ylim([0 sats_per_plane + 2]);

% Subplot: RAAN distribution
subplot(2, 2, 4);
RAAN_values = (0:num_planes-1) * 360 / num_planes;
polarplot(deg2rad(RAAN_values), ones(size(RAAN_values)), 'o', ...
          'MarkerSize', 15, 'MarkerFaceColor', [0.3 0.6 0.9], 'LineWidth', 2);
hold on;
polarplot(deg2rad([RAAN_values RAAN_values(1)]), ones(1, num_planes+1), '-', ...
          'Color', [0.3 0.6 0.9], 'LineWidth', 1.5);
title('Orbital Plane Distribution (RAAN)');
thetalim([0 360]);

sgtitle('Constellation Configuration Summary', 'FontSize', 16, 'FontWeight', 'bold');

fprintf('\nVisualization complete!\n');
fprintf('Three figures generated:\n');
fprintf('1. 3D Constellation Configuration\n');
fprintf('2. Ground Tracks and Coverage\n');
fprintf('3. Orbital Parameters Summary\n\n');
