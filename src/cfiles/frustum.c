/*
*	from: https://github.com/raysan5/raylib/issues/4114
*	original author: @SuperUserNameMan on github
*/

#include <raylib.h>
#include <raymath.h>

// BoundingBoxCornersFlag 
// NOTE: bitwise flags to select corners
typedef enum {
	BOX_NO_CORNER          = 0,

	BOX_FRONT_BOTTOM_LEFT  = 1,
	BOX_FRONT_BOTTOM_RIGHT = 2,
	BOX_FRONT_TOP_LEFT     = 4,
	BOX_FRONT_TOP_RIGHT    = 8,

	BOX_BACK_BOTTOM_LEFT  = 16,
	BOX_BACK_BOTTOM_RIGHT = 32,
	BOX_BACK_TOP_LEFT     = 64,
	BOX_BACK_TOP_RIGHT    = 128,

	BOX_ALL_CORNERS       = 255
} BoundingBoxCornersFlag;

typedef struct Frustum {
	Vector4 up;
	Vector4 down;
	Vector4 left;
	Vector4 right;
	Vector4 near;
	Vector4 far;
} Frustum;

float PlaneDistanceToPoint( Vector4 plane , Vector3 point );

bool CheckCollisionPlanePoint( Vector4 plane , Vector3 point );
bool CheckCollisionPlaneSphere( Vector4 plane , Vector3 center , float radius );
bool CheckCollisionPlaneBox( Vector4 plane , BoundingBox box );
int  CheckCollisionPlaneBoxEx( Vector4 plane , BoundingBox box ); // Return a BoundingBoxCornersFlag bitfield

Frustum CameraGetFrustum( Camera *camera , float aspect );

bool FrustumContainsPoint( Frustum frustum , Vector3 point );
bool FrustumContainsSphere( Frustum frustum , Vector3 center , float radius );
bool FrustumContainsBox( Frustum frustum , BoundingBox box );

// Return the frustum of the camera.
// NOTE : The returned frustum is in World Space coordinates.
Frustum CameraGetFrustum( Camera *camera , float aspect ) {
	Frustum frustum ;

	Matrix view = GetCameraMatrix( *camera );
	Matrix proj = MatrixPerspective(90.0f, (float)GetScreenWidth()/(float)GetScreenHeight(), 0.01f, 1000.0f);

	Matrix clip = MatrixMultiply( view , proj ); // The frustum is calculated in World Space

    frustum.left  = Vector4Normalize( (Vector4){ clip.m3 + clip.m0 , clip.m7 + clip.m4 , clip.m11 + clip.m8 , clip.m15 + clip.m12 } );
    frustum.right = Vector4Normalize( (Vector4){ clip.m3 - clip.m0 , clip.m7 - clip.m4 , clip.m11 - clip.m8 , clip.m15 - clip.m12 } );

    frustum.down  = Vector4Normalize( (Vector4){ clip.m3 + clip.m1 , clip.m7 + clip.m5 , clip.m11 + clip.m9 , clip.m15 + clip.m13 } );
    frustum.up    = Vector4Normalize( (Vector4){ clip.m3 - clip.m1 , clip.m7 - clip.m5 , clip.m11 - clip.m9 , clip.m15 - clip.m13  } );

    frustum.near  = Vector4Normalize( (Vector4){ clip.m3 + clip.m2 , clip.m7 + clip.m6 , clip.m11 + clip.m10 , clip.m15 + clip.m14 } );
    frustum.far   = Vector4Normalize( (Vector4){ clip.m3 - clip.m2 , clip.m7 - clip.m6 , clip.m11 - clip.m10 , clip.m15 - clip.m14 } );

	return frustum;
}

// Return the closest (orthogonal) signed distance between a point and a plane.
// NOTE : A negative distance means the point is under the plane.
float PlaneDistanceToPoint( Vector4 plane , Vector3 point ) {
	float d = point.x * plane.x + point.y * plane.y + point.z * plane.z + plane.w ;
	float e = sqrt( plane.x * plane.x + plane.y * plane.y + plane.z * plane.z );
	float distance = d/e ;
	return distance ;
}

// Check if the point is touching or is under the plane.
bool CheckCollisionPlanePoint( Vector4 plane , Vector3 point ) {
	return PlaneDistanceToPoint( plane , point ) <= 0.0f ;
}

// Check if the sphere is touching or is under the plane.
bool CheckCollisionPlaneSphere( Vector4 plane , Vector3 center , float radius ) {
	return PlaneDistanceToPoint( plane , center ) <= radius ;
}

