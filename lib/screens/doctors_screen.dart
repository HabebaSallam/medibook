
import 'package:flutter/material.dart';

import '../contract/keys.dart';
import '../contract/service_scope.dart';
import '../models/doctor.dart';
import '../theme.dart';
import 'login_screen.dart';
import 'booking_screen.dart';
import 'appointments_screen.dart';

class DoctorsScreen extends StatefulWidget {
  const DoctorsScreen({super.key});

  @override
  State<DoctorsScreen> createState() => _DoctorsScreenState();
}

class _DoctorsScreenState extends State<DoctorsScreen> {
  List<Doctor> _doctors = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadDoctors();
  }

  Future<void> _loadDoctors() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final doctors = await ServiceScope.of(context).api.fetchDoctors();

      if(!mounted) return;

      setState(() {
        _doctors = doctors;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _logOut() async {
    await ServiceScope.of(context).auth.signOut();

    if(!mounted) return;

    Navigator.pushReplacement(
        context,
        MaterialPageRoute(
            builder: (_) => const LoginScreen(),
        ),
    );
  }

  void _openBooking(Doctor doctor) {
    Navigator.push(
      context,
      MaterialPageRoute(
          builder: (_) => BookingScreen(
            doctorId: doctor.id,
            doctorName: doctor.name,
            city: doctor.city,
          ),
      ),
    );
  }

  void _openAppointments(){
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const AppointmentsScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final email = ServiceScope.of(context).auth.currentEmail;
    
    return Theme(
        data: buildTheme(),
        child: Scaffold(
          appBar: AppBar(
            title: const Text ('MediBook Doctors'),
            actions: [
              IconButton(
                key: K.openAppointments,
                onPressed: _openAppointments,
                icon: const Icon(Icons.calendar_month),
                tooltip: 'My Appointments',
              ),
              IconButton(
                key: K.logout,
                onPressed: _logOut,
                icon: const Icon(Icons.logout),
                tooltip: 'Log Out',
              ),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome, ${email ?? ''}',
                  key: K.greeting,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),

                const Text(
                  'Choose a doctor',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                
                Expanded(
                    child: _isLoading
                        ? const Center(
                            child: CircularProgressIndicator(
                              key: K.doctorsLoading,
                            ),
                          )
                        :_errorMessage != null
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    _errorMessage!,
                                    key: K.doctorsError,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(color: Colors.red),
                                  ),
                                  const SizedBox(height: 12),
                                  ElevatedButton(
                                      onPressed: _loadDoctors,
                                      child: const Text('Retry'),
                                  ),
                                ],
                              ),
                            )
                          : ListView.builder(
                              itemCount: _doctors.length,
                              itemBuilder: (context, index) {
                                final doctor = _doctors[index];

                                return Card(
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                          Text(
                                            doctor.name,
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          Text('City: ${doctor.city}'),
                                          const SizedBox(height: 4),
                                          Text('Phone: ${doctor.phone}'),
                                          const SizedBox(height: 12),
                                          SizedBox(
                                            width: double.infinity,
                                            child: ElevatedButton(
                                              key: K.doctorCard(doctor.id),
                                              onPressed: () => _openBooking(doctor),
                                              child: const Text('Book Appointment'),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                    ),
                ),
              ],
            ),
          ),
        ),
    );
  }

}
