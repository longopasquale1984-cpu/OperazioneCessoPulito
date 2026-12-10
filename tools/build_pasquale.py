import bpy, math, os
from mathutils import Vector, Matrix
bpy.ops.object.select_all(action='SELECT'); bpy.ops.object.delete(use_global=False)
for d in bpy.data.materials: bpy.data.materials.remove(d)
# Clear

def mat(name, color, rough=.78, metallic=0):
 m=bpy.data.materials.new(name); m.diffuse_color=(*color,1); m.use_nodes=True
 p=m.node_tree.nodes.get('Principled BSDF'); p.inputs['Base Color'].default_value=(*color,1); p.inputs['Roughness'].default_value=rough; p.inputs['Metallic'].default_value=metallic
 return m
skin=mat('Sun warmed skin',(0.55,.29,.19),.73); skinlit=mat('Face warm highlights',(.64,.36,.25),.72); skinshade=mat('Skin shadow',(.35,.17,.13),.8)
beard=mat('Salt pepper beard',(.19,.16,.14),.88); beard2=mat('Beard silver strands',(.40,.36,.31),.9); black=mat('Black cotton tank',(.018,.022,.03),.93); black2=mat('Tank stitching',(.08,.075,.07),.88)
pants=mat('Charcoal cargo fabric',(.12,.15,.17),.92); pants2=mat('Cargo seams',(.23,.24,.22),.9); boot=mat('Leather boots',(.055,.045,.035),.5); sole=mat('Rubber soles',(.018,.02,.023),.88)
straw=mat('Natural woven straw',(.69,.53,.27),.88); strawlight=mat('Straw weave highlight',(.84,.68,.39),.9); band=mat('Hat brown band',(.34,.23,.12),.86)
gold=mat('Warm wood beads',(.64,.39,.17),.35,.12); gold2=mat('Gold pendant',(.83,.56,.16),.32,.42); sunglass=mat('Matte dark frames',(.012,.015,.018),.25,.25); lens=mat('Smoked lenses',(.025,.055,.07),.18,.12); ink=mat('Black tattoo ink',(.055,.045,.04),.96)
root=bpy.data.objects.new('PasqualeRoot',None); bpy.context.collection.objects.link(root)
def parent(obj, par):
 obj.parent=par; obj.matrix_parent_inverse=Matrix.Identity(4)
def uv(name, loc, scale, material, par=root, seg=32, rings=20):
 bpy.ops.mesh.primitive_uv_sphere_add(segments=seg, ring_count=rings, radius=1, location=loc); o=bpy.context.object; o.name=name; o.scale=scale; o.data.materials.append(material); bpy.ops.object.shade_smooth(); parent(o,par); return o
def cyl(name, loc, radius, depth, material, par=root, vertices=48, scale=None):
 bpy.ops.mesh.primitive_cylinder_add(vertices=vertices, radius=radius, depth=depth, location=loc); o=bpy.context.object; o.name=name
 if scale: o.scale=scale
 o.data.materials.append(material); bpy.ops.object.shade_smooth(); bevel=o.modifiers.new('Soft rounded edges','BEVEL'); bevel.width=.025; bevel.segments=3; o.modifiers.new('Weighted corner normals','WEIGHTED_NORMAL'); parent(o,par); return o
def cube(name, loc, scale, material, par=root, bevel=.05):
 bpy.ops.mesh.primitive_cube_add(size=1, location=loc); o=bpy.context.object; o.name=name; o.dimensions=scale; bpy.ops.object.transform_apply(location=False, rotation=False, scale=True); o.data.materials.append(material)
 if bevel: b=o.modifiers.new('Fabric softened edges','BEVEL'); b.width=bevel; b.segments=3; o.modifiers.new('Weighted normals','WEIGHTED_NORMAL')
 parent(o,par); return o
def curve(name, pts, bevel_depth, material, par=root, cyclic=False):
 c=bpy.data.curves.new(name,'CURVE'); c.dimensions='3D'; c.resolution_u=16; c.bevel_depth=bevel_depth; c.bevel_resolution=3; s=c.splines.new('POLY'); s.points.add(len(pts)-1)
 for p,co in zip(s.points,pts): p.co=(*co,1)
 s.use_cyclic_u=cyclic; o=bpy.data.objects.new(name,c); bpy.context.collection.objects.link(o); o.data.materials.append(material); parent(o,par); return o
