"""
NEUT / REACTOR — Blender procedural modelling script.

Builds the full 360-degree glossy titanium/glass reactor directly from meshes.
Blender 4.3+ recommended. Tested syntactically, but must be rendered in
Blender on a Mac with Blender installed.

Run from repository root:
  /Applications/Blender.app/Contents/MacOS/Blender --background --python Blender/build_neut_reactor.py

Outputs (ignored by Git):
  Blender/output/NeutReactor.blend
  Blender/output/NeutReactor.png
  Blender/output/NeutReactor.glb
  Blender/output/NeutReactor.usdc (when USD export is supported)

The GLB interchange export is convenient for Blender/external inspection.
For RealityKit integration, prefer a USD/USDC or USDZ export, check
material compatibility, then convert to USDZ if necessary on macOS.
"""
import bpy
import bmesh
import math
import os
from mathutils import Vector

ROOT = os.path.abspath(os.path.dirname(__file__))
OUTPUT = os.path.join(ROOT, "output")
os.makedirs(OUTPUT, exist_ok=True)

bpy.ops.object.select_all(action="SELECT")
bpy.ops.object.delete(use_global=False)

scene = bpy.context.scene
scene.render.engine = "CYCLES"
scene.cycles.samples = 128
scene.cycles.use_denoising = True
scene.render.resolution_x = 1200
scene.render.resolution_y = 1400
scene.render.resolution_percentage = 100
scene.render.image_settings.file_format = "PNG"
scene.render.film_transparent = True
scene.world.color = (0.18, 0.18, 0.18)
# Filmic-neutral contrast preserves the intense neon without clipping bright metal.
try:
    scene.view_settings.view_transform = "AgX"
    scene.view_settings.look = "AgX - Medium High Contrast"
except Exception:
    pass

def make_mat(name, color, metallic=0, roughness=0.25, transmission=0, alpha=1, emission=None, strength=0):
    m = bpy.data.materials.new(name)
    m.diffuse_color = (*color, alpha)
    m.use_nodes = True
    p = m.node_tree.nodes.get("Principled BSDF")
    p.inputs["Base Color"].default_value = (*color, 1)
    p.inputs["Metallic"].default_value = metallic
    p.inputs["Roughness"].default_value = roughness
    p.inputs["Alpha"].default_value = alpha
    p.inputs["Transmission Weight"].default_value = transmission
    if emission is not None:
        p.inputs["Emission Color"].default_value = (*emission, 1)
        p.inputs["Emission Strength"].default_value = strength
    if alpha < 1:
        m.surface_render_method = 'DITHERED'
    return m

titanium = make_mat("TITANIUM / polished brushed", (0.72, 0.75, 0.82), metallic=1, roughness=0.12)

# Very fine brushed titanium microstructure. Low amplitude prevents a noisy
# sandblasted look, while long softbox reflections remain visibly glossy.
titan_nodes = titanium.node_tree.nodes
titan_links = titanium.node_tree.links
titan_bsdf = titan_nodes.get("Principled BSDF")
noise = titan_nodes.new("ShaderNodeTexNoise")
noise.name = "Subtle brushed titanium grain"
# Anisotropic-looking micro-scratch coordinates: stretched tangential machining grain.
coord = titan_nodes.new("ShaderNodeTexCoord")
stretch = titan_nodes.new("ShaderNodeVectorMath")
stretch.operation = 'MULTIPLY'
stretch.inputs[1].default_value = (1.0, 1.0, 85.0)
titan_links.new(coord.outputs["Generated"], stretch.inputs[0])
titan_links.new(stretch.outputs["Vector"], noise.inputs["Vector"])
noise.inputs["Scale"].default_value = 22.0
noise.inputs["Detail"].default_value = 2.0
noise.inputs["Roughness"].default_value = 0.42
bump = titan_nodes.new("ShaderNodeBump")
bump.name = "Microscopic machining"
bump.inputs["Strength"].default_value = 0.055
bump.inputs["Distance"].default_value = 0.0007
titan_links.new(noise.outputs["Fac"], bump.inputs["Height"])
titan_links.new(bump.outputs["Normal"], titan_bsdf.inputs["Normal"])
if titan_bsdf.inputs.get("Coat Weight"):
    titan_bsdf.inputs["Coat Weight"].default_value = 0.20
