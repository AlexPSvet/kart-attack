class Joueur {
    private Voiture car;
    private PVector posCamera;

    float distance = 300; // distance à la voiture

    class Voiture {
        PShape model;
        PVector position;

        public Voiture() {
            model = loadShape("ressources/Car.obj");
            model.scale(60);
            position = new PVector(0, 0, 0);
        }

        public void draw() {
            shape(model);
        }

        public void move(float dx, float dz) {
            position.x += dx;
            position.z += dz;
        }

        public PVector getPosition() {
            return position;
        }

        public void setPosition(float x, float z) {
            position.x = x;
            position.z = z;
        }
    }

    public Joueur() {
        car = new Voiture();
        posCamera = new PVector();
    }

    public void draw() {
        float angleX = map(mouseX, 0, width, -PI, PI); // rotation horizontale
        float angleY = map(mouseY, 0, height, -PI/4, PI/4); // hauteur limitée

        // Conversion sphérique à cartésien
        posCamera.x = distance * cos(angleY) * cos(angleX);
        posCamera.y = distance * sin(angleY);
        posCamera.z = distance * cos(angleY) * sin(angleX);

        PVector carPos = car.getPosition();
        camera(
            posCamera.x, posCamera.y, posCamera.z,
            carPos.x, carPos.y, carPos.z, // point de vue vers la voiture
            0, 1, 0
        );

        pushMatrix();
        rotateX(PI);
        car.draw();
        popMatrix();
    }

    public void zoom(float e) {
        distance += e * 20;
        distance = constrain(distance, 100, 1000);
    }
}