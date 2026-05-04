import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

void main() {
  runApp(const LodgeApp());
}

const apiBase = 'http://localhost:8080/api';
const rupee = '₹';

extension FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull {
    final iterator = this.iterator;
    return iterator.moveNext() ? iterator.current : null;
  }
}

class LodgeApp extends StatelessWidget {
  const LodgeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Lodge Manager',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff2563eb)),
        useMaterial3: true,
      ),
      home: const LoginPage(),
    );
  }
}

class Api {
  Future<Map<String, dynamic>> login(String username, String password) async {
    final res = await http.post(
      Uri.parse('$apiBase/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'username': username, 'password': password}),
    );
    if (res.statusCode >= 400) throw Exception(res.body);
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  Future<List<dynamic>> rooms() async {
    final res = await http.get(Uri.parse('$apiBase/rooms'));
    if (res.statusCode >= 400) throw Exception(res.body);
    return jsonDecode(res.body) as List<dynamic>;
  }

  Future<void> addRoom(String number, String type, int rent) async {
    final res = await http.post(
      Uri.parse('$apiBase/rooms'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'number': number, 'type': type, 'dailyRent': rent}),
    );
    if (res.statusCode >= 400) throw Exception(res.body);
  }

  Future<void> setRoomStatus(int roomId, String status) async {
    final res = await http.post(
      Uri.parse('$apiBase/rooms/$roomId/status'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'status': status}),
    );
    if (res.statusCode >= 400) throw Exception(res.body);
  }

  Future<List<dynamic>> openBookings() async {
    final res = await http.get(Uri.parse('$apiBase/bookings/open'));
    if (res.statusCode >= 400) throw Exception(res.body);
    return jsonDecode(res.body) as List<dynamic>;
  }

  Future<List<dynamic>> reservations() async {
    final res = await http.get(Uri.parse('$apiBase/reservations'));
    if (res.statusCode >= 400) throw Exception(res.body);
    return jsonDecode(res.body) as List<dynamic>;
  }

  Future<List<dynamic>> calendar(DateTime date) async {
    final day = DateFormat('yyyy-MM-dd').format(date);
    final res = await http.get(Uri.parse('$apiBase/calendar?date=$day'));
    if (res.statusCode >= 400) throw Exception(res.body);
    return jsonDecode(res.body) as List<dynamic>;
  }

