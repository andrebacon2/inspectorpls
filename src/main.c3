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

	// Mesh a = rl::genMeshCube( 3, 2, 1 );
	// Material mat = rl::loadMaterialDefault();
	// atlasTexture = rl::loadTexture("resources/textures_/Atlas.png");
	// mat.setTexture(rl::MATERIAL_MAP_ALBEDO, atlasTexture);
	// //io::printfn( "%d", a.vertex_count );
	// int[<2>] minCoords = { 20, 0 };
	// int[<2>] maxCoords = { minCoords.x+19, minCoords.y+19 };
	// for (int i = 0; i < a.vertex_count*2; i += 8) {

	// 	float[<2>] minPosi = getTextureCoord(minCoords, atlasTexture); //{ 0.0f, 0.0f };
	// 	float[<2>] maxPosi = getTextureCoord(maxCoords, atlasTexture); //{ 0.001f, 0.001f };

	// 	a.texcoords[i+ 0] = minPosi.x;
	// 	a.texcoords[i+ 1] = minPosi.y;

	// 	a.texcoords[i+ 2] = maxPosi.x;
	// 	a.texcoords[i+ 3] = minPosi.y;

	// 	a.texcoords[i+ 4] = maxPosi.x;
	// 	a.texcoords[i+ 5] = maxPosi.y;

	// 	a.texcoords[i+ 6] = minPosi.x;
	// 	a.texcoords[i+ 7] = maxPosi.y;	

	// }

	Material mat = rl::loadMaterialDefault();
	atlasTexture = rl::loadTexture("resources/textures_/Atlas.png");
	mat.setTexture(rl::MATERIAL_MAP_ALBEDO, atlasTexture);
	//newCubeVeneer( { 3, 2, 1 }, { { GRASS_TEX, GRASS_TEX, GRASS_TEX, GRASS_TEX, GRASS_TEX, GRASS_TEX } })
	
	Entity testEntity;
	testEntity.init();
	testEntity.veneers.push(newCubeVeneer( { 3, 2, 1 }, @toCubeTexProp(STONE_TEX)));
	entities.push(testEntity);

	//rl::updateMeshBuffer(a, 1, &a.texcoords[0], a.vertex_count*2*4, 0);

	defer {
		foreach_r (closeEntity : entities) {
			closeEntity.free();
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


				//io::printfn("%f, %f, %f ", tes.veneersBox.min.x, tes.veneersBox.min.y, tes.veneersBox.min.z);
				//io::printfn("%f, %f, %f ", tes.veneersBox.max.x, tes.veneersBox.max.y, tes.veneersBox.max.z);
				//io::printn();
				if (rl::isKeyDown(rl::KEY_LEFT_SHIFT)) {
					for (int i = 0; i < entities.size; ++i) {
						rl::drawBoundingBox(entities[i].veneersBox, rl::MAGENTA);
						//io::printfn("WACKY: %d", i);
						//io::printfn("%f, %f, %f ", entities[i].veneersBox.min.x, entities[i].veneersBox.min.y, entities[i].veneersBox.min.z);
						//io::printfn("%f, %f, %f ", entities[i].veneersBox.max.x, entities[i].veneersBox.max.y, entities[i].veneersBox.max.z);
						//io::printn();
						foreach (fence : entities[i].fences) {
							//rl::drawMesh(veneer.mesh, mat, entity.transform * veneer.relativeTransform);
						}
					}
				}

			};
			
			rl::drawFps(4, 4);

		};

	}

	return 0;
	
}