# Legs pivots at hips, down local -Y. Use empty groups for smooth code-driven walking.
for side,tag in [(-1,'Left'),(1,'Right')]:
 pivot=bpy.data.objects.new(tag+'LegPivot',None); bpy.context.collection.objects.link(pivot); pivot.location=(side*.21,.92,0); parent(pivot,root)
 # limb profile
 uv(tag+'Thigh',(0,-.25,0),(.19,.34,.19),pants,pivot)
 uv(tag+'Knee',(0,-.50,.005),(.165,.18,.17),pants,pivot)
 uv(tag+'Shin',(0,-.72,.01),(.145,.26,.15),pants,pivot)
 # cargo pocket on outer leg
 cube(tag+'CargoPocket',(side*.13,-.39,.12),(.15,.23,.08),pants2,pivot,.025)
 cube(tag+'PocketFlap',(side*.13,-.29,.17),(.15,.06,.025),pants,pivot,.012)
 for j in range(2): cube(tag+'PocketStitch'+str(j),(side*.13,-.36-j*.045,.164),(.095,.012,.008),strawlight,pivot,.002)
 uv(tag+'BootUpper',(0,-.99,.105),(.205,.13,.31),boot,pivot)
 cube(tag+'BootToe',(0,-1.02,.29),(.34,.17,.23),boot,pivot,.065)
 cube(tag+'BootSole',(0,-1.105,.18),(.37,.055,.43),sole,pivot,.025)
 # boot eyelets
 for k in range(3): uv(tag+'Eyelet'+str(k),(side*.08,-.93+k*.035,.25-k*.055),(.018,.018,.015),gold,pivot,16,8)
# torso neck and tank
uv('BodyTorso',(0,1.43,0),(.50,.57,.30),skin)
# black fitted tank central body
uv('BlackTankBody',(0,1.42,.045),(.49,.53,.31),black)
uv('Neck',(0,1.94,.015),(.16,.19,.15),skinlit)
# torso chest and shoulder anatomy subtle under tank
for side,tag in [(-1,'Left'),(1,'Right')]:
 uv(tag+'Shoulder',(side*.48,1.70,0),(.23,.25,.23),skin)
 # shoulder tattoo main circular band and secondary tribal stripes around upper arm
 pivot=bpy.data.objects.new(tag+'ArmPivot',None); bpy.context.collection.objects.link(pivot); pivot.location=(side*.50,1.69,0); parent(pivot,root)
 uv(tag+'UpperArm',(0,-.23,0),(.175,.30,.175),skin,pivot)
 uv(tag+'Elbow',(0,-.47,.005),(.15,.16,.15),skinlit,pivot)
 uv(tag+'Forearm',(0,-.67,.01),(.14,.25,.14),skin,pivot)
 uv(tag+'Hand',(0,-.91,.045),(.13,.16,.11),skinlit,pivot)
 # tattoo ring bands wrap cylindrical arm axis local Y (cyl default Z)
 for yy,rr in [(-.29,.183),(-.38,.177),(-.69,.148),(-.76,.14)]:
  o=cyl(tag+'TattooBand'+str(yy),(0,yy,0),rr,.028,ink,pivot,48); o.rotation_euler[0]=math.pi/2; o.scale.z=.72
 # tattoo tribal angular linework on forward facing plane, with several raised black ink segments
 for j in range(4):
  yy=-.42-j*.045
  curve(tag+'TribalMark'+str(j),[(-.075,yy,.13),(-.015,yy-.025,.163),(.045,yy,.151),(.082,yy-.024,.13)],.012,ink,pivot)
# tank straps on shoulders, front/back strips formed slim capsules as uv ellipsoids
for side,tag in [(-1,'Left'),(1,'Right')]:
 strap=uv(tag+'TankStrap',(side*.30,1.73,.065),(.115,.30,.30),black)
 # neckline piping
# Head, facial volume
uv('Head',(0,2.18,.015),(.36,.44,.31),skinlit)
uv('Jaw',(0,2.02,.035),(.30,.25,.28),skin)
uv('LeftEar',(-.36,2.20,.005),(.095,.14,.10),skin)
uv('RightEar',(.36,2.20,.005),(.095,.14,.10),skin)
# beard mass surrounds lower face and jaw; secondary sculpted locks
uv('FullBeard',(0,2.00,.235),(.325,.30,.20),beard)
for i in range(7):
 x=(i-3)*.075
 y=1.88+abs(i-3)*.012
 uv('BeardLock'+str(i),(x,y,.29),(.065,.14,.075),beard2 if i%3==0 else beard,seg=20,rings=12)
# moustache split halves, broad and swept
for side in [-1,1]:
 o=uv('Moustache'+str(side),(side*.095,2.12,.315),(.15,.075,.07),beard); o.rotation_euler[1]=side*.12
# Nose
uv('NoseBridge',(0,2.20,.295),(.075,.16,.10),skinlit)
uv('NoseTip',(0,2.13,.37),(.095,.075,.075),skin)
for side in [-1,1]: uv('Nostril'+str(side),(side*.045,2.112,.422),(.023,.016,.012),skinshade,seg=16,rings=8)
# facial weathered details
for side in [-1,1]:
 # brows sit above sunglass line
 uv('Brow'+str(side),(side*.145,2.34,.265),(.135,.055,.045),beard)
# sunglasses: dark lenses and sculpted rounded frame curves
for side in [-1,1]:
 cx=side*.145; cy=2.285; z=.292
 uv('SunglassLens'+str(side),(cx,cy,z),(.14,.085,.045),lens)
 # rounded rectangular rim, points in x/y, face points +Z
 pts=[]
 for x,y in [(-.13,-.06),(-.10,-.085),(.10,-.085),(.13,-.06),(.13,.06),(.10,.085),(-.10,.085),(-.13,.06)]: pts.append((cx+x,cy+y,z+.026))
 curve('SunglassRim'+str(side),pts,.018,sunglass,cyclic=True)
