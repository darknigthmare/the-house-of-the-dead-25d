"""Modelling helpers for the props of the rail shooter.

Everything is written in game axes (Y up, front toward +Z, metres). A Model
collects parts, each with the name of a scenery_kit.gd material; save() welds
them, bakes ambient occlusion and edge wear into the vertex colours and writes
a GLB. Needs `pip install bpy scikit-image` (Blender 5.3, Python 3.13).
"""
import math
import random
from pathlib import Path

import bpy  # first: it provides bmesh and mathutils
import bmesh
import numpy as np
from mathutils import Matrix, Vector
from mathutils.bvhtree import BVHTree
from skimage import measure

OUT = Path(__file__).resolve().parents[2] / "assets" / "models"


def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def turn(rx=0.0, ry=0.0, rz=0.0):
    return (Matrix.Rotation(math.radians(ry), 4, "Y") @ Matrix.Rotation(math.radians(rx), 4, "X") @ Matrix.Rotation(math.radians(rz), 4, "Z"))


def at(x=0.0, y=0.0, z=0.0, rx=0.0, ry=0.0, rz=0.0, s=1.0):
    scale = Matrix.Diagonal((*((s, s, s) if np.isscalar(s) else s), 1.0))
    return Matrix.Translation((x, y, z)) @ turn(rx, ry, rz) @ scale


