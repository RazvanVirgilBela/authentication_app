import 'package:authentication_app/features/auth/presentation/pages/login_page.dart';
import 'package:authentication_app/features/auth/presentation/pages/register_page.dart';
import 'package:material_ui/material_ui.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  bool showLoginPage = true;

  void togglePages() {
    setState(() {
      showLoginPage = !showLoginPage;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (showLoginPage) {
      return LoginPage(togglePages: togglePages,);
    } else {
      return RegisterPage(togglePages: togglePages,);
    }
  }
}
