#!/usr/bin/env python3
"""
Generate LEO PNT Optimization Figure
This Python script generates a demonstration figure similar to what the MATLAB code produces.
This is for demonstration purposes only - the actual submission uses MATLAB.
"""

import numpy as np
import matplotlib.pyplot as plt
from mpl_toolkits.mplot3d import Axes3D
from matplotlib import cm

# Physical constants
mu_earth = 3.986004418e14  # Earth's gravitational parameter [m^3/s^2]
R_earth = 6371e3  # Earth's mean radius [m]

# Constellation parameters
altitude = 550e3  # 550 km
a = R_earth + altitude
i = 53.0  # degrees
num_planes = 6
sats_per_plane = 11
total_sats = num_planes * sats_per_plane

# Calculate orbital period
T_orbit = 2 * np.pi * np.sqrt(a**3 / mu_earth)
T_orbit_min = T_orbit / 60

print("=" * 50)
print("LEO PNT CONSTELLATION - OPTIMIZATION FIGURE")
print("=" * 50)
print(f"Total satellites: {total_sats}")
print(f"Altitude: {altitude/1e3:.0f} km")
print(f"Inclination: {i:.0f} degrees")
print(f"Orbital period: {T_orbit_min:.2f} minutes")
print("=" * 50)

# Generate satellite positions
sat_positions = []
sat_plane_ids = []

for plane in range(num_planes):
    RAAN = plane * 360 / num_planes
    RAAN_rad = np.radians(RAAN)
    i_rad = np.radians(i)
    
    for sat in range(sats_per_plane):
        nu = sat * 360 / sats_per_plane
        nu_rad = np.radians(nu)
        
        # Position in orbital plane
        r_orbital = a * np.array([np.cos(nu_rad), np.sin(nu_rad), 0])
        
        # Rotation matrices
        R3_RAAN = np.array([
            [np.cos(RAAN_rad), -np.sin(RAAN_rad), 0],
            [np.sin(RAAN_rad), np.cos(RAAN_rad), 0],
            [0, 0, 1]
        ])
        
        R1_i = np.array([
            [1, 0, 0],
            [0, np.cos(i_rad), -np.sin(i_rad)],
            [0, np.sin(i_rad), np.cos(i_rad)]
        ])
        
        # Transform to ECI
        r_ECI = R3_RAAN @ R1_i @ r_orbital
        
        sat_positions.append(r_ECI)
        sat_plane_ids.append(plane)

sat_positions = np.array(sat_positions)

# Calculate coverage
min_elevation = 10  # degrees
eta_max = np.degrees(np.arccos(R_earth * np.cos(np.radians(90 - min_elevation)) / a))

# Create ground grid
lat_points = np.arange(-80, 81, 10)
lon_points = np.arange(0, 360, 20)
LON, LAT = np.meshgrid(lon_points, lat_points)

# Calculate visible satellites for each ground point
min_visible_sats = np.zeros_like(LON)

for i_lat, lat in enumerate(lat_points):
    for i_lon, lon in enumerate(lon_points):
        lat_rad = np.radians(lat)
        lon_rad = np.radians(lon)
        
        # Ground point in ECEF
        ground_point = R_earth * np.array([
            np.cos(lat_rad) * np.cos(lon_rad),
            np.cos(lat_rad) * np.sin(lon_rad),
            np.sin(lat_rad)
        ])
        
        # Count visible satellites
        visible_count = 0
        for sat_pos in sat_positions:
            sat_vec = sat_pos - ground_point
            sat_distance = np.linalg.norm(sat_vec)
            
            local_vertical = ground_point / np.linalg.norm(ground_point)
            cos_zenith = np.dot(sat_vec, local_vertical) / sat_distance
            elevation = 90 - np.degrees(np.arccos(np.clip(cos_zenith, -1, 1)))
            
            if elevation >= min_elevation:
                visible_count += 1
        
        min_visible_sats[i_lat, i_lon] = visible_count

# Calculate coverage statistics
coverage_matrix = (min_visible_sats >= 4).astype(int)
coverage_percentage = 100 * np.sum(coverage_matrix) / coverage_matrix.size

print(f"\nCoverage Analysis:")
print(f"Coverage percentage (4+ sats): {coverage_percentage:.2f}%")
print(f"Min visible satellites: {int(np.min(min_visible_sats))}")
print(f"Max visible satellites: {int(np.max(min_visible_sats))}")
print(f"Avg visible satellites: {np.mean(min_visible_sats):.2f}")

# Create the optimization figure
fig = plt.figure(figsize=(14, 8))
fig.suptitle('LEO PNT Constellation Optimization Results', fontsize=16, fontweight='bold')