if titan_bsdf.inputs.get("Coat Roughness"):
    titan_bsdf.inputs["Coat Roughness"].default_value = 0.10
titanium_dark = make_mat("TITANIUM / blackened", (0.13, 0.15, 0.20), metallic=0.98, roughness=0.14)
titanium_light = make_mat("TITANIUM / precision chamfer highlights", (0.88, 0.91, 0.96), metallic=1, roughness=0.055)
glass = make_mat("GLASS / clear optical containment", (0.72, 0.92, 1.0),
    roughness=0.014, transmission=0.98, alpha=1.0)
glass.node_tree.nodes.get("Principled BSDF").inputs["IOR"].default_value = 1.45
pink = make_mat("EMISSIVE / atomic magenta", (1.0, 0.0, 0.36), emission=(1, 0.005, 0.4), strength=12)
cyan = make_mat("EMISSIVE / cyan", (0.0, 0.75, 1.0), emission=(0.0, 0.92, 1.0), strength=11)
yellow = make_mat("EMISSIVE / yellow", (1.0, 0.72, 0.0), emission=(1.0, 0.82, 0.0), strength=10)
violet = make_mat("EMISSIVE / violet", (0.45, 0.09, 1.0), emission=(0.56, 0.18, 1.0), strength=9)
black = make_mat("CAUTION / carbon", (0.008, 0.008, 0.012), roughness=0.5)
hazard = make_mat("CAUTION / yellow", (1.0, 0.8, 0.0), metallic=0.1, roughness=0.24)

def assign(obj, mat):
    obj.data.materials.clear()
    obj.data.materials.append(mat)
    return obj

def bevel(obj, width=0.004, segments=1):
    """Single planar 45-degree machining chamfer, never a soft rounded fillet."""
    mod = obj.modifiers.new("Precision / 45-degree straight chamfer", "BEVEL")
    mod.width = width
    mod.segments = segments
    mod.affect = "EDGES"
    mod.limit_method = 'ANGLE'
    mod.angle_limit = math.radians(30)
    mod.loop_slide = False
    normal = obj.modifiers.new("Preserve flat face normals", "WEIGHTED_NORMAL")
    normal.keep_sharp = True

def cylinder(name, radius, depth, z, mat, verts=128, bevel_width=0.004):
    bpy.ops.mesh.primitive_cylinder_add(vertices=verts, radius=radius, depth=depth, location=(0, 0, z))
    obj = bpy.context.object
    obj.name = name
    assign(obj, mat)
    if bevel_width:
        bevel(obj, bevel_width)
    return obj

def torus(name, major, minor, z, mat, tilt=(0,0,0)):
    bpy.ops.mesh.primitive_torus_add(major_segments=128, minor_segments=16,
        location=(0,0,z), rotation=tilt, major_radius=major, minor_radius=minor)
    obj = bpy.context.object
    obj.name = name
    assign(obj, mat)
    for p in obj.data.polygons:
        p.use_smooth = True
    return obj

def sphere(name, location, radius, mat, segments=32):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=segments, ring_count=16, radius=radius, location=location)
    obj = bpy.context.object
    obj.name = name
    assign(obj, mat)
    for p in obj.data.polygons:
        p.use_smooth = True
    return obj

def cuboid(name, location, scale, mat, bevel_width=0.0015):
    bpy.ops.mesh.primitive_cube_add(size=1, location=location)
    obj = bpy.context.object
    obj.name = name
    obj.dimensions = scale
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    assign(obj, mat)
    if bevel_width: bevel(obj, bevel_width)
    return obj