class Model:
    # Below 1, round parts and bevels get fewer sides: for things seen from afar.
    detail = 1.0

    def fewer(self, count, least):
        return count if count <= least else max(least, round(count * self.detail))

    def __init__(self, name):
        reset()
        self.name = name
        self.parts = []
        self.frame = Matrix.Identity(4)

    # --- Parts -------------------------------------------------------------

    def add(self, material, verts, faces, m=None, bevel=0.0, segments=2, subsurf=0, smooth=40.0, cuts=(), solid=0.0, displace=None):
        segments = self.fewer(segments, 1)
        mesh = bpy.data.meshes.new(material)
        mesh.from_pydata([tuple(map(float, v)) for v in verts], [], [tuple(map(int, f)) for f in faces])
        obj = bpy.data.objects.new(material, mesh)
        bpy.context.scene.collection.objects.link(obj)
        bm = bmesh.new()
        bm.from_mesh(mesh)
        bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-6)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        bm.to_mesh(mesh)
        bm.free()
        helpers = []
        if solid:
            mod = obj.modifiers.new("solid", "SOLIDIFY")
            mod.thickness = solid
        for cut in cuts:
            other = self.temporary(*cut)
            helpers.append(other)
            mod = obj.modifiers.new("cut", "BOOLEAN")
            mod.operation = "DIFFERENCE"
            mod.solver = "EXACT"
            mod.object = other
        if subsurf:
            mod = obj.modifiers.new("subsurf", "SUBSURF")
            mod.levels = subsurf
        if bevel:
            mod = obj.modifiers.new("bevel", "BEVEL")
            mod.width = bevel
            mod.segments = segments
            mod.limit_method = "ANGLE"
            mod.angle_limit = math.radians(28)
            mod.harden_normals = False
        done = bpy.data.meshes.new_from_object(obj.evaluated_get(bpy.context.evaluated_depsgraph_get()))
        for helper in helpers:
            bpy.data.objects.remove(helper)
        bpy.data.objects.remove(obj)
        if displace:
            for v in done.vertices:
                v.co += Vector(displace(v.co, v.normal))
        done.transform(self.frame @ (m or Matrix.Identity(4)))
        if (self.frame @ (m or Matrix.Identity(4))).determinant() < 0:
            done.flip_normals()
        for p in done.polygons:
            p.use_smooth = True
        done.set_sharp_from_angle(angle=math.radians(smooth))
        self.parts.append((material, done))

    def temporary(self, verts, faces):
        mesh = bpy.data.meshes.new("cut")
        mesh.from_pydata([tuple(map(float, v)) for v in verts], [], faces)
        bm = bmesh.new()
        bm.from_mesh(mesh)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        bm.to_mesh(mesh)
        bm.free()
        obj = bpy.data.objects.new("cut", mesh)
        bpy.context.scene.collection.objects.link(obj)
        return obj

    def box(self, material, centre, size, m=None, bevel=None, **more):
        verts, faces = box(centre, size)
        width = min(0.012, min(size) * 0.2) if bevel is None else bevel
        if self.detail < 1.0 and max(size) < 0.07:
            width = 0.0
        self.add(material, verts, faces, m, bevel=width, **more)

    def slab(self, material, outline, x0, x1, m=None, bevel=0.0, **more):
        """Outline in the (z, y) plane, extruded along X."""
        self.add(material, *slab(outline, x0, x1), m, bevel=bevel, **more)

    def rod(self, material, a, b, r0, r1=None, sides=20, bevel=0.0, m=None, **more):
        self.add(material, *rod(a, b, r0, r1, self.fewer(sides, 8)), m, bevel=bevel, **more)

    def lathe(self, material, profile, m=None, sides=32, smooth=35.0, wobble=None, **more):
        """Profile of (radius, height) turned around Y; wobble(angle, y) scales the radius."""
        sides = self.fewer(sides, 8)
        verts, faces = [], []
        for r, y in profile:
            for k in range(sides):
                a = math.tau * k / sides
                f = wobble(a, y) if wobble else 1.0
                verts.append((r * f * math.sin(a), y, r * f * math.cos(a)))
        rows = len(profile)
        for j in range(rows - 1):
            for k in range(sides):
                n = (k + 1) % sides
                faces.append((j * sides + k, j * sides + n, (j + 1) * sides + n, (j + 1) * sides + k))
        for j in (0, rows - 1):
            if profile[j][0] > 0.002:
                faces.append(tuple(j * sides + k for k in range(sides)))
        self.add(material, verts, faces, m, smooth=smooth, **more)

    def loft(self, material, rings, m=None, caps=True, closed=True, smooth=60.0, **more):
        verts = [p for ring in rings for p in ring]
        n = len(rings[0])
        faces = []
        for j in range(len(rings) - 1):
            for k in range(n if closed else n - 1):
                o = (k + 1) % n
                faces.append((j * n + k, j * n + o, (j + 1) * n + o, (j + 1) * n + k))
        if caps:
            faces.append(tuple(range(n)))
            faces.append(tuple((len(rings) - 1) * n + k for k in range(n)))
        self.add(material, verts, faces, m, smooth=smooth, **more)

    def tube(self, material, points, radii, sides=10, steps=6, m=None, wobble=0.0, seed=0, flat=1.0, **more):
        """Round bar along a smooth curve through the points."""
        sides = self.fewer(sides, 5)
        path, sizes = curve(points, radii, self.fewer(steps, 1))
        rings, frame = [], None
        rnd = random.Random(seed)
        for i, p in enumerate(path):
            along = (path[min(i + 1, len(path) - 1)] - path[max(i - 1, 0)]).normalized()
            if frame is None:
                frame = along.orthogonal().normalized()
            frame = (frame - along * frame.dot(along)).normalized()
            side = along.cross(frame)
            ring = []
            for k in range(sides):
                a = math.tau * k / sides
                r = sizes[i] * (1.0 + (rnd.random() - 0.5) * wobble)
                ring.append(p + frame * math.cos(a) * r + side * math.sin(a) * r * flat)
            rings.append(ring)
        self.loft(material, rings, m, **more)

    def field(self, material, distance, low, high, cell, m=None, triangles=0, smooth=180.0):
        """Surface where distance(x, y, z) crosses zero."""
        axes = [np.arange(l - cell * 2, h + cell * 3, cell, dtype=np.float32) for l, h in zip(low, high)]
        grid = np.meshgrid(*axes, indexing="ij")
        verts, faces, _, _ = measure.marching_cubes(distance(*grid), 0.0)
        verts = verts * cell + np.array([a[0] for a in axes])
        mesh = bpy.data.meshes.new(material)
        mesh.from_pydata(verts.tolist(), [], faces.tolist())
        obj = bpy.data.objects.new(material, mesh)
        bpy.context.scene.collection.objects.link(obj)
        triangles = int(triangles * self.detail)
        if triangles and len(faces) > triangles:
            mod = obj.modifiers.new("less", "DECIMATE")
            mod.ratio = triangles / len(faces)
        done = bpy.data.meshes.new_from_object(obj.evaluated_get(bpy.context.evaluated_depsgraph_get()))
        bpy.data.objects.remove(obj)
        bm = bmesh.new()
        bm.from_mesh(done)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        bm.to_mesh(done)
        bm.free()
        done.transform(self.frame @ (m or Matrix.Identity(4)))
        for p in done.polygons:
            p.use_smooth = True
        if smooth < 179:
            done.set_sharp_from_angle(angle=math.radians(smooth))
        self.parts.append((material, done))

    # --- Output ------------------------------------------------------------

    def save(self, reach=0.35, ground=True, wear=1.0):
        names = sorted({material for material, _ in self.parts})
        whole = bmesh.new()
        for material, mesh in self.parts:
            for p in mesh.polygons:
                p.material_index = names.index(material)
            whole.from_mesh(mesh)
        mesh = bpy.data.meshes.new(self.name)
        bmesh.ops.triangulate(whole, faces=whole.faces)
        for name in names:
            mesh.materials.append(bpy.data.materials.new(name))
        whole.to_mesh(mesh)
        whole.free()
        self._bake(mesh, reach, ground, wear)
        obj = bpy.data.objects.new(self.name, mesh)
        bpy.context.scene.collection.objects.link(obj)
        OUT.mkdir(parents=True, exist_ok=True)
        bpy.ops.export_scene.gltf(
            filepath=str(OUT / f"{self.name}.glb"), export_format="GLB", export_yup=False, export_apply=False,
            export_texcoords=False, export_vertex_color="ACTIVE", export_all_vertex_colors=False,
            export_materials="EXPORT", export_animations=False, export_skins=False, export_morph=False)
        print(f"MODEL {self.name}: {len(mesh.polygons)} triangles, {len(names)} materials", flush=True)

    @staticmethod
    def _bake(mesh, reach, ground, wear):
        """Red: ambient occlusion. Green: 1 on flats, lower on worn convex edges."""
        count = len(mesh.vertices)
        tree = BVHTree.FromPolygons([v.co for v in mesh.vertices], [p.vertices for p in mesh.polygons])
        rnd = random.Random(4)
        rays = []
        for _ in range(20):
            z = math.sqrt(rnd.random())
            a = rnd.random() * math.tau
            r = math.sqrt(1.0 - z * z)
            rays.append((r * math.cos(a), r * math.sin(a), z))
        shade = [1.0] * count
        for v in mesh.vertices:
            n = v.normal
            if n.length < 0.1:
                continue
            u = n.orthogonal().normalized()
            w = n.cross(u)
            start = v.co + n * reach * 0.012
            blocked = 0.0
            for a, b, c in rays:
                way = u * a + w * b + n * c
                _, _, _, far = tree.ray_cast(start, way, reach)
                if far is not None:
                    blocked += 1.0 - far / reach * 0.7
                elif ground and way.y < -0.05 and start.y / -way.y < reach:
                    blocked += 0.8
            shade[v.index] = max(0.12, 1.0 - blocked / len(rays) * 1.15)
        bend = np.zeros(count)
        links = np.zeros(count)
        for e in mesh.edges:
            a, b = (mesh.vertices[i] for i in e.vertices)
            way = a.co - b.co
            if way.length > 1e-6:
                way.normalize()
                bend[a.index] += a.normal.dot(way)
                bend[b.index] -= b.normal.dot(way)
                links[a.index] += 1
                links[b.index] += 1
        bend = bend / np.maximum(links, 1)
        worn = np.clip((bend - 0.10) / 0.30, 0.0, 1.0) * wear
        colors = mesh.color_attributes.new("Color", "FLOAT_COLOR", "POINT")
        for i in range(count):
            colors.data[i].color = (shade[i], 1.0 - worn[i], 1.0, 1.0)
        mesh.color_attributes.active_color = colors


