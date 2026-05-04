package com.lodge.app.model;

import jakarta.persistence.*;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "reservations")
public class Reservation {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    @ManyToOne(optional = false)
    private Room room;
    @ManyToOne(optional = false, cascade = CascadeType.ALL)
    private Guest guest;
    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private ReservationStatus status = ReservationStatus.RESERVED;
    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private BookingSource source = BookingSource.PHONE;
    private String sourceBookingId;
    private String email;
    @Column(nullable = false)
    private LocalDateTime reservedFrom;
    @Column(nullable = false)
    private LocalDateTime reservedTo;
    @Column(nullable = false)
    private BigDecimal roomRent;
    @Column(nullable = false)
    private BigDecimal advancePaid = BigDecimal.ZERO;
    private String note;
    private boolean confirmationSent;
    private LocalDateTime createdAt = LocalDateTime.now();

    public Long getId() { return id; }
    public Room getRoom() { return room; }
    public void setRoom(Room room) { this.room = room; }
    public Guest getGuest() { return guest; }
    public void setGuest(Guest guest) { this.guest = guest; }
    public ReservationStatus getStatus() { return status; }
    public void setStatus(ReservationStatus status) { this.status = status; }
    public BookingSource getSource() { return source; }
    public void setSource(BookingSource source) { this.source = source; }
    public String getSourceBookingId() { return sourceBookingId; }
    public void setSourceBookingId(String sourceBookingId) { this.sourceBookingId = sourceBookingId; }
    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }
    public LocalDateTime getReservedFrom() { return reservedFrom; }
    public void setReservedFrom(LocalDateTime reservedFrom) { this.reservedFrom = reservedFrom; }
    public LocalDateTime getReservedTo() { return reservedTo; }
    public void setReservedTo(LocalDateTime reservedTo) { this.reservedTo = reservedTo; }
    public BigDecimal getRoomRent() { return roomRent; }
    public void setRoomRent(BigDecimal roomRent) { this.roomRent = roomRent; }
    public BigDecimal getAdvancePaid() { return advancePaid; }
    public void setAdvancePaid(BigDecimal advancePaid) { this.advancePaid = advancePaid; }
    public String getNote() { return note; }
    public void setNote(String note) { this.note = note; }
    public boolean isConfirmationSent() { return confirmationSent; }
    public void setConfirmationSent(boolean confirmationSent) { this.confirmationSent = confirmationSent; }
    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }
}
