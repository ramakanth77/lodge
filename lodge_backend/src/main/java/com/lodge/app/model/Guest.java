package com.lodge.app.model;

import jakarta.persistence.*;

@Entity
@Table(name = "guests")
public class Guest {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    @Column(nullable = false)
    private String name;
    @Column(unique = true)
    private String mobile;
    private String email;
    private String nationality = "INDIAN";
    private String country;
    private String idProofType;
    private String idProofNumber;
    private String maskedAadhaar;
    private String gender;
    private String dateOfBirth;
    private boolean aadhaarVerified;
    private String aadhaarFrontPath;
    private String aadhaarBackPath;
    @Column(length = 1000)
    private String address;

    public Long getId() { return id; }
    public String getName() { return name; }
    public void setName(String name) { this.name = name; }
    public String getMobile() { return mobile; }
    public void setMobile(String mobile) { this.mobile = mobile; }
    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }
    public String getNationality() { return nationality; }
    public void setNationality(String nationality) { this.nationality = nationality; }
    public String getCountry() { return country; }
    public void setCountry(String country) { this.country = country; }
    public String getIdProofType() { return idProofType; }
    public void setIdProofType(String idProofType) { this.idProofType = idProofType; }
    public String getIdProofNumber() { return idProofNumber; }
    public void setIdProofNumber(String idProofNumber) { this.idProofNumber = idProofNumber; }
    public String getMaskedAadhaar() { return maskedAadhaar; }
    public void setMaskedAadhaar(String maskedAadhaar) { this.maskedAadhaar = maskedAadhaar; }
    public String getGender() { return gender; }
    public void setGender(String gender) { this.gender = gender; }
    public String getDateOfBirth() { return dateOfBirth; }
    public void setDateOfBirth(String dateOfBirth) { this.dateOfBirth = dateOfBirth; }
    public boolean isAadhaarVerified() { return aadhaarVerified; }
    public void setAadhaarVerified(boolean aadhaarVerified) { this.aadhaarVerified = aadhaarVerified; }
    public String getAadhaarFrontPath() { return aadhaarFrontPath; }
    public void setAadhaarFrontPath(String aadhaarFrontPath) { this.aadhaarFrontPath = aadhaarFrontPath; }
    public String getAadhaarBackPath() { return aadhaarBackPath; }
    public void setAadhaarBackPath(String aadhaarBackPath) { this.aadhaarBackPath = aadhaarBackPath; }
    public String getAddress() { return address; }
    public void setAddress(String address) { this.address = address; }
}
