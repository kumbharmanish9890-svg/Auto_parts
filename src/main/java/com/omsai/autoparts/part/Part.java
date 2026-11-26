package com.omsai.autoparts.part;

import jakarta.persistence.*;
import java.math.BigDecimal;

@Entity
@Table(name = "parts")
public class Part {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    private String name;
    private String brand;
    @Column(name = "compatible_models")
    private String compatibleModels;
    private BigDecimal price;
    private int stock;
    @Column(name = "gst_rate")
    private BigDecimal gstRate;
    private boolean active = true;

    public Long getId() { return id; }
    public String getName() { return name; }
    public void setName(String name) { this.name = name; }
    public String getBrand() { return brand; }
    public void setBrand(String brand) { this.brand = brand; }
    public String getCompatibleModels() { return compatibleModels; }
    public void setCompatibleModels(String m) { this.compatibleModels = m; }
    public BigDecimal getPrice() { return price; }
    public void setPrice(BigDecimal price) { this.price = price; }
    public int getStock() { return stock; }
    public void setStock(int stock) { this.stock = stock; }
    public BigDecimal getGstRate() { return gstRate; }
    public void setGstRate(BigDecimal gstRate) { this.gstRate = gstRate; }
    public boolean isActive() { return active; }
    public void setActive(boolean active) { this.active = active; }
}