# Dimensions in metres, origin at chamber centre; model is rotatable 360°.
# Base and top collar are fully closed all around, not facade meshes.
cylinder("01 / titanium top crown", 0.64, 0.20, 0.89, titanium, bevel_width=0.004)
cylinder("02 / top annular lip", 0.65, 0.045, 0.76, titanium_light)
cylinder("03 / top inner bezel", 0.50, 0.045, 0.72, titanium_dark)
cylinder("04 / bottom annular lip", 0.66, 0.06, -0.75, titanium_light)
cylinder("05 / titanium lower housing", 0.65, 0.23, -0.92, titanium, bevel_width=0.004)
cylinder("06 / base foot", 0.72, 0.07, -1.055, titanium_dark)
cylinder("07 / lower accent inset", 0.57, 0.03, -0.79, titanium_dark)
cylinder("08 / crown cap", 0.54, 0.05, 1.005, titanium_light)

# Hollow cylindrical glass shell, open interior, double-wall exterior.
bpy.ops.mesh.primitive_cylinder_add(vertices=128, radius=0.515, depth=1.48, location=(0, 0, 0))
vessel = bpy.context.object
vessel.name = "09 / optical glass vessel / hollow"
assign(vessel, glass)
# Remove the filled top/bottom caps. A closed cylinder would block the nucleus
# when viewed from above; titanium crowns already seal the assembly.
bm = bmesh.new()
bm.from_mesh(vessel.data)
cap_faces = [face for face in bm.faces if abs(face.normal.z) > 0.96]
bmesh.ops.delete(bm, geom=cap_faces, context='FACES')
bm.to_mesh(vessel.data)
bm.free()
solid = vessel.modifiers.new("Hollow optical vessel", "SOLIDIFY")
solid.thickness = 0.013
solid.offset = 0
bevel(vessel, 0.002)
for poly in vessel.data.polygons: poly.use_smooth = True

# Four fully three-dimensional titanium tie-rods.
for n in range(4):
    angle = n * math.tau / 4 + math.pi / 4
    x, y = 0.557*math.cos(angle), 0.557*math.sin(angle)
    rod = cylinder(f"10 / tension rod {n+1}", 0.021, 1.41, 0, titanium_light, 24, 0.006)
    rod.location.x, rod.location.y = x, y
    for z in (-0.75, 0.78):
        sphere(f"11 / rod socket {n+1} {z:.1f}", (x, y, z), 0.05, titanium_dark)

# True machined fasteners: flat six-sided rivet heads, metal washer,
# and a black recessed socket. They are radial and visible around ALL 360 degrees.
for ring_z in (-0.92, 0.89):
    for n in range(12):
        a = n * math.tau / 12
        radial = Vector((math.cos(a), math.sin(a), 0))
        centre = radial * 0.655 + Vector((0, 0, ring_z))
        for kind, radius, depth, inset, material, sides in [
            ("washer", 0.045, 0.009, 0.000, titanium_dark, 48),
            ("hex rivet head", 0.032, 0.022, 0.012, titanium_light, 6),
            ("socket recess", 0.013, 0.002, 0.024, black, 6)
        ]:
            bpy.ops.mesh.primitive_cylinder_add(vertices=sides, radius=radius,
                depth=depth, location=tuple(centre + radial * inset))
            obj = bpy.context.object
            obj.name = f"12 / {kind} / {'top' if ring_z > 0 else 'bottom'} / {n:02d}"
            assign(obj, material)
            obj.rotation_euler = radial.to_track_quat('Z', 'Y').to_euler()
            bevel(obj, 0.001, 1)

# Circumferential light conduits on top and bottom; truly circular 3D meshes.
torus("13 / hot pink containment ring", 0.45, 0.013, 0.66, pink)
torus("14 / cyan containment ring", 0.45, 0.011, -0.65, cyan)
torus("15 / yellow lower reactor coil", 0.39, 0.017, -0.61, yellow)

# Graphic warning bands mounted around the base circumference.
for n in range(40):
    a = n*math.tau/40
    panel = cuboid(f"16 / caution inset {n:02d}",
        (0.660*math.cos(a), 0.660*math.sin(a), -0.94),
        (0.015, 0.05, 0.075), hazard if n%2 else black, 0.0004)
    panel.rotation_euler[2] = a

