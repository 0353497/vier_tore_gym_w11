import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vier_tore_gym/pages/membership_page.dart';
import 'package:vier_tore_gym/pages/sign_in_page.dart';
import 'package:vier_tore_gym/pages/studios_page.dart';
import 'package:vier_tore_gym/pages/workouts_page.dart';

class MainPage extends StatelessWidget {
  const MainPage({super.key, required this.username});
  final String username;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Image.asset("assets/images/Icon.png", width: 50, height: 50),
        ),
        title: Text(
          "VierToreGym",
          style: TextStyle(
            color: Color(0xff3ea01d),
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            spacing: 32,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Hi, $username",
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(
                    height: 32,
                    child: TextButton(
                      style: ButtonStyle(
                        backgroundColor: WidgetStatePropertyAll(Colors.white),
                        foregroundColor: WidgetStatePropertyAll(
                          Color(0xff3ea01d),
                        ),
                        padding: WidgetStatePropertyAll(
                          EdgeInsets.symmetric(vertical: 0, horizontal: 24),
                        ),
                        shape: WidgetStatePropertyAll(
                          RoundedRectangleBorder(
                            borderRadius: BorderRadiusGeometry.circular(16),
                            side: BorderSide(
                              color: Color(0xff3ea01d),
                              width: 2,
                              style: BorderStyle.solid,
                            ),
                          ),
                        ),
                      ),
                      onPressed: () => Get.to(() => SignInPage()),
                      child: Text("Sign Out"),
                    ),
                  ),
                ],
              ),
              Column(
                spacing: 16,
                children: [
                  MainPageCard(
                    image: "assets/images/User_attributes.png",
                    title: "Membership",
                    onTap: () =>
                        Get.to(() => MembershipPage(username: username)),
                  ),
                  MainPageCard(
                    image: "assets/images/Location_on.png",
                    title: "Studios",
                    onTap: () => Get.to(() => StudiosPage()),
                  ),
                  MainPageCard(
                    image: "assets/images/Icon.png",
                    title: "Workouts",
                    onTap: () => Get.to(() => WorkoutsPage(username: username)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MainPageCard extends StatelessWidget {
  const MainPageCard({
    super.key,
    required this.onTap,
    required this.image,
    required this.title,
  });
  final VoidCallback onTap;
  final String image;
  final String title;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: Get.height * .2,
      width: double.maxFinite,
      child: InkWell(
        onTap: onTap,
        child: Card(
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadiusGeometry.circular(16),
          ),
          elevation: 8,
          child: Stack(
            children: [
              Positioned(
                right: -170,
                top: -140,
                child: Container(
                  decoration: BoxDecoration(
                    color: Color(0xffdcebd7),
                    shape: BoxShape.circle,
                  ),
                  width: 350,
                  height: 350,
                ),
              ),
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  spacing: 12,
                  children: [
                    Image.asset(image, width: 50, height: 50),
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xff3ea01d),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
