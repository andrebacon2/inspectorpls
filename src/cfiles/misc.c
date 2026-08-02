#include <raylib.h>
#include <raymath.h>

#define CHARA_EYE_LEVEL 1.65f

void updateCharaCamera(float mouseDeltaX, float mouseDeltaY, float *cameraPitch, float *cameraYaw, Camera *camera, Vector3 position) {

    static const float mouseLookSensitivityV = 0.25f;
    static const float mouseLookSensitivityH = 0.25f;

    // set camera pitch/yaw based on mouse movement
    *cameraPitch += mouseDeltaY*mouseLookSensitivityV;
    *cameraYaw += mouseDeltaX*mouseLookSensitivityH;
	
    // clamp pitch and wrap yaw
	*cameraPitch = Clamp(*cameraPitch, 0.01f, 179.99f);
	while (*cameraYaw > 180.0f) *cameraYaw -= 360.0f;
	while (*cameraYaw <= -180.0f) *cameraYaw += 360.0f;

    float normalizedX = sinf(*cameraYaw*DEG2RAD)*sinf(*cameraPitch*DEG2RAD);
    float normalizedY = cosf(*cameraPitch*DEG2RAD);
    float normalizedZ = -(cosf(*cameraYaw*DEG2RAD)*sinf(*cameraPitch*DEG2RAD));

    camera->position = (Vector3){ position.x, position.y+CHARA_EYE_LEVEL, position.z };
    camera->target = (Vector3){ position.x+normalizedX, position.y+CHARA_EYE_LEVEL+normalizedY, position.z+normalizedZ };
    
}

void DrawReticle() {
    DrawLine(GetScreenWidth()/2-5, GetScreenHeight()/2, GetScreenWidth()/2+4, GetScreenHeight()/2, BLACK);
    DrawLine(GetScreenWidth()/2, GetScreenHeight()/2-5, GetScreenWidth()/2, GetScreenHeight()/2+4, BLACK);
}
