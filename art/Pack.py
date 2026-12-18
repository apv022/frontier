"""Bake GLB face materials to vertex pigment for one draw per part, retaining original sources."""
import bpy,sys
from pathlib import Path
base=Path(__file__).resolve().parent
for name in sys.argv[sys.argv.index('--')+1:]:
 bpy.ops.wm.open_mainfile(filepath=str(base/(name+'.blend')))
 for o in list(bpy.context.scene.objects):
  if o.type!='MESH':continue
  m=o.data
  col=m.color_attributes.new(name='Pigment',type='BYTE_COLOR',domain='CORNER')
  colors=[list(a.diffuse_color) for a in m.materials]
  for p in m.polygons:
   c=colors[p.material_index]
   for n in p.loop_indices:col.data[n].color=c
  m.materials.clear()
 bpy.ops.export_scene.gltf(filepath=str(base.parent/'game'/'models'/(name+'.glb')),export_format='GLB',export_apply=True,export_cameras=False,export_lights=False,export_yup=True,export_materials='NONE',export_vertex_color='ACTIVE',export_active_vertex_color_when_no_material=True)
