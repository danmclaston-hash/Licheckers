"""One picture of one place, made with Blender (called by build.py).

  python scene.py <place> <what> <file.png> [samples] [percent]

place: bench, stage, veranda, desk
what:  scene   the table with everything on it, and the empty frame of the board
       shaded  the same under the leaves of a tree (bench only)
       light, dark   the squares of the board, from above
       piece00 piece01 piece10 piece11   side (0 light, 1 dark), king (0, 1)

One unit is one square; the board is 8 x 8 units around 0,0 and its top is at
height 0. The camera is BoardCamera in app/lib/src/art.dart: change both or
the board will not lie in its frame.
"""
import math, random, sys
import bpy
from mathutils import Vector

place, what, out = sys.argv[1:4]
samples = int(sys.argv[4]) if len(sys.argv) > 4 else 64

# BoardCamera, in sides of the board (8 units).
ANGLE, DISTANCE, FRAME = math.radians(52), 3.2, .03
ZOOM = .985 * (DISTANCE - (.5 + FRAME) * math.cos(ANGLE)) / (1 + 2 * FRAME)
MIDDLE = .335
# PlaceScene in app/lib/src/places.dart: the size of the scene, and where the
# board view begins in it, in sides of the board.
WIDE, HIGH, LEFT, TOP, PIXELS = 3.0, 2.7, 1.0, .95, 680

bpy.ops.wm.read_factory_settings(use_empty=True)
S = bpy.context.scene; R = random.Random(7)
S.render.engine = 'CYCLES'; S.cycles.samples = samples; S.cycles.use_denoising = True; S.cycles.max_bounces = 6
S.view_settings.view_transform = 'AgX'; S.view_settings.look = 'AgX - Medium High Contrast'

# ---- materials ----
def mat(name, base, rough=.6, metal=0, coat=0, bump=0, mottled=None, scale=3, grain=None, spec=.4):
    """base: colour; mottled: second colour by noise; grain: (stretch) wood along x"""
    m = bpy.data.materials.new(name); m.use_nodes = True; t = m.node_tree; N = t.nodes; L = t.links
    b = N['Principled BSDF']
    b.inputs['Base Color'].default_value = (*base, 1); b.inputs['Roughness'].default_value = rough
    b.inputs['Metallic'].default_value = metal; b.inputs['Coat Weight'].default_value = coat
    b.inputs['Specular IOR Level'].default_value = spec
    if mottled or bump:
        co = N.new('ShaderNodeTexCoord'); mp = N.new('ShaderNodeMapping'); L.new(co.outputs['Object'], mp.inputs[0])
        info = N.new('ShaderNodeObjectInfo')
        n = N.new('ShaderNodeTexNoise'); n.inputs['Scale'].default_value = scale; n.inputs['Detail'].default_value = 9
        n.inputs['Roughness'].default_value = .62; n.noise_dimensions = '4D'
        k = N.new('ShaderNodeMath'); k.operation = 'MULTIPLY'; k.inputs[1].default_value = 40
        L.new(info.outputs['Random'], k.inputs[0]); L.new(k.outputs[0], n.inputs['W'])
        if grain: mp.inputs['Scale'].default_value = (1/grain, 1, 1); n.inputs['Distortion'].default_value = .6
        L.new(mp.outputs[0], n.inputs['Vector'])
        if mottled:
            r = N.new('ShaderNodeValToRGB'); r.color_ramp.elements[0].position = .34; r.color_ramp.elements[1].position = .66
            r.color_ramp.elements[0].color = (*base, 1); r.color_ramp.elements[1].color = (*mottled, 1)
            L.new(n.outputs[0], r.inputs[0]); L.new(r.outputs[0], b.inputs['Base Color'])
        if bump:
            bp = N.new('ShaderNodeBump'); bp.inputs['Strength'].default_value = bump; bp.inputs['Distance'].default_value = .06
            L.new(n.outputs[0], bp.inputs['Height']); L.new(bp.outputs[0], b.inputs['Normal'])
    return m
