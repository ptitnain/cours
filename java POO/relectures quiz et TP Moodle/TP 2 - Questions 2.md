# TP 2 - Questions 2

*Java, section « Travail Pratique 2 - Véhicules ». Relecture de ma tentative sur Moodle ([lien](https://learning.esiea.fr/mod/quiz/review.php?attempt=37884&cmid=7040)).*

## Résumé

- **Statut** : Terminée
- **Commencé** : lundi 30 novembre 2026, 09:16
- **Terminé** : lundi 30 novembre 2026, 11:53
- **Durée** : 2 heures 37 min
- **Points** : 1,00/1,00
- **Note** : 19,00 sur 19,00 (100%)

## Question 1  (Correct; Note de 1,00 sur 1,00)



**Ma réponse :**

```
class Tool{
}

interface Powered{
    public int getForce();
}

interface Motorized extends Powered {
    int getFuelLevel();
}

interface Mobile {
    int LIMIT = 1000;
    Point3D getPosition();
    void goTo(Point3D position) throws TooFarException;
}

class TooFarException extends Exception {
    private Point3D from;
    private Point3D to;

    public TooFarException() {
        super();
    }

    public TooFarException(String message) {
        super(message);
    }

    public TooFarException(Point3D from, Point3D to) {
        super("Too far: from " + from + " to " + to);
        this.from = from;
        this.to = to;
    }
    public String toString() {
        return getClass().getName() + "[from=" + from + ", to=" + to + "]";
    }
}

class Machine extends Tool implements Powered {
    private int id;
    private String name;
    private LocalDate manDate;
    private int force;

    public Machine(){
        id = 0;
        name = null;
        manDate = null;
        force = 0;
    }

    public Machine(int id, String name, LocalDate manDate, int force){
        this.id = id;
        this.name = name;
        this.manDate = manDate;
        this.force = force;
    }

    public int getForce(){
        return force;
    }

    public String toString(){
        return getClass().getName() + "[id=" + id + ", name=" + name + ", manDate=" + manDate + ", force=" + getForce() + "]";
    }
    public boolean equals(Object object) {
        if (this == object) return true;
        if (object == null || getClass() != object.getClass()) return false;
        Machine other = (Machine) object;
        return id == other.id && force == other.force
                && Objects.equals(name, other.name)
                && Objects.equals(manDate, other.manDate);
    }
    public int hashCode() {
        return Objects.hash(id, name, manDate, force);
    }
}

class Engine extends Machine{
    private int fuelLevel;

    public Engine(){
        fuelLevel = 0;
    }

    public Engine(int id, String name, LocalDate manDate, int force, int fuelLevel){
        super(id, name, manDate, force);
        this.fuelLevel = fuelLevel;
    }

    public int getFuelLevel(){
        return fuelLevel;
    }

    public void setFuelLevel(int fuelLevel){
        this.fuelLevel = fuelLevel;
    }

    public String toString(){
        return super.toString() +"[fuelLevel=" + fuelLevel + "]";
    }
    public boolean equals(Object object) {
        if (!super.equals(object)) return false;
        Engine other = (Engine) object;
        return fuelLevel == other.fuelLevel;
    }
    public int hashCode() {
        return Objects.hash(super.hashCode(), fuelLevel);
    }
}

class Wheel {
    private String brand;

    public Wheel() {
        this("unknown");
    }

    public Wheel(String brand) {
        this.brand = brand;
    }
    public String toString() {
        return getClass().getName() + "[brand=" + brand + "]";
    }
    public boolean equals(Object object) {
        if (this == object) return true;
        if (object == null || getClass() != object.getClass()) return false;
        Wheel other = (Wheel) object;
        return Objects.equals(brand, other.brand);
    }
    public int hashCode() {
        return Objects.hash(brand);
    }
}

class Vehicle extends Machine implements Mobile, Comparable<Vehicle> {
    private Wheel[] wheels;
    protected Point3D position;

    public Vehicle() {
        super();
        this.wheels = new Wheel[] { new Wheel() };
        this.position = new Point3D();
    }

    public Vehicle(int id, String name, LocalDate manDate, int force, Wheel[] wheels, Point3D position) {
        super(id, name, manDate, force);
        if (wheels == null || wheels.length == 0) {
            wheels = new Wheel[] { new Wheel() };
        }
        this.wheels = wheels;
        this.position = position;
    }
    public String toString() {
        return super.toString() + "[wheels=" + Arrays.toString(wheels) + ", position=" + position + "]";
    }
    public boolean equals(Object object) {
        if (!super.equals(object)) return false;
        Vehicle other = (Vehicle) object;
        return Arrays.equals(wheels, other.wheels)
                && Objects.equals(position, other.position);
    }
    public int hashCode() {
        return Objects.hash(super.hashCode(), Arrays.hashCode(wheels), position);
    }
    public Point3D getPosition() {
        return position;
    }
    public void goTo(Point3D position) throws TooFarException {
        if (this.position.getDistance(position) > LIMIT) {
            throw new TooFarException(this.position, position);
        }
        this.position = position;
    }
    public final int compareTo(Vehicle vehicle) {
        int byRank = Integer.compare(this.rank(), vehicle.rank());
        if (byRank != 0) {
            return byRank;
        }
        return Integer.compare(this.wheels.length, vehicle.wheels.length);
    }

    protected int rank() {
        return 0;
    }
}

class MotorVehicle extends Vehicle implements Motorized {
    private ArrayList<Engine> engines;

    public MotorVehicle() {
        super();
        this.engines = new ArrayList<>();
    }

    public MotorVehicle(int id, String name, LocalDate manDate, int force, Wheel[] wheels,
                        Point3D position, Engine... engines) {
        super(id, name, manDate, force, wheels, position);
        this.engines = new ArrayList<>(Arrays.asList(engines));
    }

    public void addEngine(Engine engine) {
        engines.add(engine);
    }
    public int getForce() {
        int total = 0;
        for (Engine e : engines) {
            total += e.getForce();
        }
        return total;
    }
    public void goTo(Point3D position) {
        this.position = position;
    }
    protected int rank() {
        return 1 + getFuelLevel();
    }
    public int getFuelLevel() {
        int total = 0;
        for (Engine e : engines) {
            total += e.getFuelLevel();
        }
        return total;
    }
    public String toString() {
        return super.toString() + "[engines=" + Objects.toString(engines) + "]";
    }
    public boolean equals(Object object) {
        if (!super.equals(object)) return false;
        MotorVehicle other = (MotorVehicle) object;
        return Objects.equals(engines, other.engines);
    }
    public int hashCode() {
        return Objects.hash(super.hashCode(), engines);
    }
}

class Bicycle extends Vehicle {
}

class Car extends MotorVehicle {
}

class Bus extends MotorVehicle {
}
```

**Retour Moodle :**

```
FeedbackTous les tests ont été réussis ! CorrectNote pour cet envoi : 1,00/1,00.
```
