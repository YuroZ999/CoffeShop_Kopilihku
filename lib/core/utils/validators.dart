class Validators {
  static String? required(String? value, {String label = 'Field'}) {
    if (value == null || value.trim().isEmpty) {
      return '$label wajib diisi';
    }
    return null;
  }

  static String? username(String? value) {
    final empty = required(value, label: 'Nama pengguna');
    if (empty != null) return empty;
    if (value!.trim().length < 3) {
      return 'Nama pengguna minimal 3 karakter';
    }
    return null;
  }

  static String? email(String? value) {
    final empty = required(value, label: 'Email');
    if (empty != null) return empty;
    final regex = RegExp(r'^[\w\.\-+]+@[\w\-]+\.[\w\.\-]+$');
    if (!regex.hasMatch(value!.trim())) {
      return 'Format email tidak valid';
    }
    return null;
  }

  static String? password(String? value) {
    final empty = required(value, label: 'Kata sandi');
    if (empty != null) return empty;
    if (value!.length < 6) {
      return 'Kata sandi minimal 6 karakter';
    }
    return null;
  }

  static String? confirmPassword(String? value, String password) {
    final empty = required(value, label: 'Konfirmasi kata sandi');
    if (empty != null) return empty;
    if (value != password) {
      return 'Konfirmasi kata sandi tidak sama';
    }
    return null;
  }

  static String? phone(String? value) {
    final empty = required(value, label: 'Nomor HP');
    if (empty != null) return empty;
    if (value!.trim().length < 9) {
      return 'Nomor HP tidak valid';
    }
    return null;
  }
}
