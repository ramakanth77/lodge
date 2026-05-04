package com.lodge.app.model;

import jakarta.persistence.*;
import java.math.BigDecimal;

@Entity
@Table(name = "kot_items")
public class KotItem {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    @ManyToOne(optional = false)
    private KotOrder kotOrder;
    @Column(nullable = false)
    private String itemName;
    @Column(nullable = false)
    private BigDecimal price;
    @Column(nullable = false)
    private int quantity;
    @Column(nullable = false)
    private BigDecimal lineTotal;

    public Long getId() { return id; }
    public KotOrder getKotOrder() { return kotOrder; }
    public void setKotOrder(KotOrder kotOrder) { this.kotOrder = kotOrder; }
    public String getItemName() { return itemName; }
    public void setItemName(String itemName) { this.itemName = itemName; }
    public BigDecimal getPrice() { return price; }
    public void setPrice(BigDecimal price) { this.price = price; }
    public int getQuantity() { return quantity; }
    public void setQuantity(int quantity) { this.quantity = quantity; }
    public BigDecimal getLineTotal() { return lineTotal; }
    public void setLineTotal(BigDecimal lineTotal) { this.lineTotal = lineTotal; }
}