def flaked(name, paint, under, amount=.52, rough=.55):
    """Old paint: the wood shows where it came off."""
    m = mat(name, paint, rough, bump=.35, scale=2.2); t = m.node_tree; N = t.nodes; L = t.links; b = N['Principled BSDF']
    n = next(x for x in N if x.type == 'TEX_NOISE')
    n2 = N.new('ShaderNodeTexNoise'); n2.inputs['Scale'].default_value = 1.1; n2.inputs['Detail'].default_value = 12; n2.inputs['Roughness'].default_value = .72
    L.new(n.inputs['Vector'].links[0].from_socket, n2.inputs['Vector'])
    r = N.new('ShaderNodeValToRGB'); r.color_ramp.elements[0].position = amount; r.color_ramp.elements[1].position = amount + .025
    r.color_ramp.elements[0].color = (*paint, 1); r.color_ramp.elements[1].color = (*under, 1)
    L.new(n2.outputs[0], r.inputs[0]); L.new(r.outputs[0], b.inputs['Base Color']); return m
def marble(name, a, vein, rough=.12):
    m = mat(name, a, rough, coat=.6); t = m.node_tree; N = t.nodes; L = t.links; b = N['Principled BSDF']
    co = N.new('ShaderNodeTexCoord'); info = N.new('ShaderNodeObjectInfo')
    w = N.new('ShaderNodeTexWave'); w.inputs['Scale'].default_value = .55; w.inputs['Distortion'].default_value = 14
    w.inputs['Detail'].default_value = 6; w.inputs['Detail Scale'].default_value = 1.3; w.bands_direction = 'DIAGONAL'
    k = N.new('ShaderNodeMath'); k.operation = 'MULTIPLY'; k.inputs[1].default_value = 60
    L.new(info.outputs['Random'], k.inputs[0]); L.new(k.outputs[0], w.inputs['Phase Offset']); L.new(co.outputs['Object'], w.inputs['Vector'])
    r = N.new('ShaderNodeValToRGB'); r.color_ramp.elements[0].position = .0; r.color_ramp.elements[1].position = .055
    r.color_ramp.elements[0].color = (*vein, 1); r.color_ramp.elements[1].color = (*a, 1)
    L.new(w.outputs[1], r.inputs[0]); L.new(r.outputs[0], b.inputs['Base Color']); return m

# ---- shapes ----
def box(x, y, z, sx, sy, sz, m, bevel=.04, rot=0):
    bpy.ops.mesh.primitive_cube_add(size=1, location=(x, y, z), rotation=(0, 0, rot)); o = bpy.context.object
    o.scale = (sx, sy, sz); bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    if bevel:
        b = o.modifiers.new('b', 'BEVEL'); b.width = bevel; b.segments = 3
    o.data.materials.append(m); return o
def lathe(pts, m, at=(0, 0, 0), n=96, fold=None, smooth=True):
    """pts: (radius, height); fold(r, z, angle) -> radius"""
    vs, fs = [], []
    for r, z in pts:
        for i in range(n):
            a = 2*math.pi*i/n; q = fold(r, z, a) if fold else r
            vs.append((q*math.cos(a), q*math.sin(a), z))
    for j in range(len(pts)-1):
        for i in range(n):
            k = (i+1) % n; fs.append((j*n+i, j*n+k, (j+1)*n+k, (j+1)*n+i))
    me = bpy.data.meshes.new('l'); me.from_pydata(vs, [], fs); me.update()
    o = bpy.data.objects.new('l', me); S.collection.objects.link(o); o.location = at; me.materials.append(m)
    if smooth:
        for p in me.polygons: p.use_smooth = True
    return o
def join(os):
    for o in bpy.data.objects: o.select_set(False)
    for o in os: o.select_set(True)
    bpy.context.view_layer.objects.active = os[0]; bpy.ops.object.join(); return os[0]
