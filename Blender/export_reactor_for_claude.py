"""
Mobile delivery contract for Neut's Claude game:
  Reactor.usdz; 1 m tall; Y-up; base centre (0,0,0); front +Z;
  exact Xform part names CapTop, CapBottom, Glass, Nucleus,
  GlowRing, Base, and empty Orbit. No lights/cameras/particles/animation.
  <= 49,999 triangles, <= 2048px textures, < 15 MB.
Run after build_neut_reactor.py:
  Blender --background --python Blender/export_reactor_for_claude.py
Works from the current generated .blend and writes output/Reactor.usdz.
The source .blend / studio render are not altered.
"""
import bpy
import json
import math
import os
import zipfile
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__))
OUTPUT = os.path.join(HERE, "output")
SOURCE = os.path.join(OUTPUT, "NeutReactor.blend")
USDZ = os.path.join(OUTPUT, "Reactor.usdz")
MANIFEST = os.path.join(OUTPUT, "Reactor.manifest.json")
MAX_TRIANGLES = 49999
MAX_BYTES = 15 * 1024 * 1024

if not os.path.exists(SOURCE):
    raise RuntimeError("Missing Blender/output/NeutReactor.blend; run build_neut_reactor.py first")
bpy.ops.wm.open_mainfile(filepath=SOURCE)

# Export a dedicated scene with ONLY geometry, materials and animatable part groups.
source = [obj for obj in bpy.data.objects if obj.type == "MESH"]
if not source:
    raise RuntimeError("Source .blend contains no meshes")

def group_for(name):
    if name.startswith(("01 /", "02 /", "03 /", "08 /")):
        return "CapTop"
    if name.startswith(("04 /", "07 /")):
        return "CapBottom"
    if name.startswith(("05 /", "06 /", "10 /", "11 /")):
        return "Base"
    if name.startswith("12 /"):
        return "CapTop" if "/ top /" in name else "Base"
    if name.startswith("09 /"):
        return "Glass"
    if name.startswith("17 /"):
        return "Nucleus"
    if name.startswith(("13 /", "14 /", "15 /", "19 /")):
        return "GlowRing"
    # Sub-particles are deliberately excluded; Claude creates them at runtime.
    return None

selected = [(obj, group_for(obj.name)) for obj in source]
selected = [(obj, group) for obj, group in selected if group]
if not selected:
    raise RuntimeError("No matching reactor parts found in source model")

deps = bpy.context.evaluated_depsgraph_get()
min_source_z = float("inf")
max_source_z = float("-inf")
for obj, group in selected:
    ev = obj.evaluated_get(deps)
    mesh = ev.to_mesh()
    try:
        for vertex in mesh.vertices:
            z = (obj.matrix_world @ vertex.co).z
            min_source_z = min(min_source_z, z)
            max_source_z = max(max_source_z, z)
    finally:
        ev.to_mesh_clear()
if not math.isfinite(min_source_z) or max_source_z <= min_source_z:
    raise RuntimeError("Invalid source geometry bounds")
scale = 1.0 / (max_source_z - min_source_z)

# Delete source objects and retain a detached snapshot of their evaluated
# triangulated meshes with world transforms. This prevents exporting cameras,
# studio lights, modifier stacks, Cycles nodes and unintended geometry.
snapshots = []
for obj, group in selected:
    ev = obj.evaluated_get(deps)
    mesh = bpy.data.meshes.new_from_object(ev, preserve_all_data_layers=True, depsgraph=deps)
    snapshots.append((obj.name, group, mesh, obj.matrix_world.copy()))

bpy.ops.object.select_all(action="SELECT")
bpy.ops.object.delete(use_global=False)

def material(name, color, metallic=0, roughness=0.3,
             emission=None, alpha=1.0, transmission=0.0):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    m.diffuse_color = (*color, alpha)
    p = m.node_tree.nodes.get("Principled BSDF")
    p.inputs["Base Color"].default_value = (*color, 1)
    p.inputs["Metallic"].default_value = metallic
    p.inputs["Roughness"].default_value = roughness
    p.inputs["Alpha"].default_value = alpha
    p.inputs["Transmission Weight"].default_value = transmission
    if emission:
        p.inputs["Emission Color"].default_value = (*emission, 1)
        p.inputs["Emission Strength"].default_value = 1.0
    if alpha < 1:
        m.surface_render_method = "DITHERED"
    return m

# Simple USD Preview Surface-compatible input values only. Blender-only
# procedural nodes are intentionally not used in the mobile asset.
titanium = material("Titanium_PBR", (0.67, 0.73, 0.81), metallic=1, roughness=0.3)
titanium_light = material("Titanium_Edge_PBR", (0.81, 0.86, 0.92), metallic=1, roughness=0.21)
titanium_dark = material("Titanium_Dark_PBR", (0.17, 0.21, 0.29), metallic=1, roughness=0.35)
glass = material("Glass_Controllable", (0.69, 0.89, 1.0),
                 metallic=0, roughness=0.05, alpha=0.15, transmission=0.85)
