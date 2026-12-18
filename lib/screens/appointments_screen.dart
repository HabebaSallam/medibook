import 'package:flutter/material.dart';

import '../contract/keys.dart';
import '../contract/service_scope.dart';
import '../models/appointment.dart';
import '../theme.dart';
import '../variant.dart';

class AppointmentsScreen extends StatefulWidget {
  const AppointmentsScreen({super.key});

  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen> {
List<Appointment> _appointments = [];
bool _isLoading = true;
String? _errorMessage;

  @override
  void initState() {
  super.initState();
  _loadAppointments();
  }

  Future<void> _loadAppointments() async {
  setState(() {
  _isLoading = true;
  _errorMessage = null;
  });

  try {
    final appointments =
        await ServiceScope.of(context).store.getAll();

        appointments.sort((a,b) {
          final aDateTime = '${a.date} ${a.time}';
          final bDateTime = '${b.date} ${b.time}';

          return sortNewestFirst
              ? bDateTime.compareTo(aDateTime)
              : aDateTime.compareTo(bDateTime);
        });

        if(!mounted) return;

        setState(() {
          _appointments = appointments;
          _isLoading = false;
        });
      } catch (e) {
          if (!mounted) return;

          setState(() {
            _errorMessage = e. toString();
            _isLoading = false;
          });
      }
    }

    Future<void> _deleteAppointment(Appointment appointment) async {
      final appointmentId = appointment.id;

      if (appointmentId == null) return;

      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: const Text('Delete Appointment'),
            content: const Text(
              'Are you sure you want to delete this appointment?',
            ),
            actions: [
              TextButton(
                key: K.cancelDelete,
                onPressed: () {
                  Navigator.pop(dialogContext, false);
                },
                child: const Text('Cancel'),
              ),
              TextButton(
                key: K.confirmDelete,
                onPressed: () {
                  Navigator.pop(dialogContext, true);
                },
                child: const Text(
                  'Delete',
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ],
          );
        },
      );

      if (confirmed != true) return;

      try {
        await ServiceScope.of(context).store.delete(appointmentId);

        if (!mounted) return;

        await _loadAppointments();
      } catch (e) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not delete appointment: $e'),
          ),
        );
      }
    }

    @override
    Widget build(BuildContext context) {
      return Theme(
        data: buildTheme(),
        child: Scaffold(
          appBar: AppBar(
            title: const Text('My Appointments'),
          ),
          body: Padding(
              padding: EdgeInsets.all(16),
              child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(),
                  )
                : _errorMessage != null
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _errorMessage!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.red),
                            ),
                            const SizedBox(height: 12),
                            ElevatedButton(
                                onPressed: _loadAppointments,
                                child: const Text('Retry'),
                            ),
                          ],
                        ),
                    )
                    : _appointments.isEmpty
                        ? const Center(
                            child: Text(
                              'No bookings yet.',
                              key: K.emptyAppointments,
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey,
                              ),
                            ),
                        )
                        : ListView.builder(
                            itemCount: _appointments.length,
                            itemBuilder: (context, index){
                              final appointment = _appointments[index];
                              final id = appointment.id!;

                              return Card(
                                key: K.appointmentCard(id),
                                child: Padding(
                                    padding:EdgeInsets.all(16),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Icon(
                                          Icons.calendar_month,
                                          color: Color(0xFF00897B),
                                          size: 32,
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                appointment.patientName,
                                                style: const TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              const SizedBox(height: 6),
                                              Text(
                                                  'Doctor: ${appointment.doctorName}',
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                  'Date: ${appointment.date}',
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                  'Time: ${appointment.time}',
                                              ),
                                            ],
                                          ),
                                        ),
                                        IconButton(
                                          key: K.appointmentDelete(id),
                                          onPressed: () => 
                                            _deleteAppointment(appointment),
                                          icon: const Icon(
                                            Icons.delete_outline,
                                            color: Colors.red,
                                          ),
                                          tooltip: 'Delete Appointment',
                                        ),
                                      ],
                                    ),
                                ),
                              );
                            },

                        ),

          ),
        ),
      );
    }
  }