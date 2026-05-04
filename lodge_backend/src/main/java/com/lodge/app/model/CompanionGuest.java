package com.lodge.app.model;

import jakarta.persistence.*;

@Entity
@Table(name = "companion_guests")
public class CompanionGuest {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    @ManyToOne(optional = false)
    private Booking booking;
    @Column(nullable = false)
    private String name;
    private String mobile;
    private String nationality = "INDIAN";
    private String country;
    private String idProofType;
    private String idProofNumber;
    private String idProofFrontPath;
    private String idProofBackPath;
    private String signaturePath;
    @Column(length = 1000)
    private String address;

    public Long getId() { return id; }
    public Booking getBooking() { return booking; }
    public void setBooking(Booking booking) { this.booking = booking; }
    public String getName() { return name; }
    public void setName(String name) { this.name = name; }
    public String getMobile() { return mobile; }
    public void setMobile(String mobile) { this.mobile = mobile; }
    public String getNationality() { return nationality; }
    public void setNationality(String nationality) { this.nationality = nationality; }
    public String getCountry() { return country; }
    public void setCountry(String country) { this.country = country; }
    public String getIdProofType() { return idProofType; }
    public void setIdProofType(String idProofType) { this.idProofType = idProofType; }
    public String getIdProofNumber() { return idProofNumber; }
    public void setIdProofNumber(String idProofNumber) { this.idProofNumber = idProofNumber; }
    public String getIdProofFrontPath() { return idProofFrontPath; }
    public void setIdProofFrontPath(String idProofFrontPath) { this.idProofFrontPath = idProofFrontPath; }
    public String getIdProofBackPath() { return idProofBackPath; }
    public void setIdProofBackPath(String idProofBackPath) { this.idProofBackPath = idProofBackPath; }
    public String getSignaturePath() { return signaturePath; }
    public void setSignaturePath(String signaturePath) { this.signaturePath = signaturePath; }
    public String getAddress() { return address; }
    public void setAddress(String address) { this.address = address; }
}
