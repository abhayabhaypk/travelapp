import 'package:flutter/material.dart';
import 'main.dart';

class BookingDetails {
  final Destination destination;
  final DateTime date;
  final TimeOfDay time;

  BookingDetails({
    required this.destination,
    required this.date,
    required this.time,
  });
}

class BookingPage extends StatefulWidget {
  final Destination destination;

  const BookingPage({super.key, required this.destination});

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  DateTime? selectedDate;
  TimeOfDay? selectedTime;

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        selectedTime = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Book Your Trip'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Booking for ${widget.destination.name}',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 24),
            ListTile(
              title: const Text('Select Date'),
              subtitle: Text(selectedDate?.toString().split(' ')[0] ?? 'Not selected'),
              trailing: const Icon(Icons.calendar_today),
              onTap: () => _selectDate(context),
            ),
            ListTile(
              title: const Text('Select Time'),
              subtitle: Text(selectedTime?.format(context) ?? 'Not selected'),
              trailing: const Icon(Icons.access_time),
              onTap: () => _selectTime(context),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: (selectedDate != null && selectedTime != null)
                    ? () {
                        final booking = BookingDetails(
                          destination: widget.destination,
                          date: selectedDate!,
                          time: selectedTime!,
                        );
                        Navigator.pop(context, booking);
                      }
                    : null,
                child: const Text('Submit Booking'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}