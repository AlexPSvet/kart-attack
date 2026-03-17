class Joueur {
    private Voiture car;
    private PVector posCamera;

    class Voiture {
        PShape car;

        public Voiture() {
            car = loadShape("ressources/Car.obj");
            car.scale(60);
        }

        public void draw() {
            shape(car);
        }
    }

    public Joueur() {
        car = new Voiture();
        posCamera = new PVector(0, 0);
    }

    public void draw() {
        beginCamera();
        rotateX(0.01 * frameCount);
        endCamera();
        car.draw();
    }
}