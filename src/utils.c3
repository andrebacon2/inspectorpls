module ugh;

import rl;

macro Matrix Matrix.multiply(&self, Matrix other) @operator(*) {
	return rl::matrixMultiply(other, *self);
}

module rl;

struct Frustum {
	Vector4 up;
	Vector4 down;
	Vector4 left;
	Vector4 right;
	Vector4 near;
	Vector4 far;
}

extern fn Frustum Camera3D.getFrustum( Camera *camera , float aspect ) @cname("CameraGetFrustum");

extern fn bool frustumContainsPoint( Frustum frustum , Vector3 point ) @cname("FrustumContainsPoint");
extern fn bool frustumContainsSphere( Frustum frustum , Vector3 center , float radius ) @cname("FrustumContainsSphere");
extern fn bool frustumContainsBox(Frustum frustum, BoundingBox box) @cname("FrustumContainsBox");