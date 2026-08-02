module ugh;

import std::io;
import std::collections::list;
import rl;

World world;

fn int main(String[] args) {

	rl::initWindow(800+400, 450+225, "Test!");
	Shader shaderStd = rl::loadShader("resources/shaders_/std_vs.glsl", "resources/shaders_/std_fs.glsl");

	world.init({ 0.0f, 1.0f, 5.0f });

	Material mat = rl::loadMaterialDefault();
	atlasTexture = rl::loadTexture("resources/textures_/Atlas.png");
	mat.setTexture(rl::MATERIAL_MAP_ALBEDO, atlasTexture);
	
	Entity testEntity;
	testEntity.init();
	testEntity.veneers.push(newCubeVeneer( { 3, 2, 1 }, @toCubeTexProp(STONE_TEX)));
	world.entities.push(testEntity);

	defer {
		for (sz i = world.entities.size-1; i > 0; --i) {
			world.entities[i].free();
			world.entities.pop()!!;
		}
		rl::unloadMaterial(mat);
		rl::unloadTexture(atlasTexture);
		rl::unloadShader(shaderStd);
		rl::closeWindow();
	}

	rl::setTargetFPS(60);
	rl::hideCursor();
	rl::disableCursor();

	while (!rl::windowShouldClose()) {

		for (int i = 0; i < world.entities.size; ++i) {
			world.entities[i].rotateAxis({ 0, 1, 0 }, 1.0f);
			updateEntity(&world.entities[i]);
		}

		Frustum frustum = world.chara.camera.getFrustum(16.0f/9.0f);

		rl::@drawing() {

			rl::clearBackground(rl::RAYWHITE);

			rl::@mode3D(world.chara.camera) {

				//rl::updateCamera(&camera, rl::CAMERA_FREE);
				handleCharaMovement(&world.chara);

				rl::@shaderMode(shaderStd) {

					foreach (entity : world.entities) {
						//if (!entity.active) continue;
						foreach (veneer : entity.veneers) {
							if (rl::frustumContainsBox(frustum, entity.veneersBox)/* && veneer.active */) {
								rl::drawMesh(veneer.mesh, mat, entity.transform);
							}
						}
					}

				};

				if (rl::isKeyDown(rl::KEY_LEFT_SHIFT)) {
					for (int i = 0; i < world.entities.size; ++i) {
						rl::drawBoundingBox(world.entities[i].veneersBox, rl::MAGENTA);
					}
				}

			};
			
			rl::drawFps(4, 4);
			rl::drawReticle();

		};

	}

	return 0;
	
}
