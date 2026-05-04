package com.lodge.app.model;

import jakarta.persistence.*;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "bookings")
public class Booking {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    @ManyToOne(optional = false)
    private Room room;
    @ManyToOne(optional = false, cascade = CascadeType.ALL)
    private Guest guest;
    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private BookingStatus status = BookingStatus.OPEN;
    @Column(nullable = false)
    private LocalDateTime checkInAt;
    private LocalDateTime expectedCheckoutAt;
    private LocalDateTime checkoutAt;
    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private BookingSource source = BookingSource.WALK_IN;
    private String sourceBookingId;
    private String agentName;
    private BigDecimal agentCommission = BigDecimal.ZERO;
    private String guestGstNumber;
    private String guestCompanyName;
    private String checkInSignaturePath;
    private boolean complimentaryBreakfast;
    private LocalDateTime wakeUpCallAt;
    @Column(length = 1000)
    private String tariffNote;
    @Column(nullable = false)
    private BigDecimal roomRent;
    @Column(nullable = false)
    private BigDecimal advancePaid = BigDecimal.ZERO;
    @Column(nullable = false)
    private BigDecimal extraCharges = BigDecimal.ZERO;
    @Column(nullable = false)
    private BigDecimal discount = BigDecimal.ZERO;
    @Column(nullable = false)
    private BigDecimal tax = BigDecimal.ZERO;
    @Column(nullable = false)
    private BigDecimal totalAmount = BigDecimal.ZERO;
    @Column(nullable = false)
    private BigDecimal paidAmount = BigDecimal.ZERO;
    @Column(nullable = false)
    private BigDecimal balanceAmount = BigDecimal.ZERO;

    public Long getId() { return id; }
    public Room getRoom() { return room; }
    public void setRoom(Room room) { this.room = room; }
    public Guest getGuest() { return guest; }
    public void setGuest(Guest guest) { this.guest = guest; }
    public BookingStatus getStatus() { return status; }
    public void setStatus(BookingStatus status) { this.status = status; }
    public LocalDateTime getCheckInAt() { return checkInAt; }
    public void setCheckInAt(LocalDateTime checkInAt) { this.checkInAt = checkInAt; }
    public LocalDateTime getExpectedCheckoutAt() { return expectedCheckoutAt; }
    public void setExpectedCheckoutAt(LocalDateTime expectedCheckoutAt) { this.expectedCheckoutAt = expectedCheckoutAt; }
    public LocalDateTime getCheckoutAt() { return checkoutAt; }
    public void setCheckoutAt(LocalDateTime checkoutAt) { this.checkoutAt = checkoutAt; }
    public BookingSource getSource() { return source; }
    public void setSource(BookingSource source) { this.source = source; }
    public String getSourceBookingId() { return sourceBookingId; }
    public void setSourceBookingId(String sourceBookingId) { this.sourceBookingId = sourceBookingId; }
    public String getAgentName() { return agentName; }
    public void setAgentName(String agentName) { this.agentName = agentName; }
    public BigDecimal getAgentCommission() { return agentCommission; }
    public void setAgentCommission(BigDecimal agentCommission) { this.agentCommission = agentCommission; }
    public String getGuestGstNumber() { return guestGstNumber; }
    public void setGuestGstNumber(String guestGstNumber) { this.guestGstNumber = guestGstNumber; }
    public String getGuestCompanyName() { return guestCompanyName; }
    public void setGuestCompanyName(String guestCompanyName) { this.guestCompanyName = guestCompanyName; }
    public String getCheckInSignaturePath() { return checkInSignaturePath; }
    public void setCheckInSignaturePath(String checkInSignaturePath) { this.checkInSignaturePath = checkInSignaturePath; }
    public boolean isComplimentaryBreakfast() { return complimentaryBreakfast; }
    public void setComplimentaryBreakfast(boolean complimentaryBreakfast) { this.complimentaryBreakfast = complimentaryBreakfast; }
    public LocalDateTime getWakeUpCallAt() { return wakeUpCallAt; }
    public void setWakeUpCallAt(LocalDateTime wakeUpCallAt) { this.wakeUpCallAt = wakeUpCallAt; }
    public String getTariffNote() { return tariffNote; }
    public void setTariffNote(String tariffNote) { this.tariffNote = tariffNote; }
    public BigDecimal getRoomRent() { return roomRent; }
    public void setRoomRent(BigDecimal roomRent) { this.roomRent = roomRent; }
    public BigDecimal getAdvancePaid() { return advancePaid; }
    public void setAdvancePaid(BigDecimal advancePaid) { this.advancePaid = advancePaid; }
    public BigDecimal getExtraCharges() { return extraCharges; }
    public void setExtraCharges(BigDecimal extraCharges) { this.extraCharges = extraCharges; }
    public BigDecimal getDiscount() { return discount; }
    public void setDiscount(BigDecimal discount) { this.discount = discount; }
    public BigDecimal getTax() { return tax; }
    public void setTax(BigDecimal tax) { this.tax = tax; }
    public BigDecimal getTotalAmount() { return totalAmount; }
    public void setTotalAmount(BigDecimal totalAmount) { this.totalAmount = totalAmount; }
    public BigDecimal getPaidAmount() { return paidAmount; }
    public void setPaidAmount(BigDecimal paidAmount) { this.paidAmount = paidAmount; }
    public BigDecimal getBalanceAmount() { return balanceAmount; }
    public void setBalanceAmount(BigDecimal balanceAmount) { this.balanceAmount = balanceAmount; }
}
