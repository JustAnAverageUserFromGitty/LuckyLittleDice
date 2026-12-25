extends SceneTree
## Which way the soles of his shoes and boots point in the model itself, in degrees: + is outwards.
func _init():
	for path in ["res://assets/night/maker.glb"]:
		var n=load(path).instantiate()
		for part in n.find_children("*","MeshInstance3D",true,false):
			if not (part.name.begins_with("boot") or part.name.begins_with("leg")):continue
			var a=part.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
			var low:=9.
			for v in a:low=minf(low,v.y)
			for side in [-1.,1.]:
				var c:=Vector2.ZERO
				var k:=0
				var pts:=[]
				for v in a:
					if v.x*side>0. and v.y<low+.035:pts.append(Vector2(v.x,v.z))
				if pts.size()<8:continue
				# The middle line of the sole: the middle of its width near the heel and near the toes.
				var z0:=9.;var z1:=-9.
				for p in pts:
					z0=minf(z0,p.y);z1=maxf(z1,p.y)
				var mid:=func(from:float,to:float)->Vector2:
					var l:=9.;var h:=-9.
					for p in pts:
						if p.y>=from and p.y<=to:
							l=minf(l,p.x);h=maxf(h,p.x)
					return Vector2((l+h)*.5,(from+to)*.5)
				var L:=z1-z0
				var heel:Vector2=mid.call(z1-L*.25,z1)
				var ball:Vector2=mid.call(z0+L*.22,z0+L*.38)
				var toe:Vector2=mid.call(z0,z0+L*.12)
				var ang:=func(q:Vector2)->float:return rad_to_deg(atan2((q.x-heel.x)*side,absf(q.y-heel.y)))
				print("SHOE ",part.name," side ",side," long %.3f heel z %.3f toe z %.3f  ball %.1f  toe %.1f"%[L,heel.y,toe.y,ang.call(ball),ang.call(toe)])
	quit()