# --- Raw geometry ------------------------------------------------------------

def box(centre, size):
    c, h = np.array(centre, float), np.array(size, float) * 0.5
    verts = [c + h * np.array(s) for s in ((-1, -1, -1), (1, -1, -1), (1, 1, -1), (-1, 1, -1), (-1, -1, 1), (1, -1, 1), (1, 1, 1), (-1, 1, 1))]
    return verts, [(0, 3, 2, 1), (4, 5, 6, 7), (0, 1, 5, 4), (2, 3, 7, 6), (1, 2, 6, 5), (0, 4, 7, 3)]


def slab(outline, x0, x1):
    n = len(outline)
    verts = [(x0, y, z) for z, y in outline] + [(x1, y, z) for z, y in outline]
    faces = [tuple(range(n)), tuple(range(2 * n - 1, n - 1, -1))]
    faces += [(k, (k + 1) % n, n + (k + 1) % n, n + k) for k in range(n)]
    return verts, faces


def rod(a, b, r0, r1=None, sides=20):
    r1 = r0 if r1 is None else r1
    a, b = Vector(a), Vector(b)
    along = (b - a).normalized()
    u = along.orthogonal().normalized()
    w = along.cross(u)
    verts = [p + (u * math.cos(math.tau * k / sides) + w * math.sin(math.tau * k / sides)) * r for p, r in ((a, r0), (b, r1)) for k in range(sides)]
    faces = [tuple(range(sides)), tuple(range(2 * sides - 1, sides - 1, -1))]
    faces += [(k, (k + 1) % sides, sides + (k + 1) % sides, sides + k) for k in range(sides)]
    return verts, faces


