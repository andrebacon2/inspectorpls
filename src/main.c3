module ugh;

import std::io;
import std::collections::list;
import rl;

List {Entity} entities;

fn int main(String[] args) {

	rl::initWindow(800, 450, "Test!");
	Shader shaderStd = rl::loadShader("resources/shaders_/std_vs.glsl", "resources/shaders_/std_fs.glsl");

	entities.init(mem);

	Camera camera = { 
		.position = { 0.0f, 5.0f, 5.0f }, 
		.target = { 0.0f, 0.0f, 0.0f },
		.up = { 0.0f, 1.0f, 0.0f },
		.fovy = 90.0f,
		.projection = rl::CAMERA_PERSPECTIVE
	};

	Material mat = rl::loadMaterialDefault();
	atlasTexture = rl::loadTexture("resources/textures_/Atlas.png");
	mat.setTexture(rl::MATERIAL_MAP_ALBEDO, atlasTexture);
	
	Entity testEntity;
	testEntity.init();
	testEntity.veneers.push(newCubeVeneer( { 3, 2, 1 }, @toCubeTexProp(STONE_TEX)));
	entities.push(testEntity);

	defer {
		for (sz i = entities.size-1; i > 0; --i) {
			entities[i].free();
			entities.pop()!!;
		}
		rl::unloadMaterial(mat);
		rl::unloadTexture(atlasTexture);
		rl::unloadShader(shaderStd);
		rl::closeWindow();
	}

	rl::setTargetFPS(60);
	rl::hideCursor();
	rl::disableCursor();

	Entity *tes = &entities[0];

	while (!rl::windowShouldClose()) {

		for (int i = 0; i < entities.size; ++i) {
			entities[i].rotateAxis({ 0, 1, 0 }, 1.0f);
			updateEntity(&entities[i]);
		}

		Frustum frustum = camera.getFrustum(16.0f/9.0f);

		rl::@drawing() {

			rl::clearBackground(rl::RAYWHITE);

			rl::@mode3D(camera) {

				rl::updateCamera(&camera, rl::CAMERA_FREE);

				rl::@shaderMode(shaderStd) {

					foreach (entity : entities) {
						foreach (veneer : entity.veneers) {
							if (rl::frustumContainsBox(frustum, entity.veneersBox)) rl::drawMesh(veneer.mesh, mat, entity.transform);
						}
					}

				};

				if (rl::isKeyDown(rl::KEY_LEFT_SHIFT)) {
					for (int i = 0; i < entities.size; ++i) {
						rl::drawBoundingBox(entities[i].veneersBox, rl::MAGENTA);
					}
				}

			};
			
			rl::drawFps(4, 4);

		};

	}

	return 0;
	
}