# Subplot 1: Number of visible satellites
ax1 = plt.subplot(2, 3, 1)
contour = ax1.contourf(LON, LAT, min_visible_sats, levels=20, cmap='jet')
plt.colorbar(contour, ax=ax1)
ax1.set_xlabel('Longitude [degrees]')
ax1.set_ylabel('Latitude [degrees]')
ax1.set_title('Number of Visible Satellites at Each Location')
ax1.grid(True, alpha=0.3)

# Subplot 2: Binary coverage map
ax2 = plt.subplot(2, 3, 2)
contour2 = ax2.contourf(LON, LAT, coverage_matrix, levels=1, cmap='RdYlGn', alpha=0.7)
plt.colorbar(contour2, ax=ax2, ticks=[0, 1])
ax2.set_xlabel('Longitude [degrees]')
ax2.set_ylabel('Latitude [degrees]')
ax2.set_title(f'Coverage Map (4+ Satellites): {coverage_percentage:.1f}% Coverage')
ax2.grid(True, alpha=0.3)

# Subplot 3: Histogram
ax3 = plt.subplot(2, 3, 3)
ax3.hist(min_visible_sats.flatten(), bins=range(int(np.max(min_visible_sats))+2), 
         color='steelblue', edgecolor='black', alpha=0.7)
ax3.set_xlabel('Number of Visible Satellites')
ax3.set_ylabel('Number of Ground Points')
ax3.set_title('Distribution of Visible Satellites')
ax3.grid(True, alpha=0.3)

# Subplot 4: Coverage vs Latitude
ax4 = plt.subplot(2, 3, 4)
avg_coverage_by_lat = np.mean(min_visible_sats, axis=1)
ax4.plot(lat_points, avg_coverage_by_lat, 'b-o', linewidth=2, markersize=6)
ax4.axhline(y=4, color='r', linestyle='--', linewidth=1.5, label='Minimum Required')
ax4.set_xlabel('Latitude [degrees]')
ax4.set_ylabel('Average Visible Satellites')
ax4.set_title('Coverage vs Latitude')
ax4.grid(True, alpha=0.3)
ax4.legend()

# Subplot 5: 3D Constellation
ax5 = plt.subplot(2, 3, 5, projection='3d')

# Plot Earth
u = np.linspace(0, 2 * np.pi, 50)
v = np.linspace(0, np.pi, 50)
x_earth = R_earth/1e3 * np.outer(np.cos(u), np.sin(v))
y_earth = R_earth/1e3 * np.outer(np.sin(u), np.sin(v))
z_earth = R_earth/1e3 * np.outer(np.ones(np.size(u)), np.cos(v))
ax5.plot_surface(x_earth, y_earth, z_earth, color='steelblue', alpha=0.6, edgecolor='none')

# Plot satellites by plane
colors = plt.cm.tab10(np.linspace(0, 1, num_planes))
for plane in range(num_planes):
    plane_sats = sat_positions[np.array(sat_plane_ids) == plane]
    ax5.scatter(plane_sats[:, 0]/1e3, plane_sats[:, 1]/1e3, plane_sats[:, 2]/1e3,
               c=[colors[plane]], s=50, marker='o', label=f'Plane {plane+1}')

ax5.set_xlabel('X [km]')
ax5.set_ylabel('Y [km]')
ax5.set_zlabel('Z [km]')
ax5.set_title('3D Constellation Snapshot')
ax5.view_init(elev=30, azim=45)

# Subplot 6: Summary text
ax6 = plt.subplot(2, 3, 6)
ax6.axis('off')
summary_text = f"""OPTIMIZATION SUMMARY

Total Satellites: {total_sats}
Altitude: {altitude/1e3:.0f} km
Inclination: {i:.0f}°
Coverage: {coverage_percentage:.1f}%
Min Visible Sats: {int(np.min(min_visible_sats))}
Avg Visible Sats: {np.mean(min_visible_sats):.1f}
Orbital Period: {T_orbit_min:.1f} min
Min Elevation: {min_elevation:.0f}°
"""
ax6.text(0.1, 0.9, summary_text, fontsize=11, verticalalignment='top', 
         family='monospace', bbox=dict(boxstyle='round', facecolor='wheat', alpha=0.3))

plt.tight_layout()

# Save figure
output_file = 'LEO_PNT_Optimization_Figure.png'
plt.savefig(output_file, dpi=300, bbox_inches='tight')
print(f"\nFigure saved as: {output_file}")
print("=" * 50)

plt.show()