def leaf(x, y, z, s, m, rot, tilt=(0, 0)):
    vs, fs = [], []; n = 10
    for i in range(n+1):
        u = i/n; w = math.sin(math.pi*u**.8)*.17*(1-u*.25); c = .10*math.sin(math.pi*u)
        vs += [(u-.5, -w, .05*w+c), (u-.5, 0, c-.02), (u-.5, w, .05*w+c)]
    for i in range(n):
        for k in (0, 1): fs.append((3*i+k, 3*i+3+k, 3*i+4+k, 3*i+1+k))
    me = bpy.data.meshes.new('f'); me.from_pydata(vs, [], fs); o = bpy.data.objects.new('f', me); S.collection.objects.link(o)
    o.location = (x, y, z); o.scale = (s, s, s); o.rotation_euler = (*tilt, rot); me.materials.append(m)
    for p in me.polygons: p.use_smooth = True
    return o

# ---- pieces ----
def cap(m, seal, up, at=(0, 0, 0), s=.40):
    fold = lambda r, z, a: r + (.075*(.5+.5*math.cos(21*a)))*max(0, min(1, (.30-z)/.24)) * (1 if r > .8 else 0)
    p = [(0.001, .36), (.62, .36), (.78, .345), (.86, .30), (.90, .22), (.94, .10), (.965, .03), (.93, .03), (.90, .10), (.86, .22), (.80, .29), (.6, .31), (.001, .31)]
    o = lathe(p, m, n=252, fold=fold); o.scale = (s, s, s)
    if not up: # lying on its back: the seal is seen
        o.rotation_euler = (math.pi, 0, 0); q = lathe([(.001, -.27), (.70, -.27), (.74, -.30)], seal); q.scale = (s, s, s)
        o.location.z = .39*s; q.location.z = .39*s; bpy.context.view_layer.update(); o = join([o, q])
        o.location = Vector(at) + Vector((0, 0, .39*s))
    else: o.location = at
    return o
def coin(m, at=(0, 0, 0), s=.40, mill=0, ring=None):
    h = .36; p = [(.001, 0), (.95, 0), (1, .05), (1, h-.05), (.95, h), (.84, h), (.82, h-.045), (.74, h-.045), (.72, h), (.60, h), (.585, h-.03), (.55, h-.03), (.535, h), (.40, h-.01), (.001, h-.05)]
    f = (lambda r, z, a: r-.02*(.5+.5*math.cos(mill*a)) if r > .97 else r) if mill else None
    o = lathe(p, m, n=240, fold=f); o.scale = (s, s, s); o.location = at
    if ring:
        q = lathe([(.83, h-.05), (.82, h+.015), (.78, h+.025), (.74, h+.015), (.73, h-.05)], ring); q.scale = (s, s, s); q.location = at; o = join([o, q])
    return o
def crown(z, s=.40):
    """A gold crown that stands on the piece."""
    n, h = 200, 5
    top = lambda a: .34 + .30*abs(math.cos(h*a/2))**1.6
    vs, fs = [], []
    for r0, r1 in ((.50, .60), (.45, .55)):
        for k in range(n):
            a = 2*math.pi*k/n
            vs += [(r0*math.cos(a), r0*math.sin(a), 0), (r1*math.cos(a), r1*math.sin(a), top(a))]
    for k in range(n):
        q = (k+1) % n; a, b, c, d = 2*k, 2*q, 2*n+2*k, 2*n+2*q
        fs += [(a, b, b+1, a+1), (c, c+1, d+1, d), (a+1, b+1, d+1, c+1), (a, c, d, b)]
    me = bpy.data.meshes.new('crown'); me.from_pydata(vs, [], fs); o = bpy.data.objects.new('crown', me); S.collection.objects.link(o)
    o.scale = (s, s, s); o.location = (0, 0, z); me.materials.append(CROWN)
    for k in range(h):
        a = 2*math.pi*k/h
        bpy.ops.mesh.primitive_uv_sphere_add(segments=24, ring_count=12, radius=.085*s, location=(.60*s*math.cos(a), .60*s*math.sin(a), z+.69*s))
        bpy.context.object.data.materials.append(CROWN); bpy.ops.object.shade_smooth()
    lathe([(.50, 0), (.535, .02), (.545, .08), (.515, .11)], CROWN, (0, 0, z)).scale = (s, s, s)
