def tri(o): return sum(len(p.vertices) - 2 for p in o.data.polygons)
print("üçgen:", {n: tri(o) for n, o in parts.items()}, sum(map(tri, parts.values())))
if "--olc" in sys.argv: sys.exit()
