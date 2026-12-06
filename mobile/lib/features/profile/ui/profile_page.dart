import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/features/auth/bloc/auth_bloc.dart';
import 'package:mobile/features/auth/bloc/auth_state.dart';
import 'package:mobile/features/profile/ui/logout_button.dart';
import 'package:mobile/features/pages/colors.dart';
import 'package:mobile/features/profile/ui/personal_info.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(gradient: MyColors.backgroundColor),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: BlocBuilder<AuthBloc, AuthState>(
              builder: (context, state) {
                if (state is AuthSuccess) {
                  final user = state.user;
                  return Column(
                    children: [
                      CircleAvatar(
                        radius: 50,
                        child: Text(
                          user.name.isNotEmpty
                              ? user.name[0].toUpperCase()
                              : '?',
                          style: const TextStyle(fontSize: 40),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        user.name,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        user.phone,
                        style: const TextStyle(
                          fontSize: 18,
                          color: MyColors.basicColor,
                        ),
                      ),
                      const SizedBox(height: 30),
                      _myField(
                        const Icon(
                          Icons.person_outline,
                          color: MyColors.basicColor,
                        ),
                        "Personal Info",
                        PersonalInfoPage(),
                        context,
                      ),
                      _myField(
                        const Icon(
                          Icons.location_on_outlined,
                          color: MyColors.basicColor,
                        ),
                        "Delivery address",
                        PersonalInfoPage(),
                        context,
                      ),
                      _myField(
                        const Icon(
                          Icons.payments_outlined,
                          color: MyColors.basicColor,
                        ),
                        "Payment methods",
                        PersonalInfoPage(),
                        context,
                      ),
                      _myField(
                        const Icon(
                          Icons.book_outlined,
                          color: MyColors.basicColor,
                        ),
                        "Previously borrowed",
                        PersonalInfoPage(),
                        context,
                      ),
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.all(Radius.circular(15)),
                          border: Border.all(color: Colors.black, width: 1),
                        ),
                        width: double.infinity,
                        height: 50,
                        margin: EdgeInsets.only(top: 5),
                        child: Center(child: LogoutButton()),
                      ),
                    ],
                  );
                }
                return const Center(child: CircularProgressIndicator());
              },
            ),
          ),
        ),
      ),
    );
  }
}

Widget _myField(Icon icon, String title, Widget page, BuildContext context) {
  return Container(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.all(Radius.circular(15)),
    ),
    width: double.infinity,
    height: 50,
    margin: EdgeInsets.symmetric(vertical: 10),
    child: MaterialButton(
      onPressed: () {
        Navigator.of(context)
            .push(MaterialPageRoute(builder: (context) => page));
      },
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: MyColors.color1,
                  borderRadius: BorderRadius.all(Radius.circular(10)),
                ),
                width: 30,
                height: 30,
                child: icon,
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          Icon(Icons.chevron_right_sharp, color: MyColors.hintColor),
        ],
      ),
    ),
  );
}
