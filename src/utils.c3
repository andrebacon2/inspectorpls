module ugh;

import rl;
import std::math;

macro Matrix Matrix.multiply(&self, Matrix other) @operator(*) {
	return rl::matrixMultiply(other, *self);
}

macro Vector3 Vector3.add(&self, Vector3 other) @operator(+) {
	return rl::vector3Add(*self, other);
}

macro Vector3 Vector3.subtract(&self, Vector3 other) @operator(-) {
	return rl::vector3Subtract(*self, other);
}

macro Vector3 Vector3.scale(&self, float scalar) @operator(*) {
	return rl::vector3Scale(*self, scalar);
}

const float MINIMUM_FPS = 20.0f;

macro float delta_time() {
	return math::min(rl::getFrameTime(), 1.0f/MINIMUM_FPS);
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

extern fn void drawReticle() @cname("DrawReticle");