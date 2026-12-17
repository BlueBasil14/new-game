# Winter Wonderland biome kit (Christmas skin). Run inside Blender via the MCP:
#   exec(open(r"C:/Users/coolb/new game/new-game/tools/blender/winter_kit.py").read())
# Builds every prop, renders it and exports FBX to assets/biomes/winter/. Part keys must exist in
# src/shared/Biomes.luau `Biomes.parts` (colours are applied in Roblox, not from FBX materials).
import bpy, bmesh, math
exec(open(r"C:/Users/coolb/new game/new-game/tools/blender/kit.py").read())
GROUND["winter"] = "#CFE6F5"
BIOME = "winter"

PAL = {
    "snow": "#F4F8FC", "ice": "#BFE3F2", "pine": "#1F6B3A", "pine_light": "#2E8B4A", "bark": "#7A5236",
    "gift_red": "#D7263D", "gift_green": "#1E8C4E", "ribbon_gold": "#FFC83D", "ribbon_white": "#FFFFFF",
    "candy_red": "#E0262F", "carrot": "#F28C28", "coal": "#2B2B2B",
}
M = {k: mat(k, v) for k, v in PAL.items()}


def mesh_from(fn, **kw):
    fn(**kw)
    return bpy.context.active_object


def joined(objs):
    """Join several meshes into the first one (same material part)."""
    bpy.ops.object.select_all(action="DESELECT")
    for o in objs:
        o.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]
    if len(objs) > 1:
        bpy.ops.object.join()
    o = bpy.context.active_object
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    return o


def cone(r1, r2, depth, z, verts=8, rot=0.0):
    o = mesh_from(bpy.ops.mesh.primitive_cone_add, vertices=verts, radius1=r1, radius2=r2, depth=depth, location=(0, 0, z + depth / 2))
    o.rotation_euler.z = rot
    return o


def cyl(r, depth, loc, verts=8, rot=(0, 0, 0)):
    o = mesh_from(bpy.ops.mesh.primitive_cylinder_add, vertices=verts, radius=r, depth=depth, location=loc)
    o.rotation_euler = rot
    return o


def ball(r, loc, sub=1):
    return mesh_from(bpy.ops.mesh.primitive_ico_sphere_add, subdivisions=sub, radius=r, location=loc)


def box(sx, sy, sz, loc):
    o = mesh_from(bpy.ops.mesh.primitive_cube_add, size=1, location=loc)
    o.scale = (sx, sy, sz)
    return o


def tree(name, h, tiers, star=True, ornaments=True):
    p = new_prop(name)
    trunk_h = h * 0.14
    part(p, "bark", joined([cyl(h * 0.06, trunk_h, (0, 0, trunk_h / 2), 6)]), M["bark"])
    greens, snows, orns = [], [], []
    z = trunk_h * 0.8
    tier_h = (h - trunk_h) / tiers * 1.25
    for i in range(tiers):
        r = h * 0.34 * (1 - i / (tiers + 0.6))
        greens.append(cone(r, r * 0.25, tier_h, z, 8, rot=i * 0.4))
        # snow cap: a thin flattened cone on the upper part of the tier
        snows.append(cone(r * 0.72, r * 0.2, tier_h * 0.34, z + tier_h * 0.5, 8, rot=i * 0.4))
        if ornaments:
            for k in range(4):
                a = i * 0.9 + k * math.pi / 2
                rr = r * 0.78
                orns.append((math.cos(a) * rr, math.sin(a) * rr, z + tier_h * 0.18, k % 2))
        z += tier_h * 0.62
    part(p, "pine", joined(greens), M["pine"])
    part(p, "snow_cap", joined(snows), M["snow"])
    if ornaments:
        reds = [ball(h * 0.035, (x, y, zz)) for x, y, zz, c in orns if c == 0]
        golds = [ball(h * 0.035, (x, y, zz)) for x, y, zz, c in orns if c == 1]
        part(p, "gift_red", joined(reds), M["gift_red"])
        golds_star = golds
    else:
        golds_star = []
    if star:
        s = ball(h * 0.07, (0, 0, z + tier_h * 0.35), 0)
        s.scale = (1.0, 0.45, 1.0)
        golds_star.append(s)
    if golds_star:
        part(p, "ribbon_gold", joined(golds_star), M["ribbon_gold"])
    return p


