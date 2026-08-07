module ugh;

import std::io;
import std::collections::list;
import std::math;
import rl;

World world;

fn int main(String[] args) {

	rl::initWindow(800+400, 450+225, "Test!");

	Material mat = rl::loadMaterialDefault();
	atlasTexture = rl::loadTexture("resources/textures_/NewAtlas.png");
	mat.setTexture(rl::MATERIAL_MAP_ALBEDO, atlasTexture);

	Shader shaderStd = rl::loadShader("resources/shaders_/std_vs.glsl", "resources/shaders_/std_fs.glsl");
	rl::setShaderValue(shaderStd, rl::getShaderLocation(shaderStd, "atlasWidth"), &atlasTexture.width, rl::SHADER_ATTRIB_FLOAT);
	rl::setShaderValue(shaderStd, rl::getShaderLocation(shaderStd, "atlasHeight"), &atlasTexture.height, rl::SHADER_ATTRIB_FLOAT);

	initLabelMeshes();

	world.init();
	
	// Entity testEntity;
	// testEntity.init(rl::matrixTranslate( 0, 0.5f, -2 ));
	// testEntity.veneers.push(newCubeVeneer( { 1, 1, 1 }, toCubeTexProp(STONE_TEX)));
	// testEntity.fences.push(newVeneerFence( { 1, 1, 1 }, &testEntity.veneers[0], WALL));
	// world.entities.push(testEntity);

	Entity testEntity = createSimpleShippingCrate(rl::matrixTranslate( 0, 0.5f, -2 )*rl::matrixRotate( { 0, 1, 0 }, (45.0f).to_radians() ));
	world.entities.push(testEntity);

	Entity floorEntity;
	floorEntity.init();
	floorEntity.veneers.push(newPlaneVeneer( { 10, 10 }, GRASS_TEX));
	world.entities.push(floorEntity);

	defer {
		world.free();
		rl::unloadMaterial(mat);
		rl::unloadTexture(atlasTexture);
		rl::unloadShader(shaderStd);
		rl::closeWindow();
	}

	rl::setTargetFPS(0);
	rl::hideCursor();
	rl::disableCursor();

	bool frustumCullingEnabled = true;

	// game loop
	while (!rl::windowShouldClose()) {

		// ----------------------------------------------------------
		// variables updated here

		for (int i = 0; i < world.entities.size; ++i) {
			//world.entities[i].rotateAxis({ 0, 1.0f*(i % 2 == 0 ? 1 : -1), 0 }, 1.0f);
			updateEntity(&world.entities[i]);
		}

		handleCharaMovement(&world);

		Frustum frustum = world.chara.camera.getFrustum((float)rl::getScreenWidth()/(float)rl::getScreenHeight());

		rl::@drawing() {

			rl::clearBackground(rl::RAYWHITE);

			rl::@mode3D(world.chara.camera) {

				rl::@shaderMode(shaderStd) {

					foreach (entity : world.entities) {
						if (!entity.active) continue;
						foreach (veneer : entity.veneers) {
							if (veneer.active && (frustumCullingEnabled ? rl::frustumContainsBox(frustum, veneer.boundingBox) : true)) {
								rl::drawMesh(veneer.mesh, mat, entity.transform*veneer.transform);
							}
						}
					}

				};

				if (rl::isKeyDown(rl::KEY_LEFT_SHIFT)) {
					for (int i = 0; i < world.entities.size; ++i) {
						if (!world.entities[i].active) continue;
						rl::drawBoundingBox(world.entities[i].veneersBox, rl::MAGENTA);
						for (int j = 0; j < world.entities[i].labels.size; ++j) {
							rl::drawBoundingBox(world.entities[i].labels[j].boundingBox, rl::BLUE);
						}
						rl::drawBoundingBox(world.entities[i].veneersBox, rl::MAGENTA);
					}
					for (int i = 0; i < world.chara.rays.len; ++i) {
						rl::drawLine3D(world.chara.rays[i].position, 
							world.chara.rays[i].position+(world.chara.rays[i].direction*CHARA_SIDE_LENGTH), rl::RED);
						//
					}
					rl::drawBoundingBox(world.chara.boundingBox, rl::GREEN);
				}

			};
			
			
			rl::drawFps(4, 4);
			@pool() {
				ZString charaPos = string::tformat_zstr("Chara pos: (%f, %f, %f)", world.chara.position.x, world.chara.position.y, world.chara.position.z);
				rl::drawText(charaPos, 4, 24, 20, rl::DARKGREEN);
				ZString charaVel = string::tformat_zstr("Chara vel: (%f, %f)", world.chara.velocity.x, world.chara.velocity.y);
				rl::drawText(charaVel, 4, 44, 20, rl::DARKGREEN);
			};
			rl::drawReticle();

		};

	}

	return 0;
	
}
