import 'package:flutter_test/flutter_test.dart';
import 'package:monitoring_daya/data/user_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('akun admin tersedia sejak pembukaan pertama', () async {
    final store = await UserStore.open();

    final user = await store.login('ADMIN@mail.com', 'admin1234');

    expect(user?.email, UserStore.adminEmail);
  });

  test('email tidak bisa didaftarkan dua kali walau beda huruf besar', () async {
    final store = await UserStore.open();

    expect(
      await store.register(name: 'Bagus', email: 'Bagus@Mail.com', password: 'rahasia123'),
      isNull,
    );
    expect(
      await store.register(name: 'Lain', email: 'bagus@mail.com', password: 'rahasia123'),
      'Email sudah terdaftar',
    );
  });

  test('password salah ditolak dan sesi bertahan setelah dibuka ulang', () async {
    final store = await UserStore.open();
    expect(await store.login('admin@mail.com', 'salah'), isNull);
    expect(store.currentUser(), isNull);

    await store.login('admin@mail.com', 'admin1234');
    final reopened = await UserStore.open();
    expect(reopened.currentUser()?.email, UserStore.adminEmail);

    await reopened.logout();
    expect((await UserStore.open()).currentUser(), isNull);
  });
}
