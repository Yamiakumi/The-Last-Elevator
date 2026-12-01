"""Original revolved prop profiles. Distances are in studs; Z is up in Blender."""
import bpy
from math import cos, sin, tau
from pathlib import Path

out = Path(__file__).resolve().parent
palette = [(0.09, .14, .16), (.85, .56, .21), (.92, .81, .55), (.16, .57, .47)]
profiles = {
    "PantryTin": [(0,1.85,0),(.12,1.96,1),(.26,1.85,1),(.44,1.8,2),(3.3,1.8,3),(3.52,1.8,2),(3.65,1.94,1),(3.78,1.94,1),(3.78,1.72,1),(3.7,1.68,0)],
    "MeridianLantern": [(0,.38,0),(.18,.55,1),(.31,.49,1),(.49,.38,0),(1.85,.54,2),(2.06,.65,1),(2.2,.54,1),(2.34,.32,0),(2.52,.15,1)],
    "SeleneReceiver": [(0,.75,0),(.15,.81,1),(.28,.51,0),(.76,.45,0),(.87,.64,1),(1.0,.64,1),(1.13,.34,0),(1.55,.27,2),(1.74,.14,2)]
}
for name, rings in profiles.items():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    n = 12 if name == "MeridianLantern" else 32
    verts = [(r*cos(tau*i/n), r*sin(tau*i/n), z) for z,r,_ in rings for i in range(n)]
    faces = [tuple(reversed(range(n)))]
    for j in range(len(rings)-1):
        for i in range(n):
            a=j*n+i
            b=j*n+(i+1)%n
            faces.append((a,b,b+n,a+n))
    faces.append(tuple(range(len(verts)-n,len(verts))))
    mesh=bpy.data.meshes.new(name)
    mesh.from_pydata(verts,[],faces)
    mesh.update()
    obj=bpy.data.objects.new(name,mesh)
    bpy.context.collection.objects.link(obj)
    for idx,col in enumerate(palette):
        mat=bpy.data.materials.new(["Enamel","Brass","Opal","Jade"][idx])
        mat.diffuse_color=(*col,1)
        mesh.materials.append(mat)
    for poly in list(mesh.polygons)[1:-1]:
        poly.material_index=rings[1+(poly.index-1)//n][2]
    bpy.ops.wm.save_as_mainfile(filepath=str(out/(name+".blend")))
    bpy.ops.export_scene.gltf(filepath=str(out/(name+".glb")),export_format="GLB")
