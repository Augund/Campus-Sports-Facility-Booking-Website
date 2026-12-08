package practice;

import java.math.BigDecimal;

public class Facility {
    private final int id;
    private final String name;
    private final String category;
    private final BigDecimal hourlyRate;
    private final String status;

    public Facility(int id, String name, String category,
                    BigDecimal hourlyRate, String status) {
        this.id = id;
        this.name = name;
        this.category = category;
        this.hourlyRate = hourlyRate;
        this.status = status;
    }

    public int getId() {
        return id;
    }

    public String getName() {
        return name;
    }

    public String getCategory() {
        return category;
    }

    public BigDecimal getHourlyRate() {
        return hourlyRate;
    }

    public String getStatus() {
        return status;
    }
}