def piece(side, king):
    if place == 'bench': cap(CAPL if side == 0 else CAPD, SEAL, side == 1)
    elif place == 'stage': cap(CAPY if side == 0 else CAPB, SEAL, True)
    elif place == 'veranda': coin(PL if side == 0 else PD, mill=40)
    else: coin(ML if side == 0 else MD, ring=GOLD)
    if king: crown({'bench': (.09, .145)[side], 'stage': .145}.get(place, .14))
GOLD = mat('gold', (.95, .62, .22), .22, 1)
# In a colour that stands out on both sides: a king must be seen at once.
CROWN = mat('crown', *{'bench': ((.80, .34, .02), .35, .6), 'stage': ((.55, .012, .015), .35), 'veranda': ((.88, .86, .78), .4)}.get(place, ((1, .68, .20), .42, .75)))
SEAL = mat('seal', (.70, .68, .60), .6)
CAPL = mat('capl', (.80, .78, .73), .30, 1, bump=.06, scale=9); CAPD = flaked('capd', (.42, .012, .012), (.45, .40, .34), .63, .32)
CAPY = flaked('capy', (.95, .55, .03), (.55, .50, .44), .60, .35); CAPB = flaked('capb', (.003, .010, .065), (.5, .47, .42), .60, .35)
PL = mat('pl', (.55, .30, .11), .45, mottled=(.80, .52, .24), scale=6, grain=5, bump=.12); PD = mat('pd', (.018, .009, .005), .38, mottled=(.07, .032, .014), scale=6, grain=5, bump=.12)
ML = marble('ml', (.86, .84, .80), (.25, .25, .27)); MD = marble('md', (.012, .013, .016), (.30, .30, .32))

# ---- the board ----
T = -.49   # height of the table under the board
def board(light, dark, frame):
    if squares:
        bpy.ops.mesh.primitive_plane_add(size=8.02); bpy.context.object.data.materials.append(light if what == 'light' else dark)
    elif scenery:
        box(0, 0, T/2, 8*(1+2*FRAME), 8*(1+2*FRAME), -T, frame, .05)
def planks(m, ys, z, th, length=44, jitter=.0):
    for y, w in ys:
        o = box(R.uniform(-3, 3), y, z-th/2+R.uniform(-jitter, jitter), length, w, th, m, .09); o.rotation_euler.x = R.uniform(-.006, .006)
def ground(m, z): bpy.ops.mesh.primitive_plane_add(size=120, location=(0, 0, z)); bpy.context.object.data.materials.append(m)

def sun(e, col, size, d=(-.55, .42, 1.05)):
    l = bpy.data.lights.new('sun', 'SUN'); l.energy = e; l.color = col; l.angle = size; o = bpy.data.objects.new('sun', l); S.collection.objects.link(o)
    o.rotation_euler = Vector(d).to_track_quat('Z', 'Y').to_euler(); return Vector(d).normalized()
def lamp(at, e, col, size, to=(0, 0, 0)):
    l = bpy.data.lights.new('lamp', 'AREA'); l.energy = e; l.color = col; l.size = size; o = bpy.data.objects.new('lamp', l); S.collection.objects.link(o); o.visible_glossy = place != 'desk'
    o.location = at; o.rotation_euler = (Vector(at)-Vector(to)).to_track_quat('Z', 'Y').to_euler()
def world(c, s):
    w = bpy.data.worlds.new('w'); S.world = w; w.use_nodes = True; b = w.node_tree.nodes['Background']; b.inputs[0].default_value = (*c, 1); b.inputs[1].default_value = s

def ball(x, y, z, r, m, scale=(1, 1, 1), rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=48, ring_count=24, radius=r, location=(x, y, z)); o = bpy.context.object
    o.scale = scale; o.rotation_euler = rot; o.data.materials.append(m); bpy.ops.object.shade_smooth(); return o
def rod(a, b, r1, r2, m, n=24):
    a, b = Vector(a), Vector(b)
    bpy.ops.mesh.primitive_cone_add(vertices=n, radius1=r1, radius2=r2, depth=(b-a).length, location=(a+b)/2); o = bpy.context.object
    o.rotation_euler = (b-a).to_track_quat('Z', 'Y').to_euler(); o.data.materials.append(m); return o
