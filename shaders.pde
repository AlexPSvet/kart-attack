class Shader {
    PShader shader;

    private PVector sunPosition = new PVector(1000, 1000, 1000);
    private PVector moonPosition = new PVector(-1000, 1000, -1000);

    Shader() {
        shader = loadShader("ressources/shaders/shader.frag", "ressources/shaders/shader.vert");
    }

    private void setup(int materialType, boolean hasTexture) {
        // Material type
        shader.set("materialType", materialType);
        
        // Day/Night
        shader.set("isNight", isNight);
        shader.set("hasTexture", hasTexture);
        
        // celestial body
        PVector celestialPos = isNight ? moonPosition : sunPosition;
        shader.set("celestialPos", celestialPos.x, celestialPos.y, celestialPos.z);
        
        // Headlight parameters
        shader.set("headlightAngle", PI/6);  // 30 degrés
        shader.set("headlightConcentration", 15.0);
        
        // car player and headlight parameters
        if (joueur != null) {
            PVector car1Pos = joueur.getDisplayPos();
            car1Pos.y -= 50;
            PVector car1Rot = joueur.getRotation();
            
            // Calculate car direction
            PVector carDir = calculateCarDirection(car1Rot);
            
            shader.set("car1On", isNight);
            shader.set("car1Pos", car1Pos.x, car1Pos.y, car1Pos.z);
            shader.set("car1Dir", carDir.x, carDir.y, carDir.z);
        } else {
            shader.set("car1On", false);
        }
        
        // car bot and headlight parameters
        if (bot != null) {
            PVector car2Pos = bot.getDisplayPos();
            car2Pos.y -= 50;
            PVector car2Rot = bot.getRotation();
            
            PVector carDir = calculateCarDirection(car2Rot);
            
            shader.set("car2On", isNight);
            shader.set("car2Pos", car2Pos.x, car2Pos.y, car2Pos.z);
            shader.set("car2Dir", carDir.x, carDir.y, carDir.z);
        } else {
            shader.set("car2On", false);
        }

        shader(shader);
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