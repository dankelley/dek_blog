using OceanAnalysis, Dates, DataFrames
using GLMakie
# Draw horizon
theta = 0:1:360
xc = cosd.(theta)
yc = sind.(theta)
fig = Figure()
ax=Axis(fig[1, 1], aspect=DataAspect())
ax_color=:gray50
tick_color=:gray20
lines!(ax, xc, yc, color=ax_color)
lines!(ax, 0.5 .* xc, 0.5 .* yc, color=ax_color)
text!(ax, 0.0, 1.0, text="N", font=:bold, align=(:center, :bottom), offset=(0, 3), color=tick_color)
text!(ax, 0.0, -1.0, text="S", font=:bold, align=(:center, :top), offset=(0, -3), color=tick_color)
text!(ax, 1.0, 0.0, text="E", font=:bold, align=(:left, :center), offset=(3, 0), color=tick_color)
text!(ax, -1.0, 0.0, text="W", font=:bold, align=(:right, :center), offset=(-3, 0), color=tick_color)
scatter!(ax, 0.0, 0.0, markersize=8, color=:black) # zenith
lines!(ax, [-1.0, 1.0], [0.0, 0.0], color=ax_color)
lines!(ax, [0.0, 0.0], [-1.0, 1.0], color=ax_color)
hidedecorations!(ax)
hidespines!(ax)

# Sun trace
lat, lon = 44.491, -63.532 # Halifax
day_start = today()
hour_offset = 4
t0 = DateTime(day_start) + Hour(hour_offset)
t = range(t0, step=Minute(10), stop=t0+Day(1))
t .- Hour(hour_offset)
d = DataFrame(sun_angle.(t, lon, lat))
look = d.altitude .>= 0.0
d = d[look, :]
function xy(d)
    R = (90.0 .- d.altitude)/90
    theta = 90 .- d.azimuth
    x = R .* cosd.(theta)
    y = R .* sind.(theta)
    return DataFrame(x=x, y=y)
end
XY=xy(d)
sun_color=:orange
lines!(ax, XY.x, XY.y, color=sun_color)
# Hour labels
t = range(t0, step=Hour(1), stop=t0+Day(1))
tlocal = t .- Hour(hour_offset)
d = DataFrame(sun_angle.(t, lon, lat))
look = d.altitude .>= 0.0
d=d[look, :]
labels = Dates.format.(tlocal[look], "H")
XY=xy(d)
text!(ax, XY.x, XY.y, text=labels, align=(:center, :bottom))
scatter!(ax, XY.x, XY.y, markersize=8, color=sun_color)

save("sunmoon_circle.png", fig, px_per_unit=4)