def gift(name, stack):
    p = new_prop(name)
    boxes, ribbons_g, ribbons_w, reds = [], [], [], []
    specs = [(2.6, 2.6, 2.0, 0, 0, 0, "gift_red", "ribbon_gold")]
    if stack:
        specs = [(3.0, 3.0, 2.2, 0, 0, 0, "gift_green", "ribbon_white"), (2.0, 2.0, 1.6, 0.2, -0.1, 2.2, "gift_red", "ribbon_gold")]
    by_mat = {}
    for sx, sy, sz, x, y, z, bm, rm in specs:
        by_mat.setdefault(bm, []).append(box(sx, sy, sz, (x, y, z + sz / 2)))
        by_mat.setdefault(rm, []).append(box(sx + 0.06, sx * 0.18, sz + 0.06, (x, y, z + sz / 2)))
        by_mat.setdefault(rm, []).append(box(sy * 0.18, sy + 0.06, sz + 0.06, (x, y, z + sz / 2)))
        bow = ball(sx * 0.16, (x, y, z + sz + sx * 0.08), 0)
        bow.scale = (1.6, 0.7, 0.7)
        by_mat[rm].append(bow)
    for k, objs in by_mat.items():
        part(p, k, joined(objs), M[k])
    return p


def candy_cane(name):
    p = new_prop(name)
    reds, whites = [], []
    r, seg, n = 0.32, 0.5, 9
    for i in range(n):  # straight shaft
        o = cyl(r, seg, (0, 0, seg / 2 + i * seg))
        (reds if i % 2 == 0 else whites).append(o)
    top = n * seg
    R = 0.9
    for i in range(7):  # hook: segments along a half circle
        a = math.pi * (i + 0.5) / 7
        x, z = R - R * math.cos(a), top + R * math.sin(a)
        o = cyl(r, seg * 0.95, (x, 0, z), rot=(0, a, 0))  # tangent of the arc = local Z turned by a about Y
        (whites if i % 2 == 0 else reds).append(o)
    part(p, "candy_red", joined(reds), M["candy_red"])
    part(p, "ribbon_white", joined(whites), M["ribbon_white"])
    return p


def snowman(name):
    p = new_prop(name)
    body = [ball(1.5, (0, 0, 1.3), 2), ball(1.1, (0, 0, 3.4), 2), ball(0.8, (0, 0, 4.9), 2)]
    part(p, "snow", joined(body), M["snow"])
    nose = cone(0.18, 0.0, 0.8, 0, 6)
    nose.rotation_euler = (math.radians(90), 0, 0)
    nose.location = (0, -0.75, 4.9)
    part(p, "carrot", joined([nose]), M["carrot"])
    coal = [ball(0.12, (-0.3, -0.7, 5.15), 0), ball(0.12, (0.3, -0.7, 5.15), 0)]
    coal += [ball(0.13, (0, -1.08, 3.0 + i * 0.35), 0) for i in range(3)]
    coal += [cyl(0.85, 0.12, (0, 0, 5.6)), cyl(0.55, 0.8, (0, 0, 6.05))]
    part(p, "coal", joined(coal), M["coal"])
    scarf = cyl(0.85, 0.3, (0, 0, 4.25), 10)
    part(p, "gift_red", joined([scarf]), M["gift_red"])
    return p


def snow_mound(name, r):
    p = new_prop(name)
    a = ball(r, (0, 0, 0), 1)
    a.scale = (1.0, 0.8, 0.45)
    b = ball(r * 0.55, (r * 0.6, r * 0.3, 0), 1)
    b.scale = (1, 1, 0.5)
    part(p, "snow", joined([a, b]), M["snow"])
    ice = ball(r * 0.3, (-r * 0.5, -r * 0.2, r * 0.15), 0)
    part(p, "ice", joined([ice]), M["ice"])
    return p


def build_all():
    setup_scene()
    props = [
        tree("xmas_tree_big", 14, 4),
        tree("xmas_tree_small", 8, 3, star=False),
        gift("xmas_gift_a", False),
        gift("xmas_gift_stack", True),
        candy_cane("xmas_candy_cane"),
        snowman("xmas_snowman"),
        snow_mound("xmas_snow_a", 2.2),
        snow_mound("xmas_snow_b", 1.3),
    ]
    out = []
    for i, p in enumerate(props):
        p.location = (0, 0, 0)
        out.append(report(p, BIOME))
        p.location = (i * 20, 40, 0)  # park it away so the next render is clean
    return out
