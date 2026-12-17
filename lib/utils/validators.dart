import '../variant.dart';

String? validatePatientName(String? v) {
  if(v == null || v.trim().isEmpty){
    return 'Enter the patient name';
  }
  return null;
}

String? validatePhone(String? v) {
  if (v == null || v.trim().isEmpty) {
    return 'Enter a phone number';
  }

  if (!RegExp(r'^\d{11}$').hasMatch(v)) {
    return 'Enter a valid phone number';
  }

  if (!v.startsWith(phonePrefix)) {
    return 'Phone number must start with $phonePrefix';
  }

  return null;
}

String? validateDate(String? v) {
  if(v == null || v.trim().isEmpty) {
    return 'Choose a date';
  }
  return null;
}

String? validateTime(String? v) {
  if(v == null || v.trim().isEmpty) {
    return 'Choose a time';
  }
  return null;
}

