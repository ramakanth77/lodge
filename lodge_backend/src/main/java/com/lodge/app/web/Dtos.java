package com.lodge.app.web;

import java.math.BigDecimal;
import java.time.LocalDateTime;

class CheckInRequest {
    public Long roomId;
    public String guestName;
    public String mobile;
    public String email;
    public String nationality = "INDIAN";
    public String country;
    public String idProofType;
    public String idProofNumber;
    public String address;
    public String maskedAadhaar;
    public String gender;
    public String dateOfBirth;
    public boolean aadhaarVerified;
    public String aadhaarFrontPath;
    public String aadhaarBackPath;
    public BigDecimal advancePaid = BigDecimal.ZERO;
    public BigDecimal roomRent;
    public BigDecimal discount = BigDecimal.ZERO;
    public String source = "WALK_IN";
    public String sourceBookingId;
    public String agentName;
    public BigDecimal agentCommission = BigDecimal.ZERO;
    public String guestGstNumber;
    public String guestCompanyName;
    public String checkInSignaturePath;
    public boolean complimentaryBreakfast;
    public String tariffNote;
    public LocalDateTime wakeUpCallAt;
    public LocalDateTime expectedCheckoutAt;
}

class RoomRequest {
    public String number;
    public String type;
    public BigDecimal dailyRent;
}

class RoomStatusRequest {
    public String status;
}

class LoginRequest {
    public String username;
    public String password;
}

class ExpenseRequest {
    public String category;
    public String description;
    public BigDecimal amount;
}

class PaymentRequest {
    public BigDecimal amount;
    public String mode;
    public String note;
}

class ExtraChargeRequest {
    public String description;
    public BigDecimal amount;
}

class CheckoutRequest {
    public BigDecimal discount = BigDecimal.ZERO;
    public BigDecimal tax = BigDecimal.ZERO;
    public BigDecimal finalPayment = BigDecimal.ZERO;
    public String paymentMode = "CASH";
}

class ReservationRequest {
    public Long roomId;
    public String guestName;
    public String mobile;
    public String email;
    public String nationality = "INDIAN";
    public String country;
    public String idProofType;
    public String idProofNumber;
    public String address;
    public String source = "PHONE";
    public String sourceBookingId;
    public LocalDateTime reservedFrom;
    public LocalDateTime reservedTo;
    public BigDecimal roomRent;
    public BigDecimal advancePaid = BigDecimal.ZERO;
    public String note;
}

class KotRequest {
    public boolean paidNow;
    public String paymentMode = "CASH";
    public java.util.List<KotItemRequest> items = java.util.List.of();
}

class KotItemRequest {
    public String itemName;
    public BigDecimal price;
    public int quantity = 1;
}

class BookingUpdateRequest {
    public String guestName;
    public String mobile;
    public String email;
    public String nationality;
    public String country;
    public String idProofType;
    public String idProofNumber;
    public String address;
    public String source;
    public String sourceBookingId;
    public String agentName;
    public BigDecimal agentCommission;
    public String guestGstNumber;
    public String guestCompanyName;
    public String checkInSignaturePath;
    public Boolean complimentaryBreakfast;
    public String tariffNote;
    public LocalDateTime wakeUpCallAt;
}

class RoomShiftRequest {
    public Long newRoomId;
    public BigDecimal newRoomRent;
    public String reason;
}

class CompanionGuestRequest {
    public String name;
    public String mobile;
    public String nationality = "INDIAN";
    public String country;
    public String idProofType;
    public String idProofNumber;
    public String idProofFrontPath;
    public String idProofBackPath;
    public String signaturePath;
    public String address;
}

class SettingsRequest {
    public String lodgeName;
    public String ourGstNumber;
    public BigDecimal sgstPercent;
    public BigDecimal cgstPercent;
    public String address;
    public String phone;
    public String email;
}