  Future<void> createReservation(Map<String, dynamic> body) async {
    final res = await http.post(
      Uri.parse('$apiBase/reservations'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );
    if (res.statusCode >= 400) throw Exception(res.body);
  }

  Future<void> checkInReservation(int reservationId) async {
    final res = await http.post(Uri.parse('$apiBase/reservations/$reservationId/check-in'));
    if (res.statusCode >= 400) throw Exception(res.body);
  }

  Future<void> cancelReservation(int reservationId) async {
    final res = await http.post(Uri.parse('$apiBase/reservations/$reservationId/cancel'));
    if (res.statusCode >= 400) throw Exception(res.body);
  }

  Future<void> noShowReservation(int reservationId) async {
    final res = await http.post(Uri.parse('$apiBase/reservations/$reservationId/no-show'));
    if (res.statusCode >= 400) throw Exception(res.body);
  }

  Future<void> sendReservationConfirmation(int reservationId) async {
    final res = await http.post(Uri.parse('$apiBase/reservations/$reservationId/send-confirmation'));
    if (res.statusCode >= 400) throw Exception(res.body);
  }

  Future<Map<String, dynamic>> todayReport() async {
    final res = await http.get(Uri.parse('$apiBase/reports/today'));
    if (res.statusCode >= 400) throw Exception(res.body);
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> checkIn(Map<String, dynamic> body) async {
    final res = await http.post(
      Uri.parse('$apiBase/bookings/check-in'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );
    if (res.statusCode >= 400) throw Exception(res.body);
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  Future<void> addPayment(int bookingId, int amount, String mode) async {
    final res = await http.post(
      Uri.parse('$apiBase/bookings/$bookingId/payment'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'amount': amount, 'mode': mode, 'note': 'Reception payment'}),
    );
    if (res.statusCode >= 400) throw Exception(res.body);
  }

  Future<void> addExtraCharge(int bookingId, String description, int amount) async {
    final res = await http.post(
      Uri.parse('$apiBase/bookings/$bookingId/extra-charge'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'description': description, 'amount': amount}),
    );
    if (res.statusCode >= 400) throw Exception(res.body);
  }

  Future<void> checkout(int bookingId, int finalPayment, int discount) async {
    final res = await http.post(
      Uri.parse('$apiBase/bookings/$bookingId/checkout'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'finalPayment': finalPayment, 'discount': discount, 'paymentMode': 'CASH'}),
    );
    if (res.statusCode >= 400) throw Exception(res.body);
  }

  Future<void> updateBooking(int bookingId, Map<String, dynamic> body) async {
    final res = await http.put(
      Uri.parse('$apiBase/bookings/$bookingId'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );
    if (res.statusCode >= 400) throw Exception(res.body);
  }

  Future<void> shiftRoom(int bookingId, int newRoomId, int newRent) async {
    final res = await http.post(
      Uri.parse('$apiBase/bookings/$bookingId/shift-room'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'newRoomId': newRoomId, 'newRoomRent': newRent, 'reason': 'Reception room shift'}),
    );
    if (res.statusCode >= 400) throw Exception(res.body);
  }

  Future<Map<String, dynamic>> bill(int bookingId) async {
    final res = await http.get(Uri.parse('$apiBase/bookings/$bookingId/bill'));
    if (res.statusCode >= 400) throw Exception(res.body);
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  Future<void> addKot(int bookingId, List<Map<String, dynamic>> items, bool paidNow) async {
    final res = await http.post(
      Uri.parse('$apiBase/bookings/$bookingId/kot'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'paidNow': paidNow, 'paymentMode': 'CASH', 'items': items}),
    );
    if (res.statusCode >= 400) throw Exception(res.body);
  }

  Future<List<dynamic>> kotOrders(int bookingId) async {
    final res = await http.get(Uri.parse('$apiBase/bookings/$bookingId/kot'));
    if (res.statusCode >= 400) throw Exception(res.body);
    return jsonDecode(res.body) as List<dynamic>;
  }

  Future<void> addCompanionGuest(int bookingId, Map<String, dynamic> body) async {
    final res = await http.post(
      Uri.parse('$apiBase/bookings/$bookingId/companions'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );
    if (res.statusCode >= 400) throw Exception(res.body);
  }

  Future<Map<String, dynamic>> settings() async {
    final res = await http.get(Uri.parse('$apiBase/settings'));
    if (res.statusCode >= 400) throw Exception(res.body);
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  Future<void> saveSettings(Map<String, dynamic> body) async {
    final res = await http.put(
      Uri.parse('$apiBase/settings'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );
    if (res.statusCode >= 400) throw Exception(res.body);
  }

  Future<List<dynamic>> expensesToday() async {
    final res = await http.get(Uri.parse('$apiBase/expenses/today'));
    if (res.statusCode >= 400) throw Exception(res.body);
    return jsonDecode(res.body) as List<dynamic>;
  }

  Future<void> addExpense(String category, String description, int amount) async {
    final res = await http.post(
      Uri.parse('$apiBase/expenses'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'category': category, 'description': description, 'amount': amount}),
    );
    if (res.statusCode >= 400) throw Exception(res.body);
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final api = Api();
  final username = TextEditingController(text: 'admin');
  final password = TextEditingController(text: 'admin');
  bool loading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SizedBox(
          width: 420,
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                const Text('Lodge Manager', style: TextStyle(fontSize: 34, fontWeight: FontWeight.w900)),
                const SizedBox(height: 8),
                const Text('Reception login'),
                const SizedBox(height: 24),
                TextField(controller: username, decoration: const InputDecoration(labelText: 'Username')),
                const SizedBox(height: 12),
                TextField(controller: password, obscureText: true, decoration: const InputDecoration(labelText: 'Password')),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: loading
                      ? null
                      : () async {
                          setState(() => loading = true);
                          try {
                            await api.login(username.text, password.text);
                            if (!mounted) return;
                            Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const DashboardPage()));
                          } catch (error) {
                            if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Login failed: $error')));
                          } finally {
                            if (mounted) setState(() => loading = false);
                          }
                        },
                  child: Text(loading ? 'Checking...' : 'Login'),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});
  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final api = Api();
  late Future<void> load;
  List<dynamic> rooms = [];
  List<dynamic> bookings = [];
  List<dynamic> reservations = [];
  List<dynamic> calendarRows = [];
  List<dynamic> expenses = [];
  Map<String, dynamic> report = {};
  int page = 0;
  DateTime selectedCalendarDate = DateTime.now();
  String workspaceTitle = 'Room Desk';
  Map<String, dynamic>? workspaceRoom;
  Map<String, dynamic>? workspaceBooking;
  Map<String, dynamic>? workspaceReservation;
  final inlineKotTea = TextEditingController(text: '0');
  final inlineKotCoffee = TextEditingController(text: '0');
  final inlineKotBreakfast = TextEditingController(text: '0');
  final inlineKotWater = TextEditingController(text: '0');
  bool inlineKotPaidNow = false;

  @override
  void initState() {
    super.initState();
    load = refreshUi();
  }

  Future<void> refresh() async {
    final values = await Future.wait([api.rooms(), api.openBookings(), api.reservations(), api.calendar(selectedCalendarDate), api.todayReport(), api.expensesToday()]);
    rooms = values[0] as List<dynamic>;
    bookings = values[1] as List<dynamic>;
    reservations = values[2] as List<dynamic>;
    calendarRows = values[3] as List<dynamic>;
    report = values[4] as Map<String, dynamic>;
    expenses = values[5] as List<dynamic>;
  }

  Future<void> refreshUi() async {
    await refresh();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lodge Manager'),
        actions: [IconButton(onPressed: () => setState(() { load = refreshUi(); }), icon: const Icon(Icons.refresh))],
      ),
      body: FutureBuilder<void>(
        future: load,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator());
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text('Backend not reachable.\n\nStart Spring Boot on http://localhost:8080\n\n${snapshot.error}', textAlign: TextAlign.center),
              ),
            );
          }
          return Row(
            children: [
              NavigationRail(
                selectedIndex: page,
                onDestinationSelected: (value) => setState(() => page = value),
                labelType: NavigationRailLabelType.all,
                destinations: const [
                  NavigationRailDestination(icon: Icon(Icons.meeting_room), label: Text('Rooms')),
                  NavigationRailDestination(icon: Icon(Icons.event_available), label: Text('Bookings')),
                  NavigationRailDestination(icon: Icon(Icons.hotel), label: Text('Guests')),
                  NavigationRailDestination(icon: Icon(Icons.bar_chart), label: Text('Reports')),
                  NavigationRailDestination(icon: Icon(Icons.receipt_long), label: Text('Expenses')),
                  NavigationRailDestination(icon: Icon(Icons.settings), label: Text('Settings')),
                ],
              ),
              const VerticalDivider(width: 1),
              Expanded(child: [roomsPage(), reservationsPage(), guestsPage(), reportsPage(), expensesPage(), settingsPage()][page]),
              if (workspaceRoom != null || workspaceBooking != null || workspaceReservation != null) ...[
                const VerticalDivider(width: 1),
                SizedBox(width: 430, child: workspacePanel()),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget roomsPage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        summaryStrip(),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
          child: Wrap(spacing: 8, children: [
            OutlinedButton.icon(onPressed: () => shiftCalendarDate(-1), icon: const Icon(Icons.chevron_left), label: const Text('Previous Day')),
            OutlinedButton.icon(onPressed: pickDashboardDate, icon: const Icon(Icons.calendar_month), label: Text(DateFormat('dd MMM yyyy').format(selectedCalendarDate), style: const TextStyle(fontWeight: FontWeight.w900))),
            OutlinedButton.icon(onPressed: () => shiftCalendarDate(1), icon: const Icon(Icons.chevron_right), label: const Text('Next Day')),
            FilledButton.icon(onPressed: showAddRoom, icon: const Icon(Icons.add), label: const Text('Add Room')),
            FilledButton.icon(onPressed: () => showReservationDialog(), icon: const Icon(Icons.event_available), label: const Text('Advance Booking')),
            OutlinedButton.icon(onPressed: () => setState(() { load = refreshUi(); }), icon: const Icon(Icons.refresh), label: const Text('Refresh')),
          ]),
        ),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 210, mainAxisExtent: 190, crossAxisSpacing: 10, mainAxisSpacing: 10),
            itemCount: calendarRows.isEmpty ? rooms.length : calendarRows.length,
            itemBuilder: (context, index) {
              final row = calendarRows.isEmpty ? null : calendarRows[index] as Map<String, dynamic>;
              final room = row == null ? rooms[index] as Map<String, dynamic> : row['room'] as Map<String, dynamic>;
              final status = row == null ? room['status'] as String : row['calendarStatus'] as String;
              final activeBooking = row == null ? activeBookingForRoom(room) : row['booking'] as Map<String, dynamic>?;
              final activeReservation = row == null ? activeReservationForRoom(room) : row['reservation'] as Map<String, dynamic>?;
              return Card(
                color: roomColor(status),
                child: InkWell(
                  onTap: () => openWorkspace(room: room, booking: activeBooking, reservation: activeReservation),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(child: Text(room['number'].toString(), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900), maxLines: 1, overflow: TextOverflow.ellipsis)),
                            Flexible(child: Align(alignment: Alignment.centerRight, child: statusPill(status))),
                          ],
                        ),
                        Text(room['type'] ?? '-', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12)),
                        if (activeBooking != null) ...[
                          const Spacer(),
                          Text((activeBooking['guest'] as Map<String, dynamic>)['name'] ?? '-', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w900)),
                          Text('$rupee${activeBooking['balanceAmount'] ?? 0}', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.red.shade700, fontWeight: FontWeight.w900)),
                          roomActionIcons(room, activeBooking: activeBooking),
                        ] else if (activeReservation != null) ...[
                          const Spacer(),
                          Text((activeReservation['guest'] as Map<String, dynamic>)['name'] ?? '-', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w900)),
                          Text('Adv $rupee${activeReservation['advancePaid'] ?? 0}', maxLines: 1, overflow: TextOverflow.ellipsis),
                          roomActionIcons(room, activeReservation: activeReservation),
                        ] else ...[
                          const Spacer(),
                          Text('$rupee${room['dailyRent'] ?? 0}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w900)),
                          roomActionIcons(room),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget guestsPage() {
    if (bookings.isEmpty) return const Center(child: Text('No occupied rooms'));
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: bookings.length,
      itemBuilder: (context, index) {
        final booking = bookings[index] as Map<String, dynamic>;
        final guest = booking['guest'] as Map<String, dynamic>;
        final room = booking['room'] as Map<String, dynamic>;
        return Card(
          child: ListTile(
            title: Text('${guest['name']} - Room ${room['number']}', style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('Mobile: ${guest['mobile'] ?? '-'}  In: ${shortDate(booking['checkInAt'])}  Out: ${shortDate(booking['expectedCheckoutAt'])}'),
            trailing: Wrap(spacing: 8, children: [
              SizedBox(width: 120, child: amountRow('Balance', booking['balanceAmount'], danger: true)),
              FilledButton.tonal(onPressed: () => openWorkspace(room: room, booking: booking, mode: 'Edit / Guest Desk'), child: const Text('Open')),
              FilledButton.tonal(onPressed: () => openWorkspace(room: room, booking: booking, mode: 'KOT Order'), child: const Text('KOT')),
              FilledButton(onPressed: () => openWorkspace(room: room, booking: booking, mode: 'Settle Bill'), child: const Text('Settle')),
            ]),
          ),
        );
      },
    );
  }

  Widget reservationsPage() {
    return Column(children: [
      Padding(
        padding: const EdgeInsets.all(16),
        child: Row(children: [
          Expanded(child: Text('Advance Bookings (${reservations.length})', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900))),
          FilledButton.icon(onPressed: () => showReservationDialog(), icon: const Icon(Icons.add), label: const Text('New Booking')),
        ]),
      ),
      Expanded(
        child: reservations.isEmpty
            ? const Center(child: Text('No advance bookings'))
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: reservations.length,
                itemBuilder: (context, index) {
                  final reservation = reservations[index] as Map<String, dynamic>;
                  final guest = reservation['guest'] as Map<String, dynamic>;
                  final room = reservation['room'] as Map<String, dynamic>;
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        SizedBox(
                          width: 210,
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text('Room ${room['number']} - ${guest['name']}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                            Text('Mobile: ${guest['mobile'] ?? '-'}'),
                            Text('Email: ${reservation['email'] ?? '-'}'),
                          ]),
                        ),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text('${sourceText(reservation['source'])}  ID: ${reservation['sourceBookingId'] ?? '-'}'),
                            Text('From: ${shortDate(reservation['reservedFrom'])}'),
                            Text('To: ${shortDate(reservation['reservedTo'])}'),
                            Text('Confirmation: ${reservation['confirmationSent'] == true ? 'Sent' : 'Not sent'}'),
                          ]),
                        ),
                        SizedBox(
                          width: 160,
                          child: Column(children: [
                            amountRow('Rent', reservation['roomRent']),
                            amountRow('Advance', reservation['advancePaid']),
                          ]),
                        ),
                        const SizedBox(width: 12),
                        Wrap(spacing: 8, runSpacing: 8, children: [
                          FilledButton(onPressed: () => reservationAction(reservation, api.checkInReservation), child: const Text('Check-in')),
                          FilledButton.tonal(onPressed: () => reservationAction(reservation, api.sendReservationConfirmation), child: const Text('Email')),
                          OutlinedButton(onPressed: () => reservationAction(reservation, api.noShowReservation), child: const Text('No-show')),
                          OutlinedButton(onPressed: () => reservationAction(reservation, api.cancelReservation), child: const Text('Cancel')),
                        ]),
                      ]),
                    ),
                  );
                },
              ),
      ),
    ]);
  }

  Widget reportsPage() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        reportTile('Today collection', report['todayCollection']),
        reportTile('Cash collection', report['cashCollection']),
        reportTile('UPI collection', report['upiCollection']),
        reportTile('Checked-out sales', report['checkedOutSales']),
        reportTile('Today expenses', report['todayExpenses']),
        reportTile('Monthly income', report['monthlyIncome']),
        reportTile('Pending payments', report['pendingPayments']),
        reportTile('Occupied rooms', report['occupiedRooms']),
        reportTile('Vacant rooms', report['vacantRooms']),
        reportTile('Cleaning rooms', report['cleaningRooms']),
        reportTile('Reserved rooms', report['reservedRooms']),
        const SizedBox(height: 16),
        const Text('Room-wise revenue', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
        for (final row in (report['roomRevenue'] as List<dynamic>? ?? []))
          reportTile('Room ${(row as Map<String, dynamic>)['room']}', row['revenue']),
      ],
    );
  }

  Widget expensesPage() {
    final total = expenses.fold<num>(0, (sum, e) => sum + ((e as Map<String, dynamic>)['amount'] as num));
    return Column(children: [
      Padding(
        padding: const EdgeInsets.all(16),
        child: Row(children: [
          Expanded(child: Text('Today Expenses: $rupee$total', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900))),
          FilledButton.icon(onPressed: showAddExpense, icon: const Icon(Icons.add), label: const Text('Add Expense')),
        ]),
      ),
      Expanded(
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: expenses.length,
          itemBuilder: (_, index) {
            final e = expenses[index] as Map<String, dynamic>;
            return Card(child: ListTile(title: Text(e['description'] ?? 'Expense'), subtitle: Text(e['category'] ?? 'General'), trailing: Text('$rupee${e['amount']}', style: const TextStyle(fontWeight: FontWeight.w900))));
          },
        ),
      ),
    ]);
  }

  Widget settingsPage() {
    return FutureBuilder<Map<String, dynamic>>(
      future: api.settings(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final data = snapshot.data!;
        final lodgeName = TextEditingController(text: data['lodgeName']?.toString() ?? '');
        final gst = TextEditingController(text: data['ourGstNumber']?.toString() ?? '');
        final sgst = TextEditingController(text: data['sgstPercent']?.toString() ?? '0');
        final cgst = TextEditingController(text: data['cgstPercent']?.toString() ?? '0');
        final address = TextEditingController(text: data['address']?.toString() ?? '');
        final phone = TextEditingController(text: data['phone']?.toString() ?? '');
        final email = TextEditingController(text: data['email']?.toString() ?? '');
        return ListView(padding: const EdgeInsets.all(24), children: [
          const Text('Settings', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
          const SizedBox(height: 16),
          TextField(controller: lodgeName, decoration: const InputDecoration(labelText: 'Lodge name')),
          TextField(controller: gst, decoration: const InputDecoration(labelText: 'Our GST number')),
          Row(children: [
            Expanded(child: TextField(controller: sgst, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'SGST %'))),
            const SizedBox(width: 12),
            Expanded(child: TextField(controller: cgst, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'CGST %'))),
          ]),
          TextField(controller: address, decoration: const InputDecoration(labelText: 'Address')),
          TextField(controller: phone, decoration: const InputDecoration(labelText: 'Phone')),
          TextField(controller: email, decoration: const InputDecoration(labelText: 'Email')),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton(
              onPressed: () async {
                await api.saveSettings({
                  'lodgeName': lodgeName.text,
                  'ourGstNumber': gst.text,
                  'sgstPercent': double.tryParse(sgst.text) ?? 0,
                  'cgstPercent': double.tryParse(cgst.text) ?? 0,
                  'address': address.text,
                  'phone': phone.text,
                  'email': email.text,
                });
                if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Settings saved')));
              },
              child: const Text('Save Settings'),
            ),
          ),
        ]);
      },
    );
  }

  Widget summaryStrip() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Wrap(spacing: 12, runSpacing: 8, children: [
        metric('Occupied', report['occupiedRooms']),
        metric('Vacant', report['vacantRooms']),
        metric('Today', '$rupee${report['todayCollection'] ?? 0}'),
        metric('Pending', '$rupee${report['pendingPayments'] ?? 0}'),
      ]),
    );
  }

  Widget metric(String label, Object? value) => Chip(label: Text('$label: ${value ?? 0}', style: const TextStyle(fontWeight: FontWeight.bold)));

  Widget reportTile(String label, Object? value) => Card(child: ListTile(title: Text(label), trailing: Text(value?.toString() ?? '0', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900))));

  Map<String, dynamic>? activeBookingForRoom(Map<String, dynamic> room) {
    return bookings.cast<Map<String, dynamic>>().where((booking) => ((booking['room'] as Map<String, dynamic>)['id']) == room['id']).firstOrNull;
  }

  Map<String, dynamic>? activeReservationForRoom(Map<String, dynamic> room) {
    return reservations.cast<Map<String, dynamic>>().where((reservation) => ((reservation['room'] as Map<String, dynamic>)['id']) == room['id']).firstOrNull;
  }

  String sourceText(Object? value) {
    return (value ?? 'PHONE').toString().replaceAll('_', ' ');
  }

  Future<void> reservationAction(Map<String, dynamic> reservation, Future<void> Function(int) action) async {
    await action(reservation['id'] as int);
    if (mounted) setState(() { load = refreshUi(); });
  }

  String shortDate(dynamic value) {
    if (value == null) return '-';
    final parsed = DateTime.tryParse(value.toString());
    if (parsed == null) return '-';
    return DateFormat('dd MMM, h:mm a').format(parsed);
  }

  Widget amountRow(String label, Object? amount, {bool danger = false}) {
    return Row(
      children: [
        Expanded(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14))),
        Text(
          '$rupee${amount ?? 0}',
          textAlign: TextAlign.right,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: danger ? Colors.red.shade700 : Colors.black87),
        ),
      ],
    );
  }

  Widget statusPill(String status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: Colors.white.withOpacity(0.75), borderRadius: BorderRadius.circular(16)),
      child: Text(
        roomStatusText(status),
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  Color roomColor(String status) {
    return switch (status) {
      'AVAILABLE' => const Color(0xffdcfce7),
      'OCCUPIED' => const Color(0xffffe4e6),
      'BOOKED' => const Color(0xffffe4e6),
      'CLEANING' => const Color(0xfffff7ed),
      'RESERVED' => const Color(0xffdbeafe),
      _ => Colors.white,
    };
  }

  void shiftCalendarDate(int days) {
    setState(() {
      selectedCalendarDate = selectedCalendarDate.add(Duration(days: days));
      load = refreshUi();
    });
  }

  Future<void> pickDashboardDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedCalendarDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 730)),
    );
    if (picked == null) return;
    setState(() {
      selectedCalendarDate = picked;
      load = refreshUi();
    });
  }

  Future<void> pickDateTime(TextEditingController controller) async {
    final current = DateTime.tryParse(controller.text) ?? DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 730)),
    );
    if (date == null) return;
    if (!mounted) return;
    final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(current));
    final selected = DateTime(date.year, date.month, date.day, time?.hour ?? current.hour, time?.minute ?? current.minute);
    controller.text = DateFormat("yyyy-MM-dd'T'HH:mm:ss").format(selected);
  }

  Widget dateTimeField(TextEditingController controller, String label) {
    return TextField(
      controller: controller,
      readOnly: true,
      decoration: InputDecoration(
        labelText: label,
        suffixIcon: IconButton(icon: const Icon(Icons.calendar_month), onPressed: () => pickDateTime(controller)),
      ),
      onTap: () => pickDateTime(controller),
    );
  }

  Widget roomActionIcons(Map<String, dynamic> room, {Map<String, dynamic>? activeBooking, Map<String, dynamic>? activeReservation}) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Wrap(spacing: 2, runSpacing: 2, children: [
        compactTileIcon(
          tooltip: 'Walk-in check-in',
          icon: Icons.person_add,
          enabled: activeBooking == null && activeReservation == null,
          onPressed: () => openWorkspace(room: room, mode: 'Walk-in Check-in'),
        ),
        compactTileIcon(
          tooltip: 'Book room',
          icon: Icons.event_available,
          enabled: activeBooking == null,
          onPressed: () => openWorkspace(room: room, reservation: activeReservation, mode: activeReservation == null ? 'Book Room' : 'Reserved Booking'),
        ),
        compactTileIcon(
          tooltip: 'KOT order',
          icon: Icons.restaurant,
          enabled: activeBooking != null,
          onPressed: () => openWorkspace(room: room, booking: activeBooking, mode: 'KOT Order'),
        ),
        compactTileIcon(
          tooltip: 'KOT bill',
          icon: Icons.receipt,
          enabled: activeBooking != null,
          onPressed: () => openWorkspace(room: room, booking: activeBooking, mode: 'KOT Bill'),
        ),
        compactTileIcon(
          tooltip: 'Payment',
          icon: Icons.payments,
          enabled: activeBooking != null,
          onPressed: () => openWorkspace(room: room, booking: activeBooking, mode: 'Payment'),
        ),
        compactTileIcon(
          tooltip: 'Settle',
          icon: Icons.done_all,
          enabled: activeBooking != null,
          onPressed: () => openWorkspace(room: room, booking: activeBooking, mode: 'Settle Bill'),
        ),
      ]),
    );
  }

  Widget compactTileIcon({required String tooltip, required IconData icon, required bool enabled, required VoidCallback onPressed}) {
    return IconButton(
      tooltip: tooltip,
      visualDensity: VisualDensity.compact,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints.tightFor(width: 30, height: 30),
      iconSize: 18,
      onPressed: enabled ? onPressed : null,
      icon: Icon(icon),
    );
  }

  void openWorkspace({Map<String, dynamic>? room, Map<String, dynamic>? booking, Map<String, dynamic>? reservation, String? mode}) {
    setState(() {
      workspaceRoom = room ?? booking?['room'] as Map<String, dynamic>? ?? reservation?['room'] as Map<String, dynamic>?;
      workspaceBooking = booking;
      workspaceReservation = reservation;
      workspaceTitle = mode ?? (booking != null ? 'Occupied Room' : reservation != null ? 'Reserved Room' : 'Room Desk');
    });
  }

  Widget workspacePanel() {
    final room = workspaceRoom;
    final booking = workspaceBooking;
    final reservation = workspaceReservation;
    final guest = booking?['guest'] as Map<String, dynamic>? ?? reservation?['guest'] as Map<String, dynamic>?;
    return Material(
      color: const Color(0xfff8fafc),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(children: [
            Expanded(child: Text(workspaceTitle, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900))),
            IconButton(onPressed: () => setState(() { workspaceRoom = null; workspaceBooking = null; workspaceReservation = null; }), icon: const Icon(Icons.close)),
          ]),
          if (room != null) ...[
            Card(child: ListTile(
              leading: const Icon(Icons.meeting_room),
              title: Text('Room ${room['number']}', style: const TextStyle(fontWeight: FontWeight.w900)),
              subtitle: Text('${room['type']}  Tariff: $rupee${room['dailyRent']}'),
            )),
          ],
          if (guest != null) ...[
            Card(child: ListTile(
              leading: const Icon(Icons.person),
              title: Text(guest['name'] ?? '-'),
              subtitle: Text('Phone: ${guest['mobile'] ?? '-'}\nID: ${guest['idProofType'] ?? '-'} ${guest['idProofNumber'] ?? ''}'),
            )),
          ],
          if (booking != null) ...[
            Card(child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                amountRow('Room rent', booking['roomRent']),
                amountRow('Paid', booking['paidAmount']),
                amountRow('Balance', booking['balanceAmount'], danger: true),
                const SizedBox(height: 12),
                if (workspaceTitle == 'KOT Order') inlineKotForm(booking)
                else if (workspaceTitle == 'KOT Bill') inlineKotBillActions(booking)
                else Wrap(spacing: 8, runSpacing: 8, children: [
                    FilledButton.icon(onPressed: () => openWorkspace(room: room, booking: booking, mode: 'KOT Order'), icon: const Icon(Icons.restaurant), label: const Text('KOT')),
                    FilledButton.icon(onPressed: () => openWorkspace(room: room, booking: booking, mode: 'KOT Bill'), icon: const Icon(Icons.receipt), label: const Text('KOT Bill')),
                    FilledButton.icon(onPressed: () => openWorkspace(room: room, booking: booking, mode: 'Payment'), icon: const Icon(Icons.payments), label: const Text('Payment')),
                    FilledButton.icon(onPressed: () => showBill(booking), icon: const Icon(Icons.picture_as_pdf), label: const Text('PDF Bill')),
                    FilledButton.icon(onPressed: () => openWorkspace(room: room, booking: booking, mode: 'Settle Bill'), icon: const Icon(Icons.done_all), label: const Text('Settle')),
                    OutlinedButton.icon(onPressed: () => openWorkspace(room: room, booking: booking, mode: 'Edit Details'), icon: const Icon(Icons.edit), label: const Text('Edit')),
                    OutlinedButton.icon(onPressed: () => openWorkspace(room: room, booking: booking, mode: 'Guest ID'), icon: const Icon(Icons.badge), label: const Text('Guest ID')),
                    OutlinedButton.icon(onPressed: () => openWorkspace(room: room, booking: booking, mode: 'Shift Room'), icon: const Icon(Icons.swap_horiz), label: const Text('Shift')),
                  ]),
              ]),
            )),
          ] else if (reservation != null) ...[
            Card(child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text('Source: ${sourceText(reservation['source'])}'),
                Text('From: ${shortDate(reservation['reservedFrom'])}'),
                Text('To: ${shortDate(reservation['reservedTo'])}'),
                amountRow('Advance', reservation['advancePaid']),
                const SizedBox(height: 12),
                FilledButton.icon(onPressed: () => reservationAction(reservation, api.checkInReservation), icon: const Icon(Icons.login), label: const Text('Check-in')),
                const SizedBox(height: 8),
                OutlinedButton.icon(onPressed: () => reservationAction(reservation, api.noShowReservation), icon: const Icon(Icons.person_off), label: const Text('No-show')),
                const SizedBox(height: 8),
                OutlinedButton.icon(onPressed: () => reservationAction(reservation, api.cancelReservation), icon: const Icon(Icons.event_busy), label: const Text('Cancel booking')),
              ]),
            )),
          ] else if (room != null) ...[
            Card(child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                FilledButton.icon(onPressed: () => showCheckIn(room), icon: const Icon(Icons.person_add), label: const Text('Walk-in Check-in')),
                const SizedBox(height: 8),
                FilledButton.tonalIcon(onPressed: () => showReservationDialog(room: room), icon: const Icon(Icons.event_available), label: const Text('Advance Booking')),
                const SizedBox(height: 8),
                OutlinedButton.icon(onPressed: () => changeRoomStatus(room, 'CLEANING'), icon: const Icon(Icons.cleaning_services), label: const Text('Send to Cleaning')),
              ]),
            )),
          ],
          const SizedBox(height: 12),
          const Text('Next step: these action forms will be embedded here, so the workflow stays on this screen.', style: TextStyle(color: Colors.black54)),
        ],
      ),
    );
  }

  Widget inlineKotForm(Map<String, dynamic> booking) {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const Text('KOT Order', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
      kotQtyRow('Tea', '20', inlineKotTea),
      kotQtyRow('Coffee', '30', inlineKotCoffee),
      kotQtyRow('Breakfast', '80', inlineKotBreakfast),
      kotQtyRow('Water Bottle', '20', inlineKotWater),
      CheckboxListTile(
        value: inlineKotPaidNow,
        onChanged: (value) => setState(() => inlineKotPaidNow = value ?? false),
        title: const Text('Pay now'),
        controlAffinity: ListTileControlAffinity.leading,
      ),
      FilledButton.icon(
        onPressed: () async {
          final items = <Map<String, dynamic>>[];
          void add(String name, int price, TextEditingController qty) {
            final quantity = int.tryParse(qty.text) ?? 0;
            if (quantity > 0) items.add({'itemName': name, 'price': price, 'quantity': quantity});
          }
          add('Tea', 20, inlineKotTea);
          add('Coffee', 30, inlineKotCoffee);
          add('Breakfast', 80, inlineKotBreakfast);
          add('Water Bottle', 20, inlineKotWater);
          if (items.isEmpty) return;
          await api.addKot(booking['id'] as int, items, inlineKotPaidNow);
          if (!mounted) return;
          showPdfPreview('KOT Print', () => buildKotPdf(booking, items, inlineKotPaidNow));
          inlineKotTea.text = '0';
          inlineKotCoffee.text = '0';
          inlineKotBreakfast.text = '0';
          inlineKotWater.text = '0';
          setState(() { load = refreshUi(); });
        },
        icon: const Icon(Icons.print),
        label: const Text('Save and Preview KOT'),
      ),
    ]);
  }

  Widget inlineKotBillActions(Map<String, dynamic> booking) {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const Text('KOT Bill', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
      const SizedBox(height: 8),
      FilledButton.icon(
        onPressed: () => showKotTotalPrint(booking),
        icon: const Icon(Icons.picture_as_pdf),
        label: const Text('Preview / Print KOT Total'),
      ),
      const SizedBox(height: 8),
      OutlinedButton.icon(
        onPressed: () => showBill(booking),
        icon: const Icon(Icons.receipt_long),
        label: const Text('Open Full Room Bill'),
      ),
    ]);
  }

  void showRoomActions(Map<String, dynamic> room) {
    final status = room['status'] as String;
    final activeBooking = activeBookingForRoom(room);
    final activeReservation = activeReservationForRoom(room);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        titlePadding: EdgeInsets.zero,
        title: Container(
          width: 520,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          color: Theme.of(context).colorScheme.primaryContainer,
          child: Text('Room ${room['number']} - ${roomStatusText(status)}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
        ),
        content: SizedBox(
          width: 520,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Type: ${room['type']}'),
              Text('Daily rent: $rupee${room['dailyRent']}'),
              const SizedBox(height: 16),
              if (status == 'AVAILABLE') ...[
                const Text('Flow: Available room can be checked in or reserved.', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    showCheckIn(room);
                  },
                  icon: const Icon(Icons.login),
                  label: const Text('Guest Check-in'),
                ),
                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    showReservationDialog(room: room);
                  },
                  icon: const Icon(Icons.bookmark),
                  label: const Text('Advance Booking'),
                ),
                OutlinedButton.icon(
                  onPressed: () => changeRoomStatus(room, 'CLEANING', closeDialog: true),
                  icon: const Icon(Icons.cleaning_services),
                  label: const Text('Send to Cleaning'),
                ),
              ] else if (status == 'OCCUPIED' && activeBooking != null) ...[
                Text('Guest: ${(activeBooking['guest'] as Map<String, dynamic>)['name']}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text('Mobile: ${(activeBooking['guest'] as Map<String, dynamic>)['mobile'] ?? '-'}'),
                Text('Balance: $rupee${activeBooking['balanceAmount']}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Colors.red)),
                const SizedBox(height: 12),
                const Text('Flow: Occupied room must be managed through guest billing, then checkout moves it to Cleaning.', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  FilledButton.tonal(onPressed: () { Navigator.pop(context); showPayment(activeBooking); }, child: const Text('Receive Payment')),
                  FilledButton.tonal(onPressed: () { Navigator.pop(context); showEditBooking(activeBooking); }, child: const Text('Edit Details')),
                  FilledButton.tonal(onPressed: () { Navigator.pop(context); showCompanionGuest(activeBooking); }, child: const Text('Add Guest ID')),
                  FilledButton.tonal(onPressed: () { Navigator.pop(context); showShiftRoom(activeBooking); }, child: const Text('Shift Room')),
                  FilledButton.tonal(onPressed: () { Navigator.pop(context); showKot(activeBooking); }, child: const Text('KOT / Food Order')),
                  FilledButton.tonal(onPressed: () { Navigator.pop(context); showExtra(activeBooking); }, child: const Text('Add Extra Charge')),
                  FilledButton.tonal(onPressed: () { Navigator.pop(context); showBill(activeBooking); }, child: const Text('Bill Preview')),
                  FilledButton(onPressed: () { Navigator.pop(context); showCheckout(activeBooking); }, child: const Text('Checkout')),
                ]),
              ] else if (status == 'CLEANING') ...[
                const Text('Flow: After housekeeping is done, mark this room Available.', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () => changeRoomStatus(room, 'AVAILABLE', closeDialog: true),
                  icon: const Icon(Icons.check_circle),
                  label: const Text('Cleaning Done - Mark Available'),
                ),
                OutlinedButton.icon(
                  onPressed: () => changeRoomStatus(room, 'RESERVED', closeDialog: true),
                  icon: const Icon(Icons.bookmark),
                  label: const Text('Mark Reserved'),
                ),
              ] else if (status == 'RESERVED') ...[
                const Text('Flow: Reserved room can be checked in, cancelled, or marked no-show.', style: TextStyle(fontWeight: FontWeight.bold)),
                if (activeReservation != null) ...[
                  const SizedBox(height: 8),
                  Text('Guest: ${(activeReservation['guest'] as Map<String, dynamic>)['name']}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  Text('From: ${shortDate(activeReservation['reservedFrom'])}'),
                  Text('To: ${shortDate(activeReservation['reservedTo'])}'),
                  Text('Advance: $rupee${activeReservation['advancePaid']}'),
                ],
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: activeReservation == null ? null : () async {
                    Navigator.pop(context);
                    await reservationAction(activeReservation, api.checkInReservation);
                  },
                  icon: const Icon(Icons.login),
                  label: const Text('Check-in Booking'),
                ),
                OutlinedButton.icon(
                  onPressed: activeReservation == null ? () => changeRoomStatus(room, 'AVAILABLE', closeDialog: true) : () async {
                    Navigator.pop(context);
                    await reservationAction(activeReservation, api.noShowReservation);
                  },
                  icon: const Icon(Icons.person_off),
                  label: const Text('No-show'),
                ),
                OutlinedButton.icon(
                  onPressed: activeReservation == null ? () => changeRoomStatus(room, 'AVAILABLE', closeDialog: true) : () async {
                    Navigator.pop(context);
                    await reservationAction(activeReservation, api.cancelReservation);
                  },
                  icon: const Icon(Icons.undo),
                  label: const Text('Cancel Booking'),
                ),
              ] else ...[
                const Text('No active booking found for this occupied room. Refresh the dashboard or set the room to Cleaning/Available after verifying.'),
                const SizedBox(height: 12),
                OutlinedButton(onPressed: () => changeRoomStatus(room, 'CLEANING', closeDialog: true), child: const Text('Move to Cleaning')),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }

  String roomStatusText(String status) {
    return switch (status) {
      'AVAILABLE' => 'Available',
      'OCCUPIED' => 'Occupied',
      'BOOKED' => 'Booked',
      'CLEANING' => 'Cleaning',
      'RESERVED' => 'Reserved',
      _ => status,
    };
  }

  Future<void> changeRoomStatus(Map<String, dynamic> room, String status, {bool closeDialog = false}) async {
    if (closeDialog) Navigator.pop(context);
    await api.setRoomStatus(room['id'] as int, status);
    if (mounted) setState(() { load = refreshUi(); });
  }

  void showAddRoom() {
    final number = TextEditingController();
    final type = TextEditingController(text: 'Double');
    final rent = TextEditingController(text: '1500');
    showDialog(context: context, builder: (_) => AlertDialog(
      title: const Text('Add Room'),
      content: SizedBox(width: 420, child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: number, decoration: const InputDecoration(labelText: 'Room number')),
        TextField(controller: type, decoration: const InputDecoration(labelText: 'Room type')),
        TextField(controller: rent, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Daily rent')),
      ])),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: () async {
          await api.addRoom(number.text, type.text, int.tryParse(rent.text) ?? 0);
          if (!mounted) return;
          Navigator.pop(context);
          setState(() { load = refreshUi(); });
        }, child: const Text('Save')),
      ],
    ));
  }

  void showReservationDialog({Map<String, dynamic>? room}) {
    final availableRooms = rooms.cast<Map<String, dynamic>>().toList();
    Map<String, dynamic>? selectedRoom = room ?? availableRooms.firstOrNull;
    final name = TextEditingController();
    final mobile = TextEditingController();
    final email = TextEditingController();
    final nationality = TextEditingController(text: 'INDIAN');
    final country = TextEditingController(text: 'India');
    final sourceBookingId = TextEditingController();
    final idType = TextEditingController(text: 'Aadhaar');
    final idNo = TextEditingController();
    final address = TextEditingController();
    final advance = TextEditingController(text: '0');
    final note = TextEditingController();
    final from = TextEditingController(text: DateFormat("yyyy-MM-dd'T'HH:mm:ss").format(DateTime.now().add(const Duration(days: 1))));
    final to = TextEditingController(text: DateFormat("yyyy-MM-dd'T'HH:mm:ss").format(DateTime.now().add(const Duration(days: 2))));
    var source = 'PHONE';
    showDialog(context: context, builder: (_) => StatefulBuilder(builder: (dialogContext, dialogSetState) {
      return AlertDialog(
        title: const Text('Advance Booking'),
        content: SizedBox(
          width: 620,
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              DropdownButtonFormField<int>(
                value: selectedRoom?['id'] as int?,
                items: [
                  for (final r in availableRooms)
                    DropdownMenuItem(value: r['id'] as int, child: Text('Room ${r['number']} - ${r['type']} - $rupee${r['dailyRent']}')),
                ],
                onChanged: room == null ? (id) => dialogSetState(() => selectedRoom = availableRooms.where((r) => r['id'] == id).firstOrNull) : null,
                decoration: const InputDecoration(labelText: 'Room'),
              ),
              Row(children: [
                Expanded(child: TextField(controller: name, decoration: const InputDecoration(labelText: 'Guest name'))),
                const SizedBox(width: 12),
                Expanded(child: TextField(controller: mobile, decoration: const InputDecoration(labelText: 'Mobile'))),
              ]),
              TextField(controller: email, decoration: const InputDecoration(labelText: 'Email for confirmation')),
              Row(children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: source,
                    items: const [
                      DropdownMenuItem(value: 'PHONE', child: Text('Phone')),
                      DropdownMenuItem(value: 'WHATSAPP', child: Text('WhatsApp')),
                      DropdownMenuItem(value: 'WALK_IN', child: Text('Walk-in')),
                      DropdownMenuItem(value: 'BOOKING_COM', child: Text('Booking.com')),
                      DropdownMenuItem(value: 'AGODA', child: Text('Agoda')),
                      DropdownMenuItem(value: 'OYO', child: Text('OYO')),
                      DropdownMenuItem(value: 'MAKE_MY_TRIP', child: Text('MakeMyTrip')),
                      DropdownMenuItem(value: 'GOIBIBO', child: Text('Goibibo')),
                      DropdownMenuItem(value: 'WEBSITE', child: Text('Website')),
                      DropdownMenuItem(value: 'OTHER', child: Text('Other')),
                    ],
                    onChanged: (value) => dialogSetState(() => source = value ?? 'PHONE'),
                    decoration: const InputDecoration(labelText: 'Booking source'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(child: TextField(controller: sourceBookingId, decoration: const InputDecoration(labelText: 'Source booking ID'))),
              ]),
              Row(children: [
                Expanded(child: dateTimeField(from, 'From')),
                const SizedBox(width: 12),
                Expanded(child: dateTimeField(to, 'To')),
              ]),
              Row(children: [
                Expanded(child: TextField(controller: idType, decoration: const InputDecoration(labelText: 'ID proof type'))),
                const SizedBox(width: 12),
                Expanded(child: TextField(controller: idNo, decoration: const InputDecoration(labelText: 'ID proof number'))),
              ]),
              TextField(controller: address, decoration: const InputDecoration(labelText: 'Address')),
              TextField(controller: advance, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Advance paid')),
              TextField(controller: note, decoration: const InputDecoration(labelText: 'Internal note')),
            ]),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(
            onPressed: selectedRoom == null ? null : () async {
              await api.createReservation({
                'roomId': selectedRoom!['id'],
                'guestName': name.text,
                'mobile': mobile.text,
                'email': email.text,
                'nationality': nationality.text,
                'country': country.text,
                'idProofType': idType.text,
                'idProofNumber': idNo.text,
                'address': address.text,
                'source': source,
                'sourceBookingId': sourceBookingId.text,
                'reservedFrom': from.text,
                'reservedTo': to.text,
                'roomRent': selectedRoom!['dailyRent'],
                'advancePaid': int.tryParse(advance.text) ?? 0,
                'note': note.text,
              });
              if (!mounted) return;
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Advance booking saved')));
              setState(() { load = refreshUi(); });
            },
            child: const Text('Save Booking'),
          ),
        ],
      );
    }));
  }

  void showCheckIn(Map<String, dynamic> room) {
    final name = TextEditingController();
    final mobile = TextEditingController();
    final idType = TextEditingController(text: 'Aadhaar');
    final idNo = TextEditingController();
    final address = TextEditingController();
    final advance = TextEditingController(text: '0');
    final email = TextEditingController();
    final nationality = TextEditingController(text: 'INDIAN');
    final country = TextEditingController(text: 'India');
    final roomRent = TextEditingController(text: room['dailyRent'].toString());
    final discount = TextEditingController(text: '0');
    final sourceBookingId = TextEditingController();
    final tariffNote = TextEditingController();
    final wakeUpCall = TextEditingController();
    final expectedCheckout = TextEditingController(text: DateFormat("yyyy-MM-dd'T'HH:mm:ss").format(DateTime.now().add(const Duration(days: 1))));
    var source = 'WALK_IN';
    var complimentaryBreakfast = false;
    final gender = TextEditingController();
    final dob = TextEditingController();
    final maskedAadhaar = TextEditingController();
    final aadhaarFront = TextEditingController();
    final aadhaarBack = TextEditingController();
    var aadhaarVerified = false;
    showDialog(context: context, builder: (_) => AlertDialog(
      title: Text('Check-in Room ${room['number']}'),
      content: StatefulBuilder(builder: (dialogContext, dialogSetState) {
        return SizedBox(width: 560, child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
          Row(children: [
            Expanded(child: Text(aadhaarVerified ? 'Aadhaar Smart Check-in: Verified / filled' : 'Aadhaar Smart Check-in: Not scanned')),
            FilledButton.tonal(
              onPressed: () => showAadhaarSmartDialog(
                name: name,
                mobile: mobile,
                idNo: idNo,
                address: address,
                gender: gender,
                dob: dob,
                maskedAadhaar: maskedAadhaar,
                aadhaarFront: aadhaarFront,
                aadhaarBack: aadhaarBack,
                onVerified: () => dialogSetState(() => aadhaarVerified = true),
              ),
              child: const Text('Scan / Fill Aadhaar'),
            ),
          ]),
          const Divider(),
          TextField(controller: name, decoration: const InputDecoration(labelText: 'Guest name')),
          TextField(controller: mobile, decoration: const InputDecoration(labelText: 'Mobile')),
          TextField(controller: email, decoration: const InputDecoration(labelText: 'Email')),
          Row(children: [
            Expanded(child: TextField(controller: nationality, decoration: const InputDecoration(labelText: 'Nationality: INDIAN / NRI / FOREIGN'))),
            const SizedBox(width: 12),
            Expanded(child: TextField(controller: country, decoration: const InputDecoration(labelText: 'Country'))),
          ]),
          DropdownButtonFormField<String>(
            value: source,
            items: const [
              DropdownMenuItem(value: 'WALK_IN', child: Text('Walk-in')),
              DropdownMenuItem(value: 'PHONE', child: Text('Phone')),
              DropdownMenuItem(value: 'WHATSAPP', child: Text('WhatsApp')),
              DropdownMenuItem(value: 'BOOKING_COM', child: Text('Booking.com')),
              DropdownMenuItem(value: 'AGODA', child: Text('Agoda')),
              DropdownMenuItem(value: 'OYO', child: Text('OYO')),
              DropdownMenuItem(value: 'MAKE_MY_TRIP', child: Text('MakeMyTrip')),
              DropdownMenuItem(value: 'GOIBIBO', child: Text('Goibibo')),
              DropdownMenuItem(value: 'OTHER', child: Text('Other')),
            ],
            onChanged: (value) => dialogSetState(() => source = value ?? 'WALK_IN'),
            decoration: const InputDecoration(labelText: 'Booking source'),
          ),
          TextField(controller: sourceBookingId, decoration: const InputDecoration(labelText: 'OTA / source booking ID')),
          TextField(controller: idType, decoration: const InputDecoration(labelText: 'ID proof type')),
          TextField(controller: idNo, decoration: const InputDecoration(labelText: 'ID proof number / masked Aadhaar')),
          Row(children: [
            Expanded(child: TextField(controller: gender, decoration: const InputDecoration(labelText: 'Gender'))),
            const SizedBox(width: 12),
            Expanded(child: TextField(controller: dob, decoration: const InputDecoration(labelText: 'DOB'))),
          ]),
          TextField(controller: address, decoration: const InputDecoration(labelText: 'Address')),
          TextField(controller: aadhaarFront, decoration: const InputDecoration(labelText: 'Aadhaar front image path / reference')),
          TextField(controller: aadhaarBack, decoration: const InputDecoration(labelText: 'Aadhaar back image path / reference')),
          Row(children: [
            Expanded(child: TextField(controller: roomRent, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Final tariff'))),
            const SizedBox(width: 12),
            Expanded(child: TextField(controller: discount, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Discount'))),
          ]),
          TextField(controller: tariffNote, decoration: const InputDecoration(labelText: 'Tariff / discount reason')),
          Row(children: [
            Expanded(child: dateTimeField(expectedCheckout, 'Expected checkout')),
            const SizedBox(width: 12),
            Expanded(child: dateTimeField(wakeUpCall, 'Wake-up call optional')),
          ]),
          CheckboxListTile(
            value: complimentaryBreakfast,
            onChanged: (value) => dialogSetState(() => complimentaryBreakfast = value ?? false),
            title: const Text('Complimentary breakfast'),
            controlAffinity: ListTileControlAffinity.leading,
          ),
          TextField(controller: advance, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Advance paid')),
        ])));
      }),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: () async {
          try {
            final savedBooking = await api.checkIn({
              'roomId': room['id'],
              'guestName': name.text,
              'mobile': mobile.text,
              'email': email.text,
              'nationality': nationality.text,
              'country': country.text,
              'source': source,
              'sourceBookingId': sourceBookingId.text,
              'idProofType': idType.text,
              'idProofNumber': idNo.text,
              'address': address.text,
              'maskedAadhaar': maskedAadhaar.text.isEmpty ? idNo.text : maskedAadhaar.text,
              'gender': gender.text,
              'dateOfBirth': dob.text,
              'aadhaarVerified': aadhaarVerified,
              'aadhaarFrontPath': aadhaarFront.text,
              'aadhaarBackPath': aadhaarBack.text,
              'roomRent': int.tryParse(roomRent.text) ?? room['dailyRent'],
              'discount': int.tryParse(discount.text) ?? 0,
              'complimentaryBreakfast': complimentaryBreakfast,
              'tariffNote': tariffNote.text,
              'wakeUpCallAt': wakeUpCall.text.isEmpty ? null : wakeUpCall.text,
              'advancePaid': int.tryParse(advance.text) ?? 0,
              'expectedCheckoutAt': expectedCheckout.text,
            });
            if (!mounted) return;
            Navigator.pop(context);
            showPdfPreview('Check-in Slip', () => buildCheckInPdf({'booking': savedBooking}));
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Room ${room['number']} checked in')));
          } catch (error) {
            if (!mounted) return;
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Check-in failed. Refreshing room status. $error')));
          } finally {
            if (mounted) setState(() { load = refreshUi(); });
          }
        }, child: const Text('Check In')),
      ],
    ));
  }

  void showPayment(Map<String, dynamic> booking) {
    final amount = TextEditingController();
    showAmountDialog('Receive Payment', amount, (value) => api.addPayment(booking['id'] as int, value, 'CASH'));
  }

  void showEditBooking(Map<String, dynamic> booking) {
    final guest = booking['guest'] as Map<String, dynamic>;
    final name = TextEditingController(text: guest['name']?.toString() ?? '');
    final mobile = TextEditingController(text: guest['mobile']?.toString() ?? '');
    final email = TextEditingController(text: guest['email']?.toString() ?? '');
    final nationality = TextEditingController(text: guest['nationality']?.toString() ?? 'INDIAN');
    final country = TextEditingController(text: guest['country']?.toString() ?? 'India');
    final idType = TextEditingController(text: guest['idProofType']?.toString() ?? '');
    final idNo = TextEditingController(text: guest['idProofNumber']?.toString() ?? '');
    final address = TextEditingController(text: guest['address']?.toString() ?? '');
    final agent = TextEditingController(text: booking['agentName']?.toString() ?? '');
    final commission = TextEditingController(text: booking['agentCommission']?.toString() ?? '0');
    final guestGst = TextEditingController(text: booking['guestGstNumber']?.toString() ?? '');
    final company = TextEditingController(text: booking['guestCompanyName']?.toString() ?? '');
    final signature = TextEditingController(text: booking['checkInSignaturePath']?.toString() ?? '');
    final wakeUp = TextEditingController(text: booking['wakeUpCallAt']?.toString() ?? '');
    final tariffNote = TextEditingController(text: booking['tariffNote']?.toString() ?? '');
    var source = booking['source']?.toString() ?? 'WALK_IN';
    var breakfast = booking['complimentaryBreakfast'] == true;
    showDialog(context: context, builder: (_) => StatefulBuilder(builder: (dialogContext, dialogSetState) {
      return AlertDialog(
        title: const Text('Edit Guest / Booking Details'),
        content: SizedBox(width: 640, child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
          Row(children: [
            Expanded(child: TextField(controller: name, decoration: const InputDecoration(labelText: 'Guest name'))),
            const SizedBox(width: 12),
            Expanded(child: TextField(controller: mobile, decoration: const InputDecoration(labelText: 'Phone / unique mobile'))),
          ]),
          TextField(controller: email, decoration: const InputDecoration(labelText: 'Email')),
          Row(children: [
            Expanded(child: TextField(controller: nationality, decoration: const InputDecoration(labelText: 'Nationality'))),
            const SizedBox(width: 12),
            Expanded(child: TextField(controller: country, decoration: const InputDecoration(labelText: 'Country'))),
          ]),
          Row(children: [
            Expanded(child: TextField(controller: idType, decoration: const InputDecoration(labelText: 'ID proof type'))),
            const SizedBox(width: 12),
            Expanded(child: TextField(controller: idNo, decoration: const InputDecoration(labelText: 'ID proof number'))),
          ]),
          TextField(controller: address, decoration: const InputDecoration(labelText: 'Address')),
          DropdownButtonFormField<String>(
            value: source,
            items: const [
              DropdownMenuItem(value: 'WALK_IN', child: Text('Walk-in')),
              DropdownMenuItem(value: 'PHONE', child: Text('Phone')),
              DropdownMenuItem(value: 'WHATSAPP', child: Text('WhatsApp')),
              DropdownMenuItem(value: 'BOOKING_COM', child: Text('Booking.com')),
              DropdownMenuItem(value: 'AGODA', child: Text('Agoda')),
              DropdownMenuItem(value: 'OYO', child: Text('OYO')),
              DropdownMenuItem(value: 'MAKE_MY_TRIP', child: Text('MakeMyTrip')),
              DropdownMenuItem(value: 'GOIBIBO', child: Text('Goibibo')),
              DropdownMenuItem(value: 'OTHER', child: Text('Other')),
            ],
            onChanged: (value) => dialogSetState(() => source = value ?? 'WALK_IN'),
            decoration: const InputDecoration(labelText: 'Booking source'),
          ),
          Row(children: [
            Expanded(child: TextField(controller: agent, decoration: const InputDecoration(labelText: 'Agent name'))),
            const SizedBox(width: 12),
            Expanded(child: TextField(controller: commission, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Agent commission'))),
          ]),
          Row(children: [
            Expanded(child: TextField(controller: guestGst, decoration: const InputDecoration(labelText: 'Guest GST number'))),
            const SizedBox(width: 12),
            Expanded(child: TextField(controller: company, decoration: const InputDecoration(labelText: 'Guest company'))),
          ]),
          TextField(controller: signature, decoration: const InputDecoration(labelText: 'Check-in signature image path')),
          dateTimeField(wakeUp, 'Wake-up call'),
          TextField(controller: tariffNote, decoration: const InputDecoration(labelText: 'Tariff / discount note')),
          CheckboxListTile(
            value: breakfast,
            onChanged: (value) => dialogSetState(() => breakfast = value ?? false),
            title: const Text('Complimentary breakfast'),
            controlAffinity: ListTileControlAffinity.leading,
          ),
        ]))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: () async {
            await api.updateBooking(booking['id'] as int, {
              'guestName': name.text,
              'mobile': mobile.text,
              'email': email.text,
              'nationality': nationality.text,
              'country': country.text,
              'idProofType': idType.text,
              'idProofNumber': idNo.text,
              'address': address.text,
              'source': source,
              'agentName': agent.text,
              'agentCommission': int.tryParse(commission.text) ?? 0,
              'guestGstNumber': guestGst.text,
              'guestCompanyName': company.text,
              'checkInSignaturePath': signature.text,
              'wakeUpCallAt': wakeUp.text.isEmpty ? null : wakeUp.text,
              'tariffNote': tariffNote.text,
              'complimentaryBreakfast': breakfast,
            });
            if (!mounted) return;
            Navigator.pop(context);
            setState(() { load = refreshUi(); });
          }, child: const Text('Save')),
        ],
      );
    }));
  }

  void showCompanionGuest(Map<String, dynamic> booking) {
    final name = TextEditingController();
    final mobile = TextEditingController();
    final nationality = TextEditingController(text: 'INDIAN');
    final country = TextEditingController(text: 'India');
    final idType = TextEditingController(text: 'Aadhaar');
    final idNo = TextEditingController();
    final front = TextEditingController();
    final back = TextEditingController();
    final signature = TextEditingController();
    final address = TextEditingController();
    showDialog(context: context, builder: (_) => AlertDialog(
      title: const Text('Add Guest ID In Same Room'),
      content: SizedBox(width: 560, child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: name, decoration: const InputDecoration(labelText: 'Guest name')),
        TextField(controller: mobile, decoration: const InputDecoration(labelText: 'Phone')),
        Row(children: [
          Expanded(child: TextField(controller: nationality, decoration: const InputDecoration(labelText: 'Nationality'))),
          const SizedBox(width: 12),
          Expanded(child: TextField(controller: country, decoration: const InputDecoration(labelText: 'Country'))),
        ]),
        TextField(controller: idType, decoration: const InputDecoration(labelText: 'ID proof type')),
        TextField(controller: idNo, decoration: const InputDecoration(labelText: 'ID proof number')),
        TextField(controller: front, decoration: const InputDecoration(labelText: 'ID front image path')),
        TextField(controller: back, decoration: const InputDecoration(labelText: 'ID back image path')),
        TextField(controller: signature, decoration: const InputDecoration(labelText: 'Signature image path')),
        TextField(controller: address, decoration: const InputDecoration(labelText: 'Address')),
      ]))),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: () async {
          await api.addCompanionGuest(booking['id'] as int, {
            'name': name.text,
            'mobile': mobile.text,
            'nationality': nationality.text,
            'country': country.text,
            'idProofType': idType.text,
            'idProofNumber': idNo.text,
            'idProofFrontPath': front.text,
            'idProofBackPath': back.text,
            'signaturePath': signature.text,
            'address': address.text,
          });
          if (!mounted) return;
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Guest ID added')));
        }, child: const Text('Save Guest')),
      ],
    ));
  }

  void showShiftRoom(Map<String, dynamic> booking) {
    final available = rooms.cast<Map<String, dynamic>>().where((room) => room['status'] == 'AVAILABLE' || room['status'] == 'RESERVED').toList();
    Map<String, dynamic>? selected = available.firstOrNull;
    final rent = TextEditingController(text: selected?['dailyRent']?.toString() ?? '0');
    showDialog(context: context, builder: (_) => StatefulBuilder(builder: (dialogContext, dialogSetState) {
      return AlertDialog(
        title: const Text('Shift Room'),
        content: SizedBox(width: 460, child: Column(mainAxisSize: MainAxisSize.min, children: [
          DropdownButtonFormField<int>(
            value: selected?['id'] as int?,
            items: [
              for (final room in available)
                DropdownMenuItem(value: room['id'] as int, child: Text('Room ${room['number']} - ${room['type']}')),
            ],
            onChanged: (id) => dialogSetState(() {
              selected = available.where((room) => room['id'] == id).firstOrNull;
              rent.text = selected?['dailyRent']?.toString() ?? '0';
            }),
            decoration: const InputDecoration(labelText: 'New room'),
          ),
          TextField(controller: rent, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'New tariff')),
        ])),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(
            onPressed: selected == null ? null : () async {
              await api.shiftRoom(booking['id'] as int, selected!['id'] as int, int.tryParse(rent.text) ?? 0);
              if (!mounted) return;
              Navigator.pop(context);
              setState(() { load = refreshUi(); });
            },
            child: const Text('Shift'),
          ),
        ],
      );
    }));
  }

  void showKot(Map<String, dynamic> booking) {
    final tea = TextEditingController(text: '0');
    final coffee = TextEditingController(text: '0');
    final breakfast = TextEditingController(text: '0');
    final water = TextEditingController(text: '0');
    final otherName = TextEditingController();
    final otherPrice = TextEditingController(text: '0');
    final otherQty = TextEditingController(text: '0');
    var paidNow = false;
    showDialog(context: context, builder: (_) => StatefulBuilder(builder: (dialogContext, dialogSetState) {
      return AlertDialog(
        title: const Text('KOT / Room Food Order'),
        content: SizedBox(
          width: 520,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            kotQtyRow('Tea', '20', tea),
            kotQtyRow('Coffee', '30', coffee),
            kotQtyRow('Breakfast', '80', breakfast),
            kotQtyRow('Water Bottle', '20', water),
            const Divider(),
            Row(children: [
              Expanded(child: TextField(controller: otherName, decoration: const InputDecoration(labelText: 'Other item'))),
              const SizedBox(width: 8),
              SizedBox(width: 90, child: TextField(controller: otherPrice, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Price'))),
              const SizedBox(width: 8),
              SizedBox(width: 90, child: TextField(controller: otherQty, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Qty'))),
            ]),
            CheckboxListTile(
              value: paidNow,
              onChanged: (value) => dialogSetState(() => paidNow = value ?? false),
              title: const Text('Pay now. If unchecked, add to checkout bill.'),
              controlAffinity: ListTileControlAffinity.leading,
            ),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: () async {
            final items = <Map<String, dynamic>>[];
            void add(String name, int price, TextEditingController qty) {
              final quantity = int.tryParse(qty.text) ?? 0;
              if (quantity > 0) items.add({'itemName': name, 'price': price, 'quantity': quantity});
            }
            add('Tea', 20, tea);
            add('Coffee', 30, coffee);
            add('Breakfast', 80, breakfast);
            add('Water Bottle', 20, water);
            final customQty = int.tryParse(otherQty.text) ?? 0;
            final customPrice = int.tryParse(otherPrice.text) ?? 0;
            if (otherName.text.trim().isNotEmpty && customQty > 0) {
              items.add({'itemName': otherName.text.trim(), 'price': customPrice, 'quantity': customQty});
            }
            if (items.isEmpty) return;
            await api.addKot(booking['id'] as int, items, paidNow);
            if (!mounted) return;
            Navigator.pop(context);
            showPdfPreview(
              'KOT Print',
              () => buildKotPdf(booking, items, paidNow),
            );
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(paidNow ? 'KOT saved and paid' : 'KOT added to checkout bill')));
            setState(() { load = refreshUi(); });
          }, child: const Text('Save KOT')),
        ],
      );
    }));
  }

  Widget kotQtyRow(String item, String price, TextEditingController qty) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(children: [
        Expanded(child: Text('$item  $rupee$price', style: const TextStyle(fontWeight: FontWeight.w700))),
        SizedBox(width: 90, child: TextField(controller: qty, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Qty'))),
      ]),
    );
  }

  void showAadhaarSmartDialog({
    required TextEditingController name,
    required TextEditingController mobile,
    required TextEditingController idNo,
    required TextEditingController address,
    required TextEditingController gender,
    required TextEditingController dob,
    required TextEditingController maskedAadhaar,
    required TextEditingController aadhaarFront,
    required TextEditingController aadhaarBack,
    required VoidCallback onVerified,
  }) {
    final scanText = TextEditingController();
    final fullAadhaar = TextEditingController();
    showDialog(context: context, builder: (_) => AlertDialog(
      title: const Text('Aadhaar Smart Check-in'),
      content: SizedBox(width: 620, child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Use a webcam/handheld QR reader or UIDAI QR reader output. Paste/scanner text here, then Auto Fill. Full Aadhaar is masked before saving.'),
        const SizedBox(height: 12),
        TextField(
          controller: scanText,
          minLines: 5,
          maxLines: 8,
          decoration: const InputDecoration(
            labelText: 'Scanned QR / OCR / reader output',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        TextField(controller: fullAadhaar, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Aadhaar number if typed manually (will save masked only)')),
        TextField(controller: aadhaarFront, decoration: const InputDecoration(labelText: 'Front image path / file reference')),
        TextField(controller: aadhaarBack, decoration: const InputDecoration(labelText: 'Back image path / file reference')),
      ]))),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(
          onPressed: () {
            final parsed = parseAadhaarText(scanText.text);
            if ((parsed['name'] ?? '').isNotEmpty) name.text = parsed['name']!;
            if ((parsed['mobile'] ?? '').isNotEmpty) mobile.text = parsed['mobile']!;
            if ((parsed['address'] ?? '').isNotEmpty) address.text = parsed['address']!;
            if ((parsed['gender'] ?? '').isNotEmpty) gender.text = parsed['gender']!;
            if ((parsed['dob'] ?? '').isNotEmpty) dob.text = parsed['dob']!;
            final aadhaar = fullAadhaar.text.isNotEmpty ? fullAadhaar.text : (parsed['aadhaar'] ?? '');
            if (aadhaar.isNotEmpty) {
              maskedAadhaar.text = maskAadhaar(aadhaar);
              idNo.text = maskedAadhaar.text;
            } else if ((parsed['maskedAadhaar'] ?? '').isNotEmpty) {
              maskedAadhaar.text = parsed['maskedAadhaar']!;
              idNo.text = maskedAadhaar.text;
            }
            onVerified();
            Navigator.pop(context);
          },
          child: const Text('Auto Fill Guest'),
        ),
      ],
    ));
  }

  Map<String, String> parseAadhaarText(String text) {
    final normalized = text.replaceAll('\n', ' ').replaceAll(RegExp(r'\s+'), ' ').trim();
    String pick(List<String> keys) {
      for (final key in keys) {
        final match = RegExp('$key\\s*[:=]\\s*([^,;|]+)', caseSensitive: false).firstMatch(normalized);
        if (match != null) return match.group(1)!.trim();
      }
      return '';
    }

    final aadhaarMatch = RegExp(r'\b\d{4}\s?\d{4}\s?\d{4}\b').firstMatch(normalized);
    final maskedMatch = RegExp(r'(x{4}[- ]?x{4}[- ]?\d{4}|\*{4}[- ]?\*{4}[- ]?\d{4})', caseSensitive: false).firstMatch(normalized);
    return {
      'name': pick(['name', 'resident name', 'guest']),
      'mobile': pick(['mobile', 'phone']),
      'address': pick(['address', 'addr']),
      'gender': pick(['gender', 'sex']),
      'dob': pick(['dob', 'date of birth', 'birth']),
      'aadhaar': aadhaarMatch?.group(0)?.replaceAll(' ', '') ?? '',
      'maskedAadhaar': maskedMatch?.group(0) ?? '',
    };
  }

  String maskAadhaar(String value) {
    final digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 4) return value;
    return 'xxxx-xxxx-${digits.substring(digits.length - 4)}';
  }

  void showBill(Map<String, dynamic> booking) async {
    final bill = await api.bill(booking['id'] as int);
    if (!mounted) return;
    final b = bill['booking'] as Map<String, dynamic>;
    final guest = b['guest'] as Map<String, dynamic>;
    final room = b['room'] as Map<String, dynamic>;
    showDialog(context: context, builder: (_) => AlertDialog(
      title: const Text('A4 Bill Preview'),
      content: SingleChildScrollView(
        child: Container(
          width: 620,
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: Colors.black26),
            boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 12)],
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
            const Center(child: Text('LODGE BILL', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, letterSpacing: 1))),
            const Center(child: Text('Checkout Summary')),
            const SizedBox(height: 20),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Guest: ${guest['name']}', style: const TextStyle(fontWeight: FontWeight.w900)),
                Text('Mobile: ${guest['mobile'] ?? '-'}'),
                Text('ID: ${guest['idProofType'] ?? '-'} ${guest['idProofNumber'] ?? ''}'),
                Text('Address: ${guest['address'] ?? '-'}'),
              ])),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text('Room: ${room['number']} (${room['type']})', style: const TextStyle(fontWeight: FontWeight.w900)),
                Text('Bill No: ${b['id']}'),
                Text('Check-in: ${shortDate(b['checkInAt'])}'),
                Text('Expected out: ${shortDate(b['expectedCheckoutAt'])}'),
                Text('Days: ${bill['days']}'),
              ])),
            ]),
            const Divider(height: 32),
            billAmountRow('Room rent', b['roomRent']),
            billAmountRow('Extra charges', b['extraCharges']),
            billAmountRow('Discount', b['discount'], negative: true),
            billAmountRow('Tax', b['tax']),
            const Divider(height: 24),
            billAmountRow('Total amount', b['totalAmount'], bold: true),
            billAmountRow('Advance / paid', b['paidAmount'], negative: true),
            const Divider(height: 24),
            billAmountRow('Balance payable', b['balanceAmount'], bold: true, danger: true),
            const SizedBox(height: 36),
            const Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('Guest Signature'),
              Text('Reception Signature'),
            ]),
          ]),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        OutlinedButton(onPressed: () => showKotTotalPrint(booking), child: const Text('KOT Total Print')),
        FilledButton(onPressed: () => showPdfPreview('Checkout Bill', () => buildCheckoutPdf(bill)), child: const Text('Preview / Print')),
      ],
    ));
  }

  Widget billAmountRow(String label, Object? amount, {bool bold = false, bool danger = false, bool negative = false}) {
    final style = TextStyle(fontSize: 16, fontWeight: bold ? FontWeight.w900 : FontWeight.w500, color: danger ? Colors.red.shade700 : Colors.black87);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(children: [
        Expanded(child: Text(label, style: style)),
        Text('${negative ? '-' : ''}$rupee${amount ?? 0}', textAlign: TextAlign.right, style: style),
      ]),
    );
  }

  void showPdfPreview(String title, Future<Uint8List> Function() buildPdf) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(title: Text(title)),
          body: PdfPreview(
            canChangePageFormat: true,
            canChangeOrientation: false,
            canDebug: false,
            build: (_) async => buildPdf(),
          ),
        ),
      ),
    );
  }

  Future<Uint8List> buildCheckInPdf(Map<String, dynamic> bill) async {
    final booking = bill['booking'] as Map<String, dynamic>;
    final guest = booking['guest'] as Map<String, dynamic>;
    final room = booking['room'] as Map<String, dynamic>;
    final doc = pw.Document();
    doc.addPage(pw.Page(
      pageFormat: PdfPageFormat.a4,
      build: (_) => pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
        pdfTitle('CHECK-IN SLIP'),
        pdfLine('Guest', guest['name']),
        pdfLine('Phone', guest['mobile']),
        pdfLine('Room', '${room['number']} (${room['type']})'),
        pdfLine('Check-in', shortDate(booking['checkInAt'])),
        pdfLine('Expected checkout', shortDate(booking['expectedCheckoutAt'])),
        pdfLine('Tariff', 'Rs ${booking['roomRent']}'),
        pdfLine('Advance paid', 'Rs ${booking['advancePaid']}'),
        pdfLine('Source', booking['source'] ?? 'WALK_IN'),
        pw.Spacer(),
        pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [pw.Text('Guest Signature'), pw.Text('Reception Signature')]),
      ]),
    ));
    return doc.save();
  }

  Future<Uint8List> buildKotPdf(Map<String, dynamic> booking, List<Map<String, dynamic>> items, bool paidNow) async {
    final guest = booking['guest'] as Map<String, dynamic>;
    final room = booking['room'] as Map<String, dynamic>;
    final total = items.fold<num>(0, (sum, item) => sum + ((item['price'] as num) * (item['quantity'] as num)));
    final doc = pw.Document();
    doc.addPage(pw.Page(
      pageFormat: PdfPageFormat.roll80,
      build: (_) => pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
        pdfTitle('KOT'),
        pdfLine('Room', room['number']),
        pdfLine('Guest', guest['name']),
        pdfLine('Time', DateFormat('dd MMM yyyy, h:mm a').format(DateTime.now())),
        pw.Divider(),
        for (final item in items)
          pdfLine('${item['itemName']} x ${item['quantity']}', 'Rs ${(item['price'] as num) * (item['quantity'] as num)}'),
        pw.Divider(),
        pdfLine('Total', 'Rs $total', bold: true),
        pdfLine('Payment', paidNow ? 'Paid now' : 'Add to checkout'),
      ]),
    ));
    return doc.save();
  }

  Future<void> showKotTotalPrint(Map<String, dynamic> booking) async {
    final orders = await api.kotOrders(booking['id'] as int);
    if (!mounted) return;
    showPdfPreview('KOT Total Bill', () => buildKotTotalPdf(booking, orders));
  }

  Future<Uint8List> buildKotTotalPdf(Map<String, dynamic> booking, List<dynamic> orders) async {
    final guest = booking['guest'] as Map<String, dynamic>;
    final room = booking['room'] as Map<String, dynamic>;
    final total = orders.fold<num>(0, (sum, order) => sum + (((order as Map<String, dynamic>)['totalAmount'] ?? 0) as num));
    final doc = pw.Document();
    doc.addPage(pw.Page(
      pageFormat: PdfPageFormat.a4,
      build: (_) => pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
        pdfTitle('KOT TOTAL BILL'),
        pdfLine('Room', room['number']),
        pdfLine('Guest', guest['name']),
        pw.Divider(),
        for (final raw in orders)
          pdfLine('KOT #${(raw as Map<String, dynamic>)['id']}  ${shortDate(raw['createdAt'])}', 'Rs ${raw['totalAmount']}'),
        pw.Divider(),
        pdfLine('KOT Total', 'Rs $total', bold: true),
      ]),
    ));
    return doc.save();
  }

  Future<Uint8List> buildCheckoutPdf(Map<String, dynamic> bill) async {
    final booking = bill['booking'] as Map<String, dynamic>;
    final guest = booking['guest'] as Map<String, dynamic>;
    final room = booking['room'] as Map<String, dynamic>;
    final doc = pw.Document();
    doc.addPage(pw.Page(
      pageFormat: PdfPageFormat.a4,
      build: (_) => pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
        pdfTitle('CHECKOUT BILL'),
        pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
          pw.Expanded(child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
            pdfText('Guest: ${guest['name']}'),
            pdfText('Phone: ${guest['mobile'] ?? '-'}'),
            pdfText('ID: ${guest['idProofType'] ?? '-'} ${guest['idProofNumber'] ?? ''}'),
            pdfText('GST: ${booking['guestGstNumber'] ?? '-'}'),
          ])),
          pw.Expanded(child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.end, children: [
            pdfText('Room: ${room['number']} (${room['type']})'),
            pdfText('Bill No: ${booking['id']}'),
            pdfText('In: ${shortDate(booking['checkInAt'])}'),
            pdfText('Out: ${shortDate(booking['expectedCheckoutAt'])}'),
          ])),
        ]),
        pw.Divider(),
        pdfLine('Room rent', 'Rs ${booking['roomRent']}'),
        pdfLine('KOT / extra charges', 'Rs ${booking['extraCharges']}'),
        pdfLine('Discount', '-Rs ${booking['discount']}'),
        pdfLine('Tax', 'Rs ${booking['tax']}'),
        pw.Divider(),
        pdfLine('Total', 'Rs ${booking['totalAmount']}', bold: true),
        pdfLine('Paid', 'Rs ${booking['paidAmount']}'),
        pdfLine('Balance', 'Rs ${booking['balanceAmount']}', bold: true),
        pw.Spacer(),
        pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [pw.Text('Guest Signature'), pw.Text('Reception Signature')]),
      ]),
    ));
    return doc.save();
  }

  pw.Widget pdfTitle(String text) => pw.Center(child: pw.Text(text, style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold)));
  pw.Widget pdfText(String text) => pw.Padding(padding: const pw.EdgeInsets.symmetric(vertical: 2), child: pw.Text(text));
  pw.Widget pdfLine(String label, Object? value, {bool bold = false}) {
    final style = pw.TextStyle(fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal);
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(children: [
        pw.Expanded(child: pw.Text(label, style: style)),
        pw.Text((value ?? '-').toString(), style: style),
      ]),
    );
  }

  void showExtra(Map<String, dynamic> booking) {
    final amount = TextEditingController();
    final desc = TextEditingController(text: 'Extra charge');
    showDialog(context: context, builder: (_) => AlertDialog(
      title: const Text('Extra Charge'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: desc, decoration: const InputDecoration(labelText: 'Description')),
        TextField(controller: amount, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Amount')),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: () async {
          await api.addExtraCharge(booking['id'] as int, desc.text, int.tryParse(amount.text) ?? 0);
          if (!mounted) return;
          Navigator.pop(context);
          setState(() { load = refreshUi(); });
        }, child: const Text('Add')),
      ],
    ));
  }

  void showCheckout(Map<String, dynamic> booking) {
    final finalPayment = TextEditingController(text: booking['balanceAmount'].toString());
    final discount = TextEditingController(text: '0');
    showDialog(context: context, builder: (_) => AlertDialog(
      title: const Text('Checkout'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        Text('Balance: $rupee${booking['balanceAmount']}'),
        TextField(controller: discount, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Discount')),
        TextField(controller: finalPayment, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Final payment')),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: () async {
          await api.checkout(booking['id'] as int, int.tryParse(finalPayment.text) ?? 0, int.tryParse(discount.text) ?? 0);
          final bill = await api.bill(booking['id'] as int);
          if (!mounted) return;
          Navigator.pop(context);
          showPdfPreview('Checkout Bill', () => buildCheckoutPdf(bill));
          setState(() { load = refreshUi(); });
        }, child: const Text('Checkout')),
      ],
    ));
  }

  void showAddExpense() {
    final category = TextEditingController(text: 'Maintenance');
    final description = TextEditingController();
    final amount = TextEditingController();
    showDialog(context: context, builder: (_) => AlertDialog(
      title: const Text('Add Expense'),
      content: SizedBox(width: 420, child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: category, decoration: const InputDecoration(labelText: 'Category')),
        TextField(controller: description, decoration: const InputDecoration(labelText: 'Description')),
        TextField(controller: amount, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Amount')),
      ])),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: () async {
          await api.addExpense(category.text, description.text, int.tryParse(amount.text) ?? 0);
          if (!mounted) return;
          Navigator.pop(context);
          setState(() { load = refreshUi(); });
        }, child: const Text('Save')),
      ],
    ));
  }

  void showAmountDialog(String title, TextEditingController amount, Future<void> Function(int) onDone) {
    showDialog(context: context, builder: (_) => AlertDialog(
      title: Text(title),
      content: TextField(controller: amount, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Amount')),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: () async {
          await onDone(int.tryParse(amount.text) ?? 0);
          if (!mounted) return;
          Navigator.pop(context);
          setState(() { load = refreshUi(); });
        }, child: const Text('Save')),
      ],
    ));
  }
}