# Luminous central nucleus and orbital particles.
nucleus = sphere("17 / nuclear luminous core", (0,0,0.01), 0.23, pink)
for i in range(8):
    a = i*math.tau/8
    sphere(f"18 / nucleus {i}", (0.15*math.cos(a), 0.15*math.sin(a),
        0.1*math.sin(2*a)), 0.095, (yellow, cyan, violet)[i%3])
for i, (mat, angles) in enumerate(((pink,(0.30,0.24,0)),
                                  (cyan,(0.55,-0.23,0.70)),
                                  (yellow,(0.75,0.60,1.30)))):
    torus(f"19 / nucleus orbit {i}", 0.39, 0.012, 0, mat, angles)

for i in range(8):
    a = math.tau*i/8
    sphere(f"20 / free electron {i}", (0.39*math.cos(a), 0.39*math.sin(a),
        0.49*math.sin(a+0.6)), 0.053, (yellow, cyan, pink)[i%3])

# Photographic-style studio lighting and magenta/cyan accents.
def area(name, pos, color, power, size, target=(0,0,0)):
    bpy.ops.object.light_add(type="AREA", location=pos)
    light = bpy.context.object
    light.name = name
    light.data.energy = power
    light.data.color = color
    light.data.shape = "RECTANGLE"
    light.data.size = size
    light.data.size_y = max(0.35, size * 0.18)
    direction = Vector(target) - light.location
    light.rotation_euler = direction.to_track_quat("-Z","Y").to_euler()

# Long stripboxes draw clean straight reflections in sharply chamfered metal.
area("Tall key / straight edge", (-2.8,-2.7,2.8), (0.93,0.95,1.0), 850, 3.7)
area("Right rim / straight edge", (3.0,2.3,1.8), (1.0,0.76,0.91), 780, 3.2)
area("Cyan glass rim", (2.3,-1.7,-0.25), (0.40,0.95,1.0), 500, 1.7)
area("Upper metallic chamfer", (-0.8,2.8,3.5), (1,1,1), 650, 2.6)
area("Rear separation", (0.3,3.0,0.8), (1.0,0.96,0.9), 450, 2.0)

bpy.ops.object.camera_add(location=(3.3,-4.5,2.35))
camera = bpy.context.object
camera.name = "Studio view / 3-4"
direction = Vector((0,0,-0.03))-camera.location
camera.rotation_euler = direction.to_track_quat("-Z","Y").to_euler()
camera.data.type = "ORTHO"
camera.data.ortho_scale = 3.1
scene.camera = camera

# Save complete native edit-ready Blender project before export.
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUTPUT,"NeutReactor.blend"))
scene.render.filepath = os.path.join(OUTPUT,"NeutReactor.png")
bpy.ops.render.render(write_still=True)

# Export only actual reactor meshes. Blender camera and studio lights remain in
# the editable .blend and PNG render, but must not be embedded in the iOS asset.
bpy.ops.object.select_all(action="DESELECT")
for obj in bpy.data.objects:
    if obj.type == "MESH":
        obj.select_set(True)
if bpy.context.view_layer.objects.active and bpy.context.view_layer.objects.active.type != "MESH":
    bpy.context.view_layer.objects.active = None
for obj in bpy.context.selected_objects:
    bpy.context.view_layer.objects.active = obj
    break

# Interchange model. Materials may need conversion on Apple platforms.
try:
    bpy.ops.export_scene.gltf(
        filepath=os.path.join(OUTPUT,"NeutReactor.glb"),
        export_format='GLB', export_apply=True, export_selected=True
    )
    print("GLB export completed")
except Exception as error:
    print("GLB export failed:", error)

# USD support varies by Blender version/build.
try:
    bpy.ops.wm.usd_export(
        filepath=os.path.join(OUTPUT,"NeutReactor.usdc"),
        selected_objects_only=True
    )
    print("USD export completed")
except Exception as error:
    print("USD export not supported in this Blender build:", error)

print("Neut reactor outputs:", OUTPUT)
