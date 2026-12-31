using OceanAnalysis, Dates, DataFrames
using GLMakie

"""
    sunmoon(date=today(), longitude=-63.532, latitude=44.491, png=true)

Draw a sun-trace diagram for specified time and location. If `png` is
true, save the diagram to a PNG file.  Otherwise, just show it on
the screen
"""
function sunmoon(date=today(), longitude=-63.532, latitude=44.491,
    title="", png=true)
    # Draw axes
    theta = 0:1:360
    xc = cosd.(theta)
    yc = sind.(theta)
    fig = Figure()
    ax=Axis(fig[1, 1], aspect=DataAspect())
    ax_color=:gray50
    tick_color=:gray20
    text!(ax, 0.7, 0.95, align=(:left, :center), fontsize=13,
        text="$date\n$title\n$longitude E\n$latitude N")
    lines!(ax, xc, yc, color=ax_color)
    lines!(ax, 0.5 .* xc, 0.5 .* yc, color=ax_color)
    text!(ax, 0.0, 1.0, text="N", font=:bold, align=(:center, :bottom), offset=(0, 3), color=tick_color)
    text!(ax, 0.0, -1.0, text="S", font=:bold, align=(:center, :top), offset=(0, -3), color=tick_color)
    text!(ax, 1.0, 0.0, text="E", font=:bold, align=(:left, :center), offset=(3, 0), color=tick_color)
    text!(ax, -1.0, 0.0, text="W", font=:bold, align=(:right, :center), offset=(-3, 0), color=tick_color)
    lines!(ax, [-1.0, 1.0], [0.0, 0.0], color=ax_color)
    lines!(ax, [-1.0, 1.0]/sqrt(2), [1.0, -1.0]/sqrt(2), color=ax_color)
    lines!(ax, [-1.0, 1.0]/sqrt(2), [-1.0, 1.0]/sqrt(2), color=ax_color)
    lines!(ax, [0.0, 0.0], [-1.0, 1.0], color=ax_color)
    hidedecorations!(ax)
    hidespines!(ax)
    # Sun trace from 0h to 24h of the day, local time.
    # Note the use of hour_offset to get to UTC, for the
    # computation of azimuth and altitude.
    hour_offset = (now(UTC) - now())/Millisecond(1000)/3600.0
    t0 = DateTime(date) + Hour(hour_offset)
    t = range(t0, step=Minute(10), stop=t0+Day(1))
    t .- Hour(hour_offset)
    d = DataFrame(sun_angle.(t, longitude, latitude))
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
    d = DataFrame(sun_angle.(t, longitude, latitude))
    look = d.altitude .>= 0.0
    d=d[look, :]
    labels = Dates.format.(tlocal[look], "H")
    XY=xy(d)
    text!(ax, XY.x, XY.y, text=labels, align=(:center, :bottom))
    scatter!(ax, XY.x, XY.y, markersize=8, color=sun_color)
    if png
        save("sunmoon_circle_$(title)_$(date).png", fig, px_per_unit=4)
    end
end

sunmoon(today(), -63.532, 44.491, "Halifax, NS", true)
sunmoon(Date("2026-06-21"), -63.532, 44.491, "Halifax, NS", true)
sunmoon(Date("2026-09-22"), -63.532, 44.491, "Halifax, NS", true)

sunmoon(today(), -65.069, 44.775, "Trout Lake, NS", true)
sunmoon(Date("2026-06-21"), -65.069, 44.775, "Trout Lake, NS", true)
sunmoon(Date("2026-09-22"), -65.069, 44.775, "Trout Lake, NS", true)


