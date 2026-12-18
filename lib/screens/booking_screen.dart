import 'package:flutter/material.dart';

import '../contract/keys.dart';
import '../contract/service_scope.dart';
import '../models/appointment.dart';
import '../theme.dart';
import '../utils/validators.dart';
import 'appointments_screen.dart';
import 'package:intl/intl.dart';

class BookingScreen extends StatefulWidget{
  final int doctorId;
  final String doctorName;
  final String city;

  const BookingScreen({
    super.key,
    required this.doctorId,
    required this.doctorName,
    required this.city,
  });

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final _formKey = GlobalKey<FormState>();

  final _patientNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _dateController = TextEditingController();
  final _timeController = TextEditingController();

  bool _isSaving = false;

  Future<void> _chooseDate() async {
    final selectedDate = await showDatePicker(
        context: context,
        initialDate: DateTime.now(),
        firstDate: DateTime.now(),
        lastDate: DateTime(2100),
    );

    if(selectedDate != null) {
      setState(() {
        _dateController.text =
            DateFormat('dd MMM yyyy').format(selectedDate);
      });
    }
  }

  Future<void> _chooseTime() async {
    final selectedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
    );

    if(selectedTime != null) {
      setState(() {
        _timeController.text =
          '${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}';
      });
    }
  }

  Future<void> _confirmBooking() async {
    if(!_formKey.currentState!.validate()){
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final services = ServiceScope.of(context);

      final appointment = Appointment(
          doctorId: widget.doctorId,
          doctorName: widget.doctorName,
          patientName: _patientNameController.text.trim(),
          phone: _phoneController.text.trim(),
          date: _dateController.text,
          time: _timeController.text,
          userEmail: services.auth.currentEmail ?? '',
      );

      await services.store.insert(appointment);

      if(!mounted) return;

      Navigator.pushReplacement(
          context,
          MaterialPageRoute(
              builder: (_) => const AppointmentsScreen(),
          ),
      );
    } catch (e) {
      if(!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save appointment: $e')),
      );
    } finally {
        if (mounted) {
          setState(() {
            _isSaving = false;
          });
        }
    }
  }

  @override
  void dispose(){
    _patientNameController.dispose();
    _phoneController.dispose();
    _dateController.dispose();
    _timeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: buildTheme(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Book Appointment'),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Card(
                  key: K.bookingDoctorCard,
                  color: const Color(0xFFE0F2F1),
                  child: Padding(
                      padding: const EdgeInsetsGeometry.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Dr. ${widget.doctorName}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text('Doctor Id: ${widget.doctorId}'),
                          const SizedBox(height: 4),
                          Text('${widget.city}'),

                        ],
                      ),
                  ),
                ),

                const SizedBox(height: 20),

                const Text(
                  'Patient name *',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),

                TextFormField(
                  key: K.patientName,
                  controller: _patientNameController,
                  decoration: const InputDecoration(
                    labelText: 'Patient Name',
                  ),
                  validator: validatePatientName,
                ),
                const SizedBox(height: 20),

                const Text(
                  'Phone *',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 16),

                TextFormField(
                  key: K.phone,
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Phone Number',
                  ),
                  validator: validatePhone,
                ),
                const SizedBox(height: 20),

                const Text(
                  'Date *',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 16),

                TextFormField(
                  key: K.date,
                  controller: _dateController,
                  readOnly: true,
                  onTap: _chooseDate,
                  decoration: const InputDecoration(
                    labelText: 'Appointment Date',
                  ),
                  validator: validateDate,
                ),
                const SizedBox(height: 20),

                const Text(
                  'Time *',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 16),

                TextFormField(
                  key: K.time,
                  controller: _timeController,
                  readOnly: true,
                  onTap: _chooseTime,
                  decoration: const InputDecoration(
                    labelText: 'Appointment Time',
                  ),
                  validator: validateTime,
                ),

                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                      key: K.confirm,
                      onPressed: _isSaving ? null : _confirmBooking,
                      child: _isSaving
                        ? const CircularProgressIndicator(
                           color: Colors.white,
                          )
                        : const Text('Confirm Booking'),
                  ) ,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

