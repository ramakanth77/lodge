package com.lodge.app.model;

import jakarta.persistence.*;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "kot_orders")
public class KotOrder {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    @ManyToOne(optional = false)
    private Booking booking;
    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private KotStatus status = KotStatus.ADDED_TO_CHECKOUT;
    @Column(nullable = false)
    private BigDecimal totalAmount = BigDecimal.ZERO;
    private boolean paidNow;
    private LocalDateTime createdAt = LocalDateTime.now();
    @OneToMany(mappedBy = "kotOrder", cascade = CascadeType.ALL, orphanRemoval = true)
    private List<KotItem> items = new ArrayList<>();

    public Long getId() { return id; }
    public Booking getBooking() { return booking; }
    public void setBooking(Booking booking) { this.booking = booking; }
    public KotStatus getStatus() { return status; }
    public void setStatus(KotStatus status) { this.status = status; }
    public BigDecimal getTotalAmount() { return totalAmount; }
    public void setTotalAmount(BigDecimal totalAmount) { this.totalAmount = totalAmount; }
    public boolean isPaidNow() { return paidNow; }
    public void setPaidNow(boolean paidNow) { this.paidNow = paidNow; }
    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }
    public List<KotItem> getItems() { return items; }
    public void setItems(List<KotItem> items) { this.items = items; }
}
