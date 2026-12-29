using Tyler, GLMakie, TileProviders, MapTiles
lat, lon = 44.591066, -63.531965
lat = 44.62946
lon = -63.59332
width, height = 800, 500
dlat = 0.04
dlon = dlat * (width / height) / cosd(lat)
area = Rect2f(lon - dlon/2, lat - dlat/2, dlon, dlat)
m = Tyler.Map(area;
    provider=TileProviders.Esri(:WorldTopoMap),
    size=(1200, 700),
    axis=(; type=Axis, aspect=nothing))
hidedecorations!(m.axis)
wait(m) # ensure that figure is finished
save("2026-12-26-sunrise-map.png", m.figure, px_per_unit=1)