nucleus = material("Nucleus_Emission", (0.95, 0.12, 0.62),
                   emission=(0.95, 0.12, 0.62))
glow = material("GlowRing_Emission", (0.99, 0.24, 0.88),
                emission=(0.99, 0.24, 0.88))
black = material("Rivet_Recess", (0.018, 0.022, 0.032), metallic=0.15, roughness=0.45)

# Explicit 512x128 PNG texture for warning stripes on the circumference.
# Using a single image map avoids dozens of independent warning geometry meshes.
w, h = 512, 128
pixels = [0.0] * (w * h * 4)
for y in range(h):
    for x in range(w):
        stripe = ((x + y // 2) // 22) % 2
        rgb = (0.99, 0.79, 0.015) if stripe else (0.01, 0.012, 0.018)
        index = 4 * (y*w + x)
        pixels[index:index+4] = (*rgb, 1.0)
image = bpy.data.images.new("HazardStripes_512", width=w, height=h, alpha=True)
image.pixels.foreach_set(pixels)
image.filepath_raw = os.path.join(OUTPUT, "HazardStripes.png")
image.file_format = "PNG"
image.save()
hazard = material("Hazard_Stripe_Texture", (1, 1, 1), roughness=0.3)
node = hazard.node_tree.nodes.new("ShaderNodeTexImage")
node.image = image
hazard.node_tree.links.new(node.outputs["Color"],
                           hazard.node_tree.nodes.get("Principled BSDF").inputs["Base Color"])

# Source geometry remains Z-up; Blender exporter writes Y-up USD.
parts = {}
for group in ("CapTop", "CapBottom", "Glass", "Nucleus", "GlowRing", "Base", "Orbit"):
    empty = bpy.data.objects.new(group, None)
    bpy.context.collection.objects.link(empty)
    empty.empty_display_type = 'PLAIN_AXES'
    empty.empty_display_size = 0.05
    empty.location = (0, 0, 0)
    parts[group] = empty

def choose_material(name, group):
    if group == "Glass":
        return glass
    if group == "Nucleus":
        return nucleus
    if group == "GlowRing":
        return glow
    if "socket recess" in name:
        return black
    if "blackened" in name or "washer" in name or "inner bezel" in name or "foot" in name:
        return titanium_dark
    if "mirror" in name or "lip" in name or "rivet head" in name or "hex" in name:
        return titanium_light
    return titanium

total_triangles = 0
triangle_by_part = {}
for name, group, mesh, world in snapshots:
    # Bake object transforms and 1m scale; exporter rotates Z-up to Y-up.
    for vertex in mesh.vertices:
        worldpoint = world @ vertex.co
        vertex.co = Vector((worldpoint.x * scale,
            worldpoint.y * scale, (worldpoint.z - min_source_z) * scale))
    # Drop inherited material slots, including procedural Blender nodes.
    mesh.materials.clear()
    mesh.materials.append(choose_material(name, group))
    for polygon in mesh.polygons:
        polygon.material_index = 0
    mesh.update()
    obj = bpy.data.objects.new(name.replace(" / ", "_"), mesh)
    bpy.context.collection.objects.link(obj)
    obj.parent = parts[group]
    triangles = sum(max(0, len(poly.vertices) - 2) for poly in mesh.polygons)
    total_triangles += triangles
    triangle_by_part[name] = triangles

# A continuous 360-degree hazard stripe sleeve, with UV across the
# cylinder and 512 x 128 texture. Also Y-up and metre-scaled.
segments = 96
top_y = (-0.90 - min_source_z) * scale
bottom_y = (-0.98 - min_source_z) * scale
radius = 0.662 * scale
verts = []
faces = []
for i in range(segments):
    angle = math.tau*i/segments
    x, y = radius*math.cos(angle), radius*math.sin(angle)
    verts.extend(((x, y, bottom_y), (x, y, top_y)))
for i in range(segments):
    k = (i+1) % segments
    faces.append((2*i, 2*k, 2*k+1, 2*i+1))
mesh = bpy.data.meshes.new("HazardStripeSleeveMesh")
mesh.from_pydata(verts, [], faces)
mesh.update()
uvs = mesh.uv_layers.new(name="UVMap")
for poly in mesh.polygons:
    i = poly.index
    u0, u1 = i / segments, (i+1) / segments
    for loop_index, uv in zip(poly.loop_indices,
                              ((u0,0), (u1,0), (u1,1), (u0,1))):
        uvs.data[loop_index].uv = uv
mesh.materials.append(hazard)
stripe_obj = bpy.data.objects.new("HazardStripeTexture", mesh)
bpy.context.collection.objects.link(stripe_obj)
stripe_obj.parent = parts["Base"]
total_triangles += len(faces)*2

if total_triangles >= MAX_TRIANGLES:
    offenders = sorted(triangle_by_part.items(), key=lambda item: -item[1])[:10]
    raise RuntimeError(
        f"{total_triangles} triangles exceeds the iPhone/Apple TV contract "
        f"of < {MAX_TRIANGLES+1}. Largest meshes: {offenders}. "
        "Regenerate NeutReactor.blend with the latest low-poly orbit tubes.")

# Selection includes named groups and meshes, *not* lights/cameras.
bpy.ops.object.select_all(action="DESELECT")
for obj in bpy.data.objects:
    if obj.type in {'MESH', 'EMPTY'}:
        obj.select_set(True)
# No animation, custom scene lighting or camera exported.
bpy.context.scene.unit_settings.system = 'METRIC'
bpy.context.scene.unit_settings.scale_length = 1.0

# Blender USD exporter recognizes .usdz and packages embedded PNG dependencies.
export_args = {
    "filepath": USDZ,
    "selected_objects_only": True,
    "export_animation": False,
    "export_lights": False,
    "export_cameras": False,
    "export_materials": True,
    "export_uvmaps": True,
    "generate_preview_surface": True,
    "convert_orientation": True,
    "export_global_up_selection": "Y",
    "export_global_forward_selection": "Z",
    "convert_scene_units": "METERS",
    "meters_per_unit": 1.0,
    "export_textures": True,
}
available = set(bpy.ops.wm.usd_export.get_rna_type().properties.keys())
export_args = {key: value for key, value in export_args.items() if key in available}
if "convert_orientation" not in available:
    raise RuntimeError("Blender version cannot guarantee Y-up USDZ export")
bpy.ops.wm.usd_export(**export_args)
if not os.path.isfile(USDZ):
    raise RuntimeError("Blender USDZ export did not create Reactor.usdz")
size = os.path.getsize(USDZ)
if size >= MAX_BYTES:
    raise RuntimeError(f"Reactor.usdz is {size} bytes, above 15 MB limit")
if not zipfile.is_zipfile(USDZ):
    raise RuntimeError("Output Reactor.usdz is not a valid USDZ zip archive")

# Validate actual USDZ prim hierarchy and axis metadata, not just the
# pre-export Blender object list. These stage checks are authoritative.
from pxr import Usd, UsdGeom
stage = Usd.Stage.Open(USDZ)
if stage is None:
    raise RuntimeError("USD stage cannot be opened from Reactor.usdz")
stage_up = UsdGeom.GetStageUpAxis(stage)
if str(stage_up) != "Y":
    raise RuntimeError(f"USDZ stage up axis must be Y, got {stage_up!s}")
prim_names = {prim.GetName() for prim in stage.Traverse()}
required = {"CapTop", "CapBottom", "Glass", "Nucleus",
            "GlowRing", "Base", "Orbit"}
missing = required - prim_names
if missing:
    raise RuntimeError(f"USDZ missing named Xform groups: {sorted(missing)}")
for prim in stage.Traverse():
    if prim.GetTypeName() in {"Camera", "DistantLight", "SphereLight",
                              "RectLight", "DiskLight", "DomeLight"}:
        raise RuntimeError(f"Unexpected camera or lighting primitive: {prim.GetPath()}")
with zipfile.ZipFile(USDZ, "r") as pack:
    entries = pack.namelist()
    if not any("HazardStripes" in entry and entry.endswith(".png")
               for entry in entries):
        raise RuntimeError("USDZ did not package its hazard stripe PNG texture")

report = {
    "file": "Reactor.usdz",
    "height_metres": 1.0,
    "up_axis": "+Y",
    "front_axis": "+Z",
    "base_center": [0,0,0],
    "object_transforms": "baked scale=1 rotation=0",
    "named_parts": sorted(required),
    "usd_stage_up_axis": str(stage_up),
    "triangles": total_triangles,
    "max_triangles_exclusive": 50000,
    "texture_files": ["HazardStripes.png"],
    "texture_dimensions": [w, h],
    "file_bytes": size,
    "max_bytes_exclusive": MAX_BYTES,
    "contains_cameras_lights_or_animation": False,
    "notes": "Requires visual and hierarchy verification in Reality Converter."
}
with open(MANIFEST, "w", encoding="utf-8") as handle:
    json.dump(report, handle, indent=2)
print("VALIDATED Reactor.usdz:", json.dumps(report, indent=2))
