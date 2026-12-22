extends Node3D
var head: Node3D
var arms := []
var feet := []
var glove: Node3D

func build(setup):
	head = setup.model(self,"june_head",Vector3(0,1.,0))
	setup.model(self,"jumper")
	for side in [-1,1]:
		var arm = setup.model(self,"sleeve",Vector3(side*.164,.91,0))
		arms.append(arm)
		feet.append(setup.model(self,"trousers",Vector3(side*.083,.54,0)))
		if side==-1:
			glove = setup.mitten(arm)
			glove.position = Vector3(0,-.445,.041)
			glove.rotation.z = PI
			glove.scale = Vector3.ONE*1.18

func pose(time: float, down: float, nod: float, run: float, speaking: bool):
	head.rotation.x = down*.57+nod*.23+.018*sin(time*2.1)+(.023*sin(time*9.) if speaking else 0.)
	head.rotation.y = down*.26+.036*sin(time*1.4)
	for i in 2:
		var step := sin(time*12+i*PI)*run
		feet[i].rotation.x = .47*step
		arms[i].rotation = Vector3(-.13-down*1.03+.34*step,0,(1-i*2)*(.22*down-.09))