// Check if the box is touching or is under the plane.
bool CheckCollisionPlaneBox( Vector4 plane , BoundingBox box ) {
/*
      F---------G
     /|        /|
    B---------C |
    | |       | |
    | E-------|-H
    |/        |/
    A---------D
*/

	// A and G corners :
	if ( CheckCollisionPlanePoint( plane , box.min ) ) return true;
	if ( CheckCollisionPlanePoint( plane , box.max ) ) return true;

	// B corner :
	if ( CheckCollisionPlanePoint( plane , (Vector3){ box.min.x , box.max.y , box.min.z } ) ) return true;

	// C corner :
	if ( CheckCollisionPlanePoint( plane , (Vector3){ box.max.x , box.max.y , box.min.z } ) ) return true;

	// D corner :
	if ( CheckCollisionPlanePoint( plane , (Vector3){ box.max.x , box.min.y , box.min.z } ) ) return true;

	// E corner :
	if ( CheckCollisionPlanePoint( plane , (Vector3){ box.min.x , box.min.y , box.max.z } ) ) return true;

	// F corner :
	if ( CheckCollisionPlanePoint( plane , (Vector3){ box.min.x , box.max.y , box.max.z } ) ) return true;

	// H corner :
	if ( CheckCollisionPlanePoint( plane , (Vector3){ box.max.x , box.min.y , box.max.z } ) ) return true;

	return false;
}

// Check which box corners are touching or are under the plane.
int CheckCollisionPlaneBoxEx( Vector4 plane , BoundingBox box ) {
/*
      F---------G
     /|        /|
    B---------C |
    | |       | |
    | E-------|-H
    |/        |/
    A---------D
*/
	int corners = BOX_NO_CORNER;

	// A and G corners :
	if ( CheckCollisionPlanePoint( plane , box.min ) ) corners |= BOX_FRONT_BOTTOM_LEFT;
	if ( CheckCollisionPlanePoint( plane , box.max ) ) corners |= BOX_BACK_TOP_RIGHT;

	// B corner :
	if ( CheckCollisionPlanePoint( plane , (Vector3){ box.min.x , box.max.y , box.min.z } ) ) corners |= BOX_FRONT_TOP_LEFT;

	// C corner :
	if ( CheckCollisionPlanePoint( plane , (Vector3){ box.max.x , box.max.y , box.min.z } ) ) corners |= BOX_FRONT_TOP_RIGHT;

	// D corner :
	if ( CheckCollisionPlanePoint( plane , (Vector3){ box.max.x , box.min.y , box.min.z } ) ) corners |= BOX_FRONT_BOTTOM_RIGHT;

	// E corner :
	if ( CheckCollisionPlanePoint( plane , (Vector3){ box.min.x , box.min.y , box.max.z } ) ) corners |= BOX_BACK_BOTTOM_LEFT;

	// F corner :
	if ( CheckCollisionPlanePoint( plane , (Vector3){ box.min.x , box.max.y , box.max.z } ) ) corners |= BOX_BACK_TOP_LEFT;

	// H corner :
	if ( CheckCollisionPlanePoint( plane , (Vector3){ box.max.x , box.min.y , box.max.z } ) ) corners |= BOX_BACK_BOTTOM_RIGHT;

	return corners;
}

bool FrustumContainsSphere( Frustum frustum , Vector3 center , float radius ) {
	if ( PlaneDistanceToPoint( frustum.left , center ) <= -radius ) return false;
	if ( PlaneDistanceToPoint( frustum.right, center ) <= -radius ) return false;
	if ( PlaneDistanceToPoint( frustum.up   , center ) <= -radius ) return false;
	if ( PlaneDistanceToPoint( frustum.down , center ) <= -radius ) return false;
	if ( PlaneDistanceToPoint( frustum.far  , center ) <= -radius ) return false;
	if ( PlaneDistanceToPoint( frustum.near , center ) <= -radius ) return false;
	return true;
}


bool FrustumContainsPoint( Frustum frustum , Vector3 point ) {
	return FrustumContainsSphere(frustum , point , 0.0f);
}

bool FrustumContainsBox( Frustum frustum , BoundingBox box ) {
	// A box is outside the frustum if all its corners are outside a single plane

	if ( CheckCollisionPlaneBoxEx( frustum.up   , box ) == BOX_ALL_CORNERS ) return false ;
	if ( CheckCollisionPlaneBoxEx( frustum.down , box ) == BOX_ALL_CORNERS ) return false ;
	if ( CheckCollisionPlaneBoxEx( frustum.left , box ) == BOX_ALL_CORNERS ) return false ;
	if ( CheckCollisionPlaneBoxEx( frustum.right, box ) == BOX_ALL_CORNERS ) return false ;
	if ( CheckCollisionPlaneBoxEx( frustum.near , box ) == BOX_ALL_CORNERS ) return false ;
	if ( CheckCollisionPlaneBoxEx( frustum.far  , box ) == BOX_ALL_CORNERS ) return false ;

	return true;
}