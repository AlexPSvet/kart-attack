class Shader {
    PShader shader;

    private PVector sunPosition = new PVector(1000, 1000, 1000);
    private PVector moonPosition = new PVector(-1000, 1000, -1000);

    Shader() {
        shader = loadShader("ressources/shaders/shader.frag", "ressources/shaders/shader.vert");
    }

    private void setup(int materialType) {
        // Material type
        shader.set("materialType", materialType);  // MATERIAL_DESERT
        
        // Day/Night
        shader.set("isNight", isNight);
        
        // celestial body
        PVector celestialPos = isNight ? moonPosition : sunPosition;
        shader.set("celestialPos", celestialPos.x, celestialPos.y, celestialPos.z);
        
        // heqdlight parameters
        shader.set("headlightAngle", PI/4);
        shader.set("headlightConcentration", 10.0);
        
        // car player and headlight parameters
        if (joueur != null) {
            PVector car1Pos = joueur.getDisplayPos();
            car1Pos.y += 150;  // Adjust for headlight height
            PVector car1Rot = joueur.getRotation();
            
            // Calculate both headlight directions
            PVector leftDir = calculateHeadlightDirection(car1Rot, true);   // Left
            PVector rightDir = calculateHeadlightDirection(car1Rot, false); // Right
            
            shader.set("car1On", isNight);
            shader.set("car1Pos", car1Pos.x, car1Pos.y, car1Pos.z);
            shader.set("car1LeftDir", leftDir.x, leftDir.y, leftDir.z);
            shader.set("car1RightDir", rightDir.x, rightDir.y, rightDir.z);
        } else {
            shader.set("car1On", false);
        }
        
        // car bot and headlight parameters
        if (bot != null) {
            PVector car2Pos = bot.getDisplayPos();
            car2Pos.y += 150;  // Adjust for headlight height
            PVector car2Rot = bot.getRotation();
            
            PVector leftDir = calculateHeadlightDirection(car2Rot, true);
            PVector rightDir = calculateHeadlightDirection(car2Rot, false);
            
            shader.set("car2On", isNight);
            shader.set("car2Pos", car2Pos.x, car2Pos.y, car2Pos.z);
            shader.set("car2LeftDir", leftDir.x, leftDir.y, leftDir.z);
            shader.set("car2RightDir", rightDir.x, rightDir.y, rightDir.z);
        } else {
            shader.set("car2On", false);
        }

        shader(shader);
    }

    // Calculate headlight direction (left or right headlight)
    private PVector calculateHeadlightDirection(PVector rotation, boolean isLeft) {
        PMatrix3D matrix = new PMatrix3D();
        matrix.rotateY(rotation.y);
        matrix.rotateX(rotation.x);
        matrix.rotateZ(rotation.z);
        
        // Forward direction (same for both headlights)
        PVector localDir = new PVector(0, -0.2, 1);
        
        PVector worldDir = new PVector();
        matrix.mult(localDir, worldDir);
        worldDir.normalize();
        
        return worldDir;
    }
}