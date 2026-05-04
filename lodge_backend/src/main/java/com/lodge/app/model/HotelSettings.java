package com.lodge.app.model;

import jakarta.persistence.*;
import java.math.BigDecimal;

@Entity
@Table(name = "hotel_settings")
public class HotelSettings {
    @Id
    private Long id = 1L;
    private String lodgeName = "Lodge Manager";
    private String ourGstNumber;
    private BigDecimal sgstPercent = BigDecimal.ZERO;
    private BigDecimal cgstPercent = BigDecimal.ZERO;
    @Column(length = 1000)
    private String address;
    private String phone;
    private String email;

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public String getLodgeName() { return lodgeName; }
    public void setLodgeName(String lodgeName) { this.lodgeName = lodgeName; }
    public String getOurGstNumber() { return ourGstNumber; }
    public void setOurGstNumber(String ourGstNumber) { this.ourGstNumber = ourGstNumber; }
    public BigDecimal getSgstPercent() { return sgstPercent; }
    public void setSgstPercent(BigDecimal sgstPercent) { this.sgstPercent = sgstPercent; }
    public BigDecimal getCgstPercent() { return cgstPercent; }
    public void setCgstPercent(BigDecimal cgstPercent) { this.cgstPercent = cgstPercent; }
    public String getAddress() { return address; }
    public void setAddress(String address) { this.address = address; }
    public String getPhone() { return phone; }
    public void setPhone(String phone) { this.phone = phone; }
    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }
}