# bridge and temples
curve('GlassesBridge',[(-.02,2.29,.32),(0,2.31,.345),(.02,2.29,.32)],.018,sunglass)
for side in [-1,1]: curve('GlassesTemple'+str(side),[(side*.275,2.29,.29),(side*.34,2.27,.20),(side*.36,2.23,.08)],.019,sunglass)
# hat brim wide, soft floppy visual as layered ovals
bpy.ops.mesh.primitive_cylinder_add(vertices=96, radius=1, depth=.075, location=(0,2.61,0)); brim=bpy.context.object; brim.name='WideSoftStrawBrim'; brim.scale=(.69,.11,.58); bpy.ops.object.transform_apply(location=False,rotation=False,scale=True); brim.data.materials.append(straw); bpy.ops.object.shade_smooth(); bevel=brim.modifiers.new('Rounded woven brim','BEVEL'); bevel.width=.04; bevel.segments=4; brim.modifiers.new('Brim normals','WEIGHTED_NORMAL'); parent(brim,root)
# brim edge piping ellipse
pts=[(.69*math.cos(2*math.pi*i/96),2.61,.58*math.sin(2*math.pi*i/96)) for i in range(96)]; curve('BrimEdge',pts,.018,strawlight,cyclic=True)
# crown profile using bevelled cylinders
cyl('HatCrown',(0,2.82,-.005),.405,.39,straw,vertices=64,scale=(1,.72,1))
cyl('HatTop',(0,3.025,-.005),.37,.045,strawlight,vertices=64,scale=(1,.72,1))
cyl('HatBand',(0,2.70,-.005),.415,.075,band,vertices=64,scale=(1,.72,1))
# woven decorative thin rings around crown profile at several heights
for n in range(7):
 y=2.68+n*.047; radius=.416-(n*.009)
 pts=[(radius*math.cos(2*math.pi*i/72),y,-.005+radius*.72*math.sin(2*math.pi*i/72)) for i in range(72)]
 curve('HatWeaveRing'+str(n),pts,.006,strawlight if n%2==0 else band,cyclic=True)
# sun badge at front of hatband
uv('HatBadge',(0.29,2.72,.323),(.071,.071,.025),gold2)
uv('BadgeCenter',(0.29,2.72,.35),(.021,.021,.009),strawlight)
# necklace beads on two curved paths draped across chest. Front z positive.
for strand in range(2):
 N=43; radius= .42+strand*.12; z=.34+strand*.012
 for i in range(N):
  t=i/(N-1); x=-.34+.68*t; y=1.83-math.sin(math.pi*t)*radius
  bead=uv('WoodBead_%d_%02d'%(strand,i),(x,y,z),(.035,.043,.034),gold if i%4 else gold2,seg=16,rings=10)
# necklace thread lines visible between beads
for strand in range(2):
 pts=[]
 for i in range(40):
  t=i/39; pts.append((-.34+.68*t,1.83-math.sin(math.pi*t)*(.42+strand*.12),.337+strand*.012))
 curve('NecklaceCord'+str(strand),pts,.012,band)
# large pendant and bead loop
uv('PendantLoop',(0,1.36,.40),(.10,.12,.045),gold2)
uv('Pendant',(0,1.27,.41),(.10,.14,.065),gold2)
uv('PendantInset',(0,1.27,.47),(.046,.068,.018),straw)
# tattoo sleeve rings on biceps/shoulders are separate and set; add shoulder motif surfaces at front
for side in [-1,1]:
 for i in range(3):
  curve('ShoulderTattoo'+str(side)+'_'+str(i),[(side*.36,1.77-i*.05,.175),(side*.45,1.80-i*.05,.205),(side*.54,1.75-i*.05,.17)],.012,ink)
# small shirt hem and ribbed neckline accent
curve('TankNeckline',[(-.18,1.91,.20),(-.12,1.84,.30),(0,1.81,.33),(.12,1.84,.30),(.18,1.91,.20)],.022,black2)
# pants waist belt and drawstring
cyl('WaistBelt',(0,.91,.01),.31,.06,boot,vertices=48,scale=(1,.55,.72))
# Export GLB
# Orient authored Y-up coordinates into Blender Z-up before glTF converts them back to Y-up.
root.rotation_euler[0]=math.pi/2
bpy.ops.object.select_all(action='SELECT')
out=os.path.normpath(os.path.join(os.path.dirname(__file__), '..', 'assets', 'pasquale.glb'))
os.makedirs(os.path.dirname(out), exist_ok=True)
bpy.ops.object.select_all(action='SELECT'); bpy.ops.export_scene.gltf(filepath=out, export_format='GLB', use_selection=True, export_apply=True, export_yup=True, export_animations=False, export_materials='EXPORT', export_image_format='AUTO')
print('EXPORTED',out,os.path.getsize(out))
