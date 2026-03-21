class Joueur {
    private Voiture car;
    private PVector posCamera;

    float distance = 300; // distance à la voiture

    class Voiture {
        PShape model;

        PVector position;
        float rotationY;
        float speed;

        public Voiture() {
            model = loadShape("ressources/Car.obj");
            model.scale(30);
            position = new PVector(0, 0, 0);
            rotationY = 0;
            speed = 0;
        }

        public void draw() {
            update();
            car.control(forward, backward, left, right);

            pushMatrix();
            translate(position.x, position.y, position.z);
            rotateY(rotationY);
            rotateX(PI); // orienter la voiture à plat
            rotateY(PI); // orienter la voiture sur bonne direction
            shape(model);
            popMatrix();
        }

        public void update() {
            // avancer dans la direction de rotation
            position.x += sin(rotationY) * speed;
            position.z += cos(rotationY) * speed;
        }

        public void move(float dx, float dz) {
            position.x += dx;
            position.z += dz;
        }

        public void control(boolean f, boolean b, boolean l, boolean r) {
            if (f) speed = 20;
            else if (b) speed = -2;
            else speed = 0;

            if (l) rotationY += 0.05;
            if (r) rotationY -= 0.05;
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
        float angleY = map(mouseY, 0, height, PI/4, -PI/4); // hauteur limitée

        // Conversion sphérique à cartésien
        posCamera.x = distance * cos(angleY) * cos(angleX);
        posCamera.y = distance * sin(angleY);
        posCamera.z = distance * cos(angleY) * sin(angleX);

        PVector carPos = car.getPosition();
        camera(
            posCamera.x + carPos.x, posCamera.y + carPos.y, posCamera.z + carPos.z,
            carPos.x, carPos.y, carPos.z, // point de vue vers la voiture
            0, 1, 0
        );

        car.draw();
    }

    public void zoom(float e) {
        distance += e * 20;
        distance = constrain(distance, 100, 1000);
    }

    public PVector getCam() {
        PVector posCar = car.getPosition();
        return new PVector (posCamera.x + posCar.x, posCamera.y + posCar.y, posCamera.z + posCar.z);
    }
}