def torus(at, major, minor, m, rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_torus_add(major_segments=64, major_radius=major, minor_radius=minor, location=at, rotation=rot); o = bpy.context.object
    o.data.materials.append(m); bpy.ops.object.shade_smooth()
def bowl(x, y, m, s=1.35):
    """Groundnuts to share."""
    lathe([(.001, .04), (.45, .04), (.5, 0), (.62, .03), (.98, .55), (1, .6), (.96, .6), (.6, .12), (.001, .1)], m, (x, y, T)).scale = (s, s, s)
    nut = mat('nut', (.42, .13, .06), .55, mottled=(.58, .24, .11), scale=6)
    for k in range(110):
        a, q = R.uniform(0, 6.3), R.random()**.5*.78; h = .30+.26*(1-q*q)+R.uniform(-.03, .05)
        ball(x+q*s*math.cos(a), y+q*s*math.sin(a), T+h*s, .125, nut, (1.45, 1, 1), (R.uniform(-.5, .5), R.uniform(-.5, .5), R.uniform(0, 3)))

scenery = what in ('scene', 'shaded')
squares = what in ('light', 'dark')
wood = lambda n, a, b, rough=.55, bump=.2, coat=0: mat(n, a, rough, mottled=b, scale=3, grain=6, bump=bump, coat=coat)

if place == 'bench':
    d = sun(4.6, (1, .87, .68), .03); world((.55, .68, .85), .55)
    board(wood('l', (.66, .45, .24), (.80, .60, .36)), wood('d', (.040, .016, .007), (.085, .036, .016)), wood('f', (.16, .075, .032), (.26, .13, .06)))
    if scenery:
        planks(mat('w', (.20, .125, .075), .8, mottled=(.40, .29, .19), scale=2.6, grain=9, bump=.7), [(-5.9, 3.5), (-2.25, 3.6), (1.45, 3.6), (5.1, 3.5)], T, .7, jitter=.02)
        ground(mat('soil', (.30, .085, .03), .95, mottled=(.46, .17, .07), scale=2.6, bump=1), -8)
        g = mat('g', (.05, .14, .02), .45, mottled=(.13, .22, .03), scale=3); dry = mat('dry', (.38, .20, .05), .7, mottled=(.52, .33, .10), scale=3)
        for x, y, size, m, rot in [(-2.9, 6.0, 2.5, g, .5), (-1.6, 5.7, 2.1, dry, 2.6), (3.0, -5.9, 2.0, dry, .3), (-8.6, -3.2, 2.4, dry, 1.1), (-10.5, 4.4, 2.5, g, 2.2), (9.4, 3.6, 2.4, g, .4), (11.2, -4.6, 2.2, dry, 2.9)]:
            leaf(x, y, T+.05, size, m, rot)
        peb = mat('peb', (.30, .16, .10), .9)
        for k in range(110): leaf(R.uniform(-24, 24), R.uniform(13.5, 24), -7.9, R.uniform(1.6, 2.6), R.choice([g, dry, dry]), R.uniform(0, 6), (R.uniform(-.3, .3), 0))
        for k in range(220): ball(R.uniform(-24, 24), R.uniform(13, 24), -7.95, R.uniform(.05, .16), peb)
        mango = mat('mango', (.62, .30, .02), .35, mottled=(.22, .30, .03), scale=.6, coat=.2)
        for x, y, rot in [(2.75, 6.1, .5), (-8.6, 2.0, 2.0), (-7.2, 1.3, .2)]: ball(x, y, T+.62, 1, mango, (.92, .70, .64), (.1, .12, rot))
        for x, y, up in [(-3.0, -5.8, 1), (-2.0, -6.2, 0), (-1.1, -5.6, 1), (-8.3, -.9, 0), (-9.2, -.3, 1)]: cap(CAPD if up else CAPL, SEAL, bool(up), (x, y, T))
        if what == 'shaded':
            for k in range(900):
                u, w = R.uniform(-20, 20), R.uniform(-14, 16)
                if (math.sin(u*.8+1)*math.cos(w*.55) + R.uniform(-.7, .7)) < .12: continue
                at = Vector((u, w, 0)) + d*R.uniform(16, 24); leaf(*at, R.uniform(2.2, 3.6), g, R.uniform(0, 6.3), (R.uniform(-.8, .8), R.uniform(-.8, .8)))
elif place == 'stage':
    sun(5.2, (1, .95, .86), .012, (-.42, .60, 1.25)); world((.62, .74, .90), .65)
    board(flaked('l', (.80, .74, .60), (.50, .36, .22), .62), flaked('d', (.03, .15, .07), (.24, .17, .09), .64), mat('f', (.30, .19, .10), .7, mottled=(.42, .28, .15), scale=3, grain=6, bump=.4))
    if scenery:
        blue = flaked('blue', (.03, .22, .30), (.36, .25, .15), .53, .6)
        planks(blue, [(-5.75, 2.55), (-3.0, 2.6), (-.25, 2.6), (2.5, 2.6), (5.25, 2.6), (8.0, 2.6)], T, .45, length=23, jitter=.03)
        ground(mat('tar', (.20, .13, .09), .95, mottled=(.42, .27, .18), scale=2.2, bump=.9), -7)
        # A small radio.
        red = mat('red', (.50, .03, .02), .35, coat=.4); black_ = mat('black', (.015, .015, .017), .45); steel = mat('steel', (.62, .60, .57), .28, 1); dial = mat('dial', (.80, .70, .45), .4)
        x, y, z = -1.7, 7.3, T+1.25
        box(x, y, z, 4.3, 1.35, 2.5, red, .22); box(x, y-.66, z, 3.95, .1, 2.15, steel, .05); box(x-.85, y-.70, z-.1, 1.95, .1, 1.75, black_, .04)
        for r_ in (.18, .36, .54, .72): torus((x-.85, y-.76, z-.1), r_, .035, steel, (math.pi/2, 0, 0))
        box(x+1.05, y-.70, z+.55, 1.5, .1, .55, dial, .03); box(x+1.25, y-.76, z+.55, .05, .05, .5, red, 0)
        for dx, q in ((.62, .33), (1.48, .33)): rod((x+dx, y-.68, z-.45), (x+dx, y-.98, z-.45), q, q*.9, black_); rod((x+dx, y-.98, z-.45), (x+dx, y-1.0, z-.45), q*.6, q*.6, steel)
        rod((x+1.9, y+.3, z+1.2), (x+4.6, y+.9, z+3.4), .05, .03, steel); ball(x+4.6, y+.9, z+3.4, .09, steel)
        for k, (x, y, up) in enumerate([(2.2, 5.8, 1), (3.1, 5.5, 1), (2.75, 6.4, 0), (-3.2, -5.9, 1), (-2.2, -5.6, 1), (-1.3, -6.1, 1)]): cap(CAPY if k < 3 else CAPB, SEAL, bool(up), (x, y, T))
        # A key on a ring.
        torus((2.8, -5.8, T+.05), .42, .045, steel); box(2.9, -6.55, T+.07, .16, 1.0, .07, steel, .02, .15); rod((2.83, -6.1, T+.04), (2.83, -6.1, T+.12), .3, .3, black_)
        bowl(-8.3, 1.5, steel)
elif place == 'veranda':
    lamp((-7.0, 6.2, 6.4), 2100, (1, .56, .23), 1.2); world((.10, .12, .22), .75)
    board(mat('l', (.62, .38, .18), .9, mottled=(.82, .58, .33), scale=7, bump=.5), mat('d', (.17, .068, .028), .9, mottled=(.29, .125, .055), scale=7, bump=.5), wood('f', (.10, .045, .02), (.18, .085, .04), .5))
    if scenery:
        straw = mat('m1', (.52, .36, .16), .85, mottled=(.64, .47, .24), scale=5, bump=.4); maroon = mat('m2', (.24, .035, .02), .85, mottled=(.34, .07, .035), scale=5, bump=.4); green = mat('m3', (.03, .07, .05), .85, mottled=(.06, .12, .08), scale=5, bump=.4)
        # A woven mat: strips that go over and under each other.
        for j in range(92):
            y = -13+j*.44; m = maroon if j % 14 in (3, 4) else green if j % 14 in (8, 9) else straw
            vs, fs = [], []
            for k in range(311):
                x = -17.5+k*.1125; z = .022*math.cos(math.pi*(x/.45)+math.pi*j); vs += [(x, y-.21, z), (x, y, z+.03), (x, y+.21, z)]
            for k in range(310): fs += [(3*k+q, 3*k+3+q, 3*k+4+q, 3*k+1+q) for q in (0, 1)]
            me = bpy.data.meshes.new('strip'); me.from_pydata(vs, [], fs); o = bpy.data.objects.new('strip', me); S.collection.objects.link(o); o.location.z = T-.08; me.materials.append(m)
            for q in me.polygons: q.use_smooth = True
        ground(mat('floor', (.05, .03, .02), .6), T-.2)
        # A hurricane lamp.
        tin = mat('tin', (.10, .13, .09), .35, 1)
        glass = mat('glass', (1, .85, .6), .05); glass.node_tree.nodes['Principled BSDF'].inputs['Transmission Weight'].default_value = 1
        flame = mat('flame', (1, .5, .2)); q = flame.node_tree.nodes['Principled BSDF']; q.inputs['Emission Color'].default_value = (1, .45, .10, 1); q.inputs['Emission Strength'].default_value = 28
        at = (-2.5, 7.3, T)
        lathe([(.001, 0), (.9, 0), (1.05, .15), (1.05, .6), (.9, .75), (.001, .75)], tin, at); lathe([(.35, .75), (.62, 1.1), (.72, 1.6), (.6, 2.2), (.4, 2.6)], glass, at)
        lathe([(.001, 1.0), (.10, 1.15), (.17, 1.4), (.10, 1.75), (.001, 2.05)], flame, at); lathe([(.45, 2.55), (.6, 2.7), (.35, 3.0), (.3, 3.4), (.001, 3.5)], tin, at)
        for x in (-1.0, 1.0): rod((at[0]+x, at[1], T+.3), (at[0]+x, at[1], T+3.1), .06, .06, tin)
        # Tea in an enamel cup.
        enamel = mat('enamel', (.80, .80, .76), .18, coat=1); rim = mat('rim', (.01, .03, .16), .2, coat=1); tea = mat('tea', (.32, .12, .03), .08, coat=1)
        at = (2.6, 6.2, T); lathe([(.001, 0), (.72, 0), (.78, .08), (.88, 1.15), (.86, 1.2)], enamel, at); lathe([(.86, 1.17), (.90, 1.2), (.86, 1.23), (.82, 1.2), (.78, .9)], rim, at); lathe([(.80, .98), (.001, .98)], tea, at)
        torus((3.55, 6.05, T+.65), .36, .085, enamel, (math.pi/2, 0, -.15))
        for x, y in [(-3.0, -5.8), (-2.1, -6.0)]: coin(PD, (x, y, T), mill=40)
        coin(PL, (2.9, -5.9, T), mill=40); bowl(-8.2, 1.0, wood('bowl', (.16, .065, .028), (.28, .13, .06)))
else:
    lamp((-6.5, 8.5, 9.0), 3300, (1, .82, .60), 2.6); world((.45, .52, .62), .62)
    board(marble('l', (.80, .77, .70), (.42, .38, .32), .34), marble('d', (.045, .125, .09), (.28, .38, .32), .34), wood('f', (.20, .09, .035), (.34, .17, .07), .3, coat=.5))
    if scenery:
        planks(mat('w', (.045, .017, .008), .28, mottled=(.13, .052, .024), scale=1.6, grain=10, bump=.05, coat=.5), [(y*4.0, 3.985) for y in range(-4, 9)], T, .5, length=70)
        page = mat('page', (.86, .82, .72), .8); navy = mat('navy', (.02, .055, .16), .55, bump=.15, scale=30); wine = mat('wine', (.30, .03, .025), .55, bump=.15, scale=30); olive = mat('olive', (.10, .11, .04), .55, bump=.15, scale=30)
        def book(x, y, z, w, d, h, m, rot):
            box(x, y, z+h/2, w-.12, d-.12, h-.1, page, .02, rot); box(x, y, z+.04, w, d, .08, m, .03, rot); box(x, y, z+h-.04, w, d, .08, m, .03, rot)
        book(-1.7, 7.7, T, 5.0, 3.4, .75, navy, .10); book(-1.5, 7.9, T+.75, 4.2, 2.9, .55, wine, -.12)
        book(-9.0, 2.2, T, 4.0, 5.6, .8, olive, .18); book(-8.8, 2.0, T+.8, 3.4, 4.8, .5, navy, -.08)
        # A pencil.
        yellow = mat('yellow', (.85, .42, .02), .35, coat=.4); lead = mat('lead', (.02, .02, .02), .5); bare = mat('bare', (.75, .5, .28), .7); rubber = mat('rubber', (.75, .25, .22), .8)
        u = Vector((.985, .17, 0)); q = Vector((-2.5, -6.3, T+.14))
        rod(q, q+u*4.2, .14, .14, yellow, 6); rod(q+u*4.2, q+u*4.75, .14, .035, bare); rod(q+u*4.75, q+u*4.88, .035, .003, lead); rod(q-u*.3, q, .145, .145, GOLD); rod(q-u*.6, q-u*.3, .135, .14, rubber)
        at = (3.0, 6.3, T); mug = mat('mug', (.05, .16, .13), .2, coat=1); coffee = mat('coffee', (.05, .018, .008), .06, coat=1)
        lathe([(.001, 0), (.8, 0), (.86, .08), (.86, 1.3), (.82, 1.34), (.77, 1.3), (.77, 1.0)], mug, at); lathe([(.78, 1.12), (.001, 1.12)], coffee, at); torus((3.95, 6.2, T+.7), .42, .10, mug, (math.pi/2, 0, -.1))
        coin(MD, (3.1, -5.8, T), ring=GOLD); coin(ML, (3.6, -6.6, T), ring=GOLD)

# ---- the camera ----
cam = bpy.data.cameras.new('c'); C = bpy.data.objects.new('c', cam); S.collection.objects.link(C); S.camera = C
back = Vector((0, -math.cos(ANGLE), math.sin(ANGLE)))
S.render.image_settings.file_format = 'PNG'
if scenery:
    S.render.resolution_x, S.render.resolution_y = round(WIDE*PIXELS), round(HIGH*PIXELS)
    C.location = back*DISTANCE*8; C.rotation_euler = (math.pi/2-ANGLE, 0, 0)
    cam.sensor_fit = 'HORIZONTAL'; cam.angle = 2*math.atan(WIDE/2/ZOOM)
    cam.shift_x = (WIDE/2 - (LEFT + .5))/WIDE; cam.shift_y = -(HIGH/2 - (TOP + MIDDLE))/WIDE
elif squares:
    S.render.resolution_x = S.render.resolution_y = 512
    cam.type = 'ORTHO'; cam.ortho_scale = 8; C.location = (0, 0, 20)
else:
    # One cell of a piece picture: 3 radii wide, a radius is .39 of a square,
    # and the piece stands at .68 of the height (_Sprites in board_view.dart).
    S.render.resolution_x = S.render.resolution_y = 224
    piece(int(what[5]), int(what[6])); bpy.ops.mesh.primitive_plane_add(size=6); bpy.context.object.is_shadow_catcher = True
    S.render.film_transparent = True; S.render.image_settings.color_mode = 'RGBA'
    cam.type = 'ORTHO'; cam.ortho_scale = 3*.39; cam.shift_y = .18
    C.location = back*20; C.rotation_euler = (math.pi/2-ANGLE, 0, 0)
if len(sys.argv) > 5: S.render.resolution_percentage = int(sys.argv[5])
S.render.filepath = out
bpy.ops.render.render(write_still=True)
