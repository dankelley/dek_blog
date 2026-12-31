using OceanAnalysis, Dates, TimeZones, DataFrames
using GLMakie

function xy(d)
    # Convert to x-y coordinates for plotting.
    R = (90.0 .- d.altitude)/90
    theta = 90 .- d.azimuth
    x = R .* cosd.(theta)
    y = R .* sind.(theta)
    return DataFrame(x=x, y=y)
end

function draw_axes(ax, date, longitude, latitude, title)
    # Draw axes
    theta = 0:1:360
    xc = cosd.(theta)
    yc = sind.(theta)
    ax_color=:gray50
    tick_color=:gray20
    ax_lw = 0.8
    text!(ax, -0.95, 0.95, align=(:left, :center), fontsize=12, text="Orange sun\nblue moon")
    text!(ax, 0.65, 0.95, align=(:left, :center), fontsize=12,
        text="$date\n$title\n$longitude E\n$latitude N")
    lines!(ax, xc, yc, color=ax_color, linewidth=ax_lw)
    lines!(ax, 0.5 .* xc, 0.5 .* yc, color=ax_color, linewidth=ax_lw)
    text!(ax, 0.0, 1.0, text="N", font=:bold, align=(:center, :bottom), offset=(0, 3), color=tick_color)
    text!(ax, 0.0, -1.0, text="S", font=:bold, align=(:center, :top), offset=(0, -3), color=tick_color)
    text!(ax, 1.0, 0.0, text="E", font=:bold, align=(:left, :center), offset=(3, 0), color=tick_color)
    text!(ax, -1.0, 0.0, text="W", font=:bold, align=(:right, :center), offset=(-3, 0), color=tick_color)
    lines!(ax, [-1.0, 1.0], [0.0, 0.0], color=ax_color, linewidth=ax_lw)
    lines!(ax, [-1.0, 1.0]/sqrt(2), [1.0, -1.0]/sqrt(2), color=ax_color, linewidth=ax_lw)
    lines!(ax, [-1.0, 1.0]/sqrt(2), [-1.0, 1.0]/sqrt(2), color=ax_color, linewidth=ax_lw)
    lines!(ax, [0.0, 0.0], [-1.0, 1.0], color=ax_color, linewidth=ax_lw)
    hidedecorations!(ax)
    hidespines!(ax)
end

function draw_trace(ax, date, longitude, latitude; angle_function, color=:orange, tz="America/Halifax")
    # Draw sun and moon traces from 0h to 24h local time. Use large dots and
    # labels at hours; small dots at 10-minute intervals
    datetime = DateTime(date)
    hour_offset = tz_offset(date, tz=tz)
    t0 = DateTime(date) - Hour(hour_offset)
    t = range(t0, step=Minute(10), stop=t0+Day(1))
    t .- Hour(hour_offset)
    d = DataFrame(angle_function.(t, longitude, latitude))
    look = d.altitude .>= 0.0
    d = d[look, :]
    XY = xy(d)
    scatter!(ax, XY.x, XY.y, color=color, markersize=5)
    t = range(t0, step=Hour(1), stop=t0+Day(1))
    tlocal = t .- Hour(hour_offset)
    d = DataFrame(angle_function.(t, longitude, latitude))
    look = d.altitude .>= 0.0
    d=d[look, :]
    labels = Dates.format.(tlocal[look], "H")
    XY=xy(d)
    text!(ax, XY.x, XY.y, fontsize=11, text=labels,
        align=(:center, :bottom), offset=(0, 5), color=color)
    scatter!(ax, XY.x, XY.y, markersize=10, color=color)
end

"""
    sunmoon(date=today(), longitude=-63.532, latitude=44.491, png=true)

Draw a sun-trace diagram for specified time and location. If `png` is
true, save the diagram to a PNG file.  Otherwise, just show it on
the computer screen.
"""
function sunmoon(date=today(), longitude=-63.532, latitude=44.491;
    title="", tz="America/Halifax", png=true)
    fig = Figure()
    ax=Axis(fig[1, 1], aspect=DataAspect())
    draw_axes(ax, date, longitude, latitude, title)
    draw_trace(ax, date, longitude, latitude, angle_function=sun_angle, color=:orange, tz=tz)
    draw_trace(ax, date, longitude, latitude, angle_function=moon_angle, color=:blue, tz=tz)
    if png
        save("2026-12-31-sunmoon.png", fig, px_per_unit=2)
    end
    fig
end

sunmoon(Date("2024-04-07"), -63.61, 44.47, title="Halifax, NS")

