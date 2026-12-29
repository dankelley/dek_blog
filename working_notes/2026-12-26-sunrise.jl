using Dates, FileIO
using GLMakie # or CairoMakie
using OceanAnalysis

img = load("2026-12-26-sunrise-map.png");
lat, lon = 44.591066, -63.531965

# I got tweb from a website. I suspect it is defining sunrise as the time when
# the sun centre has altitude -0.83 degrees (see
# https://en.wikipedia.org/wiki/Sunrise). I recover this altitude by altering
# tweb by 10 seconds.
tweb = DateTime("2026-12-21T07:48:00") + Hour(4)
t = tweb - Second(10)
ra, dec = sun_coordinates(t)
az, alt = equatorial2local(ra, dec, t, lon, lat)
m = tand(90-az) # slope for drawing a line
println("$t az=$az az+180=$(az+180), alt=$alt")
fig, ax, plt = image(rotr90(img),
    axis=(aspect=DataAspect(),
        title="Solstice Sunrise $t UTC"))
hidedecorations!(ax) # comment out to get scales, for setting b formula
b = 670-m*(100) # choose numbers for a line within the Northwest Arm
ablines!(b, m, color=:red)
save("2026-12-26-sunrise.png", fig, px_per_unit=2)

