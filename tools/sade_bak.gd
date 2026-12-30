extends SceneTree
## Sade takımı aslıyla yan yana gösterir (sol sade, sağ asıl): godot ... --script tools/sade_bak.gd -- MDL_091 /tmp/a.png zemin,saat 5 2.4
## Son iki sayı: sıradaki çift, parçaların arası (m). Pembe görünen yer deliktir.
var n:=0
func _process(_d):
	n+=1
	if n==1:
		var a:=OS.get_cmdline_user_args(); var M=load("res://game/scripts/map/models.gd")
		var world:=Node3D.new(); root.add_child(world)
		RenderingServer.global_shader_parameter_set("kahraman_yer", Vector3(0, 0, -500)) # Önündeki duvar erimesin.
		var env:=WorldEnvironment.new(); env.environment=Environment.new(); env.environment.background_mode=Environment.BG_COLOR; env.environment.background_color=Color(.9,.2,.9); env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR; env.environment.ambient_light_color=Color(.8,.8,1); env.environment.ambient_light_energy=0.7; world.add_child(env)
		var l:=DirectionalLight3D.new(); l.rotation_degrees=Vector3(-50,-40,0); world.add_child(l)
		M.lean(a[0]+":zemin_0")
		var ks:Array=M._kits[a[0]+"_sade"].keys(); ks.sort()
		ks=ks.filter(func(k): return a[2].split(",").has(String(k).get_slice("_",0)))
		var cols:=int(a[3]); var gap:=float(a[4])
		var i:=0
		for k in ks:
			for v in 2:
				var m:=MeshInstance3D.new(); m.mesh=(M.lean if v==0 else M.mesh).call(a[0]+":"+k)
				m.position=Vector3((i%cols*2+v)*gap,0,i/cols*gap*1.25); world.add_child(m)
			var t:=Label3D.new(); t.text=k; t.font_size=48; t.position=Vector3((i%cols*2+.5)*gap,1.5,i/cols*gap*1.25+gap*.6); t.billboard=1; t.no_depth_test=true; world.add_child(t)
			i+=1
		var c:=Camera3D.new(); c.projection=1; world.add_child(c); var rows:=ceili(float(i)/cols)
		var mid:=Vector3((cols*2-1)*gap*.5,0,(rows-1)*gap*1.25*.5)
		c.size=maxf(rows*gap*1.25*.75+gap*1.2, cols*2*gap*1200.0/1900.0); c.look_at_from_position(mid+Vector3(0,30,29.5),mid); c.current=true
	if n==6:
		root.get_texture().get_image().save_png(OS.get_cmdline_user_args()[1]); quit()
	return false