def curve(points, radii, steps):
    """Catmull-Rom through the points, with the radii following."""
    pts = [Vector(p) for p in points]
    if np.isscalar(radii):
        radii = [radii] * len(pts)
    path, sizes = [], []
    for i in range(len(pts) - 1):
        p0, p1, p2, p3 = pts[max(i - 1, 0)], pts[i], pts[i + 1], pts[min(i + 2, len(pts) - 1)]
        for s in range(steps):
            t = s / steps
            path.append(((p1 * 2) + (p2 - p0) * t + (p0 * 2 - p1 * 5 + p2 * 4 - p3) * t * t + (p1 * 3 - p0 - p2 * 3 + p3) * t ** 3) * 0.5)
            sizes.append(radii[i] + (radii[i + 1] - radii[i]) * t)
    path.append(pts[-1])
    sizes.append(radii[-1])
    return path, sizes


def oval(centre, wide, deep, power=2.6, count=20, tilt=0.0):
    """Horizontal squared circle, tilted around X: a section for grips and stocks."""
    out = []
    for k in range(count):
        a = math.tau * k / count
        c, s = math.cos(a), math.sin(a)
        x = wide * math.copysign(abs(c) ** (2 / power), c)
        z = deep * math.copysign(abs(s) ** (2 / power), s)
        out.append(Vector(centre) + Vector((x, -z * math.sin(math.radians(tilt)), z * math.cos(math.radians(tilt)))))
    return out


# --- Distance fields (numpy) ---------------------------------------------------

def d_capsule(x, y, z, a, b, r0, r1=None):
    r1 = r0 if r1 is None else r1
    ax, ay, az = a
    bx, by, bz = b[0] - ax, b[1] - ay, b[2] - az
    t = np.clip(((x - ax) * bx + (y - ay) * by + (z - az) * bz) / (bx * bx + by * by + bz * bz + 1e-9), 0, 1)
    return np.sqrt((x - ax - bx * t) ** 2 + (y - ay - by * t) ** 2 + (z - az - bz * t) ** 2) - (r0 + (r1 - r0) * t)


def d_ellipsoid(x, y, z, c, r):
    k = np.sqrt(((x - c[0]) / r[0]) ** 2 + ((y - c[1]) / r[1]) ** 2 + ((z - c[2]) / r[2]) ** 2)
    return (k - 1.0) * min(r)


def d_path(x, y, z, points, radii, steps=5):
    path, sizes = curve(points, radii, steps)
    out = None
    for i in range(len(path) - 1):
        d = d_capsule(x, y, z, path[i], path[i + 1], sizes[i], sizes[i + 1])
        out = d if out is None else np.minimum(out, d)
    return out


def blend(a, b, k):
    h = np.clip(0.5 + 0.5 * (b - a) / k, 0, 1)
    return b * (1 - h) + a * h - k * h * (1 - h)


def noise(x, y, z, scale, seed=0):
    """Smooth value noise, about -1..1."""
    r = np.random.default_rng(seed).random((16, 16, 16)).astype(np.float32)
    x, y, z = x * scale + 100.0, y * scale + 100.0, z * scale + 100.0
    xi, yi, zi = np.floor(x).astype(int), np.floor(y).astype(int), np.floor(z).astype(int)
    fx, fy, fz = (v - i for v, i in ((x, xi), (y, yi), (z, zi)))
    fx, fy, fz = (f * f * (3 - 2 * f) for f in (fx, fy, fz))
    out = 0
    for i in (0, 1):
        for j in (0, 1):
            for k in (0, 1):
                w = (fx if i else 1 - fx) * (fy if j else 1 - fy) * (fz if k else 1 - fz)
                out = out + w * r[(xi + i) % 16, (yi + j) % 16, (zi + k) % 16]
    return out * 2 - 1
