---
title: Renewable energy
author: Dan Kelley
date: 2026-12-13
tags:
  - energy
  - Julia language
---

The following Julia code downloads a renewable-energy dataset from the [Our
World in Data](https://ourworldindata.org) website, and plots timeseries
representations of the history of three source types.

![Renewable energy sources.](/dek_blog/docs/assets/images/2026-12-13-renewable_energy.png)

```julia
using HTTP, DataFrames, CSV
using GLMakie # or CairoMakie
# Construct URL. For related tasks, start by changing 'item'.
prefix = "https://ourworldindata.org/grapher/"
suffix = ".csv?v=1&csvType=full&useColumnShortNames=false"
item = "installed-global-renewable-energy-capacity-by-technology"
url = string(prefix, item, suffix)
# Get data
resp = HTTP.get(url)
df = CSV.read(resp.body, DataFrame)
rename!(df, names(df)[3] => "Capacity") # shorten the full name
# Find entities
entities = unique(df.Entity)
println(entities)
# Graph three groups of entity
fig = Figure(fontsize=10)
ax = Axis(fig[1, 1], xlabel="Year", ylabel="Capacity [TWh]", title=string(prefix, item))
for entity in ["Hydropower", "Solar", "Wind"]
    d = df[occursin.(entity, df.Entity), :]
    result = combine(groupby(d, :Year), :Capacity => sum => :total)
    scatterlines!(ax, unique(d.Year), result.total, label=entity)
end
fig[1, 2] = Legend(fig, ax)
save("renewable_energy.png", fig, px_per_unit=2)
```
