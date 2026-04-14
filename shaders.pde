class Shader {
    PShader shader;

    private PVector sunPosition = new PVector(1000, 1000, 1000);
    private PVector moonPosition = new PVector(-1000, 1000, -1000);

    private PMatrix3D cameraView;
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                            
    Shader() {
        shader = loadShader("ressources/shaders/shader.frag", "ressources/shaders/shader.vert");
    }

    public void updateCameraView() {
        cameraView = (PMatrix3D) getMatrix();
    }
    
    private void setup(int materialType, boolean hasTexture) {
        // Material type
        shader.set("materialType", materialType);

        // Day/Night & fog
        shader.set("isNight", isNight);
        shader.set("isFog", fog);
        shader.set("hasTexture", hasTexture);
        shader.set("freddyEnabled", menu.freddyEnabled);
        
        // Fog intensity - higher when freddy mode is enabled
        float fogIntensityDay = 0.001;
        float fogIntensityNight = menu.freddyEnabled ? 0.8 : 0.3;
        float fogIntensity = isNight ? fogIntensityNight : fogIntensityDay;
        shader.set("fogIntensity", fogIntensity);
        PVector fogNightColor = menu.freddyEnabled ? new PVector(0.05, 0.02, 0.02) : new PVector(0.02, 0.02, 0.03);
        shader.set("fogNightColor", fogNightColor.x, fogNightColor.y, fogNightColor.z);

        // Use stored camera view matrix for all lighting calculations
        PMatrix3D mv = cameraView != null ? cameraView : (PMatrix3D) getMatrix();

        // Celestial body
        PVector celestialWorld = isNight ? moonPosition : sunPosition;
        PVector celestialView = worldToView(celestialWorld, mv);
        shader.set("celestialPos", celestialView.x, celestialView.y, celestialView.z);

        // Headlight parameters
        shader.set("headlightAngle", PI/6);  // 30 degrees
        shader.set("headlightConcentration", 15.0);

        // Player car
        if (joueur != null) {
            PVector carWorldPos = joueur.getDisplayPos();
            carWorldPos.y -= 50; // offset if needed
            PVector carRot = joueur.getRotation();
            PVector carDir = calculateCarDirection(carRot);

            // Transform to view space
            PVector carViewPos = worldToView(carWorldPos, mv);
            PVector carViewDir = worldDirToViewDir(carDir, mv);

            shader.set("car1On", isNight);
            shader.set("car1Pos", carViewPos.x, carViewPos.y, carViewPos.z);
            shader.set("car1Dir", carViewDir.x, carViewDir.y, carViewDir.z);
        } else {
            shader.set("car1On", false);
        }

        // Bot car
        if (bot != null) {
            PVector carWorldPos = bot.getDisplayPos();
            carWorldPos.y -= 50;
            PVector carRot = bot.getRotation();
            PVector carDir = calculateCarDirection(carRot);

            PVector carViewPos = worldToView(carWorldPos, mv);
            PVector carViewDir = worldDirToViewDir(carDir, mv);

            shader.set("car2On", isNight && !menu.freddyEnabled);
            shader.set("car2Pos", carViewPos.x, carViewPos.y, carViewPos.z);
            shader.set("car2Dir", carViewDir.x, carViewDir.y, carViewDir.z);
        } else {
            shader.set("car2On", false);
        }

        shader(shader);
    }

    PVector worldToView(PVector worldPos, PMatrix3D mv) {
        float[] vec = {worldPos.x, worldPos.y, worldPos.z, 1.0f};
        float[] res = new float[4];
        mv.mult(vec, res);
        return new PVector(res[0], res[1], res[2]);
    }

    PVector worldDirToViewDir(PVector dir, PMatrix3D mv) {
        PMatrix3D rotationOnly = mv.get();  // copy
        rotationOnly.m03 = rotationOnly.m13 = rotationOnly.m23 = 0; // remove translation
        float[] vec = {dir.x, dir.y, dir.z, 0}; // w = 0 for direction
        float[] res = new float[4];
        rotationOnly.mult(vec, res);
        return new PVector(res[0], res[1], res[2]).normalize();
    }

    // Calculer la direction vers laquelle la voiture fait face
    private PVector calculateCarDirection(PVector rotation) {
        float yaw = rotation.y; // Rotation autour de Y

        // Direction avant sur le plan XZ
        PVector dir = new PVector(sin(yaw), 0, cos(yaw));

        dir.normalize();
        return dir;
    }
}